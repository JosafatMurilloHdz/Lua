import 'package:flutter/material.dart';

import '../theme/lua_text_styles.dart';
import '../theme/lua_tokens.dart';

/// Pill compacta de estado (guardado, guardando, sincronizando…).
///
/// Texto 12/16 peso 600 sobre un contenedor semántico o de fase;
/// `liveRegion` anuncia los cambios a lectores de pantalla (PLAN.md §4.9).
class LuaStatusPill extends StatelessWidget {
  const LuaStatusPill({
    super.key,
    required this.text,
    required this.foreground,
    required this.background,
    this.icon,
    this.liveRegion = false,
  });

  final String text;
  final Color foreground;
  final Color background;
  final IconData? icon;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    Widget pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: LuaSpacing.md, vertical: LuaSpacing.xs),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(LuaRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: LuaSpacing.xs),
          ],
          Text(
            text,
            style: LuaTextStyles.labelMedium.copyWith(color: foreground),
          ),
        ],
      ),
    );

    if (liveRegion) {
      pill = Semantics(liveRegion: true, child: pill);
    }
    return pill;
  }
}
