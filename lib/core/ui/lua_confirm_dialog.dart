import 'package:flutter/material.dart';

import '../theme/lua_text_styles.dart';
import '../theme/lua_tokens.dart';
import 'lua_button.dart';

/// Diálogo de confirmación reutilizable de Lúa.
///
/// Siempre desplazable (`scrollable: true`) para soportar escalado de texto
/// al 200 % sin recortes, con `LuaRadius.dialog` (24 px) y botón destructivo
/// opcional cuando la acción elimina o sobrescribe datos.
Future<bool> showLuaConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Confirmar',
  String cancelLabel = 'Cancelar',
  bool destructive = false,
  IconData? icon,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogCtx) {
      final theme = Theme.of(dialogCtx);
      final critical = LuaTokens.semanticCriticalOf(theme.brightness);
      return AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
        icon: icon != null
            ? Icon(
                icon,
                color: destructive ? critical.on : theme.colorScheme.primary,
                size: 28,
              )
            : null,
        title: Text(
          title,
          style: LuaTextStyles.titleLarge.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
        content: Text(
          message,
          style: LuaTextStyles.bodyMedium.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        actions: [
          LuaButton.text(
            label: cancelLabel,
            onPressed: () => Navigator.of(dialogCtx).pop(false),
          ),
          if (destructive)
            LuaButton.destructive(
              label: confirmLabel,
              onPressed: () => Navigator.of(dialogCtx).pop(true),
            )
          else
            LuaButton.primary(
              label: confirmLabel,
              onPressed: () => Navigator.of(dialogCtx).pop(true),
            ),
        ],
      );
    },
  );
  return result == true;
}
