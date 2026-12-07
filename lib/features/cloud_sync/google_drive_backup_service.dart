import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/security/biometric_lock_service.dart';
import '../../core/security/envelope_backup_crypto.dart';
import '../../core/security/local_key_manager.dart';
import 'backup_payload_service.dart';

const String kLuaDailyBackupTask = 'lua_daily_encrypted_drive_backup';
const String _prefEnvelopeHeaderKey = 'lua_backup_envelope_header_v1';

/// Punto de entrada de WorkManager para respaldos nocturnos automáticos sin Activity.
@pragma('vm:entry-point')
void luaWorkmanagerDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != kLuaDailyBackupTask) return true;
    try {
      final keyManager = LocalKeyManager();
      final dbKeyHex = await keyManager.getOrCreateDatabaseKeyHex();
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
/// - Ejecuta respaldos silenciosos nocturnos mediante `WorkManager` usando la DEK del Keystore.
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

  GoogleSignIn _createGoogleSignIn() {
    return GoogleSignIn(
      scopes: const [driveAppDataScope],
      serverClientId: AppConfig.googleOAuthClientId.isEmpty
          ? null
          : AppConfig.googleOAuthClientId,
    );
  }

  /// Inicializa la tarea periódica diaria en segundo plano (Wi-Fi por defecto).
  static Future<void> registerBackgroundSchedule({bool wifiOnly = true}) async {
    await Workmanager().initialize(luaWorkmanagerDispatcher);
    await Workmanager().registerPeriodicTask(
      kLuaDailyBackupTask,
      kLuaDailyBackupTask,
      frequency: const Duration(hours: 24),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      constraints: Constraints(
        networkType: wifiOnly ? NetworkType.unmetered : NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
    );
  }

  /// Inicia sesión con Google en primer plano solicitando solo `drive.appdata`.
  /// Nunca persiste el correo electrónico en texto plano: guarda un identificador opaco SHA-256.
  Future<bool> connectGoogleAccount() async {
    biometricLockService?.markInternalOsIntentInProgress();
    final googleSignIn = _createGoogleSignIn();
    final account = await googleSignIn.signIn();
    if (account == null) return false;

    final auth = await account.authentication;
    if (auth.accessToken == null || auth.accessToken!.isEmpty) {
      return false;
    }

    final opaqueId = sha256.convert(utf8.encode(account.id)).toString().substring(0, 16);
    await _upsertCloudState(opaqueAccountId: opaqueId);
    return true;
  }

  Future<void> disconnectGoogleAccount() async {
    final googleSignIn = _createGoogleSignIn();
    await googleSignIn.signOut();
    await keyManager.saveGoogleRefreshToken(null);
    await (db.delete(db.estadoRespaldoNube)
          ..where((t) => t.proveedor.equals('google_drive')))
        .go();
  }

  /// Configura o rota la contraseña de respaldo + genera un nuevo código de recuperación,
  /// creando una DEK fresca y guardando el encabezado de doble envoltura para WorkManager.
  Future<({String recoveryCode, bool uploaded})> configureBackupPassphraseAndUpload({
    required String backupPassword,
    bool rotateExistingDek = false,
  }) async {
    final dek = rotateExistingDek
        ? await keyManager.rotateBackupDek()
        : await keyManager.getOrCreateBackupDek();
    final recoveryCode = EnvelopeBackupCrypto.generateRecoveryCode();
    final payload = await BackupPayloadService(db).exportLogicalPayload();
    final logicalHash = EnvelopeBackupCrypto.computeDeterministicLogicalHash(payload);

    final encryptedBytes = await EnvelopeBackupCrypto.encryptEnvelope(
      logicalPayload: payload,
      dek: dek,
      backupPassword: backupPassword,
      recoveryCode: recoveryCode,
    );

    // Guardar bloques envueltos A y B (ya cifrados con Argon2id) para respaldos nocturnos silenciosos
    final header = EnvelopeBackupCrypto.extractHeader(encryptedBytes);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefEnvelopeHeaderKey, jsonEncode(header));

    var uploaded = false;
    final token = await _acquireSilentAccessToken();
    if (token != null) {
      await _uploadBytesAndRotate(
        accessToken: token,
        encryptedBytes: encryptedBytes,
      );
      await _upsertCloudState(
        logicalHash: logicalHash,
        lastBackupIso: DateTime.now().toUtc().toIso8601String(),
      );
      uploaded = true;
    }

    return (recoveryCode: recoveryCode, uploaded: uploaded);
  }

  /// Ejecuta un respaldo silencioso (nocturno vía WorkManager o tras evento crítico).
  /// Omite la subida si el hash lógico determinístico no cambió.
  Future<bool> runSilentBackgroundBackup({bool forceUpload = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final rawHeader = prefs.getString(_prefEnvelopeHeaderKey);
    if (rawHeader == null || rawHeader.isEmpty) return false;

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

    final header = jsonDecode(rawHeader) as Map<String, dynamic>;
    final dek = await keyManager.getOrCreateBackupDek();
    final encrypted = await EnvelopeBackupCrypto.encryptSilentWithExistingWrappers(
      logicalPayload: payload,
      dek: dek,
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

  /// Lista las copias `.luabackup` almacenadas en `appDataFolder` (hasta 5).
  Future<List<DriveBackupFileMeta>> listCloudBackups() async {
    final token = await _acquireSilentAccessToken();
    if (token == null) return const [];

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
        .toList();
    return files;
  }

  /// Descarga la copia más reciente desde Google Drive `appDataFolder` y la restaura.
  Future<void> restoreLatestFromDrive({
    required String secret,
    required bool useRecoveryCode,
  }) async {
    final token = await _acquireSilentAccessToken();
    if (token == null) {
      throw Exception('Conecta primero tu cuenta de Google Drive.');
    }
    final files = await listCloudBackups();
    if (files.isEmpty) {
      throw Exception('No se encontraron copias de respaldo en tu Google Drive.');
    }

    final latest = files.first;
    final resp = await _dio.get<List<int>>(
      'https://www.googleapis.com/drive/v3/files/${latest.id}',
      queryParameters: const {'alt': 'media'},
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.bytes,
      ),
    );
    final bytes = Uint8List.fromList(resp.data ?? const []);
    final decrypted = useRecoveryCode
        ? await EnvelopeBackupCrypto.decryptWithRecoveryCode(
            encryptedBytes: bytes,
            recoveryCode: secret,
          )
        : await EnvelopeBackupCrypto.decryptWithPassword(
            encryptedBytes: bytes,
            backupPassword: secret,
          );

    await BackupPayloadService(db).importLogicalPayload(decrypted.payload);
    await keyManager.saveBackupDek(decrypted.dek);

    final header = EnvelopeBackupCrypto.extractHeader(bytes);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefEnvelopeHeaderKey, jsonEncode(header));
  }

  Future<String?> _acquireSilentAccessToken() async {
    try {
      final googleSignIn = _createGoogleSignIn();
      final account = await googleSignIn.signInSilently(suppressErrors: true);
      if (account == null) return null;
      final auth = await account.authentication;
      return auth.accessToken;
    } catch (_) {
      return null;
    }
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

    await _dio.post<Map<String, dynamic>>(
      'https://www.googleapis.com/upload/drive/v3/files',
      queryParameters: const {'uploadType': 'multipart'},
      data: bodyBuilder.toBytes(),
      options: Options(
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'multipart/related; boundary=$boundary',
        },
      ),
    );

    // Rotación estricta: conservar únicamente las últimas 5 copias completas
    final files = await listCloudBackups();
    if (files.length > maxRollingCopies) {
      for (final old in files.sublist(maxRollingCopies)) {
        await _dio.delete<void>(
          'https://www.googleapis.com/drive/v3/files/${old.id}',
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
        );
      }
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
