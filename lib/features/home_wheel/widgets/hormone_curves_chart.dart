import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/lua_theme.dart';
import '../../cycle_engine/models/cycle_models.dart';

/// Gráfica ilustrativa de referencia con las 4 curvas hormonales clásicas
/// (Estrógeno, Progesterona, LH y FSH).
/// - Incluye etiqueta visible aclarando que es una referencia genérica (no mide sangre).
/// - Se oculta automáticamente cuando el modo anticonceptivo hormonal está activo.
class HormoneCurvesReferenceCard extends StatelessWidget {
  const HormoneCurvesReferenceCard({
    super.key,
    required this.goalMode,
    required this.cycleDay,
    required this.cycleLength,
  });

  final UserGoalMode goalMode;
  final int cycleDay;
  final int cycleLength;

  /// Regla clínica estricta: ocultar en modos hormonales, embarazo o posparto.
  static bool shouldShowForMode(UserGoalMode mode) {
    return !mode.isHormonalSuppressed &&
        mode != UserGoalMode.embarazo &&
        mode != UserGoalMode.posparto;
  }

  @override
  Widget build(BuildContext context) {
    if (!shouldShowForMode(goalMode)) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final safeCycleLength = cycleLength.clamp(21, 45);
    final normalizedDay =
        ((cycleDay.clamp(1, safeCycleLength) / safeCycleLength) * 28.0)
            .clamp(1.0, 28.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Curvas hormonales de referencia', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Gráfica ilustrativa de un ciclo ovulatorio genérico de referencia; no mide tus niveles hormonales reales en sangre.',
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(height: 14),
            // Descripción semántica de la gráfica (Fase 4): TalkBack anuncia
            // qué representa y dónde está hoy, no solo "imagen".
            Semantics(
              label:
                  'Gráfica ilustrativa de las curvas de estrógeno, progesterona, '
                  'LH y FSH de un ciclo de 28 días de referencia. Hoy está en el '
                  'día ${normalizedDay.round()} de la escala. No mide tus niveles '
                  'hormonales reales.',
              excludeSemantics: true,
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: CustomPaint(
                  painter: _HormoneCurvesPainter(
                    normalizedDay: normalizedDay,
                    isDark: theme.brightness == Brightness.dark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _CurveLegendDot(color: Color(0xFF2EC4B6), label: 'Estrógeno'),
                _CurveLegendDot(color: Color(0xFFF6AE2D), label: 'Progesterona'),
                _CurveLegendDot(color: Color(0xFF845EC2), label: 'LH'),
                _CurveLegendDot(color: Color(0xFFFF6B81), label: 'FSH'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CurveLegendDot extends StatelessWidget {
  const _CurveLegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _HormoneCurvesPainter extends CustomPainter {
  _HormoneCurvesPainter({
    required this.normalizedDay,
    required this.isDark,
  });

  final double normalizedDay; // 1..28
  final bool isDark;

  double _gaussian(double x, double mu, double sigma) {
    final z = (x - mu) / sigma;
    return exp(-0.5 * z * z);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final axisPaint = Paint()
      ..color = (isDark ? Colors.white : LuaColors.inkPrimary).withValues(alpha: 0.14)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height - 6),
      Offset(size.width, size.height - 6),
      axisPaint,
    );

    void drawCurve(Color color, double Function(double day) fn) {
      final path = Path();
      const steps = 84;
      for (var i = 0; i <= steps; i++) {
        final day = 1.0 + (i / steps) * 27.0;
        final x = (i / steps) * size.width;
        final v = fn(day).clamp(0.0, 1.0);
        final y = (size.height - 10) - v * (size.height - 20);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // Estrógeno (pico pre-ovulatorio día 12-13 + segunda elevación lútea día 21)
    drawCurve(
      const Color(0xFF2EC4B6),
      (d) => 0.12 + 0.72 * _gaussian(d, 12.8, 2.2) + 0.40 * _gaussian(d, 21.0, 3.3),
    );
    // Progesterona (baja en folicular, meseta alta en fase lútea día 21)
    drawCurve(
      const Color(0xFFF6AE2D),
      (d) => 0.06 + 0.78 * _gaussian(d, 21.2, 3.6),
    );
    // LH (pico agudo justo antes de la ovulación día 13.8)
    drawCurve(
      const Color(0xFF845EC2),
      (d) => 0.10 + 0.88 * _gaussian(d, 13.8, 0.9),
    );
    // FSH (elevación folicular temprana + pico pequeño en ovulación)
    drawCurve(
      const Color(0xFFFF6B81),
      (d) => 0.14 + 0.30 * _gaussian(d, 4.0, 3.0) + 0.38 * _gaussian(d, 13.8, 1.1),
    );

    // Marcador vertical del día actual del ciclo
    final markerX = ((normalizedDay - 1.0) / 27.0) * size.width;
    canvas.drawLine(
      Offset(markerX, 4),
      Offset(markerX, size.height - 6),
      Paint()
        ..color = isDark ? LuaColors.darkWarmText : LuaColors.inkPrimary
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(covariant _HormoneCurvesPainter oldDelegate) =>
      oldDelegate.normalizedDay != normalizedDay || oldDelegate.isDark != isDark;
}
