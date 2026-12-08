import 'package:flutter/material.dart';

import '../theme/lua_tokens.dart';

/// Tarjeta de Lúa (PLAN.md §4.3): radio 20, fondo `surface`, borde 1 px
/// `border.subtle`, elevación 0 y padding de 16 px.
///
/// Con `onTap` la tarjeta es interactiva: ripple al 8 %, semántica de botón y
/// área táctil completa. El fondo y el borde los pinta el `Material`
/// subyacente: si los pintara un `Container` opaco, taparía el ripple del
/// `InkWell` (deuda de revisión: el ripple nunca era visible).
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

    // El Material pinta fondo y borde BAJO el ink del InkWell: el ripple se
    // ve encima del fondo y recortado por el radio de la tarjeta.
    final card = Material(
      color: background,
      type: MaterialType.canvas,
      shape: RoundedRectangleBorder(
        borderRadius: LuaRadius.card,
        side: BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Sin onTap el InkWell no absorbe gestos ni pinta hover/ripple.
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );

    if (onTap == null) {
      return Container(
        margin: margin,
        child: card,
      );
    }

    return Container(
      margin: margin,
      child: Semantics(
        button: true,
        child: card,
      ),
    );
  }
}
