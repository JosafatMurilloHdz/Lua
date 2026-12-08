import 'package:flutter/material.dart';

/// Fases visuales fisiológicas de Lúa con contraste WCAG AA (>= 4.5:1 en texto).
enum LuaVisualPhase {
  menstrual,
  calmFollicular,
  fertile,
  ovulation,
  pregnancyPostpartum,
}

/// Paleta accesible correspondiente a una fase fisiológica.
/// Los tonos pastel luminosos solo se usan como superficies o acentos con texto oscuro;
/// todo texto de color o botón principal con texto blanco utiliza `accessibleText`.
class PhasePalette {
  const PhasePalette({
    required this.decorative,
    required this.background,
    required this.accessibleText,
    required this.surfaceTint,
    required this.label,
  });

  final Color decorative;
  final Color background;
  final Color accessibleText;
  final Color surfaceTint;
  final String label;
}

class LuaColors {
  // Paleta oficial WCAG AA de PLAN_MAESTRO_LUA.md §1
  static const PhasePalette menstrual = PhasePalette(
    decorative: Color(0xFFFF6B81),
    background: Color(0xFFFFF2F4),
    accessibleText: Color(0xFFB82035),
    surfaceTint: Color(0xFFFFE1E6),
    label: 'Fase Menstrual',
  );

  static const PhasePalette calmFollicular = PhasePalette(
    decorative: Color(0xFFFF9E7D),
    background: Color(0xFFFFF8F4),
    accessibleText: Color(0xFFA33D22),
    surfaceTint: Color(0xFFFFEAE0),
    label: 'Fase Folicular / Calma',
  );

  static const PhasePalette fertile = PhasePalette(
    decorative: Color(0xFF2EC4B6),
    background: Color(0xFFEFFBF9),
    accessibleText: Color(0xFF0D6E6B),
    surfaceTint: Color(0xFFD7F5F1),
    label: 'Ventana Fértil',
  );

  static const PhasePalette ovulation = PhasePalette(
    decorative: Color(0xFF845EC2),
    background: Color(0xFFF5F0FF),
    accessibleText: Color(0xFF532E9E),
    surfaceTint: Color(0xFFE6DAFC),
    label: 'Ovulación Estimada',
  );

  static const PhasePalette pregnancyPostpartum = PhasePalette(
    decorative: Color(0xFFF6AE2D),
    background: Color(0xFFFFFDF2),
    accessibleText: Color(0xFF9A5508),
    surfaceTint: Color(0xFFFFF1CC),
    label: 'Embarazo y Posparto',
  );

  // Marcador del día actual en el anillo ("Hoy"): color característico propio,
  // independiente de la fase, con contraste suficiente sobre todas las paletas.
  static const Color todayMarker = Color(0xFF2A2438); // modo claro
  static const Color todayMarkerDark = Color(0xFFF3EEF9); // modo oscuro
  static const Color todayMarkerRing = Colors.white; // aro interior en claro
  static const Color todayMarkerRingDark = Color(0xFF1B1822); // aro interior en oscuro

  // Modo oscuro nocturno
  static const Color darkBackground = Color(0xFF1B1822);
  static const Color darkSurface = Color(0xFF262230);
  static const Color darkSurfaceElevated = Color(0xFF312C3D);
  static const Color darkCoralAccent = Color(0xFFFF8598);
  static const Color darkWarmText = Color(0xFFF3EEF9);
  static const Color darkMutedText = Color(0xFFC4B9D1);

  // Neutros modo claro
  static const Color inkPrimary = Color(0xFF1B1822);
  static const Color inkSecondary = Color(0xFF564F63);
  static const Color borderSoft = Color(0xFFEADFE4);
  static const Color warningAmber = Color(0xFFD97706);

  static PhasePalette forPhase(LuaVisualPhase phase) {
    switch (phase) {
      case LuaVisualPhase.menstrual:
        return menstrual;
      case LuaVisualPhase.calmFollicular:
        return calmFollicular;
      case LuaVisualPhase.fertile:
        return fertile;
      case LuaVisualPhase.ovulation:
        return ovulation;
      case LuaVisualPhase.pregnancyPostpartum:
        return pregnancyPostpartum;
    }
  }
}

class LuaTheme {
  static const String headingFont = 'PlusJakartaSans';
  static const String bodyFont = 'Inter';

