import 'package:flutter/services.dart';

/// Controla la bandera `FLAG_SECURE` de Android para evitar capturas de pantalla
/// y ocultar el contenido de Lúa en la vista de aplicaciones recientes.
class ScreenSecurityService {
  static const MethodChannel _channel =
      MethodChannel('app.luaciclo.android/security');

  static Future<void> setFlagSecure(bool enabled) async {
    try {
      await _channel.invokeMethod<bool>('setFlagSecure', {'enabled': enabled});
    } on MissingPluginException {
      // Ignorar en entornos de prueba sin canal nativo de Android.
    }
  }
}
