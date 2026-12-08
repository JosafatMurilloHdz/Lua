import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_config.dart';
import '../../core/security/biometric_lock_service.dart';

/// Excepción específica para fallos de seguridad o integridad (SHA-256 / origen HTTPS)
/// durante la descarga OTA, distinguible de errores de red o cancelaciones.
class OtaSecurityException implements Exception {
  const OtaSecurityException(this.message);
  final String message;

  @override
  String toString() => 'OtaSecurityException: $message';
}

class ReleaseUpdateInfo {
  const ReleaseUpdateInfo({
    required this.version,
    required this.versionCode,
    required this.apkUrl,
    required this.sizeMb,
    required this.sha256,
    required this.changelog,
    required this.publishedAt,
  });

  final String version;
  final int versionCode;
  final String apkUrl;
  final double sizeMb;
  final String sha256;
  final String changelog;
  final String publishedAt;

  factory ReleaseUpdateInfo.fromVersionJson(Map<String, dynamic> json) {
    return ReleaseUpdateInfo(
      version: json['version'] as String? ?? '0.0.0',
      versionCode: (json['versionCode'] as num?)?.toInt() ?? 0,
      apkUrl: json['apkUrl'] as String? ?? '',
      sizeMb: (json['sizeMb'] as num?)?.toDouble() ?? 0.0,
      sha256: (json['sha256'] as String? ?? '').toLowerCase().trim(),
      changelog: json['changelog'] as String? ??
          'Mejoras de rendimiento y estabilidad en Lúa.',
      publishedAt: json['publishedAt'] as String? ?? '',
    );
  }
}