  static ThemeData buildLightTheme({
    required LuaVisualPhase activePhase,
    String themePreset = 'lua_clasico',
  }) {
    final palette = _resolvePalette(activePhase, themePreset);

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: palette.accessibleText,
      onPrimary: Colors.white,
      primaryContainer: palette.surfaceTint,
      onPrimaryContainer: LuaColors.inkPrimary,
      secondary: LuaColors.fertile.accessibleText,
      onSecondary: Colors.white,
      secondaryContainer: LuaColors.fertile.surfaceTint,
      onSecondaryContainer: LuaColors.inkPrimary,
      tertiary: LuaColors.ovulation.accessibleText,
      onTertiary: Colors.white,
      tertiaryContainer: LuaColors.ovulation.surfaceTint,
      onTertiaryContainer: LuaColors.inkPrimary,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: Colors.white,
      onSurface: LuaColors.inkPrimary,
      onSurfaceVariant: LuaColors.inkSecondary,
      outline: LuaColors.borderSoft,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      fontFamily: bodyFont,
      textTheme: _buildTextTheme(LuaColors.inkPrimary, LuaColors.inkSecondary),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: LuaColors.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontFamily: headingFont,
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: LuaColors.inkPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: LuaColors.borderSoft, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accessibleText,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: headingFont,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.accessibleText,
          side: BorderSide(color: palette.accessibleText, width: 1.4),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LuaColors.borderSoft),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LuaColors.borderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.accessibleText, width: 1.6),
        ),
      ),
    );
  }

  /// Modo oscuro dinámico por fase (tokens oscuros completos del plan §3.2):
  /// si se entrega la paleta oscura de la fase activa, el color primario y su
  /// contenedor la siguen; sin paleta se conserva el coral nocturno clásico.
  /// Los tonos claros (`accessibleText`) van sobre fondos oscuros con
  /// contraste verificado >= 4.5:1 (wcag_contrast_test.dart).
  static ThemeData buildDarkTheme({PhasePalette? activePhasePalette}) {
    final primary = activePhasePalette?.accessibleText ?? LuaColors.darkCoralAccent;
    final onPrimary = LuaColors.darkBackground;
    final primaryContainer =
        activePhasePalette?.surfaceTint ?? const Color(0xFF472534);
    final onPrimaryContainer =
        activePhasePalette?.accessibleText ?? LuaColors.darkWarmText;

    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: const Color(0xFF63D9CD),
      onSecondary: LuaColors.darkBackground,
      secondaryContainer: const Color(0xFF1C3F3C),
      onSecondaryContainer: LuaColors.darkWarmText,
      tertiary: const Color(0xFFB59AE8),
      onTertiary: LuaColors.darkBackground,
      tertiaryContainer: const Color(0xFF372854),
      onTertiaryContainer: LuaColors.darkWarmText,
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      surface: LuaColors.darkSurface,
      onSurface: LuaColors.darkWarmText,
      onSurfaceVariant: LuaColors.darkMutedText,
      outline: const Color(0xFF423B52),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LuaColors.darkBackground,
      fontFamily: bodyFont,
      textTheme: _buildTextTheme(LuaColors.darkWarmText, LuaColors.darkMutedText),
      appBarTheme: const AppBarTheme(
        backgroundColor: LuaColors.darkBackground,
        foregroundColor: LuaColors.darkWarmText,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: headingFont,
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: LuaColors.darkWarmText,
        ),
      ),
      cardTheme: CardThemeData(
        color: LuaColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF3E374D), width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: LuaColors.darkCoralAccent,
          foregroundColor: LuaColors.darkBackground,
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: headingFont,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LuaColors.darkWarmText,
          minimumSize: const Size(48, 48),
          side: const BorderSide(color: Color(0xFF564D6B)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2E293B),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF423B52)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF423B52)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: LuaColors.darkCoralAccent, width: 1.8),
        ),
      ),
    );
  }

  static PhasePalette _resolvePalette(LuaVisualPhase phase, String preset) {
    if (preset == 'lavanda_serena' && phase == LuaVisualPhase.calmFollicular) {
      return LuaColors.ovulation;
    }
    if (preset == 'bosque_menta' && phase == LuaVisualPhase.calmFollicular) {
      return LuaColors.fertile;
    }
    return LuaColors.forPhase(phase);
  }

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w700,
        fontSize: 32,
        color: primary,
        height: 1.15,
      ),
      headlineMedium: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w700,
        fontSize: 24,
        color: primary,
      ),
      headlineSmall: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w700,
        fontSize: 20,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w600,
        fontSize: 18,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontFamily: headingFont,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFont,
        fontWeight: FontWeight.w400,
        fontSize: 15,
        color: primary,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFont,
        fontWeight: FontWeight.w400,
        fontSize: 14,
        color: secondary,
        height: 1.45,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFont,
        fontWeight: FontWeight.w600,
        fontSize: 13,
        color: primary,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFont,
        fontWeight: FontWeight.w500,
        fontSize: 11,
        color: secondary,
      ),
    );
  }
}
