import 'package:flutter/material.dart';

import '../theme/lua_text_styles.dart';

/// Encabezado de sección de Lúa: título 16/22 px peso 600 con semántica de
/// `header` y acción opcional alineada a la derecha (máximo una).
class LuaSectionHeader extends StatelessWidget {
  const LuaSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding,
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: LuaTextStyles.titleMedium.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}