/// Cliente de actualizaciones in-app vía GitHub Releases (repositorio público `lua-ciclo`).
/// - Sin tokens incrustados en el APK.
/// - Verifica integridad de descarga por SHA-256 antes de invocar al instalador nativo.
/// - Limpia automáticamente los archivos `.apk` residuales al arrancar la app.
class GithubUpdaterService {
  GithubUpdaterService({
    Dio? dio,
    BiometricLockService? biometricLockService,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 60),
                headers: const {
                  'Accept': 'application/vnd.github+json',
                  'User-Agent': 'LuaCiclo-Android-OTA',
                },
              ),
            ),
        _biometricLockService = biometricLockService;

  static const MethodChannel _otaChannel = MethodChannel('app.luaciclo.android/ota');
  static const String _lastCheckPrefKey = 'lua_ota_last_check_ms';

  final Dio _dio;
  final BiometricLockService? _biometricLockService;

  /// Limpia archivos `.apk` residuales de actualizaciones anteriores al abrir Lúa.
  Future<void> cleanupResidualApks() async {
    try {
      final dir = await _getOtaCacheDir();
      if (!await dir.exists()) return;
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.toLowerCase().endsWith('.apk')) {
          try {
            await entity.delete();
          } catch (_) {
            // Continuar con el resto de archivos
          }
        }
      }
    } catch (_) {
      // Fallo no crítico en limpieza de caché
    }
  }

  /// Comprueba si existe una nueva release en GitHub.
  /// Si [force] es falso, respeta el intervalo mínimo de 12 horas para ahorrar batería y datos.
  Future<ReleaseUpdateInfo?> checkForUpdate({bool force = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (!force) {
      final lastMs = prefs.getInt(_lastCheckPrefKey) ?? 0;
      if (nowMs - lastMs < AppConfig.otaCheckInterval.inMilliseconds) {
        return null;
      }
    }

    final response = await _dio.getUri<Map<String, dynamic>>(
      AppConfig.githubLatestReleaseUri,
    );

    final data = response.data;
    if (data == null) return null;

    final assets = (data['assets'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();

    final versionAsset = assets.cast<Map<String, dynamic>?>().firstWhere(
          (a) => a?['name'] == 'version.json',
          orElse: () => null,
        );

    ReleaseUpdateInfo? candidate;
    if (versionAsset != null && versionAsset['browser_download_url'] is String) {
      final manifestUrl = versionAsset['browser_download_url'] as String;
      if (!isAllowedDownloadUrl(manifestUrl)) {
        return null;
      }
      // GitHub sirve assets de release con Content-Type: application/octet-stream,
      // por lo que ResponseType.plain evita errores de parseo automático de Dio.
      final manifestResp = await _dio.get<String>(
        manifestUrl,
        options: Options(responseType: ResponseType.plain),
      );
      final rawManifest = manifestResp.data;
      if (rawManifest != null && rawManifest.trim().isNotEmpty) {
        final decoded = jsonDecode(rawManifest);
        if (decoded is Map<String, dynamic>) {
          candidate = ReleaseUpdateInfo.fromVersionJson(decoded);
        }
      }
    }

    // Registrar timestamp solo cuando la comprobación completa del manifiesto tuvo éxito
    await prefs.setInt(_lastCheckPrefKey, nowMs);

    if (candidate == null || candidate.apkUrl.isEmpty) return null;
    if (!isAllowedDownloadUrl(candidate.apkUrl)) return null;
    if (!_sha256HexRegex.hasMatch(candidate.sha256)) return null;

    final current = await PackageInfo.fromPlatform();
    final installedBuild = int.tryParse(current.buildNumber) ?? 0;
    final hasNewer = isNewerVersion(
      installedVersion: current.version,
      installedBuild: installedBuild,
      remoteVersion: candidate.version,
      remoteBuild: candidate.versionCode,
    );

    return hasNewer ? candidate : null;
  }

  /// Verifica que la URL de descarga sea HTTPS y pertenezca a los dominios oficiales de GitHub.
  static bool isAllowedDownloadUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return false;
    }
    final host = uri.host.toLowerCase();
    return host == 'github.com' ||
        host.endsWith('.github.com') ||
        host == 'githubusercontent.com' ||
        host.endsWith('.githubusercontent.com');
  }

  /// Comparación por versionCode (prioritario en Android) + semver.
  /// Si ambos builds son positivos y `remoteBuild <= installedBuild`, siempre devuelve `false`
  /// para impedir proponer downgrades que Android rechazaría.
  static bool isNewerVersion({
    required String installedVersion,
    required int installedBuild,
    required String remoteVersion,
    required int remoteBuild,
  }) {
    if (remoteBuild > 0 && installedBuild > 0) {
      if (remoteBuild > installedBuild) return true;
      if (remoteBuild <= installedBuild) return false;
    }
    final instParts = installedVersion
        .replaceFirst(RegExp(r'^v'), '')
        .split('.')
        .map((s) => int.tryParse(s) ?? 0)
        .toList();
    final remParts = remoteVersion
        .replaceFirst(RegExp(r'^v'), '')
        .split('.')
        .map((s) => int.tryParse(s) ?? 0)
        .toList();
    final len = instParts.length > remParts.length ? instParts.length : remParts.length;
    for (var i = 0; i < len; i++) {
      final a = i < instParts.length ? instParts[i] : 0;
      final b = i < remParts.length ? remParts[i] : 0;
      if (b > a) return true;
      if (b < a) return false;
    }
    return false;
  }

  static final RegExp _sha256HexRegex = RegExp(r'^[0-9a-f]{64}$');

  /// Descarga el APK con reporte de progreso, valida obligatoriamente su SHA-256 y devuelve el archivo listo.
  Future<File> downloadAndVerifyApk({
    required ReleaseUpdateInfo release,
    required void Function(double progress) onProgress,
    CancelToken? cancelToken,
  }) async {
    if (!isAllowedDownloadUrl(release.apkUrl)) {
      throw const OtaSecurityException(
        'La URL de descarga no pertenece a GitHub HTTPS. Se canceló por seguridad.',
      );
    }

    final expectedHash = release.sha256.toLowerCase().trim();
    if (!_sha256HexRegex.hasMatch(expectedHash)) {
      throw const OtaSecurityException(
        'La publicación no incluye un código SHA-256 válido. Se canceló la descarga por seguridad.',
      );
    }

    final dir = await _getOtaCacheDir();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final safeVersion = release.version.replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '_');
    final targetFile = File(p.join(dir.path, 'lua_$safeVersion.apk'));
    if (await targetFile.exists()) {
      await targetFile.delete();
    }

    try {
      await _dio.download(
        release.apkUrl,
        targetFile.path,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            onProgress((received / total).clamp(0.0, 1.0));
          }
        },
      );
    } catch (_) {
      if (await targetFile.exists()) {
        try {
          await targetFile.delete();
        } catch (_) {}
      }
      rethrow;
    }

    // Verificar integridad obligatoria de la descarga mediante SHA-256
    final digest = await computeFileSha256(targetFile);
    if (digest.toLowerCase() != expectedHash) {
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      throw const OtaSecurityException(
        'La verificación SHA-256 de la descarga falló. Se eliminó el archivo por seguridad.',
      );
    }

    return targetFile;
  }

  static Future<String> computeFileSha256(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString().toLowerCase();
  }

  Future<bool> canRequestPackageInstalls() async {
    try {
      return await _otaChannel.invokeMethod<bool>('canRequestPackageInstalls') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> openUnknownSourcesSettings() async {
    _biometricLockService?.markFireAndForgetOsIntent();
    await _otaChannel.invokeMethod<bool>('openUnknownSourcesSettings');
  }

  /// Invoca al PackageInstaller nativo de Android mediante FileProvider.
  Future<void> launchNativeInstaller(File apkFile) async {
    _biometricLockService?.markFireAndForgetOsIntent();
    await _otaChannel.invokeMethod<bool>(
      'installApk',
      {'apkPath': apkFile.path},
    );
  }

  Future<Directory> _getOtaCacheDir() async {
    final cache = await getTemporaryDirectory();
    return Directory(p.join(cache.path, 'ota_updates'));
  }
}
