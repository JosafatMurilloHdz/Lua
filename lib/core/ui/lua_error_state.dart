import 'package:flutter/material.dart';

import '../theme/lua_tokens.dart';
import 'lua_alert_card.dart';
import 'lua_button.dart';

/// Estado de error de Lúa (PLAN.md §6): tarjeta semántica crítica con
/// mensaje humano y reintento. No expone detalles técnicos.
class LuaErrorState extends StatelessWidget {
  const LuaErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.title = 'Algo no salió bien',
    this.retryLabel = 'Reintentar',
  });

  final String message;
  final VoidCallback? onRetry;
  final String title;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(LuaSpacing.lg),
      child: LuaAlertCard(
        level: LuaAlertLevel.priorityCare,
        title: title,
        body: message,
        actions: [
          if (onRetry != null)
            LuaButton.tonal(
              label: retryLabel,
              onPressed: onRetry,
              icon: Icons.refresh_rounded,
            ),
        ],
      ),
    );
  }
}
