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

/// Fallo al buscar o descargar una actualización, con un mensaje claro para la usuaria.
class UpdateException implements Exception {
  const UpdateException(this.message);
  final String message;

  static const String _noConnection =
      'No hay conexión a internet. Revisa tu red e inténtalo de nuevo.';
  static const String _notReady =
      'La nueva versión todavía no está lista para instalarse desde la app. Inténtalo más tarde.';

  /// Traduce errores de red, de disco o de formato en un mensaje comprensible.
  factory UpdateException.from(Object error, {bool downloading = false}) {
    if (error is UpdateException) return error;
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const UpdateException(
            'La conexión tardó demasiado. Inténtalo de nuevo con mejor señal.',
          );
        case DioExceptionType.connectionError:
          return const UpdateException(_noConnection);
        case DioExceptionType.badResponse:
          return _fromStatus(error.response?.statusCode, downloading);
        default:
          if (error.error is SocketException) {
            return const UpdateException(_noConnection);
          }
      }
    }
    if (error is FileSystemException) {
      return const UpdateException(
        'No se pudo guardar la actualización en el teléfono. Libera espacio e inténtalo de nuevo.',
      );
    }
    if (error is FormatException) {
      return const UpdateException(_notReady);
    }
    return UpdateException(
      downloading
          ? 'No se pudo descargar la actualización. Inténtalo de nuevo más tarde.'
          : 'No se pudo comprobar la versión. Inténtalo de nuevo más tarde.',
    );
  }

  static UpdateException _fromStatus(int? status, bool downloading) {
    if (status == 403 || status == 429) {
      return const UpdateException(
        'El servidor de actualizaciones recibió demasiadas consultas desde tu red. '
        'Inténtalo de nuevo en unos minutos.',
      );
    }
    if (status == 404) {
      return UpdateException(
        downloading
            ? 'La actualización ya no está disponible para descargar. Busca actualizaciones de nuevo.'
            : 'Todavía no hay una versión publicada para descargar.',
      );
    }
    if (status != null && status >= 500) {
      return const UpdateException(
        'El servidor de actualizaciones no está disponible ahora. Inténtalo más tarde.',
      );
    }
    final ref = status != null ? ' (código $status)' : '';
    return UpdateException(
      downloading
          ? 'No se pudo descargar la actualización$ref. Inténtalo de nuevo más tarde.'
          : 'No se pudo comprobar la versión$ref. Inténtalo de nuevo más tarde.',
    );
  }

  @override
  String toString() => 'UpdateException: $message';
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

