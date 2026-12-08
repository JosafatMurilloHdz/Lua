import 'package:flutter/material.dart';

import '../theme/lua_text_styles.dart';

/// Estado de carga de Lúa (PLAN.md §6): spinner discreto con etiqueta
/// opcional. Con `absorbInteraction` bloquea las acciones dependientes.
class LuaLoadingState extends StatelessWidget {
  const LuaLoadingState({
    super.key,
    this.label,
    this.expanded = true,
    this.absorbInteraction = false,
  });

  final String? label;

  /// Centra verticalmente en el espacio disponible; `false` para listas.
  final bool expanded;

  /// Bloquea la interacción del área dependiente mientras carga.
  final bool absorbInteraction;

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          height: 32,
          width: 32,
          child: CircularProgressIndicator(strokeWidth: 2.6),
        ),
        if (label != null) ...[
          const SizedBox(height: 12),
          Text(
            label!,
            textAlign: TextAlign.center,
            style: LuaTextStyles.bodyMedium.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );

    if (expanded) {
      content = Center(child: content);
    }

    if (absorbInteraction) {
      return AbsorbPointer(absorbing: true, child: content);
    }
    return content;
  }
}
