import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/lua_theme.dart';
import '../../cycle_engine/models/cycle_models.dart';

/// Pintor nativo en Flutter (`CustomPainter`) del anillo segmentado del ciclo.
/// Cada cuenta en la circunferencia representa un día del ciclo actual con color +
/// forma/patrón diferenciado para accesibilidad total (sin depender solo del color).
class CycleRingPainter extends CustomPainter {
  CycleRingPainter({
    required this.totalDays,
    required this.activeDayIndex, // 1-based
    required this.periodLength,
    required this.fertileStartDay,
    required this.fertileEndDay,
    required this.ovulationDay,
    required this.activeKind,
    required this.waveProgress, // 0.0..1.0 animación de onda coral al confirmar periodo
    required this.isDark,
    this.hideFertility = false,
  });

  final int totalDays;
  final int activeDayIndex;
  final int periodLength;
  final int? fertileStartDay;
  final int? fertileEndDay;
  final int? ovulationDay;
  final CycleDayKind activeKind;
  final double waveProgress;
  final bool isDark;
  final bool hideFertility;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) / 2) - 22;

    // 1. Onda expansiva coral suave al confirmar inicio de periodo
    if (waveProgress > 0 && waveProgress < 1) {
      final wavePaint = Paint()
        ..color = LuaColors.menstrual.decorative.withValues(alpha: (1 - waveProgress) * 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14 * (1 - waveProgress);
      canvas.drawCircle(center, radius * (0.75 + waveProgress * 0.42), wavePaint);
    }

    // 2. Halo interior suave
    final haloColor = _paletteForKind(activeKind).decorative;
    final haloPaint = Paint()
      ..color = haloColor.withValues(alpha: isDark ? 0.14 : 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 14, haloPaint);

    final trackPaint = Paint()
      ..color = (isDark ? Colors.white : LuaColors.inkPrimary).withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, trackPaint);

    // 3. Cuentas/segmentos alrededor de la circunferencia
    final count = totalDays.clamp(20, 42);
    for (var day = 1; day <= count; day++) {
      final angle = -pi / 2 + ((day - 1) / count) * 2 * pi;
      final pt = Offset(
        center.dx + cos(angle) * radius,
        center.dy + sin(angle) * radius,
      );

      final isPeriod = day <= periodLength;
      final isOvu = !hideFertility && ovulationDay != null && day == ovulationDay;
      final isFertile = !hideFertility &&
          fertileStartDay != null &&
          fertileEndDay != null &&
          day >= fertileStartDay! &&
          day <= fertileEndDay!;
      final isCurrent = day == activeDayIndex.clamp(1, count);

      Color beadColor;
      if (activeKind == CycleDayKind.pregnancy || activeKind == CycleDayKind.postpartum) {
        beadColor = LuaColors.pregnancyPostpartum.decorative;
      } else if (isPeriod) {
        beadColor = LuaColors.menstrual.decorative;
      } else if (isOvu) {
        beadColor = LuaColors.ovulation.decorative;
      } else if (isFertile) {
        beadColor = LuaColors.fertile.decorative;
      } else {
        beadColor = LuaColors.calmFollicular.decorative.withValues(alpha: 0.55);
      }

      final beadRadius = isCurrent ? 9.0 : (isOvu ? 6.5 : 4.8);

      if (isCurrent) {
        // Doble anillo exterior para el día seleccionado/actual
        final focusRing = Paint()
          ..color = beadColor.withValues(alpha: 0.35)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(pt, beadRadius + 5, focusRing);

        final borderPaint = Paint()
          ..color = isDark ? LuaColors.darkBackground : Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4;
        canvas.drawCircle(pt, beadRadius, Paint()..color = beadColor);
        canvas.drawCircle(pt, beadRadius, borderPaint);
      } else if (isOvu) {
        // Doble anillo lavanda para ovulación (distinguible sin color)
        canvas.drawCircle(pt, beadRadius, Paint()..color = beadColor);
        canvas.drawCircle(
          pt,
          beadRadius + 2.8,
          Paint()
            ..color = LuaColors.ovulation.accessibleText
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      } else {
        canvas.drawCircle(pt, beadRadius, Paint()..color = beadColor);
      }
    }
  }

  PhasePalette _paletteForKind(CycleDayKind kind) {
    switch (kind) {
      case CycleDayKind.confirmedPeriod:
      case CycleDayKind.estimatedPeriod:
        return LuaColors.menstrual;
      case CycleDayKind.fertileWindow:
        return LuaColors.fertile;
      case CycleDayKind.estimatedOvulation:
        return LuaColors.ovulation;
      case CycleDayKind.pregnancy:
      case CycleDayKind.postpartum:
      case CycleDayKind.delay:
        return LuaColors.pregnancyPostpartum;
      default:
        return LuaColors.calmFollicular;
    }
  }

  @override
  bool shouldRepaint(covariant CycleRingPainter oldDelegate) {
    return oldDelegate.activeDayIndex != activeDayIndex ||
        oldDelegate.totalDays != totalDays ||
        oldDelegate.waveProgress != waveProgress ||
        oldDelegate.activeKind != activeKind ||
        oldDelegate.ovulationDay != ovulationDay ||
        oldDelegate.hideFertility != hideFertility;
  }
}
