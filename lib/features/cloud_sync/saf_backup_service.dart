import 'package:flutter/services.dart';

import '../../core/security/biometric_lock_service.dart';

/// Exportación e importación manual de respaldos cifrados `.luabackup`
/// utilizando el selector nativo de Android (Storage Access Framework - SAF).
class SafBackupService {
  SafBackupService({BiometricLockService? biometricLockService})
      : _biometricLockService = biometricLockService;

  static const MethodChannel _channel = MethodChannel('app.luaciclo.android/saf');
  final BiometricLockService? _biometricLockService;

  /// Abre `ACTION_CREATE_DOCUMENT` para guardar el archivo cifrado donde elija la usuaria.
  Future<String?> exportEncryptedBackup({
    required Uint8List encryptedBytes,
    required String suggestedFileName,
  }) async {
    _biometricLockService?.markInternalOsIntentInProgress();
    try {
      return await _channel.invokeMethod<String>('exportBackup', {
        'fileName': suggestedFileName,
        'bytes': encryptedBytes,
      });
    } finally {
      _biometricLockService?.finishInternalOsIntent();
    }
  }

  /// Abre `ACTION_OPEN_DOCUMENT` para leer un archivo `.luabackup` elegido por la usuaria.
  Future<Uint8List?> importEncryptedBackup() async {
    _biometricLockService?.markInternalOsIntentInProgress();
    try {
      return await _channel.invokeMethod<Uint8List>('importBackup');
    } finally {
      _biometricLockService?.finishInternalOsIntent();
    }
  }
}
