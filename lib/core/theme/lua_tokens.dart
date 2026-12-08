import 'package:flutter/material.dart';

import 'lua_theme.dart';

/// Sistema de tokens de diseño de Lúa (PLAN.md §3).
///
/// Estos valores sustituyen progresivamente los valores hardcodeados de las
/// pantallas. `LuaColors`/`LuaTheme` siguen siendo la fuente de las paletas
/// por fase en uso; este archivo añade neutros, semánticos, sombras, radios,
/// espaciados y movimiento en una sola fuente de verdad.
class LuaTokens {
  LuaTokens._();

  // ── Neutros modo claro (PLAN.md §3.1) ────────────────────────────────────
  static const Color inkPrimary = LuaColors.inkPrimary; // #1B1822
  static const Color inkSecondary = LuaColors.inkSecondary; // #564F63
  static const Color inkTertiary = Color(0xFF6E667C);
  static const Color borderSubtle = LuaColors.borderSoft; // #EADFE4
  static const Color borderInteractive = Color(0xFF7A7288);
  static const Color focus = Color(0xFF532E9E);
  static const Color todayMarker = LuaColors.todayMarker; // #2A2438
  static const Color todayMarkerRing = LuaColors.todayMarkerRing;

  // ── Neutros modo oscuro (PLAN.md §3.2) ───────────────────────────────────
  static const Color inkPrimaryDark = LuaColors.darkWarmText; // #F3EEF9
  static const Color inkSecondaryDark = LuaColors.darkMutedText; // #C4B9D1
  static const Color inkTertiaryDark = Color(0xFFA79BB8);
  static const Color borderSubtleDark = Color(0xFF423B52);
  static const Color borderInteractiveDark = Color(0xFFA79BB8);
  static const Color focusDark = Color(0xFFCDBAF3);
  static const Color todayMarkerDark = LuaColors.todayMarkerDark; // #F3EEF9
  static const Color todayMarkerRingDark = LuaColors.todayMarkerRingDark;

  // Resolución por brillo del tema activo.
  static Color inkPrimaryOf(Brightness b) =>
      b == Brightness.dark ? inkPrimaryDark : inkPrimary;
  static Color inkSecondaryOf(Brightness b) =>
      b == Brightness.dark ? inkSecondaryDark : inkSecondary;
  static Color inkTertiaryOf(Brightness b) =>
      b == Brightness.dark ? inkTertiaryDark : inkTertiary;
  static Color borderSubtleOf(Brightness b) =>
      b == Brightness.dark ? borderSubtleDark : borderSubtle;
  static Color borderInteractiveOf(Brightness b) =>
      b == Brightness.dark ? borderInteractiveDark : borderInteractive;
  static Color focusOf(Brightness b) => b == Brightness.dark ? focusDark : focus;

  // ── Semánticos (PLAN.md §3.1 y §3.2) ─────────────────────────────────────
  static LuaSemanticPalette semanticInfoOf(Brightness b) =>
      b == Brightness.dark ? LuaSemanticColors.infoDark : LuaSemanticColors.info;
  static LuaSemanticPalette semanticSuccessOf(Brightness b) =>
      b == Brightness.dark ? LuaSemanticColors.successDark : LuaSemanticColors.success;
  static LuaSemanticPalette semanticWarningOf(Brightness b) =>
      b == Brightness.dark ? LuaSemanticColors.warningDark : LuaSemanticColors.warning;
  static LuaSemanticPalette semanticCriticalOf(Brightness b) =>
      b == Brightness.dark ? LuaSemanticColors.criticalDark : LuaSemanticColors.critical;
  static LuaSemanticPalette semanticNeutralOf(Brightness b) =>
      b == Brightness.dark ? LuaSemanticColors.neutralDark : LuaSemanticColors.neutral;

  /// Paleta por fase según el brillo activo (claro u oscuro).
  static PhasePalette phaseOf(Brightness b, LuaVisualPhase phase) =>
      b == Brightness.dark ? darkPhaseFor(phase) : LuaColors.forPhase(phase);

