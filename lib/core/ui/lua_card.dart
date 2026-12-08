import 'package:flutter/material.dart';

import '../theme/lua_tokens.dart';

/// Tarjeta de Lúa (PLAN.md §4.3): radio 20, fondo `surface`, borde 1 px
/// `border.subtle`, elevación 0 y padding de 16 px.
///
/// Con `onTap` la tarjeta es interactiva: ripple al 8 %, semántica de botón y
/// área táctil completa.
class LuaCard extends StatelessWidget {
  const LuaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(LuaSpacing.lg),
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Fondo personalizado (p. ej. fondo de fase). Por defecto `surface`.
  final Color? backgroundColor;

  /// Borde personalizado. Por defecto `border.subtle` de 1 px.
  final Color? borderColor;

  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final background = backgroundColor ?? theme.colorScheme.surface;
    final border = borderColor ?? LuaTokens.borderSubtleOf(bright);

    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: background,
        borderRadius: LuaRadius.card,
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );

    if (onTap == null) {
      return card;
    }

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: LuaRadius.card,
        child: card,
      ),
    );
  }
}
