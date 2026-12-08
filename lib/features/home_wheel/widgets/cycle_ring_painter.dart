import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/lua_theme.dart';
import '../../../core/theme/lua_tokens.dart';
import '../../cycle_engine/models/cycle_models.dart';

/// Pintor nativo en Flutter (`CustomPainter`) del anillo segmentado del ciclo.
/// Cada cuenta en la circunferencia representa un día del ciclo actual con color +
/// forma/patrón diferenciado para accesibilidad total (sin depender solo del color).
///
/// `activeDayIndex` es el día explorado (hoy cuando no se gira el anillo) y
/// `todayDayIndex` es siempre el día calendario actual: son conceptos separados
/// para que el marcador de "Hoy" siga visible al explorar otras fechas.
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
    this.todayDayIndex, // 1-based; null desactiva el marcador de hoy
    this.todayKind, // fase del día actual, para el halo accesible
    this.todayPulse = 0.0, // 0.0..1.0 progreso del pulso de hoy
    this.pulseActive = false, // false = movimiento reducido: halo estático
    this.periodConfirmed = true, // gota sólida vs outline (UI-028)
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
  final int? todayDayIndex;
  final CycleDayKind? todayKind;
  final double todayPulse;
  final bool pulseActive;
  final bool periodConfirmed;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (min(size.width, size.height) / 2) - 22;

    final bright = isDark ? Brightness.dark : Brightness.light;
    final menstrualPal = LuaTokens.phaseOf(bright, LuaVisualPhase.menstrual);
    final calmPal = LuaTokens.phaseOf(bright, LuaVisualPhase.calmFollicular);
    final fertilePal = LuaTokens.phaseOf(bright, LuaVisualPhase.fertile);
    final ovuPal = LuaTokens.phaseOf(bright, LuaVisualPhase.ovulation);
    final pregPal = LuaTokens.phaseOf(bright, LuaVisualPhase.pregnancyPostpartum);

    // 1. Onda expansiva coral suave al confirmar inicio de periodo
    if (waveProgress > 0 && waveProgress < 1) {
      final wavePaint = Paint()
        ..color = menstrualPal.decorative.withValues(alpha: (1 - waveProgress) * 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14 * (1 - waveProgress);
      canvas.drawCircle(center, radius * (0.75 + waveProgress * 0.42), wavePaint);
    }

    // 2. Halo interior suave
    final haloColor =
        (isDark ? _darkPaletteForKind(activeKind) : _paletteForKind(activeKind))
            .decorative;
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
    final count = totalDays.clamp(20, 45);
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
      final isToday = todayDayIndex != null && day == todayDayIndex!.clamp(1, count);
      final isCurrent = day == activeDayIndex.clamp(1, count) && !isToday;

      Color beadColor;
      if (activeKind == CycleDayKind.pregnancy || activeKind == CycleDayKind.postpartum) {
        beadColor = pregPal.decorative;
      } else if (isPeriod) {
        beadColor = menstrualPal.decorative;
      } else if (isOvu) {
        beadColor = ovuPal.decorative;
      } else if (isFertile) {
        beadColor = fertilePal.decorative;
      } else {
        beadColor = calmPal.decorative.withValues(alpha: 0.55);
      }

      if (isToday) {
        // Marcador característico de "Hoy": punto mayor con color propio (no de fase),
        // aro interior y halo exterior pulsante con el color accesible de la fase actual.
        // Con movimiento reducido el halo es estático (sin pulso).
        final markerPaint = Paint()
          ..color = isDark ? LuaColors.todayMarkerDark : LuaColors.todayMarker;
        final markerRingPaint = Paint()
          ..color = isDark ? LuaColors.todayMarkerRingDark : LuaColors.todayMarkerRing
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

        // Halo con la paleta de la fase SEGÚN el brillo (bug de contraste
        // reportado): en oscuro, el accesible claro de la paleta nocturna.
        final todayHaloColor = todayKind != null
            ? (isDark
                ? _darkPaletteForKind(todayKind!).accessibleText
                : _paletteForKind(todayKind!).accessibleText)
            : (isDark ? LuaColors.todayMarkerDark : LuaColors.todayMarker);
        if (pulseActive) {
          final t = todayPulse.clamp(0.0, 1.0);
          final todayHaloPaint = Paint()
            ..color = todayHaloColor.withValues(alpha: 0.35 * (1 - t))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2;
          canvas.drawCircle(pt, 16 + 6 * t, todayHaloPaint);
        } else {
          final todayHaloPaint = Paint()
            ..color = todayHaloColor.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2;
          canvas.drawCircle(pt, 17, todayHaloPaint);
        }

        canvas.drawCircle(pt, 11, markerPaint);
        canvas.drawCircle(pt, 9.8, markerRingPaint);
      } else if (isCurrent) {
        // Doble anillo exterior para el día explorado/seleccionado
        final beadRadius = 9.0;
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
        final beadRadius = 6.5;
        // Doble anillo lavanda para ovulación (distinguible sin color)
        canvas.drawCircle(pt, beadRadius, Paint()..color = beadColor);
        canvas.drawCircle(
          pt,
          beadRadius + 2.8,
          Paint()
            ..color = ovuPal.accessibleText
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      } else if (isPeriod) {
        // Gota (UI-028): sólida para periodo confirmado, outline para estimado;
        // distinguible sin depender del color.
        final dropPath = _dropPath(pt, 6.2);
        if (periodConfirmed) {
          canvas.drawPath(dropPath, Paint()..color = beadColor);
        } else {
          canvas.drawPath(
            dropPath,
            Paint()
              ..color = beadColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }
      } else if (isFertile) {
        // Banda rectangular redondeada para la ventana fértil (UI-028)
        final rect = Rect.fromCenter(center: pt, width: 11, height: 4.2);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(2.4)),
          Paint()..color = beadColor,
        );
      } else {
        canvas.drawCircle(pt, 4.8, Paint()..color = beadColor);
      }
    }
  }

  /// Trazo de gota centrado en [c] con base circular de radio [r].
  Path _dropPath(Offset c, double r) {
    return Path()
      ..moveTo(c.dx, c.dy - r * 1.6)
      ..cubicTo(
        c.dx + r * 0.75, c.dy - r * 0.7,
        c.dx + r, c.dy - r * 0.1,
        c.dx + r, c.dy + r * 0.5,
      )
      ..arcTo(
        Rect.fromCircle(center: Offset(c.dx, c.dy + r * 0.5), radius: r),
        0,
        pi,
        false,
      )
      ..cubicTo(
        c.dx - r, c.dy - r * 0.1,
        c.dx - r * 0.75, c.dy - r * 0.7,
        c.dx, c.dy - r * 1.6,
      )
      ..close();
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

  /// Paleta por fase en modo oscuro (PLAN.md §3.2): tonos claros legibles
  /// sobre los fondos nocturnos.
  PhasePalette _darkPaletteForKind(CycleDayKind kind) {
    switch (kind) {
      case CycleDayKind.confirmedPeriod:
      case CycleDayKind.estimatedPeriod:
        return LuaDarkPhasePalettes.menstrual;
      case CycleDayKind.fertileWindow:
        return LuaDarkPhasePalettes.fertile;
      case CycleDayKind.estimatedOvulation:
        return LuaDarkPhasePalettes.ovulation;
      case CycleDayKind.pregnancy:
      case CycleDayKind.postpartum:
      case CycleDayKind.delay:
        return LuaDarkPhasePalettes.pregnancyPostpartum;
      default:
        return LuaDarkPhasePalettes.calmFollicular;
    }
  }

  @override
  bool shouldRepaint(covariant CycleRingPainter oldDelegate) {
    // UI-031: incluye duración de sangrado, rangos fértiles, brillo y confirmación del
    // periodo; antes un cambio solo de tema o pauta fértil no repintaba el anillo.
    return oldDelegate.isDark != isDark ||
        oldDelegate.activeDayIndex != activeDayIndex ||
        oldDelegate.todayDayIndex != todayDayIndex ||
        oldDelegate.todayPulse != todayPulse ||
        oldDelegate.pulseActive != pulseActive ||
        oldDelegate.todayKind != todayKind ||
        oldDelegate.totalDays != totalDays ||
        oldDelegate.periodLength != periodLength ||
        oldDelegate.periodConfirmed != periodConfirmed ||
        oldDelegate.fertileStartDay != fertileStartDay ||
        oldDelegate.fertileEndDay != fertileEndDay ||
        oldDelegate.waveProgress != waveProgress ||
        oldDelegate.activeKind != activeKind ||
        oldDelegate.ovulationDay != ovulationDay ||
        oldDelegate.hideFertility != hideFertility;
  }
}
