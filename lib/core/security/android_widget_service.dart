import 'package:flutter/services.dart';

import '../../features/cycle_engine/models/cycle_models.dart';

/// Actualiza los widgets nativos de pantalla de inicio de Android (2x2 y 4x1)
/// en menos de 1 segundo tras guardar cambios, respetando el modo discreto.
class AndroidWidgetService {
  /// Canal compartido con la capa nativa: envía actualizaciones de contenido y
  /// recibe solicitudes de apertura del registro (deep link de los widgets).
  static const MethodChannel channel = MethodChannel('app.luaciclo.android/widget');

  static Future<void> syncFromAnalysis({
    required CycleAnalysisSummary analysis,
    required bool discreetMode,
    required String discreetText,
  }) async {
    final String headline;
    final String subtext;

    if (discreetMode) {
      final clean = discreetText.trim();
      headline = clean.isEmpty ? 'Bienestar diario' : clean;
      subtext = 'Toca para abrir tu registro rápido';
    } else {
      final today = analysis.todayStatus;
      headline = today.primaryTitle;
      final days = analysis.daysUntilNextPeriod;
      if (days == 0) {
        subtext = 'Periodo previsto hoy';
      } else if (days == 1) {
        subtext = 'Siguiente periodo mañana';
      } else if (days != null) {
        subtext = 'Siguiente periodo en $days días';
      } else {
        subtext = today.subtitle;
      }
    }

    await _pushUpdate(headline: headline, subtext: subtext);
  }

  /// Restaura el widget a texto genérico neutro (usado tras borrado total de datos).
  static Future<void> resetToDiscreet() async {
    await _pushUpdate(
      headline: 'Bienestar diario',
      subtext: 'Toca para abrir tu registro rápido',
    );
  }

  static Future<void> _pushUpdate({
    required String headline,
    required String subtext,
  }) async {
    try {
      await channel.invokeMethod<bool>('updateWidget', {
        'headline': headline,
        'subtext': subtext,
      });
    } on MissingPluginException {
      // No-op en pruebas unitarias fuera de Android
    } on PlatformException {
      // Ignorar fallo transitorio de widget sin afectar la UI
    }
  }
}
