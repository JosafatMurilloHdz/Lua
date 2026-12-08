import 'package:flutter/material.dart';

import '../theme/lua_tokens.dart';

/// Chip de Lúa (PLAN.md §4.2).
///
/// - Altura visual ~40 px (etiqueta con padding vertical) y área táctil de
///   48 px (`MaterialTapTargetSize.padded`).
/// - Radio pill.
/// - No seleccionado: `surface`, borde `border.interactive` de 1 px, texto
///   `ink.primary`.
/// - Seleccionado: fondo del color accesible indicado (`selectedColor`) con
///   texto del color indicado (`onSelectedColor`); texto blanco solo cuando
///   el contraste supere 4.5:1.
/// - Feedback pressed vía ripple de Material (sin animaciones extra).
class LuaChip extends StatelessWidget {
  const LuaChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onToggle,
    this.icon,
    this.selectedColor,
    this.onSelectedColor,
    this.tooltip,
  });

  final String label;
  final bool selected;

  /// Alterna el chip. `null` deshabilita el chip.
  final VoidCallback? onToggle;

  /// Icono decorativo de 17 px (los chips de Lúa usan iconos pequeños).
  final IconData? icon;

  /// Color accesible de fase o semántico para el estado seleccionado.
  /// `null` usa el color primario del tema.
  final Color? selectedColor;

  /// Texto/icono sobre el estado seleccionado. `null` usa `onPrimary` del
  /// tema (contraste garantizado sobre el primario en claro y oscuro).
  final Color? onSelectedColor;

  /// Descripción accesible cuando la acción no es evidente (PLAN.md §3.8).
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final effectiveSelectedColor =
        selectedColor ?? theme.colorScheme.primary;
    // Contraste garantizado en claro y oscuro: si se pasa selectedColor
    // explícito sin onSelectedColor, elegir blanco/oscuro según luminancia.
    final effectiveOnSelectedColor = onSelectedColor ??
        (selectedColor != null
            ? (ThemeData.estimateBrightnessForColor(effectiveSelectedColor) ==
                    Brightness.dark
                ? Colors.white
                : LuaTokens.inkPrimary)
            : theme.colorScheme.onPrimary);
    final unselectedForeground = LuaTokens.inkPrimaryOf(bright);
    final isDisabled = onToggle == null;

    Widget chip = FilterChip(
      avatar: icon != null
          ? Icon(
              icon,
              size: 17,
              color: selected
                  ? effectiveOnSelectedColor
                  : (isDisabled
                      ? unselectedForeground.withValues(alpha: 0.38)
                      : effectiveSelectedColor),
            )
          : null,
      label: Text(label),
      selected: selected,
      onSelected: onToggle == null ? null : (_) => onToggle!(),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      labelPadding: const EdgeInsets.symmetric(vertical: LuaSpacing.xs),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected
            ? effectiveOnSelectedColor
            : (isDisabled
                ? unselectedForeground.withValues(alpha: 0.38)
                : unselectedForeground),
      ),
      checkmarkColor: effectiveOnSelectedColor,
      showCheckmark: icon == null && selected,
      selectedColor: effectiveSelectedColor,
      backgroundColor: theme.colorScheme.surface,
      side: selected
          ? BorderSide(color: effectiveSelectedColor)
          : BorderSide(
              color: isDisabled
                  ? LuaTokens.borderInteractiveOf(bright).withValues(alpha: 0.38)
                  : LuaTokens.borderInteractiveOf(bright),
            ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuaRadius.pill),
      ),
    );

    if (tooltip != null) {
      chip = Tooltip(message: tooltip!, child: chip);
    }
    return chip;
  }
}
