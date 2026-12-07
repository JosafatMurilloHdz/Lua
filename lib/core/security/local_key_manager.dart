import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Excepción lanzada cuando existe una base cifrada en disco pero falta su llave en Android Keystore.
/// Impide sobrescribir silenciosamente la llave y permite mostrar recuperación guiada.
class DatabaseKeyMissingException implements Exception {
  DatabaseKeyMissingException(this.message);
  final String message;

  @override
  String toString() => 'DatabaseKeyMissingException: $message';
}

/// Material criptográfico verificado para respaldos silenciosos en segundo plano.
class BackupEnvelopeMaterial {
  const BackupEnvelopeMaterial({
    required this.dek,
    required this.header,
    required this.dekSha256,
  });

  final Uint8List dek;
  final Map<String, dynamic> header;
  final String dekSha256;
}

/// Administra la llave AES-256 de SQLCipher y la llave DEK de respaldos en Android Keystore.
/// Las llaves NO exigen biometría en el acceso al Keystore para permitir respaldos nocturnos
/// silenciosos mediante WorkManager. La biometría protege el acceso visual a la interfaz.
class LocalKeyManager {
  LocalKeyManager({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
              ),
            );

  static const String _dbKeyStorageName = 'lua_sqlcipher_key_v1';
  static const String _backupDekStorageName = 'lua_backup_dek_v1';
  static const String _backupHeaderStorageName = 'lua_backup_envelope_header_v2';
  static const String _backupDekFingerprintName = 'lua_backup_dek_sha256_v2';
  static const String _googleRefreshTokenName = 'lua_google_refresh_token_v1';
  static const String _legacyPrefsHeaderKey = 'lua_backup_envelope_header_v1';

  final FlutterSecureStorage _storage;

  static final RegExp _hex64Regex = RegExp(r'^[0-9a-fA-F]{64}$');

  /// Lee la llave de la base de datos sin crear ni sobrescribir nada.
  Future<String?> readDatabaseKeyHex() async {
    final existing = await _storage.read(key: _dbKeyStorageName);
    if (existing != null && _hex64Regex.hasMatch(existing)) {
      return existing;
    }
    return null;
  }

  /// Devuelve o genera una llave aleatoria criptográfica de 256 bits en hexadecimal (64 chars).
  /// Si [databaseFileExists] es true y no se encuentra llave válida en Keystore, lanza
  /// [DatabaseKeyMissingException] en lugar de generar una llave nueva que corrompería el acceso.
  Future<String> getOrCreateDatabaseKeyHex({bool databaseFileExists = false}) async {
    final existing = await readDatabaseKeyHex();
    if (existing != null) {
      return existing;
    }
    if (databaseFileExists) {
      throw DatabaseKeyMissingException(
        'Existe una base de datos local cifrada, pero su llave en Android Keystore no está disponible. '
        'Puedes restaurar desde un respaldo .luabackup o reiniciar la base local.',
      );
    }
    return createAndSaveDatabaseKeyHex();
  }

  /// Genera y persiste una nueva llave de base de datos (solo instalación limpia o tras reinicio confirmado).
  Future<String> createAndSaveDatabaseKeyHex() async {
    final bytes = generateRandomBytes(32);
    final hex = bytesToHex(bytes);
    await _storage.write(key: _dbKeyStorageName, value: hex);
    return hex;
  }

  /// Lee la DEK actual sin crear una nueva.
  Future<Uint8List?> readBackupDek() async {
    final existing = await _storage.read(key: _backupDekStorageName);
    if (existing != null && _hex64Regex.hasMatch(existing)) {
      return hexToBytes(existing);
    }
    return null;
  }

  /// Devuelve o genera la DEK (Data Encryption Key) de 256 bits.
  Future<Uint8List> getOrCreateBackupDek() async {
    final existing = await readBackupDek();
    if (existing != null) return existing;
    final bytes = generateRandomBytes(32);
    await _storage.write(key: _backupDekStorageName, value: bytesToHex(bytes));
    return bytes;
  }

