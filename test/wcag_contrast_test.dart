import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/core/theme/lua_theme.dart';

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final lighter = max(l1, l2);
  final darker = min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Accesibilidad cromática WCAG AA (>= 4.5:1)', () {
    test('Todas las variantes accesibles de texto superan 4.5:1 sobre su fondo y blanco sobre botón', () {
      final palettes = [
        LuaColors.menstrual,
        LuaColors.calmFollicular,
        LuaColors.fertile,
        LuaColors.ovulation,
        LuaColors.pregnancyPostpartum,
      ];

      for (final p in palettes) {
        final onBg = _contrastRatio(p.accessibleText, p.background);
        final whiteOnPrimary = _contrastRatio(Colors.white, p.accessibleText);
        expect(
          onBg,
          greaterThanOrEqualTo(4.5),
          reason: '${p.label} accessibleText sobre background debe cumplir WCAG AA (>=4.5)',
        );
        expect(
          whiteOnPrimary,
          greaterThanOrEqualTo(4.5),
          reason: '${p.label} blanco sobre accessibleText debe cumplir WCAG AA (>=4.5)',
        );
      }

      // Modo nocturno
      final darkTextRatio = _contrastRatio(LuaColors.darkWarmText, LuaColors.darkBackground);
      expect(darkTextRatio, greaterThanOrEqualTo(4.5));
      final darkAccentRatio = _contrastRatio(LuaColors.darkCoralAccent, LuaColors.darkBackground);
      expect(darkAccentRatio, greaterThanOrEqualTo(4.5));
    });
  });
}