  /// Paleta por fase en modo oscuro (PLAN.md §3.2).
  static PhasePalette darkPhaseFor(LuaVisualPhase phase) => switch (phase) {
        LuaVisualPhase.menstrual => LuaDarkPhasePalettes.menstrual,
        LuaVisualPhase.calmFollicular => LuaDarkPhasePalettes.calmFollicular,
        LuaVisualPhase.fertile => LuaDarkPhasePalettes.fertile,
        LuaVisualPhase.ovulation => LuaDarkPhasePalettes.ovulation,
        LuaVisualPhase.pregnancyPostpartum =>
          LuaDarkPhasePalettes.pregnancyPostpartum,
      };
}

/// Paleta semántica: fondo + texto/icono + borde opcional.
/// Solo colores que superan 4.5:1 en texto (validado en wcag_contrast_test.dart).
class LuaSemanticPalette {
  const LuaSemanticPalette({required this.background, required this.on, this.border});

  final Color background;
  final Color on;
  final Color? border;
}

/// Semánticos claros y oscuros exactos del plan.
class LuaSemanticColors {
  LuaSemanticColors._();

  // Modo claro (PLAN.md §3.1)
  static const LuaSemanticPalette info = LuaSemanticPalette(
    background: Color(0xFFEFFBF9),
    on: Color(0xFF0D6E6B),
    border: Color(0xFF0D6E6B),
  );
  static const LuaSemanticPalette success = LuaSemanticPalette(
    background: Color(0xFFE8F5F2),
    on: Color(0xFF0D6E6B),
    border: Color(0xFF0D6E6B),
  );
  static const LuaSemanticPalette warning = LuaSemanticPalette(
    background: Color(0xFFFFF4D6),
    on: Color(0xFF8A4B08),
    border: Color(0xFF8A4B08),
  );
  static const LuaSemanticPalette critical = LuaSemanticPalette(
    background: Color(0xFFFDECEA),
    on: Color(0xFFB3261E),
    border: Color(0xFFB3261E),
  );
  static const LuaSemanticPalette neutral = LuaSemanticPalette(
    background: Color(0xFFF3F0F5),
    on: Color(0xFF564F63),
    border: Color(0xFF7A7288),
  );

  // Modo oscuro (PLAN.md §3.2)
  static const LuaSemanticPalette infoDark = LuaSemanticPalette(
    background: Color(0xFF1C2B2A),
    on: Color(0xFF8DE7DF),
    border: Color(0xFF8DE7DF),
  );
  static const LuaSemanticPalette successDark = LuaSemanticPalette(
    background: Color(0xFF1C3F3C),
    on: Color(0xFF8DE7DF),
    border: Color(0xFF8DE7DF),
  );
  static const LuaSemanticPalette warningDark = LuaSemanticPalette(
    background: Color(0xFF2B261B),
    on: Color(0xFFFFD980),
    border: Color(0xFFFFD980),
  );
  static const LuaSemanticPalette criticalDark = LuaSemanticPalette(
    background: Color(0xFF2A1E26),
    on: Color(0xFFFFB4AB),
    border: Color(0xFFFFB4AB),
  );
  static const LuaSemanticPalette neutralDark = LuaSemanticPalette(
    background: Color(0xFF312C3D),
    on: Color(0xFFC4B9D1),
    border: Color(0xFFA79BB8),
  );
}

/// Paletas por fase en modo oscuro (PLAN.md §3.2). `accessibleText` de cada
/// fase es un tono claro pensado para texto sobre fondos oscuros.
class LuaDarkPhasePalettes {
  LuaDarkPhasePalettes._();

  static const PhasePalette menstrual = PhasePalette(
    decorative: Color(0xFFFF8598),
    background: Color(0xFF2A1E26),
    accessibleText: Color(0xFFFFB3C0),
    surfaceTint: Color(0xFF472534),
    label: 'Fase Menstrual',
  );

  static const PhasePalette calmFollicular = PhasePalette(
    decorative: Color(0xFFFFB199),
    background: Color(0xFF2A221F),
    accessibleText: Color(0xFFFFC7B5),
    surfaceTint: Color(0xFF493027),
    label: 'Fase Folicular / Calma',
  );

  static const PhasePalette fertile = PhasePalette(
    decorative: Color(0xFF63D9CD),
    background: Color(0xFF1C2B2A),
    accessibleText: Color(0xFF8DE7DF),
    surfaceTint: Color(0xFF1C3F3C),
    label: 'Ventana Fértil',
  );

