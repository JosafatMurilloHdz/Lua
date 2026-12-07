import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/database_provider.dart';
import '../../core/security/envelope_backup_crypto.dart';
import '../cloud_sync/backup_payload_service.dart';
import '../cloud_sync/saf_backup_service.dart';
import '../github_updater/github_updater_service.dart';
import '../github_updater/update_sheet.dart';
import '../../shared/widgets/incognito_text_field.dart';

/// Pantalla base Hoy para v0.1 (cimiento operativo: estado del ciclo,
/// registro rápido de periodo, respaldo cifrado manual vía SAF y OTA GitHub Releases).
class HomeWheelScreen extends ConsumerWidget {
  const HomeWheelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(cycleAnalysisProvider);
    final periods = ref.watch(confirmedPeriodsProvider).valueOrNull ?? const [];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lúa'),
        actions: [
          IconButton(
            tooltip: 'Buscar actualizaciones',
            icon: const Icon(Icons.system_update_rounded),
            onPressed: () => _checkUpdatesManually(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Text(
                    LocalDateUtil.formatShortEs(analysis.todayStatus.dateIso),
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    analysis.todayStatus.primaryTitle,
                    style: theme.textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    analysis.todayStatus.subtitle,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () async {
                      await ref
                          .read(periodDomainServiceProvider)
                          .startPeriod(startDateIso: LocalDateUtil.todayIso());
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Inicio de periodo registrado para hoy.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.water_drop_rounded),
                    label: const Text('Registrar periodo hoy'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Respaldo local cifrado (SAF)', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Protegido con cifrado de sobre AES-256-GCM, Argon2id y código de recuperación.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _exportSafDialog(context, ref),
                          icon: const Icon(Icons.upload_file_rounded),
                          label: const Text('Exportar'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _importSafDialog(context, ref),
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('Restaurar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Periodos confirmados (${periods.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final p in periods.reversed.take(6))
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.water_drop_rounded),
                title: Text(LocalDateUtil.formatShortEs(p.fechaInicio)),
                subtitle: Text(
                  p.fechaFin == null
                      ? 'Periodo abierto'
                      : 'Hasta ${LocalDateUtil.formatShortEs(p.fechaFin!)}',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _checkUpdatesManually(BuildContext context, WidgetRef ref) async {
    final updater = GithubUpdaterService(
      biometricLockService: ref.read(biometricLockServiceProvider),
    );
    try {
      final info = await updater.checkForUpdate(force: true);
      if (!context.mounted) return;
      if (info == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ya tienes la versión más reciente de Lúa.')),
        );
        return;
      }
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => UpdateSheet(release: info, updaterService: updater),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo consultar GitHub Releases. Revisa tu conexión.'),
        ),
      );
    }
  }

  Future<void> _exportSafDialog(BuildContext context, WidgetRef ref) async {
    final passCtrl = TextEditingController();
    final recoveryCode = EnvelopeBackupCrypto.generateRecoveryCode();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exportar respaldo cifrado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Si olvidas tu contraseña y pierdes el código de recuperación, no será posible abrir este respaldo.',
            ),
            const SizedBox(height: 12),
            IncognitoTextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña de respaldo (mín. 6 caracteres)',
              ),
            ),
            const SizedBox(height: 12),
            const Text('Guarda tu código de recuperación en un lugar seguro:'),
            const SizedBox(height: 4),
            SelectableText(
              recoveryCode,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cifrar y guardar'),
          ),
        ],
      ),
    );
    if (confirmed != true || passCtrl.text.trim().length < 6) return;

    final db = ref.read(appDatabaseProvider);
    final keyMgr = ref.read(localKeyManagerProvider);
    final payload = await BackupPayloadService(db).exportLogicalPayload();
    final dek = await keyMgr.getOrCreateBackupDek();
    final encrypted = await EnvelopeBackupCrypto.encryptEnvelope(
      logicalPayload: payload,
      dek: dek,
      backupPassword: passCtrl.text.trim(),
      recoveryCode: recoveryCode,
    );
    final saf = SafBackupService(
      biometricLockService: ref.read(biometricLockServiceProvider),
    );
    final uri = await saf.exportEncryptedBackup(
      encryptedBytes: encrypted,
      suggestedFileName: 'lua_${LocalDateUtil.todayIso()}.luabackup',
    );
    if (context.mounted && uri != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Respaldo cifrado guardado correctamente.')),
      );
    }
  }

  Future<void> _importSafDialog(BuildContext context, WidgetRef ref) async {
    final saf = SafBackupService(
      biometricLockService: ref.read(biometricLockServiceProvider),
    );
    final bytes = await saf.importEncryptedBackup();
    if (bytes == null || !context.mounted) return;

    final secretCtrl = TextEditingController();
    var useRecovery = false;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Restaurar respaldo cifrado'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Usar código de recuperación'),
                value: useRecovery,
                onChanged: (v) => setState(() => useRecovery = v),
              ),
              IncognitoTextField(
                controller: secretCtrl,
                obscureText: !useRecovery,
                decoration: InputDecoration(
                  labelText: useRecovery ? 'Código LUA-XXXX-...' : 'Contraseña de respaldo',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Restaurar'),
            ),
          ],
        ),
      ),
    );
    if (proceed != true || secretCtrl.text.trim().isEmpty) return;

    try {
      final result = useRecovery
          ? await EnvelopeBackupCrypto.decryptWithRecoveryCode(
              encryptedBytes: bytes,
              recoveryCode: secretCtrl.text.trim(),
            )
          : await EnvelopeBackupCrypto.decryptWithPassword(
              encryptedBytes: bytes,
              backupPassword: secretCtrl.text.trim(),
            );
      final db = ref.read(appDatabaseProvider);
      await BackupPayloadService(db).importLogicalPayload(result.payload);
      await ref.read(localKeyManagerProvider).saveBackupDek(result.dek);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Historial restaurado con éxito.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo restaurar: $e')),
        );
      }
    }
  }
}
