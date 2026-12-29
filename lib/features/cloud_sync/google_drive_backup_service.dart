import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:workmanager/workmanager.dart';

import '../../core/database/app_database.dart';
import '../../core/security/biometric_lock_service.dart';
import '../../core/security/envelope_backup_crypto.dart';
import '../../core/security/local_key_manager.dart';
import 'backup_payload_service.dart';
import 'drive_backup_exception.dart';

const String kLuaDailyBackupTask = 'lua_daily_encrypted_drive_backup';

/// Punto de entrada de WorkManager para respaldos nocturnos automáticos sin Activity.
@pragma('vm:entry-point')
void luaWorkmanagerDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != kLuaDailyBackupTask) return true;
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final keyManager = LocalKeyManager();
      final dbKeyHex = await keyManager.readDatabaseKeyHex();
      if (dbKeyHex == null) return false;
      final db = await AppDatabase.openEncrypted(encryptionKeyHex: dbKeyHex);
      try {
        final driveService = GoogleDriveBackupService(
          db: db,
          keyManager: keyManager,
        );
        await driveService.runSilentBackgroundBackup();
      } finally {
        await db.close();
      }
      return true;
    } catch (_) {
      return false;
    }
  });
}

class DriveBackupFileMeta {
  const DriveBackupFileMeta({
    required this.id,
    required this.name,
    required this.modifiedTime,
    required this.sizeBytes,
  });

  final String id;
  final String name;
  final String modifiedTime;
  final int sizeBytes;
}