  static const PhasePalette ovulation = PhasePalette(
    decorative: Color(0xFFB59AE8),
    background: Color(0xFF272134),
    accessibleText: Color(0xFFCDBAF3),
    surfaceTint: Color(0xFF372854),
    label: 'Ovulación Estimada',
  );

  static const PhasePalette pregnancyPostpartum = PhasePalette(
    decorative: Color(0xFFF6C65B),
    background: Color(0xFF2B261B),
    accessibleText: Color(0xFFFFD980),
    surfaceTint: Color(0xFF463A1F),
    label: 'Embarazo y Posparto',
  );
}

/// Escala de espaciado (PLAN.md §3.5).
class LuaSpacing {
  LuaSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double xhuge = 48;
  static const double xxhuge = 56;
  static const double mega = 64;
  static const double xmega = 80;
  static const double xxmega = 96;

  /// Padding inferior de listas con navegación inferior (PLAN.md §3.5).
  static const double scrollBottomWithNav = 96;
}

/// Escala de radios (PLAN.md §3.6).
class LuaRadius {
  LuaRadius._();

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double sheet = 28;
  static const double pill = 999;

  static BorderRadius allOf(double radius) => BorderRadius.circular(radius);

  static final BorderRadius button = BorderRadius.circular(md);
  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius dialog = BorderRadius.circular(xl);
  static final BorderRadius alertCard = BorderRadius.circular(md);
  static final BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Movimiento y háptica (PLAN.md §3.9).
class LuaMotion {
  LuaMotion._();

  static const Duration pressed = Duration(milliseconds: 120);
  static const Duration stateChange = Duration(milliseconds: 180);
  static const Duration screenEnter = Duration(milliseconds: 240);
  static const Duration screenExit = Duration(milliseconds: 180);
  static const Duration bottomSheet = Duration(milliseconds: 280);
  static const Duration periodWave = Duration(milliseconds: 600);

  static const Curve pressedCurve = Curves.easeOut;
  static const Curve stateCurve = Curves.easeInOut;
  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeIn;

  /// Duración efectiva respetando movimiento reducido (0 ms).
  static Duration effective(Duration duration, bool reduceMotion) =>
      reduceMotion ? Duration.zero : duration;

  /// Movimiento reducido combinando la preferencia de la usuaria con la del
  /// sistema: si cualquiera de las dos lo pide, las animaciones decorativas se
  /// suprimen (PLAN.md §3.9). Un solo helper para no dispersar el criterio
  /// (deuda de revisión: cada pantalla lo resolvía por su cuenta).
  static bool reducedMotionOf(BuildContext context, bool userPreference) =>
      userPreference || MediaQuery.disableAnimationsOf(context);
}

/// Elevación y sombras (PLAN.md §3.7). Nivel 0 = sin sombra.
class LuaElevation {
  LuaElevation._();

  static const List<BoxShadow> level1 = [
    BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: Color(0x141B1822)),
    BoxShadow(offset: Offset(0, 1), blurRadius: 3, color: Color(0x0F1B1822)),
  ];

  static const List<BoxShadow> level2 = [
    BoxShadow(offset: Offset(0, 4), blurRadius: 12, color: Color(0x1F1B1822)),
  ];

  static const List<BoxShadow> level3 = [
    BoxShadow(offset: Offset(0, 8), blurRadius: 24, color: Color(0x291B1822)),
  ];
}

/// Breakpoints y adaptación de contenido (PLAN.md §3.10).
class LuaBreakpoints {
  LuaBreakpoints._();

  static const double compactMax = 360;
  static const double largeMin = 600;
  static const double tabletMin = 840;

  static const double standardRing = 276;
  static const double compactRing = 248;
  static const double largeRing = 300;

  static const double contentMaxWidth = 640;
  static const double tabletContentMaxWidth = 720;

  static bool isCompact(double width) => width < compactMax;
  static bool isLarge(double width) => width >= largeMin;
  static bool isTablet(double width) => width >= tabletMin;

  /// Margen horizontal de pantalla (PLAN.md §3.5): 16 compacto, 20 estándar,
  /// 24 en pantallas grandes.
  static double screenMargin(double width) {
    if (isCompact(width)) return LuaSpacing.lg;
    if (isLarge(width)) return LuaSpacing.xxl;
    return LuaSpacing.xl;
  }
}
