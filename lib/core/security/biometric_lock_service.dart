import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Gestiona el bloqueo visual biométrico o por PIN del dispositivo.
/// Incluye tiempo de gracia configurable (ej. 60 s) y exclusión para intents internos
/// del sistema operativo (selector SAF, autenticación OAuth e instalador OTA) para evitar bucles.
class BiometricLockService {
  BiometricLockService({LocalAuthentication? localAuth})
      : _auth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  DateTime? _backgroundSince;
  bool _suppressNextResumeLock = false;

  /// Marca que la app va a lanzar un intent interno (SAF, OAuth u OTA) y no debe volver
  /// a pedir biometría al regresar de inmediato.
  void markInternalOsIntentInProgress() {
    _suppressNextResumeLock = true;
  }

  void onAppPaused() {
    if (_suppressNextResumeLock) return;
    _backgroundSince = DateTime.now();
  }

  /// Devuelve true si se excedió el tiempo de gracia y debe bloquearse la vista al reanudar.
  bool shouldLockOnResume({
    required bool biometricEnabled,
    required int gracePeriodSeconds,
  }) {
    if (_suppressNextResumeLock) {
      _suppressNextResumeLock = false;
      _backgroundSince = null;
      return false;
    }
    if (!biometricEnabled) return false;
    if (_backgroundSince == null) return false;
    final elapsed = DateTime.now().difference(_backgroundSince!).inSeconds;
    _backgroundSince = null;
    return elapsed >= gracePeriodSeconds;
  }

  Future<bool> isDeviceSupported() async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      return supported || canCheck;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> authenticate({
    String reason = 'Desbloquea Lúa para ver tu historial privado',
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false, // Permite PIN/patrón del sistema como respaldo
          stickyAuth: true,
        ),
      );
    } on PlatformException {
      return false;
    }
  }
}
