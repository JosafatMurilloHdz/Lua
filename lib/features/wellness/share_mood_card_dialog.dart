import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_card.dart';
import '../../core/ui/lua_text_field.dart';

/// Opción voluntaria "Compartir mi estado de hoy" sin cuentas ni servidores externos.
/// Usa por defecto un texto breve y neutro + recordatorio transparente sobre mensajería externa.
class ShareMoodCardDialog extends ConsumerStatefulWidget {
  const ShareMoodCardDialog({super.key});

  @override
  ConsumerState<ShareMoodCardDialog> createState() => _ShareMoodCardDialogState();
}

class _ShareMoodCardDialogState extends ConsumerState<ShareMoodCardDialog> {
  final _messageCtrl = TextEditingController(
    text: 'Hoy tengo poca energía, un té caliente me vendría bien.',
  );

  static const _presets = [
    'Hoy tengo poca energía, un té caliente me vendría bien.',
    'Hoy me siento con buen ánimo y energía para salir a caminar.',
    'Hoy necesito un día tranquilo y descansar temprano.',
    'Hoy estoy un poco sensible, un abrazo me ayudaría mucho.',
  ];

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final calmPal = LuaTokens.phaseOf(theme.brightness, LuaVisualPhase.calmFollicular);
    final msg = _messageCtrl.text.trim();

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
      title: const Text('Compartir mi estado de hoy'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: calmPal.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: calmPal.decorative),
              ),
              child: Text(
                msg.isEmpty ? 'Escribe un mensaje breve...' : '“$msg”',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            LuaTextField(
              controller: _messageCtrl,
              maxLines: 2,
              label: 'Edita tu mensaje',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            for (final p in _presets)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: LuaCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  backgroundColor: msg == p
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.surface,
                  onTap: () => setState(() => _messageCtrl.text = p),
                  child: Text(
                    p,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: msg == p
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Nota de privacidad: tú decides exactamente qué enviar. Cualquier mensaje enviado por apps de mensajería externas transita por los servidores de esa app.',
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: msg.isEmpty
              ? null
              : () async {
                  final lockSvc = ref.read(biometricLockServiceProvider);
                  // Capturado ANTES de cerrar el diálogo: tras pop, el
                  // contexto del diálogo ya no sirve para mostrar nada.
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(context);
                  lockSvc.markInternalOsIntentInProgress();
                  try {
                    await Share.share(msg);
                  } catch (_) {
                    // Error visible (UI-071): nunca fallar en silencio.
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'No se pudo abrir la hoja de compartir. Intenta de nuevo.',
                        ),
                      ),
                    );
                  } finally {
                    lockSvc.finishInternalOsIntent();
                  }
                },
          icon: const Icon(Icons.send_rounded, size: 18),
          label: const Text('Compartir'),
        ),
      ],
    );
  }
}