  /// Rota la DEK cuando la usuaria cambia su contraseña de respaldo.
  Future<Uint8List> rotateBackupDek() async {
    final bytes = generateRandomBytes(32);
    await _storage.write(key: _backupDekStorageName, value: bytesToHex(bytes));
    return bytes;
  }

  /// Guarda una DEK restaurada al importar un respaldo.
  Future<void> saveBackupDek(Uint8List dek) async {
    await _storage.write(key: _backupDekStorageName, value: bytesToHex(dek));
  }

  /// Persiste la DEK junto con el encabezado de doble envoltura (bloques A/B) y la huella SHA-256
  /// de la DEK dentro de almacenamiento seguro para garantizar sincronización estricta.
  Future<void> saveBackupDekAndHeader({
    required Uint8List dek,
    required Map<String, dynamic> header,
  }) async {
    if (dek.length != 32) {
      throw ArgumentError('La DEK debe medir exactamente 32 bytes.');
    }
    final fingerprint = computeDekFingerprint(dek);
    final headerJson = jsonEncode(header);
    await _storage.write(key: _backupDekStorageName, value: bytesToHex(dek));
    await _storage.write(key: _backupHeaderStorageName, value: headerJson);
    await _storage.write(key: _backupDekFingerprintName, value: fingerprint);
    await _removeLegacyPrefsHeader();
  }

  /// Lee y valida que la DEK almacenada coincida con la huella del encabezado A/B.
  /// Devuelve `null` si falta la DEK, falta el encabezado o están desincronizados.
  Future<BackupEnvelopeMaterial?> readVerifiedBackupMaterial() async {
    final dek = await readBackupDek();
    if (dek == null) return null;

    final rawHeader = await _storage.read(key: _backupHeaderStorageName);
    final storedFingerprint = await _storage.read(key: _backupDekFingerprintName);
    if (rawHeader == null ||
        rawHeader.isEmpty ||
        storedFingerprint == null ||
        storedFingerprint.isEmpty) {
      return null;
    }

    final actualFingerprint = computeDekFingerprint(dek);
    if (actualFingerprint != storedFingerprint) {
      return null;
    }

    try {
      final decoded = jsonDecode(rawHeader);
      if (decoded is! Map<String, dynamic>) return null;
      return BackupEnvelopeMaterial(
        dek: dek,
        header: decoded,
        dekSha256: actualFingerprint,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveGoogleRefreshToken(String? token) async {
    if (token == null || token.isEmpty) {
      await _storage.delete(key: _googleRefreshTokenName);
    } else {
      await _storage.write(key: _googleRefreshTokenName, value: token);
    }
  }

  Future<String?> readGoogleRefreshToken() async {
    return _storage.read(key: _googleRefreshTokenName);
  }

  /// Limpia credenciales de respaldo, encabezado A/B y nube de forma atómica.
  Future<void> clearCloudAndBackupKeys() async {
    await _storage.delete(key: _backupDekStorageName);
    await _storage.delete(key: _backupHeaderStorageName);
    await _storage.delete(key: _backupDekFingerprintName);
    await _storage.delete(key: _googleRefreshTokenName);
    await _removeLegacyPrefsHeader();
  }

  Future<void> _removeLegacyPrefsHeader() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_legacyPrefsHeaderKey)) {
        await prefs.remove(_legacyPrefsHeaderKey);
      }
    } catch (_) {
      // No-op en entornos de pruebas sin SharedPreferences inicializado
    }
  }

  static String computeDekFingerprint(Uint8List dek) {
    return sha256.convert(dek).toString();
  }

  static Uint8List generateRandomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(List<int>.generate(length, (_) => rng.nextInt(256)));
  }

  static String bytesToHex(Uint8List bytes) {
    final buffer = StringBuffer();
    for (final b in bytes) {
      buffer.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  static Uint8List hexToBytes(String hex) {
    final result = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < result.length; i++) {
      result[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return result;
  }
}
