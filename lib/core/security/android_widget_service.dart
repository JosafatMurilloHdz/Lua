import 'package:flutter/services.dart';

import '../../features/cycle_engine/models/cycle_models.dart';

/// Actualiza los widgets nativos de pantalla de inicio de Android (2x2 y 4x1)
/// en menos de 1 segundo tras guardar cambios, respetando el modo discreto.
class AndroidWidgetService {
  static const MethodChannel _channel = MethodChannel('app.luaciclo.android/widget');

  static Future<void> syncFromAnalysis({
    required CycleAnalysisSummary analysis,
    required bool discreetMode,
    required String discreetText,
  }) async {
    final String headline;
    final String subtext;

    if (discreetMode) {
      headline = discreetText.trim().isEmpty ? 'Lúa · Bienestar diario' : discreetText.trim();
      subtext = 'Toca para abrir tu registro rápido';
    } else {
      final today = analysis.todayStatus;
      headline = today.cycleDayNumber != null
          ? 'Día ${today.cycleDayNumber} · ${today.primaryTitle}'
          : today.primaryTitle;
      subtext = analysis.daysUntilNextPeriod != null
          ? 'Siguiente periodo en ${analysis.daysUntilNextPeriod} días'
          : today.subtitle;
    }

    try {
      await _channel.invokeMethod<bool>('updateWidget', {
        'headline': headline,
        'subtext': subtext,
      });
    } on MissingPluginException {
      // No-op en pruebas unitarias fuera de Android
    }
  }
}
