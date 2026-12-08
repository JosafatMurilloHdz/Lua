import 'package:flutter/material.dart';

import '../theme/lua_text_styles.dart';
import '../theme/lua_tokens.dart';

/// Estado vacío de Lúa (PLAN.md §6): icono 40 px, título 18 px, explicación
/// 14 px y CTA opcional. Nunca muestra datos falsos.
class LuaEmptyState extends StatelessWidget {
  const LuaEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.action,
    this.expanded = true,
  });

  final IconData icon;
  final String title;
  final String description;

  /// CTA opcional (un botón, como máximo).
  final Widget? action;

  /// Centra verticalmente en el espacio disponible; `false` para listas.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 40,
          color: LuaTokens.inkTertiaryOf(bright),
        ),
        const SizedBox(height: LuaSpacing.md),
        Text(
          title,
          textAlign: TextAlign.center,
          style: LuaTextStyles.titleLarge.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: LuaSpacing.xs),
        Text(
          description,
          textAlign: TextAlign.center,
          style: LuaTextStyles.bodyMedium.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: LuaSpacing.lg),
          action!,
        ],
      ],
    );

    if (expanded) {
      return Center(child: content);
    }
    return Padding(
      padding: const EdgeInsets.all(LuaSpacing.xxl),
      child: content,
    );
  }
}