/// Respaldo cifrado directo hacia el contenedor privado `appDataFolder` de Google Drive.
/// - Solicita únicamente el alcance mínimo `drive.appdata`.
/// - Conserva historial rotativo de las últimas 5 copias completas `.luabackup`.
/// - Ejecuta respaldos silenciosos nocturnos mediante `WorkManager` usando DEK y bloques A/B verificados.
class GoogleDriveBackupService {
  GoogleDriveBackupService({
    required this.db,
    required this.keyManager,
    this.biometricLockService,
    Dio? dio,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 40),
              ),
            );

  static const String driveAppDataScope =
      'https://www.googleapis.com/auth/drive.appdata';
  static const int maxRollingCopies = 5;

  final AppDatabase db;
  final LocalKeyManager keyManager;
  final BiometricLockService? biometricLockService;
  final Dio _dio;

  /// En Android la app se identifica ante Google por paquete + huella SHA-1 de la firma;
  /// no se envía ningún `serverClientId` porque no se usa token de identidad en un servidor.
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: const [driveAppDataScope],
  );
  String? _cachedAccessToken;

  /// Inicializa la tarea periódica diaria en segundo plano (Wi-Fi por defecto).
  /// Usa `ExistingPeriodicWorkPolicy.keep` para no reiniciar el ciclo de 24 h al abrir la app.
  static Future<void> registerBackgroundSchedule({bool wifiOnly = true}) async {
    await Workmanager().initialize(luaWorkmanagerDispatcher);
    await Workmanager().registerPeriodicTask(
      kLuaDailyBackupTask,
      kLuaDailyBackupTask,
      frequency: const Duration(hours: 24),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(
        networkType: wifiOnly ? NetworkType.unmetered : NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
    );
  }

  /// Cancela la tarea periódica de respaldo en segundo plano (usado en borrado total).
  static Future<void> cancelBackgroundSchedule() async {
    try {
      await Workmanager().cancelByUniqueName(kLuaDailyBackupTask);
    } catch (_) {
      // No-op fuera de Android
    }
  }

  /// Inicia sesión con Google en primer plano solicitando solo `drive.appdata`.
  /// Devuelve `false` si la usuaria cierra el selector de cuenta sin elegir una;
  /// cualquier otro fallo se lanza como [DriveBackupException] con un mensaje claro.
  /// Nunca persiste el correo electrónico en texto plano: guarda un identificador opaco SHA-256.
  Future<bool> connectGoogleAccount() async {
    biometricLockService?.markInternalOsIntentInProgress();
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return false;

      final auth = await account.authentication;
      final token = auth.accessToken;
      if (token == null || token.isEmpty) {
        throw const DriveBackupException(
          'Google no concedió el permiso para usar Drive. '
          'Inténtalo de nuevo y acepta el permiso cuando se te pida.',
        );
      }
      _cachedAccessToken = token;

      final opaqueId = sha256.convert(utf8.encode(account.id)).toString().substring(0, 16);
      await _upsertCloudState(opaqueAccountId: opaqueId);
      return true;
    } on DriveBackupException {
      rethrow;
    } on PlatformException catch (e) {
      throw DriveBackupException.from(e);
    } finally {
      biometricLockService?.finishInternalOsIntent();
    }
  }

  Future<void> disconnectGoogleAccount() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    _cachedAccessToken = null;
    await keyManager.clearCloudAndBackupKeys();
    await (db.delete(db.estadoRespaldoNube)
          ..where((t) => t.proveedor.equals('google_drive')))
        .go();
  }

  /// Configura o rota la contraseña de respaldo + genera un nuevo código de recuperación.
  /// La DEK y el encabezado A/B solo se persisten tras confirmar la subida, para nunca dejar
  /// a WorkManager cifrando con un código de recuperación que la usuaria no vio.
  /// Devuelve el código de recuperación; si la subida falla lanza [DriveBackupException].
  Future<String> configureBackupPassphraseAndUpload({
    required String backupPassword,
    bool rotateExistingDek = false,
  }) async {
    final existingDek = rotateExistingDek ? null : await keyManager.readBackupDek();
    final candidateDek = existingDek ?? LocalKeyManager.generateRandomBytes(32);

    final recoveryCode = EnvelopeBackupCrypto.generateRecoveryCode();
    final payload = await BackupPayloadService(db).exportLogicalPayload();
    final logicalHash = EnvelopeBackupCrypto.computeDeterministicLogicalHash(payload);

    final encryptedBytes = await EnvelopeBackupCrypto.encryptEnvelope(
      logicalPayload: payload,
      dek: candidateDek,
      backupPassword: backupPassword,
      recoveryCode: recoveryCode,
    );

    final header = EnvelopeBackupCrypto.extractHeader(encryptedBytes);

    final token = await _requireAccessToken();
    await _uploadBytesAndRotate(
      accessToken: token,
      encryptedBytes: encryptedBytes,
    );
    await keyManager.saveBackupDekAndHeader(dek: candidateDek, header: header);
    await _upsertCloudState(
      logicalHash: logicalHash,
      lastBackupIso: DateTime.now().toUtc().toIso8601String(),
    );
    return recoveryCode;
  }

  /// Ejecuta un respaldo silencioso (nocturno vía WorkManager o tras evento crítico).
  /// Solo cifra si la DEK y el encabezado A/B existen y coinciden en huella SHA-256.
  /// Omite la subida si el hash lógico determinístico no cambió.
  Future<bool> runSilentBackgroundBackup({bool forceUpload = false}) async {
    final material = await keyManager.readVerifiedBackupMaterial();
    if (material == null) return false;

    final token = await _acquireSilentAccessToken();
    if (token == null) return false;

    final payload = await BackupPayloadService(db).exportLogicalPayload();
    final logicalHash = EnvelopeBackupCrypto.computeDeterministicLogicalHash(payload);

    final existingState = await (db.select(db.estadoRespaldoNube)
          ..where((t) => t.proveedor.equals('google_drive'))
          ..limit(1))
        .getSingleOrNull();

    if (!forceUpload &&
        existingState != null &&
        existingState.hashContenidoLogico == logicalHash) {
      return true; // Sin cambios nuevos; omitimos subida redundante
    }

    final header = material.header;
    final encrypted = await EnvelopeBackupCrypto.encryptSilentWithExistingWrappers(
      logicalPayload: payload,
      dek: material.dek,
      existingWrappedBlockA:
          Map<String, dynamic>.from(header['wrapped_dek_password'] as Map),
      existingWrappedBlockB:
          Map<String, dynamic>.from(header['wrapped_dek_recovery'] as Map),
      argon2Params: Argon2Params.fromJson(
        Map<String, dynamic>.from(header['kdf'] as Map),
      ),
    );

    await _uploadBytesAndRotate(
      accessToken: token,
      encryptedBytes: encrypted,
    );
    await _upsertCloudState(
      logicalHash: logicalHash,
      lastBackupIso: DateTime.now().toUtc().toIso8601String(),
    );
    return true;
  }

  /// Lista únicamente las copias `.luabackup` válidas almacenadas en `appDataFolder`.
  Future<List<DriveBackupFileMeta>> listCloudBackups() async {
    return _listBackups(await _requireAccessToken());
  }

  Future<List<DriveBackupFileMeta>> _listBackups(String token) async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        'https://www.googleapis.com/drive/v3/files',
        queryParameters: const {
          'spaces': 'appDataFolder',
          'fields': 'files(id,name,modifiedTime,size)',
          'orderBy': 'modifiedTime desc',
          'pageSize': 20,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final files = (resp.data?['files'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(
            (f) => DriveBackupFileMeta(
              id: f['id'] as String? ?? '',
              name: f['name'] as String? ?? '',
              modifiedTime: f['modifiedTime'] as String? ?? '',
              sizeBytes: int.tryParse(f['size']?.toString() ?? '0') ?? 0,
            ),
          )
          .where((f) => f.id.isNotEmpty && f.name.toLowerCase().endsWith('.luabackup'))
          .toList();
      return files;
    } on DioException catch (e) {
      throw DriveBackupException.from(e);
    }
  }

  /// Descarga la copia más reciente válida desde Google Drive `appDataFolder` y la restaura.
  /// Si el archivo más reciente está corrupto/dañado, intenta con la siguiente copia disponible
  /// (nunca hace fallback si la contraseña/código de recuperación es incorrecto).
  Future<void> restoreLatestFromDrive({
    required String secret,
    required bool useRecoveryCode,
  }) async {
    final token = await _requireAccessToken();
    final files = await _listBackups(token);
    if (files.isEmpty) {
      throw const DriveBackupException(
        'No encontramos respaldos de Lúa en esta cuenta de Google Drive. '
        'Verifica que sea la misma cuenta con la que hiciste el respaldo.',
      );
    }

    Object? lastCorruptionError;
    for (final candidate in files.take(maxRollingCopies)) {
      Uint8List bytes;
      try {
        final resp = await _dio.get<List<int>>(
          'https://www.googleapis.com/drive/v3/files/${candidate.id}',
          queryParameters: const {'alt': 'media'},
          options: Options(
            headers: {'Authorization': 'Bearer $token'},
            responseType: ResponseType.bytes,
          ),
        );
        bytes = Uint8List.fromList(resp.data ?? const []);
      } on DioException catch (e) {
        throw DriveBackupException.from(e);
      }

      if (bytes.isEmpty) {
        lastCorruptionError = BackupDecryptionException('El archivo de respaldo está vacío.');
        continue;
      }

      try {
        final decrypted = useRecoveryCode
            ? await EnvelopeBackupCrypto.decryptWithRecoveryCode(
                encryptedBytes: bytes,
                recoveryCode: secret,
              )
            : await EnvelopeBackupCrypto.decryptWithPassword(
                encryptedBytes: bytes,
                backupPassword: secret,
              );

        final previousCloudState = await (db.select(db.estadoRespaldoNube)
              ..where((t) => t.proveedor.equals('google_drive'))
              ..limit(1))
            .getSingleOrNull();
        await BackupPayloadService(db).importLogicalPayload(decrypted.payload);
        final header = EnvelopeBackupCrypto.extractHeader(bytes);
        await keyManager.saveBackupDekAndHeader(dek: decrypted.dek, header: header);
        final restoredHash =
            EnvelopeBackupCrypto.computeDeterministicLogicalHash(decrypted.payload);
        await _upsertCloudState(
          opaqueAccountId: previousCloudState?.idCuentaOpaco,
          logicalHash: restoredHash,
          lastBackupIso: candidate.modifiedTime.isNotEmpty
              ? candidate.modifiedTime
              : decrypted.createdAtUtc,
        );
        return;
      } on BackupDecryptionException catch (e) {
        if (e.isWrongSecret || e.isVersionMismatch) {
          rethrow;
        }
        lastCorruptionError = e;
      }
    }

    if (lastCorruptionError != null) {
      throw lastCorruptionError;
    }
    throw const DriveBackupException('No fue posible restaurar ninguna copia de respaldo.');
  }

  Future<String?> _acquireSilentAccessToken() async {
    final cached = _cachedAccessToken;
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final account = await _googleSignIn.signInSilently(suppressErrors: true);
      if (account == null) return null;
      final auth = await account.authentication;
      final token = auth.accessToken;
      if (token != null && token.isNotEmpty) {
        _cachedAccessToken = token;
      }
      return token;
    } catch (_) {
      return null;
    }
  }

  /// Token de acceso para acciones iniciadas por la usuaria: si Google ya no lo entrega
  /// (sesión caducada o cuenta desvinculada) se avisa en lugar de fallar en silencio.
  Future<String> _requireAccessToken() async {
    final token = await _acquireSilentAccessToken();
    if (token == null || token.isEmpty) {
      throw const DriveBackupException(
        'Tu sesión de Google caducó. Vuelve a vincular tu cuenta.',
      );
    }
    return token;
  }

  Future<void> _uploadBytesAndRotate({
    required String accessToken,
    required Uint8List encryptedBytes,
  }) async {
    final fileName =
        'lua_backup_${DateTime.now().toUtc().millisecondsSinceEpoch}.luabackup';
    const boundary = 'lua_drive_multipart_boundary_v1';
    final metadataJson = jsonEncode({
      'name': fileName,
      'parents': ['appDataFolder'],
      'mimeType': 'application/octet-stream',
    });

    final bodyBuilder = BytesBuilder()
      ..add(utf8.encode('--$boundary\r\n'))
      ..add(utf8.encode('Content-Type: application/json; charset=UTF-8\r\n\r\n'))
      ..add(utf8.encode('$metadataJson\r\n'))
      ..add(utf8.encode('--$boundary\r\n'))
      ..add(utf8.encode('Content-Type: application/octet-stream\r\n\r\n'))
      ..add(encryptedBytes)
      ..add(utf8.encode('\r\n--$boundary--\r\n'));

    final Response<Map<String, dynamic>> uploadResp;
    try {
      uploadResp = await _dio.post<Map<String, dynamic>>(
        'https://www.googleapis.com/upload/drive/v3/files',
        queryParameters: const {'uploadType': 'multipart', 'fields': 'id,name,size'},
        data: bodyBuilder.toBytes(),
        options: Options(
          headers: {
            'Authorization': 'Bearer $accessToken',
            'Content-Type': 'multipart/related; boundary=$boundary',
          },
        ),
      );
    } on DioException catch (e) {
      throw DriveBackupException.from(e);
    }

    final uploadedId = uploadResp.data?['id'] as String?;
    if (uploadResp.statusCode != 200 || uploadedId == null || uploadedId.isEmpty) {
      throw const DriveBackupException(
        'Google Drive no confirmó que el respaldo se guardó. Inténtalo de nuevo.',
      );
    }

    // Rotación no fatal tras confirmar la subida: un fallo al borrar copias
    // viejas nunca debe ocultar el código de recuperación ni abortar el respaldo.
    try {
      final files = await _listBackups(accessToken);
      if (files.length > maxRollingCopies) {
        for (final old in files.sublist(maxRollingCopies)) {
          if (old.id == uploadedId) continue;
          await _dio.delete<void>(
            'https://www.googleapis.com/drive/v3/files/${old.id}',
            options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
          );
        }
      }
    } catch (_) {
      // Mejor esfuerzo: la copia nueva ya quedó confirmada en appDataFolder.
    }
  }

  Future<void> _upsertCloudState({
    String? opaqueAccountId,
    String? logicalHash,
    String? lastBackupIso,
  }) async {
    final existing = await (db.select(db.estadoRespaldoNube)
          ..where((t) => t.proveedor.equals('google_drive'))
          ..limit(1))
        .getSingleOrNull();

    if (existing == null) {
      await db.into(db.estadoRespaldoNube).insert(
            EstadoRespaldoNubeCompanion.insert(
              proveedor: 'google_drive',
              idCuentaOpaco: Value(opaqueAccountId ?? ''),
              hashContenidoLogico: Value(logicalHash ?? ''),
              ultimoRespaldoExitoso: Value(lastBackupIso),
            ),
          );
    } else {
      await (db.update(db.estadoRespaldoNube)
            ..where((t) => t.id.equals(existing.id)))
          .write(
        EstadoRespaldoNubeCompanion(
          idCuentaOpaco: opaqueAccountId != null
              ? Value(opaqueAccountId)
              : const Value.absent(),
          hashContenidoLogico:
              logicalHash != null ? Value(logicalHash) : const Value.absent(),
          ultimoRespaldoExitoso: lastBackupIso != null
              ? Value(lastBackupIso)
              : const Value.absent(),
        ),
      );
    }
  }
}
