import 'package:flutter/material.dart';

import '../theme/lua_text_styles.dart';
import '../theme/lua_tokens.dart';

/// Marco estándar de hoja modal de Lúa.
///
/// - Radio superior de 28 px (`LuaRadius.sheetTop`).
/// - Asa de arrastre centrada (`40 x 4 px`).
/// - Encabezado opcional con título, subtítulo y botón de cierre de 48x48 px.
/// - Barra interna opcional anclada al pie (p. ej. "Deshacer") para que los
///   avisos de acciones dentro de un modal nunca queden tapados detrás del sheet.
class LuaBottomSheetFrame extends StatelessWidget {
  const LuaBottomSheetFrame({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.showCloseButton = true,
    this.bottomBanner,
    this.padding = const EdgeInsets.fromLTRB(
      LuaSpacing.xl,
      LuaSpacing.md,
      LuaSpacing.xl,
      LuaSpacing.xxl,
    ),
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final bool showCloseButton;

  /// Barra opcional anclada en la parte inferior del sheet (ej. Undo banner).
  final Widget? bottomBanner;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final borderSubtle = LuaTokens.borderSubtleOf(bright);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: LuaRadius.sheetTop,
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: LuaSpacing.sm),
            Center(
              child: ExcludeSemantics(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: borderSubtle,
                    borderRadius: BorderRadius.circular(LuaRadius.pill),
                  ),
                ),
              ),
            ),
            if (title != null || trailing != null || showCloseButton)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  LuaSpacing.xl,
                  LuaSpacing.sm,
                  LuaSpacing.sm,
                  LuaSpacing.xs,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (title != null)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title!,
                              style: LuaTextStyles.titleLarge.copyWith(
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle!,
                                style: LuaTextStyles.caption.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    else
                      const Spacer(),
                    ?trailing,
                    if (showCloseButton)
                      IconButton(
                        tooltip: 'Cerrar',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                  ],
                ),
              ),
            Flexible(
              child: Padding(
                padding: padding,
                child: child,
              ),
            ),
            ?bottomBanner,
          ],
        ),
      ),
    );
  }
}

/// Barra interna de "Deshacer" pensada para `LuaBottomSheetFrame.bottomBanner`,
/// garantizando visibilidad encima del modal y contraste WCAG AA en ambos modos.
class LuaInlineUndoBar extends StatelessWidget {
  const LuaInlineUndoBar({
    super.key,
    required this.message,
    required this.onUndo,
    this.actionLabel = 'Deshacer',
  });

  final String message;
  final VoidCallback onUndo;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF3A334A) : const Color(0xFF2A2438);
    const fg = Color(0xFFF3EEF9);
    final accent = isDark ? theme.colorScheme.primary : const Color(0xFFFFB3C0);

    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          LuaSpacing.lg,
          0,
          LuaSpacing.lg,
          LuaSpacing.md,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: LuaSpacing.lg,
          vertical: LuaSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(LuaRadius.md),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: LuaTextStyles.bodyMedium.copyWith(color: fg),
              ),
            ),
            TextButton(
              onPressed: onUndo,
              style: TextButton.styleFrom(
                foregroundColor: accent,
                minimumSize: const Size(48, 40),
              ),
              child: Text(
                actionLabel,
                style: LuaTextStyles.labelLarge.copyWith(color: accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
