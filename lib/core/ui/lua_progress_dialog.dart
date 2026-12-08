import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/lua_text_styles.dart';
import '../theme/lua_tokens.dart';

/// Ejecuta una operación asíncrona mostrando un diálogo modal de progreso no cancelable
/// y cerrándolo de forma segura mediante `Completer` (sin riesgo de `pop` huérfano si
/// la tarea termina antes de que se monte el diálogo).
Future<T> showLuaProgressDialog<T>({
  required BuildContext context,
  required String message,
  required Future<T> Function() task,
}) async {
  final dialogReady = Completer<BuildContext>();
  var dialogDismissed = false;

  // Lanzar el diálogo sin bloquear la ejecución de `task`.
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        if (!dialogReady.isCompleted) {
          dialogReady.complete(dialogCtx);
        }
        final theme = Theme.of(dialogCtx);
        return PopScope(
          canPop: false,
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
            content: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: LuaSpacing.lg),
                Expanded(
                  child: Text(
                    message,
                    style: LuaTextStyles.bodyMedium.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      dialogDismissed = true;
    }),
  );

  try {
    return await task();
  } finally {
    if (!dialogDismissed) {
      final dialogCtx = await dialogReady.future.timeout(
        const Duration(milliseconds: 500),
        onTimeout: () => context,
      );
      if (dialogCtx.mounted && !dialogDismissed) {
        Navigator.of(dialogCtx, rootNavigator: true).maybePop();
      }
    }
  }
}
