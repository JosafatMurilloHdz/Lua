import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/lua_text_styles.dart';
import '../theme/lua_tokens.dart';

/// Ejecuta una operación asíncrona mostrando un diálogo modal de progreso no cancelable.
/// Al terminar la tarea (con éxito o error) quita exactamente la ruta de ese diálogo con
/// `removeRoute`: `pop`/`maybePop` respetan el `PopScope(canPop: false)` del diálogo y lo
/// dejaban en pantalla para siempre. Si la tarea termina antes de que se monte el diálogo,
/// se quita en cuanto aparece, sin tocar ninguna otra pantalla.
Future<T> showLuaProgressDialog<T>({
  required BuildContext context,
  required String message,
  required Future<T> Function() task,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final routeReady = Completer<Route<dynamic>?>();
  var taskFinished = false;
  var dialogDismissed = false;

  void closeRoute(Route<dynamic> route) {
    if (!dialogDismissed && route.isActive) {
      navigator.removeRoute(route);
    }
  }

  // Lanzar el diálogo sin bloquear la ejecución de `task`.
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (dialogCtx) {
        final route = ModalRoute.of(dialogCtx);
        if (route != null && !routeReady.isCompleted) {
          routeReady.complete(route);
          if (taskFinished) {
            WidgetsBinding.instance.addPostFrameCallback((_) => closeRoute(route));
          }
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
    taskFinished = true;
    if (!dialogDismissed) {
      final route = await routeReady.future.timeout(
        const Duration(milliseconds: 500),
        onTimeout: () => null,
      );
      if (route != null) closeRoute(route);
    }
  }
}
