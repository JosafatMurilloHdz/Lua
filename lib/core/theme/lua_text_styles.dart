import 'package:flutter/material.dart';

import 'lua_theme.dart';

/// Escala tipográfica exacta de Lúa (PLAN.md §3.4).
///
/// Encabezados en `PlusJakartaSans`, texto y etiquetas en `Inter`.
/// Los estilos no fijan color: se componen con el ColorScheme activo.
/// Ningún tamaño funcional baja de 12 px.
class LuaTextStyles {
  LuaTextStyles._();

  // ── Encabezados ──────────────────────────────────────────────────────────
  /// Cifras destacadas del anillo. 32/38 px, peso 700.
  static const TextStyle displayLarge = TextStyle(
    fontFamily: LuaTheme.headingFont,
    fontSize: 32,
    height: 38 / 32,
    fontWeight: FontWeight.w700,
  );

  /// Títulos de pantalla. 24/30 px, peso 700.
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: LuaTheme.headingFont,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w700,
  );

  /// Título de AppBar. 20/26 px, peso 700.
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: LuaTheme.headingFont,
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w700,
  );

  /// Título de tarjeta. 18/24 px, peso 600.
  static const TextStyle titleLarge = TextStyle(
    fontFamily: LuaTheme.headingFont,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
  );

  /// Título de sección. 16/22 px, peso 600.
  static const TextStyle titleMedium = TextStyle(
    fontFamily: LuaTheme.headingFont,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
  );

  // ── Cuerpo ───────────────────────────────────────────────────────────────
  /// Lectura y contenido principal. 16/24 px, peso 400.
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: LuaTheme.bodyFont,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );

  /// Texto secundario. 14/21 px, peso 400.
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: LuaTheme.bodyFont,
    fontSize: 14,
    height: 21 / 14,
    fontWeight: FontWeight.w400,
  );

  // ── Etiquetas ────────────────────────────────────────────────────────────
  /// Botones y etiquetas. 14/20 px, peso 600.
  static const TextStyle labelLarge = TextStyle(
    fontFamily: LuaTheme.bodyFont,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
  );

  /// Chips y navegación. 12/16 px, peso 600.
  static const TextStyle labelMedium = TextStyle(
    fontFamily: LuaTheme.bodyFont,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
  );

  /// Ayuda y metadatos. 12/16 px, peso 500.
  static const TextStyle caption = TextStyle(
    fontFamily: LuaTheme.bodyFont,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
  );
}
