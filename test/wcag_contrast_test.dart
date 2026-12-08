import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/core/theme/lua_theme.dart';
import 'package:lua_ciclo/core/theme/lua_tokens.dart';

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

    test('Tokens semánticos de Fase 0 superan 4.5:1 en claro y oscuro', () {
      final lightPairs = <String, LuaSemanticPalette>{
        'info claro': LuaSemanticColors.info,
        'éxito claro': LuaSemanticColors.success,
        'advertencia clara': LuaSemanticColors.warning,
        'crítico claro': LuaSemanticColors.critical,
        'neutral claro': LuaSemanticColors.neutral,
      };
      final darkPairs = <String, LuaSemanticPalette>{
        'info oscuro': LuaSemanticColors.infoDark,
        'éxito oscuro': LuaSemanticColors.successDark,
        'advertencia oscura': LuaSemanticColors.warningDark,
        'crítico oscuro': LuaSemanticColors.criticalDark,
        'neutral oscuro': LuaSemanticColors.neutralDark,
      };

      for (final e in lightPairs.entries) {
        expect(
          _contrastRatio(e.value.on, e.value.background),
          greaterThanOrEqualTo(4.5),
          reason: '${e.key}: texto semántico sobre fondo debe cumplir WCAG AA (>=4.5)',
        );
      }
      for (final e in darkPairs.entries) {
        expect(
          _contrastRatio(e.value.on, e.value.background),
          greaterThanOrEqualTo(4.5),
          reason: '${e.key}: texto semántico sobre fondo debe cumplir WCAG AA (>=4.5)',
        );
      }
    });

    test('Neutros y paletas por fase en oscuro de Fase 0 superan 4.5:1', () {
      // Neutros claros sobre blanco/superficie
      expect(_contrastRatio(LuaTokens.inkTertiary, Colors.white), greaterThanOrEqualTo(4.5));
      expect(_contrastRatio(LuaTokens.inkSecondary, Colors.white), greaterThanOrEqualTo(4.5));

      // Neutros oscuros sobre superficie y fondo oscuros
      expect(
        _contrastRatio(LuaTokens.inkTertiaryDark, LuaColors.darkSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(LuaTokens.inkSecondaryDark, LuaColors.darkBackground),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(LuaTokens.borderInteractiveDark, LuaColors.darkBackground),
        greaterThanOrEqualTo(4.5),
      );

      // Paletas por fase en modo oscuro: texto claro sobre fondo oscuro de fase
      final darkPalettes = [
        LuaDarkPhasePalettes.menstrual,
        LuaDarkPhasePalettes.calmFollicular,
        LuaDarkPhasePalettes.fertile,
        LuaDarkPhasePalettes.ovulation,
        LuaDarkPhasePalettes.pregnancyPostpartum,
      ];
      for (final p in darkPalettes) {
        expect(
          _contrastRatio(p.accessibleText, p.background),
          greaterThanOrEqualTo(4.5),
          reason: '${p.label} (oscuro) accessibleText sobre background debe cumplir WCAG AA (>=4.5)',
        );
      }
    });
  });
}

