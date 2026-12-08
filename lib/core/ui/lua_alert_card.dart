import 'package:flutter/material.dart';

import '../theme/lua_tokens.dart';
import '../theme/lua_text_styles.dart';

/// Niveles de atención de las tarjetas de alerta (PLAN.md §4.10).
enum LuaAlertLevel {
  /// Información neutral.
  informative,

  /// Advertencia: conviene comentarlo en consulta.
  consultationSuggested,

  /// Crítico: atención médica pronta.
  priorityCare,

  /// Crítico con acción inmediata y tiempo sensible.
  emergencyTimeSensitive,
}

/// Tarjeta de alerta de Lúa (PLAN.md §4.10): padding 16, radio 16, icono 24,
/// título 16/22 peso 600, cuerpo 14/21 y acciones tonal/texto.
/// Colores exclusivamente semánticos (nunca decorativos con texto blanco).
class LuaAlertCard extends StatelessWidget {
  const LuaAlertCard({
    super.key,
    required this.level,
    required this.title,
    required this.body,
    this.actions = const <Widget>[],
    this.icon,
  });

  final LuaAlertLevel level;
  final String title;
  final String body;
  final List<Widget> actions;

  /// Icono de 24 px; por defecto uno por nivel.
  final IconData? icon;

  LuaSemanticPalette _paletteOf(Brightness bright) => switch (level) {
        LuaAlertLevel.informative => LuaTokens.semanticInfoOf(bright),
        LuaAlertLevel.consultationSuggested => LuaTokens.semanticWarningOf(bright),
        LuaAlertLevel.priorityCare => LuaTokens.semanticCriticalOf(bright),
        LuaAlertLevel.emergencyTimeSensitive => LuaTokens.semanticCriticalOf(bright),
      };

  IconData get _defaultIcon => switch (level) {
        LuaAlertLevel.informative => Icons.info_outline_rounded,
        LuaAlertLevel.consultationSuggested => Icons.health_and_safety_outlined,
        LuaAlertLevel.priorityCare => Icons.local_hospital_rounded,
        LuaAlertLevel.emergencyTimeSensitive => Icons.emergency_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final bright = Theme.of(context).brightness;
    final palette = _paletteOf(bright);

    return Container(
      padding: const EdgeInsets.all(LuaSpacing.lg),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: LuaRadius.alertCard,
        border: palette.border != null
            ? Border.all(color: palette.border!)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon ?? _defaultIcon, size: 24, color: palette.on),
              const SizedBox(width: LuaSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: LuaTextStyles.titleMedium.copyWith(color: palette.on),
                ),
              ),
            ],
          ),
          const SizedBox(height: LuaSpacing.xs),
          Padding(
            padding: const EdgeInsets.only(left: 24 + LuaSpacing.md),
            child: Text(
              body,
              style: LuaTextStyles.bodyMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: LuaSpacing.md),
            Padding(
              padding: const EdgeInsets.only(left: 24 + LuaSpacing.md),
              child: Wrap(spacing: LuaSpacing.sm, runSpacing: LuaSpacing.sm, children: actions),
            ),
          ],
        ],
      ),
    );
  }
}
