import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
  static const String _googleRefreshTokenName = 'lua_google_refresh_token_v1';

  final FlutterSecureStorage _storage;

  /// Devuelve o genera una llave aleatoria criptográfica de 256 bits en hexadecimal (64 chars).
  Future<String> getOrCreateDatabaseKeyHex() async {
    final existing = await _storage.read(key: _dbKeyStorageName);
    if (existing != null && existing.length == 64) {
      return existing;
    }
    final bytes = generateRandomBytes(32);
    final hex = bytesToHex(bytes);
    await _storage.write(key: _dbKeyStorageName, value: hex);
    return hex;
  }

  /// Devuelve o genera la DEK (Data Encryption Key) de 256 bits para respaldos automáticos.
  Future<Uint8List> getOrCreateBackupDek() async {
    final existing = await _storage.read(key: _backupDekStorageName);
    if (existing != null && existing.length == 64) {
      return hexToBytes(existing);
    }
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

  /// Limpia credenciales de respaldo y nube (mantiene o regenera llave DB según se requiera).
  Future<void> clearCloudAndBackupKeys() async {
    await _storage.delete(key: _backupDekStorageName);
    await _storage.delete(key: _googleRefreshTokenName);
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
