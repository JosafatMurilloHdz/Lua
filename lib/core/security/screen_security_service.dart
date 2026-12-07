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

  /// Copia texto sensible marcándolo como `EXTRA_IS_SENSITIVE` en Android 13+
  /// para evitar vistas previas en el portapapeles del sistema.
  static Future<void> copySensitiveText(String text, {String label = 'Lúa'}) async {
    try {
      await _channel.invokeMethod<bool>('copySensitiveText', {
        'label': label,
        'text': text,
      });
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }
}
