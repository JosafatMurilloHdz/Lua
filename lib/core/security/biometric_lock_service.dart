import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Gestiona el bloqueo visual biométrico o por PIN del dispositivo.
/// Incluye tiempo de gracia configurable (ej. 60 s) y exclusión para intents internos
/// del sistema operativo (selector SAF, autenticación OAuth e instalador OTA) para evitar bucles.
class BiometricLockService {
  BiometricLockService({LocalAuthentication? localAuth})
      : _auth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  static const Duration _maxInternalIntentAge = Duration(seconds: 90);
  static const Duration _maxFireAndForgetAge = Duration(seconds: 15);

  final Stopwatch _backgroundWatch = Stopwatch();
  final Stopwatch _internalIntentWatch = Stopwatch();
  bool _suppressNextResumeLock = false;
  bool _pausedDuringInternalIntent = false;
  Duration _currentIntentMaxAge = _maxInternalIntentAge;

  bool get isInternalIntentInProgress {
    if (!_suppressNextResumeLock) return false;
    if (_internalIntentWatch.isRunning &&
        _internalIntentWatch.elapsed > _currentIntentMaxAge) {
      _clearInternalIntent();
      return false;
    }
    return true;
  }

  /// Marca que la app va a lanzar un intent interno bloqueante (SAF, OAuth, Share)
  /// y no debe volver a pedir biometría al regresar de inmediato.
  void markInternalOsIntentInProgress() {
    _suppressNextResumeLock = true;
    _pausedDuringInternalIntent = false;
    _internalIntentWatch
      ..reset()
      ..start();
    _currentIntentMaxAge = _maxInternalIntentAge;
  }

  /// Marca un intent `startActivity` no bloqueante (Ajustes de Android, PackageInstaller)
  /// cuyo `MethodChannel` responde antes de que Android despache `onPause()`.
  /// Caduca automáticamente tras 15 s si la Activity nunca llega a pausarse.
  void markFireAndForgetOsIntent() {
    _suppressNextResumeLock = true;
    _pausedDuringInternalIntent = false;
    _internalIntentWatch
      ..reset()
      ..start();
    _currentIntentMaxAge = _maxFireAndForgetAge;
  }

  /// Debe llamarse en `finally` al concluir un intent interno bloqueante.
  /// Si el intent se canceló o falló sin llegar a pausar la Activity, limpia la bandera
  /// para que el siguiente paso a segundo plano sí active el bloqueo biométrico.
  void finishInternalOsIntent() {
    if (_suppressNextResumeLock && !_pausedDuringInternalIntent) {
      _clearInternalIntent();
    }
  }

  void _clearInternalIntent() {
    _suppressNextResumeLock = false;
    _pausedDuringInternalIntent = false;
    _internalIntentWatch
      ..stop()
      ..reset();
  }

  void onAppPaused() {
    if (isInternalIntentInProgress) {
      _pausedDuringInternalIntent = true;
      // Una vez pausada, ampliar ventana para permitir completar la acción externa
      _currentIntentMaxAge = _maxInternalIntentAge;
      return;
    }
    _backgroundWatch
      ..reset()
      ..start();
  }

  /// Devuelve true si se excedió el tiempo de gracia y debe bloquearse la vista al reanudar.
  bool shouldLockOnResume({
    required bool biometricEnabled,
    required int gracePeriodSeconds,
  }) {
    if (isInternalIntentInProgress) {
      _clearInternalIntent();
      _backgroundWatch
        ..stop()
        ..reset();
      return false;
    }
    if (!_backgroundWatch.isRunning) return false;
    final elapsed = _backgroundWatch.elapsed.inSeconds;
    _backgroundWatch
      ..stop()
      ..reset();
    if (!biometricEnabled) return false;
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