/// Cliente de actualizaciones in-app vía GitHub Releases (repositorio configurado en [AppConfig.githubRepo]).
/// - Sin tokens incrustados en el APK.
/// - Verifica integridad de descarga por SHA-256 antes de invocar al instalador nativo.
/// - Limpia automáticamente los archivos `.apk` residuales al arrancar la app.
class GithubUpdaterService {
  GithubUpdaterService({
    Dio? dio,
    BiometricLockService? biometricLockService,
    Future<Directory> Function()? cacheDirectoryProvider,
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
        _biometricLockService = biometricLockService,
        _cacheDirectoryProvider = cacheDirectoryProvider ?? getTemporaryDirectory;

  static const MethodChannel _otaChannel = MethodChannel('app.luaciclo.android/ota');
  static const String _lastCheckPrefKey = 'lua_ota_last_check_ms';

  final Dio _dio;
  final BiometricLockService? _biometricLockService;
  final Future<Directory> Function() _cacheDirectoryProvider;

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
  /// Devuelve `null` si ya tienes la última versión; ante cualquier fallo lanza [UpdateException]
  /// con un mensaje claro (sin conexión, límite de consultas, publicación incompleta…).
  Future<ReleaseUpdateInfo?> checkForUpdate({bool force = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (!force) {
      final lastMs = prefs.getInt(_lastCheckPrefKey) ?? 0;
      if (nowMs - lastMs < AppConfig.otaCheckInterval.inMilliseconds) {
        return null;
      }
    }

    try {
      final candidate = await _fetchLatestManifest();

      final current = await PackageInfo.fromPlatform();
      final installedBuild = int.tryParse(current.buildNumber) ?? 0;
      final hasNewer = isNewerVersion(
        installedVersion: current.version,
        installedBuild: installedBuild,
        remoteVersion: candidate.version,
        remoteBuild: candidate.versionCode,
      );
      if (hasNewer &&
          (candidate.apkUrl.isEmpty ||
              !isAllowedDownloadUrl(candidate.apkUrl) ||
              !_sha256HexRegex.hasMatch(candidate.sha256))) {
        throw const UpdateException(
          'La nueva versión todavía no está lista para instalarse desde la app. '
          'Inténtalo más tarde.',
        );
      }

      // Registrar timestamp solo cuando la comprobación completa tuvo éxito
      await prefs.setInt(_lastCheckPrefKey, nowMs);
      return hasNewer ? candidate : null;
    } on UpdateException {
      rethrow;
    } catch (e) {
      throw UpdateException.from(e);
    }
  }

  /// Descarga el manifiesto `version.json` de la última release.
  /// Primero consulta la API de GitHub; si responde con límite de uso o con un error del
  /// servidor, lee el manifiesto directo de github.com, que no consume cuota de la API.
  Future<ReleaseUpdateInfo> _fetchLatestManifest() async {
    String manifestUrl;
    try {
      final response = await _dio.getUri<Map<String, dynamic>>(
        AppConfig.githubLatestReleaseUri,
      );
      manifestUrl = _manifestUrlFromRelease(response.data);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (e.type != DioExceptionType.badResponse || status == 404) rethrow;
      manifestUrl = AppConfig.githubLatestManifestUri.toString();
    }

    if (!isAllowedDownloadUrl(manifestUrl)) {
      throw const UpdateException(
        'La información de la actualización no viene de una fuente oficial de Lúa, '
        'así que se ignoró por seguridad.',
      );
    }

    // GitHub sirve assets de release con Content-Type: application/octet-stream,
    // por lo que ResponseType.plain evita errores de parseo automático de Dio.
    final manifestResp = await _dio.get<String>(
      manifestUrl,
      options: Options(
        responseType: ResponseType.plain,
        headers: const {'Accept': '*/*'},
      ),
    );
    final rawManifest = manifestResp.data;
    if (rawManifest == null || rawManifest.trim().isEmpty) {
      throw const FormatException('Manifiesto vacío');
    }
    final decoded = jsonDecode(rawManifest);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Manifiesto inválido');
    }
    return ReleaseUpdateInfo.fromVersionJson(decoded);
  }

  static String _manifestUrlFromRelease(Map<String, dynamic>? release) {
    final assets = (release?['assets'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>();
    for (final asset in assets) {
      final url = asset['browser_download_url'];
      if (asset['name'] == 'version.json' && url is String) return url;
    }
    throw const UpdateException(
      'La nueva versión todavía no está lista para instalarse desde la app. '
      'Inténtalo más tarde.',
    );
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
        'La actualización no viene de una fuente oficial de Lúa, así que se canceló por seguridad.',
      );
    }

    final expectedHash = release.sha256.toLowerCase().trim();
    if (!_sha256HexRegex.hasMatch(expectedHash)) {
      throw const OtaSecurityException(
        'La publicación de la actualización está incompleta, así que no se descargó. '
        'Inténtalo más tarde.',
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
        options: Options(headers: const {'Accept': '*/*'}),
        onReceiveProgress: (received, total) {
          if (total > 0) {
            onProgress((received / total).clamp(0.0, 1.0));
          }
        },
      );
    } catch (e) {
      if (await targetFile.exists()) {
        try {
          await targetFile.delete();
        } catch (_) {}
      }
      if (e is DioException && e.type == DioExceptionType.cancel) rethrow;
      throw UpdateException.from(e, downloading: true);
    }

    // Verificar integridad obligatoria de la descarga mediante SHA-256
    final digest = await computeFileSha256(targetFile);
    if (digest.toLowerCase() != expectedHash) {
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      throw const OtaSecurityException(
        'La descarga no pasó la verificación de seguridad y se descartó. Inténtalo de nuevo.',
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
    try {
      await _otaChannel.invokeMethod<bool>('openUnknownSourcesSettings');
    } on PlatformException {
      throw const UpdateException(
        'No se pudieron abrir los ajustes de Android. Activa el permiso en '
        'Ajustes › Apps › Lúa › Instalar apps desconocidas.',
      );
    }
  }

  /// Invoca al PackageInstaller nativo de Android mediante FileProvider.
  Future<void> launchNativeInstaller(File apkFile) async {
    _biometricLockService?.markFireAndForgetOsIntent();
    try {
      await _otaChannel.invokeMethod<bool>(
        'installApk',
        {'apkPath': apkFile.path},
      );
    } on PlatformException {
      throw const UpdateException(
        'No se pudo abrir el instalador de Android. Inténtalo de nuevo.',
      );
    }
  }

  Future<Directory> _getOtaCacheDir() async {
    final cache = await _cacheDirectoryProvider();
    return Directory(p.join(cache.path, 'ota_updates'));
  }
}
