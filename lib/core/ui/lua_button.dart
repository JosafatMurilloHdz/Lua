import 'package:flutter/material.dart';

import '../theme/lua_text_styles.dart';
import '../theme/lua_tokens.dart';

/// Botones de Lúa (PLAN.md §4.1).
///
/// | Variante    | Altura | Radio | Padding horizontal |
/// |-------------|--------|-------|--------------------|
/// | primary     | 52 px  | 16    | 20                 |
/// | secondary   | 48 px  | 16    | 20                 |
/// | tonal       | 48 px  | 16    | 16                 |
/// | text        | 48 px  | 12    | 12                 |
/// | destructive | 48 px  | 16    | 20                 |
///
/// Icono de 20 px con 8 px de separación; estado `loading` deshabilita la
/// acción y muestra un spinner; estado disabled al 38 % sin sombra.
enum LuaButtonVariant { primary, secondary, tonal, text, destructive }

class LuaButton extends StatelessWidget {
  const LuaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = LuaButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expanded = false,
  });

  /// Variante primaria (52 px de alto; un máximo por vista).
  const LuaButton.primary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expanded = false,
  }) : variant = LuaButtonVariant.primary;

  /// Variante secundaria (borde, 48 px).
  const LuaButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expanded = false,
  }) : variant = LuaButtonVariant.secondary;

  /// Variante tonal (contenedor primario, 48 px).
  const LuaButton.tonal({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expanded = false,
  }) : variant = LuaButtonVariant.tonal;

  /// Variante de texto (48 px, radio 12).
  const LuaButton.text({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expanded = false,
  }) : variant = LuaButtonVariant.text;

  /// Variante destructiva (semántico crítico; nunca primaria por defecto).
  const LuaButton.destructive({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expanded = false,
  }) : variant = LuaButtonVariant.destructive;

  final String label;
  final VoidCallback? onPressed;
  final LuaButtonVariant variant;
  final IconData? icon;

  /// Muestra un spinner y bloquea la acción (evita doble envío).
  final bool loading;

  /// Ocupa todo el ancho disponible (CTA principal).
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final critical = LuaTokens.semanticCriticalOf(bright);
    final effectiveOnPressed = loading ? null : onPressed;

    // Primer plano real de cada variante sobre su propio fondo.
    final Color loadingColor;
    switch (variant) {
      case LuaButtonVariant.primary:
        loadingColor = theme.colorScheme.onPrimary;
      case LuaButtonVariant.secondary:
      case LuaButtonVariant.text:
        loadingColor = theme.colorScheme.primary;
      case LuaButtonVariant.tonal:
        loadingColor = theme.colorScheme.onPrimaryContainer;
      case LuaButtonVariant.destructive:
        loadingColor = critical.on;
    }

    Widget content;
    if (loading) {
      content = SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: loadingColor,
        ),
      );
    } else if (icon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: LuaSpacing.sm),
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      );
    } else {
      content = Text(label, overflow: TextOverflow.ellipsis);
    }

    Widget button;
    switch (variant) {
      case LuaButtonVariant.primary:
        button = FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            disabledBackgroundColor: loading
                ? theme.colorScheme.primary.withValues(alpha: 0.85)
                : null,
            disabledForegroundColor: loading
                ? theme.colorScheme.onPrimary
                : null,
            minimumSize: const Size(48, 52),
            padding: const EdgeInsets.symmetric(horizontal: LuaSpacing.xl),
            shape: RoundedRectangleBorder(borderRadius: LuaRadius.button),
            textStyle: LuaButtonStyles.label,
          ),
          child: content,
        );
        break;
      case LuaButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: effectiveOnPressed,
          style: OutlinedButton.styleFrom(
            disabledForegroundColor: loading ? theme.colorScheme.primary : null,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: LuaSpacing.xl),
            shape: RoundedRectangleBorder(borderRadius: LuaRadius.button),
            textStyle: LuaButtonStyles.label,
          ),
          child: content,
        );
        break;
      case LuaButtonVariant.tonal:
        button = FilledButton.tonal(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.primaryContainer,
            foregroundColor: theme.colorScheme.onPrimaryContainer,
            disabledBackgroundColor: loading
                ? theme.colorScheme.primaryContainer.withValues(alpha: 0.85)
                : null,
            disabledForegroundColor: loading
                ? theme.colorScheme.onPrimaryContainer
                : null,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: LuaSpacing.lg),
            shape: RoundedRectangleBorder(borderRadius: LuaRadius.button),
            textStyle: LuaButtonStyles.label,
          ),
          child: content,
        );
        break;
      case LuaButtonVariant.text:
        button = TextButton(
          onPressed: effectiveOnPressed,
          style: TextButton.styleFrom(
            disabledForegroundColor: loading ? theme.colorScheme.primary : null,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: LuaSpacing.md),
            shape: RoundedRectangleBorder(borderRadius: LuaRadius.allOf(LuaRadius.sm)),
            textStyle: LuaButtonStyles.label,
          ),
          child: content,
        );
        break;
      case LuaButtonVariant.destructive:
        button = FilledButton(
          onPressed: effectiveOnPressed,
          style: FilledButton.styleFrom(
            backgroundColor: critical.background,
            foregroundColor: critical.on,
            disabledBackgroundColor: loading
                ? critical.background.withValues(alpha: 0.85)
                : critical.background.withValues(alpha: 0.38),
            disabledForegroundColor: loading
                ? critical.on
                : critical.on.withValues(alpha: 0.38),
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: LuaSpacing.xl),
            shape: RoundedRectangleBorder(borderRadius: LuaRadius.button),
            textStyle: LuaButtonStyles.label,
          ),
          child: content,
        );
        break;
    }

    if (expanded) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    }
    return button;
  }
}

class LuaButtonStyles {
  const LuaButtonStyles._();

  /// Texto de botón: `label.large` (14/20, peso 600, PLAN.md §4.1).
  static const TextStyle label = LuaTextStyles.labelLarge;
}
