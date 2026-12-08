import 'dart:async';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/security/android_widget_service.dart';
import '../../core/security/envelope_backup_crypto.dart';
import '../../core/security/local_key_manager.dart';
import '../../core/security/reminder_alarm_service.dart';
import '../../core/security/screen_security_service.dart';
import '../../core/theme/lua_theme.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_alert_card.dart';
import '../../core/ui/lua_button.dart';
import '../../core/ui/lua_progress_dialog.dart';
import '../../core/ui/lua_section_header.dart';
import '../../shared/widgets/incognito_text_field.dart';
import '../cloud_sync/backup_payload_service.dart';
import '../cloud_sync/drive_backup_exception.dart';
import '../cloud_sync/google_drive_backup_service.dart';
import '../cloud_sync/saf_backup_service.dart';
import '../cycle_engine/models/cycle_models.dart';
import '../github_updater/github_updater_service.dart';
import '../github_updater/update_sheet.dart';
import '../health_alerts/gynecological_pdf_service.dart';

/// Pestaña Perfil: privacidad, biometría, temas WCAG AA, métodos anticonceptivos,
/// alarmas exactas persistentes, Google Drive appDataFolder + SAF, OTA y borrado total.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final reminders = ref.watch(remindersProvider).valueOrNull ?? const [];
    final driveState = ref.watch(driveBackupStateProvider).valueOrNull;
    final theme = Theme.of(context);

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentGoal = UserGoalMode.fromDb(profile.modoObjetivo);

    return Scaffold(
      // UI-047: la pantalla se renombra a "Ajustes" y se reagrupa en
      // secciones con encabezados claros (la pestaña sigue siendo Perfil).
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          const LuaSectionHeader(title: 'Tú'),
          const SizedBox(height: 8),
          // Identidad y objetivo actual
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset('assets/logo_lua.png', width: 48, height: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    profile.nombreApodo.isEmpty
                                        ? 'Usuaria de Lúa'
                                        : profile.nombreApodo,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                ),
                                // Editar apodo (UI-049): el saludo de Hoy usa
                                // este nombre; se edita aquí, no solo en el
                                // onboarding.
                                IconButton(
                                  tooltip: 'Editar tu apodo',
                                  icon: const Icon(Icons.edit_rounded, size: 20),
                                  onPressed: () =>
                                      _editNickname(context, ref, profile),
                                ),
                              ],
                            ),
                            Text(
                              'Objetivo actual: ${_goalLabel(currentGoal)}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<UserGoalMode>(
                    isExpanded: true,
                    value: currentGoal,
                    decoration: const InputDecoration(
                      labelText: 'Objetivo / modo clínico',
                    ),
                    items: UserGoalMode.values
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(_goalLabel(m)),
                          ),
                        )
                        .toList(),
                    onChanged: (next) async {
                      if (next == null || next == currentGoal) return;
                      await _switchGoalMode(context, ref, profile, currentGoal, next);
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          const LuaSectionHeader(title: 'Apariencia y accesibilidad'),
          const SizedBox(height: 8),

          // Apariencia y accesibilidad
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Tema visual'),
                  subtitle: Text(_themeLabel(profile.temaVisual)),
                  trailing: DropdownButton<String>(
                    value: const [
                      'lua_clasico',
                      'lavanda_serena',
                      'bosque_menta',
                      'modo_nocturno',
                      'sistema',
                    ].contains(profile.temaVisual)
                        ? profile.temaVisual
                        : 'lua_clasico',
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'lua_clasico', child: Text('Lúa Clásico')),
                      DropdownMenuItem(value: 'lavanda_serena', child: Text('Lavanda')),
                      DropdownMenuItem(value: 'bosque_menta', child: Text('Menta')),
                      DropdownMenuItem(value: 'modo_nocturno', child: Text('Nocturno')),
                      // UI-080: seguir el modo claro/oscuro del sistema.
                      DropdownMenuItem(value: 'sistema', child: Text('Seguir sistema')),
                    ],
                    onChanged: (v) async {
                      if (v == null) return;
                      await _updateProfile(
                        ref,
                        profile.id,
                        PerfilUsuariaCompanion(temaVisual: Value(v)),
                      );
                    },
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.motion_photos_off_outlined),
                  title: const Text('Modo animaciones reducidas'),
                  subtitle: const Text('Ahorra batería y suaviza transiciones'),
                  value: profile.animacionesReducidas,
                  onChanged: (v) => _updateProfile(
                    ref,
                    profile.id,
                    PerfilUsuariaCompanion(animacionesReducidas: Value(v)),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const LuaSectionHeader(title: 'Seguridad local'),
          const SizedBox(height: 8),
          // Seguridad local (SQLCipher + Biometría + FLAG_SECURE)
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint_rounded),
                  title: const Text('Bloqueo biométrico o PIN'),
                  subtitle: Text(
                    'Tiempo de gracia al cambiar de app: ${profile.graciaBiometriaSegundos} s',
                  ),
                  value: profile.bloqueoBiometrico,
                  onChanged: (v) async {
                    final lockSvc = ref.read(biometricLockServiceProvider);
                    if (v) {
                      final supported = await lockSvc.isDeviceSupported();
                      if (!supported && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Configura primero huella o PIN en los ajustes de Android.',
                            ),
                          ),
                        );
                        return;
                      }
                    }
                    await _updateProfile(
                      ref,
                      profile.id,
                      PerfilUsuariaCompanion(bloqueoBiometrico: Value(v)),
                    );
                  },
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.screenshot_monitor_rounded),
                  title: const Text('Protección de pantalla'),
                  subtitle: const Text('Impide capturas y oculta Lúa en apps recientes'),
                  value: profile.pantallaSegura,
                  onChanged: (v) async {
                    await ScreenSecurityService.setFlagSecure(v);
                    await _updateProfile(
                      ref,
                      profile.id,
                      PerfilUsuariaCompanion(pantallaSegura: Value(v)),
                    );
                  },
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.widgets_outlined),
                  title: const Text('Modo discreto en widget de inicio'),
                  subtitle: Text(
                    profile.modoDiscreto
                        ? 'Muestra texto neutro: "${profile.textoWidgetDiscreto}"'
                        : 'Muestra día del ciclo y cuenta regresiva en el widget',
                  ),
                  value: profile.modoDiscreto,
                  onChanged: (v) async {
                    await _updateProfile(
                      ref,
                      profile.id,
                      PerfilUsuariaCompanion(modoDiscreto: Value(v)),
                    );
                    final analysis = ref.read(cycleAnalysisProvider);
                    await AndroidWidgetService.syncFromAnalysis(
                      analysis: analysis,
                      discreetMode: v,
                      discreetText: profile.textoWidgetDiscreto,
                    );
                  },
                ),
                // Editar el texto neutro del widget (UI-049).
                if (profile.modoDiscreto)
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => _editDiscreetText(context, ref, profile),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: const Text('Editar texto discreto del widget'),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const LuaSectionHeader(title: 'Recordatorios discretos'),
          const SizedBox(height: 8),
          // Recordatorios discretos y alarmas exactas persistentes
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications_active_outlined),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Recordatorios discretos y alarmas exactas',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Nuevo recordatorio',
                        icon: const Icon(Icons.add_alarm_rounded),
                        onPressed: () => _addReminderDialog(context, ref),
                      ),
                    ],
                  ),
                  Text(
                    'Siguen activos aunque reinicies el teléfono o actualices Lúa. En pantalla bloqueada muestran el texto neutro que elijas.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  if (reminders.isEmpty)
                    OutlinedButton.icon(
                      onPressed: () => _addReminderDialog(context, ref),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Crear primer recordatorio'),
                    )
                  else
                    for (final r in reminders)
                      Row(
                        children: [
                          Expanded(
                            child: SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('${_reminderTypeLabel(r.tipo)} · ${r.horaLocal}'),
                              subtitle: Text('Texto discreto: "${r.textoDiscreto}"'),
                              value: r.activo,
                              onChanged: (v) async {
                                final db = ref.read(appDatabaseProvider);
                                await (db.update(db.recordatoriosProgramados)
                                      ..where((t) => t.id.equals(r.id)))
                                    .write(RecordatoriosProgramadosCompanion(activo: Value(v)));
                                await ReminderAlarmService(
                                  biometricLockService: ref.read(biometricLockServiceProvider),
                                ).syncFromDatabase(db);
                              },
                            ),
                          ),
                          IconButton(
                            tooltip: 'Eliminar recordatorio',
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () =>
                                _deleteReminderWithUndo(context, ref, r),
                          ),
                        ],
                      ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          const LuaSectionHeader(title: 'Respaldos'),
          const SizedBox(height: 8),
          // Respaldos: Google Drive + archivo guardado donde elija la usuaria
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Respaldo de tu historial',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Tus respaldos se protegen con una contraseña que solo tú conoces y un código de recuperación. En Google Drive se conservan las últimas 5 copias.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  // Estado del último respaldo (UI-048): fecha real y legible,
                  // sin prometer respaldos que no existen.
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      driveState?.ultimoRespaldoExitoso != null
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                      color: driveState?.ultimoRespaldoExitoso != null
                          ? LuaTokens.semanticSuccessOf(theme.brightness).on
                          : LuaTokens.inkSecondaryOf(theme.brightness),
                    ),
                    title: Text(
                      driveState?.ultimoRespaldoExitoso != null
                          ? 'Último respaldo en Drive'
                          : 'Sin respaldos en Drive todavía',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      driveState?.ultimoRespaldoExitoso != null
                          ? _formatBackupTimestamp(
                              driveState!.ultimoRespaldoExitoso!)
                          : 'Vincula tu cuenta de Google y respalda para tener una copia segura.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () => _connectAndConfigureDrive(context, ref),
                        icon: const Icon(Icons.cloud_upload_outlined),
                        label: const Text('Respaldar en Drive'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _restoreFromDrive(context, ref),
                        icon: const Icon(Icons.cloud_download_outlined),
                        label: const Text('Restaurar de Drive'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _disconnectDrive(context, ref),
                        icon: const Icon(Icons.link_off_rounded),
                        label: const Text('Desvincular Drive'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _exportSaf(context, ref),
                        icon: const Icon(Icons.save_alt_rounded),
                        label: const Text('Guardar en archivo'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _importSaf(context, ref),
                        icon: const Icon(Icons.restore_rounded),
                        label: const Text('Restaurar de archivo'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Con "Guardar en archivo" eliges dónde queda tu respaldo: en el teléfono o en otra nube instalada, como OneDrive.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          const LuaSectionHeader(title: 'Actualizaciones'),
          const SizedBox(height: 8),
          // Actualizaciones in-app vía GitHub Releases
          Card(
            child: ListTile(
              leading: const Icon(Icons.system_update_rounded),
              title: const Text('Buscar actualizaciones de Lúa'),
              subtitle: const Text('Comprueba si hay una versión nueva'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _checkUpdates(context, ref),
            ),
          ),

          const SizedBox(height: 24),
          const LuaSectionHeader(title: 'Aviso médico'),
          const SizedBox(height: 8),
          // Aviso médico permanente (WCAG AA en claro y oscuro)
          const LuaAlertCard(
            level: LuaAlertLevel.priorityCare,
            title: 'Aviso médico y límites de uso',
            body:
                'Lúa es una herramienta personal de autoconocimiento, registro y orientación educativa. '
                'No constituye un método anticonceptivo certificado ni emite diagnósticos médicos. '
                'Ante dolor persistente o dudas reproductivas, acude a valoración ginecológica.',
          ),

          const SizedBox(height: 18),

          // Borrado total con doble confirmación
          LuaButton.destructive(
            expanded: true,
            onPressed: () => _doubleConfirmedWipe(context, ref),
            icon: Icons.delete_forever_rounded,
            label: 'Borrar todos mis datos locales',
          ),
        ],
      ),
    );
  }

  Future<void> _updateProfile(
    WidgetRef ref,
    int id,
    PerfilUsuariaCompanion companion,
  ) async {
    final db = ref.read(appDatabaseProvider);
    await (db.update(db.perfilUsuaria)..where((t) => t.id.equals(id))).write(companion);
  }

  void _disposeControllerLater(TextEditingController controller) {
    Future<void>.delayed(const Duration(milliseconds: 300), controller.dispose);
  }

  /// Edita el apodo (UI-049): el saludo de "Hoy" usa este nombre.
  Future<void> _editNickname(
    BuildContext context,
    WidgetRef ref,
    PerfilUsuariaData profile,
  ) async {
    final ctrl = TextEditingController(text: profile.nombreApodo);
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tu apodo'),
        content: IncognitoTextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: '¿Cómo te llamamos en el saludo?',
            hintText: 'Ej. Ana',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    final nickname = ctrl.text.trim();
    _disposeControllerLater(ctrl);
    if (save != true || nickname == profile.nombreApodo) return;
    await _updateProfile(
      ref,
      profile.id,
      PerfilUsuariaCompanion(nombreApodo: Value(nickname)),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Apodo actualizado.')),
      );
    }
  }

  /// Edita el texto neutro que muestra el widget en modo discreto (UI-049).
  Future<void> _editDiscreetText(
    BuildContext context,
    WidgetRef ref,
    PerfilUsuariaData profile,
  ) async {
    final ctrl = TextEditingController(text: profile.textoWidgetDiscreto);
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Texto discreto del widget'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Es lo que verá cualquier persona que mire tu pantalla de inicio. '
              'Evita nombres o palabras que te identifiquen.',
            ),
            const SizedBox(height: 12),
            IncognitoTextField(
              controller: ctrl,
              decoration: const InputDecoration(
                labelText: 'Texto neutro',
                hintText: 'Bienestar diario',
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
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    final text = ctrl.text.trim();
    _disposeControllerLater(ctrl);
    if (save != true || text.isEmpty || text == profile.textoWidgetDiscreto) {
      return;
    }
    await _updateProfile(
      ref,
      profile.id,
      PerfilUsuariaCompanion(textoWidgetDiscreto: Value(text)),
    );
    final analysis = ref.read(cycleAnalysisProvider);
    await AndroidWidgetService.syncFromAnalysis(
      analysis: analysis,
      discreetMode: true,
      discreetText: text,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Texto discreto actualizado en tu widget.')),
      );
    }
  }

  /// Mensaje de error visible el tiempo suficiente para leerlo, con botón de cierre.
  void _showErrorSnack(ScaffoldMessengerState messenger, String message) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 8),
        showCloseIcon: true,
      ),
    );
  }

  /// Fecha legible del último respaldo (UI-048): ISO-8601 UTC → hora local.
  String _formatBackupTimestamp(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return 'fecha no disponible';
    final dd = dt.day.toString().padLeft(2, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mi = dt.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${dt.year} a las $hh:$mi';
  }

  /// Ejecuta una operación larga con diálogo de progreso no descartable
  /// (UI-052): bloquea interacciones mientras se respalda o restaura y cierra el
  /// diálogo pase lo que pase, incluso si la operación falla.
  Future<T?> _runWithProgress<T>(
    BuildContext context,
    Future<T> Function() operation,
  ) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final dialogShown = Completer<void>();
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          if (!dialogShown.isCompleted) dialogShown.complete();
          return PopScope(
            canPop: false,
            child: AlertDialog(
              title: const Text('Trabajando…'),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 32,
                    width: 32,
                    child: CircularProgressIndicator(strokeWidth: 2.6),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Esto puede tardar unos segundos. No cierres la app.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    await dialogShown.future;
    try {
      return await operation();
    } finally {
      navigator.pop();
    }
  }

  /// Diálogo no descartable del código de recuperación: no se cierra al tocar
  /// fuera ni con "Atrás" hasta confirmar explícitamente "Ya guardé el código"
  /// (Fase 1: nunca se muestra el código y se deja escapar por accidente).
  Future<void> _showRecoveryCodeDialog({
    required BuildContext context,
    required String recoveryCode,
    required String introText,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Guarda tu código de recuperación'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(introText),
                const SizedBox(height: 12),
                SelectableText(
                  recoveryCode,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sin este código no podrás abrir tus respaldos si olvidas la contraseña. Guárdalo en un lugar seguro fuera del teléfono (papel o gestor de contraseñas).',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () async {
                await ScreenSecurityService.copySensitiveText(
                  recoveryCode,
                  label: 'Código de recuperación Lúa',
                );
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Código de recuperación copiado.')),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Copiar código'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Ya guardé el código'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _switchGoalMode(
    BuildContext context,
    WidgetRef ref,
    PerfilUsuariaData profile,
    UserGoalMode prev,
    UserGoalMode next,
  ) async {
    final db = ref.read(appDatabaseProvider);
    final todayIso = LocalDateUtil.todayIso();

    // Método anticonceptivo vigente: el asistente debe avisar qué se desactiva.
    final activeConfig = await (db.select(db.configuracionAnticonceptivo)
          ..where((t) => t.activo.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.id)])
          ..limit(1))
        .getSingleOrNull();
    if (!context.mounted) return;

    // Asistente de cambio de modo clínico (UI-050): la anticoncepción nunca se
    // sobrescribe con valores por defecto; el método, la pauta, la fecha
    // efectiva y la renovación se configuran explícitamente o no se toca.
    final plan = await _showGoalModeAssistant(
      context,
      next: next,
      activeMethodCode: activeConfig?.metodo,
    );
    if (plan == null || !context.mounted) return;

    String? newPregnancyFum;
    if (next == UserGoalMode.embarazo) {
      final existing = await (db.select(db.seguimientoEmbarazo)
            ..where((t) => t.etapa.equals('gestacion'))
            ..orderBy([(t) => OrderingTerm.desc(t.idEmbarazo)])
            ..limit(1))
          .getSingleOrNull();
      if (existing == null) {
        if (!context.mounted) return;
        final today = LocalDateUtil.parseUtc(todayIso);
        final picked = await showDatePicker(
          context: context,
          initialDate: today.subtract(const Duration(days: 28)),
          firstDate: today.subtract(const Duration(days: 294)),
          lastDate: today,
          helpText: 'Fecha de tu última menstruación (FUM)',
        );
        if (picked == null) return;
        newPregnancyFum = LocalDateUtil.toIso(picked);
      }
    }

    // Si sale de un anticonceptivo hormonal hacia ciclo natural, activar calibración de 3 ciclos
    final leavingHormonal = prev.isHormonalSuppressed && !next.isHormonalSuppressed;
    await _updateProfile(
      ref,
      profile.id,
      PerfilUsuariaCompanion(
        modoObjetivo: Value(next.toDb()),
        fechaSalidaHormonal: leavingHormonal
            ? Value(todayIso)
            : const Value.absent(),
      ),
    );

    if (newPregnancyFum != null) {
      await db.into(db.seguimientoEmbarazo).insert(
            SeguimientoEmbarazoCompanion.insert(
              fumReferencia: newPregnancyFum,
              etapa: const Value('gestacion'),
            ),
          );
    }

    // Anticoncepción exactamente como se configuró en el asistente: primero se
    // desactiva el método previo (si el plan lo indica) y luego se registra el
    // nuevo con su pauta, ventana de olvido y renovación explícitas.
    if (plan.deactivateCurrentMethod || plan.method != null) {
      await (db.update(db.configuracionAnticonceptivo)
            ..where((t) => t.activo.equals(true)))
          .write(const ConfiguracionAnticonceptivoCompanion(activo: Value(false)));
    }
    if (plan.method != null) {
      await db.into(db.configuracionAnticonceptivo).insert(
            ConfiguracionAnticonceptivoCompanion.insert(
              metodo: plan.method!,
              fechaInicio: plan.startDateIso,
              diasActivos: Value(plan.activeDays),
              diasPausa: Value(plan.pauseDays),
              ventanaOlvidoHoras: Value(plan.missedWindowHours),
              fechaRenovacion: Value(plan.renewalDateIso),
              activo: const Value(true),
            ),
          );
    }

    if (leavingHormonal && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Activamos calibración post-hormonal por 3 ciclos mientras tu ovulación se estabiliza.',
          ),
        ),
      );
    }
  }

  /// Diálogo del asistente de cambio de modo clínico: explica el impacto sobre
  /// el método actual y pide método, pauta, fecha efectiva y renovación antes
  /// de tocar la configuración anticonceptiva.
  Future<_GoalModeSwitchPlan?> _showGoalModeAssistant(
    BuildContext context, {
    required UserGoalMode next,
    required String? activeMethodCode,
  }) async {
    final today = DateTime.now();

    // Valores iniciales por modo (editables dentro del asistente).
    final initialMethod = switch (next) {
      UserGoalMode.hormonalConPausa => 'pastilla_combinada',
      UserGoalMode.hormonalContinuo => 'minipildora',
      UserGoalMode.hormonalLargaDuracion => 'implante',
      UserGoalMode.diuCobre => 'diu_cobre',
      _ => '',
    };
    var method = initialMethod;
    var continuousPill = false;
    var packCurrentDay = 1;
    var effectiveDate = today;
    var renewalDate = DateTime(
      today.year + (next == UserGoalMode.diuCobre ? 5 : 3),
      today.month,
      today.day,
    );

    final isContraceptive = next == UserGoalMode.hormonalConPausa ||
        next == UserGoalMode.hormonalContinuo ||
        next == UserGoalMode.hormonalLargaDuracion ||
        next == UserGoalMode.diuCobre;

    return showDialog<_GoalModeSwitchPlan>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Cambiar a: ${_goalLabel(next)}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (activeMethodCode != null) ...[
                  Builder(
                    builder: (ctx) {
                      // Colores por brillo (bug de contraste reportado): el
                      // banner claro con texto de tema oscuro era ilegible.
                      final bright = Theme.of(ctx).brightness;
                      // Fondo y texto de la MISMA paleta por brillo: la clara
                      // en modo claro, la oscura en modo oscuro (contraste AA).
                      final palette = bright == Brightness.dark
                          ? LuaDarkPhasePalettes.pregnancyPostpartum
                          : LuaColors.pregnancyPostpartum;
                      final bannerBg = palette.background;
                      final bannerFg = palette.accessibleText;
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: bannerBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: bannerFg,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isContraceptive
                                    ? 'Se desactivará tu método actual (${_methodLabel(activeMethodCode)}) y se registrará la configuración que elijas aquí.'
                                    : 'Se desactivará tu método actual (${_methodLabel(activeMethodCode)}); tus predicciones volverán a basarse en tu ciclo natural.',
                                style: Theme.of(ctx)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: bannerFg),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                if (next == UserGoalMode.hormonalConPausa) ...[
                  const Text('Pastilla combinada (estrógeno + progestina).'),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Toma continua (sin semana de pausa)'),
                    value: continuousPill,
                    onChanged: (v) => setState(() => continuousPill = v),
                  ),
                  const SizedBox(height: 4),
                  Text('Día actual de tu paquete/blíster: Día $packCurrentDay de 28'),
                  Slider(
                    value: packCurrentDay.toDouble(),
                    min: 1,
                    max: 28,
                    divisions: 27,
                    label: 'Día $packCurrentDay',
                    onChanged: (v) => setState(() => packCurrentDay = v.round()),
                  ),
                ] else if (next == UserGoalMode.hormonalContinuo) ...[
                  DropdownButtonFormField<String>(
                    value: method,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Método específico'),
                    items: const [
                      DropdownMenuItem(
                        value: 'minipildora',
                        child: Text('Minipíldora (progestina)'),
                      ),
                      DropdownMenuItem(
                        value: 'inyeccion_mensual',
                        child: Text('Inyección mensual'),
                      ),
                      DropdownMenuItem(
                        value: 'inyeccion_trimestral',
                        child: Text('Inyección trimestral'),
                      ),
                    ],
                    onChanged: (v) => setState(() => method = v ?? 'minipildora'),
                  ),
                ] else if (next == UserGoalMode.hormonalLargaDuracion) ...[
                  DropdownButtonFormField<String>(
                    value: const ['implante', 'diu_hormonal'].contains(method)
                        ? method
                        : 'implante',
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Dispositivo específico'),
                    items: const [
                      DropdownMenuItem(
                        value: 'implante',
                        child: Text('Implante subdérmico (3 años)'),
                      ),
                      DropdownMenuItem(
                        value: 'diu_hormonal',
                        child: Text('DIU hormonal (3 a 5 años)'),
                      ),
                    ],
                    onChanged: (v) => setState(() => method = v ?? 'implante'),
                  ),
                ] else if (next == UserGoalMode.diuCobre) ...[
                  const Text('DIU de cobre (no hormonal; conserva tu ciclo natural).'),
                ],
                if (isContraceptive) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: effectiveDate,
                        firstDate: today.subtract(const Duration(days: 365)),
                        lastDate: today,
                        helpText: 'Fecha efectiva del cambio',
                      );
                      if (picked != null) setState(() => effectiveDate = picked);
                    },
                    icon: const Icon(Icons.event_rounded),
                    label: Text(
                      'Fecha efectiva: '
                      '${LocalDateUtil.formatShortEs(LocalDateUtil.toIso(effectiveDate))}',
                    ),
                  ),
                ],
                if (next == UserGoalMode.hormonalLargaDuracion ||
                    next == UserGoalMode.diuCobre) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: renewalDate,
                        firstDate: today,
                        lastDate: DateTime(today.year + 10),
                        helpText: 'Fecha de renovación o cambio',
                      );
                      if (picked != null) setState(() => renewalDate = picked);
                    },
                    icon: const Icon(Icons.event_available_rounded),
                    label: Text(
                      'Renovación: '
                      '${LocalDateUtil.formatShortEs(LocalDateUtil.toIso(renewalDate))}',
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final effectiveIso = LocalDateUtil.toIso(effectiveDate);
                Navigator.pop(
                  ctx,
                  _GoalModeSwitchPlan(
                    method: isContraceptive ? method : null,
                    startDateIso:
                        next == UserGoalMode.hormonalConPausa
                            ? LocalDateUtil.addDays(
                                effectiveIso,
                                -(packCurrentDay - 1),
                              )
                            : effectiveIso,
                    activeDays: switch (next) {
                      UserGoalMode.hormonalConPausa => continuousPill ? 28 : 21,
                      UserGoalMode.hormonalContinuo => 28,
                      UserGoalMode.hormonalLargaDuracion => 1095,
                      UserGoalMode.diuCobre => 1825,
                      _ => 0,
                    },
                    pauseDays:
                        next == UserGoalMode.hormonalConPausa && !continuousPill
                            ? 7
                            : 0,
                    missedWindowHours: switch (method) {
                      'minipildora' => 3,
                      'pastilla_combinada' => 12,
                      _ => 24,
                    },
                    renewalDateIso:
                        next == UserGoalMode.hormonalLargaDuracion ||
                                next == UserGoalMode.diuCobre
                            ? LocalDateUtil.toIso(renewalDate)
                            : null,
                    deactivateCurrentMethod: activeMethodCode != null,
                  ),
                );
              },
              child: const Text('Aplicar cambio'),
            ),
          ],
        ),
      ),
    );
  }

  String _methodLabel(String code) => switch (code) {
        'pastilla_combinada' => 'pastilla combinada',
        'minipildora' => 'minipíldora',
        'inyeccion_mensual' => 'inyección mensual',
        'inyeccion_trimestral' => 'inyección trimestral',
        'implante' => 'implante subdérmico',
        'diu_hormonal' => 'DIU hormonal',
        'diu_cobre' => 'DIU de cobre',
        _ => code,
      };

  Future<void> _addReminderDialog(BuildContext context, WidgetRef ref) async {
    var tipo = 'anticonceptivo';
    var time = const TimeOfDay(hour: 21, minute: 0);
    final discreetCtrl = TextEditingController(text: 'Lúa: tienes una nota nueva');

    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Nuevo recordatorio discreto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: tipo,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Tipo'),
                  items: const [
                    DropdownMenuItem(value: 'anticonceptivo', child: Text('Anticonceptivo')),
                    DropdownMenuItem(value: 'periodo', child: Text('Inicio de periodo')),
                    DropdownMenuItem(value: 'acido_folico', child: Text('Ácido fólico')),
                    DropdownMenuItem(value: 'hierro', child: Text('Suplemento de hierro')),
                    DropdownMenuItem(value: 'mamas', child: Text('Conocimiento de mamas (días 7–10)')),
                  ],
                  onChanged: (v) => setState(() => tipo = v ?? 'anticonceptivo'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showTimePicker(context: ctx, initialTime: time);
                    if (picked != null) setState(() => time = picked);
                  },
                  icon: const Icon(Icons.access_time_rounded),
                  label: Text(
                    'Hora: ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                  ),
                ),
                const SizedBox(height: 12),
                IncognitoTextField(
                  controller: discreetCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Texto en pantalla bloqueada',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    final discreetText = discreetCtrl.text.trim();
    _disposeControllerLater(discreetCtrl);
    if (save != true) return;

    final alarmSvc = ReminderAlarmService(
      biometricLockService: ref.read(biometricLockServiceProvider),
    );
    // UI-054: se verifica el permiso real antes de anunciar éxito.
    final notificationsGranted = await alarmSvc.requestNotificationPermission();
    final canExact = await alarmSvc.canScheduleExactAlarms();
    if (!canExact && tipo == 'anticonceptivo' && context.mounted) {
      await alarmSvc.openExactAlarmSettings();
    }

    final db = ref.read(appDatabaseProvider);
    final hhmm =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    await db.into(db.recordatoriosProgramados).insert(
          RecordatoriosProgramadosCompanion.insert(
            tipo: tipo,
            horaLocal: hhmm,
            textoDiscreto: Value(
              discreetText.isEmpty ? 'Lúa: tienes una nota nueva' : discreetText,
            ),
          ),
        );
    await alarmSvc.syncFromDatabase(db);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            // Microcopy del plan (UI-054): nunca éxito sin permiso efectivo.
            notificationsGranted
                ? 'Recordatorio programado a las $hhmm.'
                : 'Recordatorio guardado; activa las notificaciones para recibirlo.',
          ),
        ),
      );
    }
  }

  /// Elimina un recordatorio con deshacer (UI-055): reversible durante unos
  /// segundos; el deshacer reinserta la fila con sus datos y reprograma las
  /// alarmas persistentes.
  Future<void> _deleteReminderWithUndo(
    BuildContext context,
    WidgetRef ref,
    RecordatoriosProgramado r,
  ) async {
    final db = ref.read(appDatabaseProvider);
    await (db.delete(db.recordatoriosProgramados)
          ..where((t) => t.id.equals(r.id)))
        .go();
    await ReminderAlarmService(
      biometricLockService: ref.read(biometricLockServiceProvider),
    ).syncFromDatabase(db);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Recordatorio eliminado.'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () async {
              await db.into(db.recordatoriosProgramados).insert(
                    RecordatoriosProgramadosCompanion.insert(
                      tipo: r.tipo,
                      horaLocal: r.horaLocal,
                      textoDiscreto: Value(r.textoDiscreto),
                      diasSemana: Value(r.diasSemana),
                      activo: Value(r.activo),
                    ),
                  );
              await ReminderAlarmService(
                biometricLockService: ref.read(biometricLockServiceProvider),
              ).syncFromDatabase(db);
            },
          ),
        ),
      );
  }

  Future<void> _connectAndConfigureDrive(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final drive = GoogleDriveBackupService(
      db: ref.read(appDatabaseProvider),
      keyManager: ref.read(localKeyManagerProvider),
      biometricLockService: ref.read(biometricLockServiceProvider),
    );

    final passCtrl = TextEditingController();
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Respaldo en Google Drive'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tu respaldo se guardará en un espacio privado de tu Google Drive que solo Lúa puede abrir. Si olvidas tu contraseña y tu código de recuperación, nadie podrá abrirlo.',
              ),
              const SizedBox(height: 12),
              IncognitoTextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña de respaldo (mín. 8 caracteres)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Vincular y respaldar'),
          ),
        ],
      ),
    );
    final password = passCtrl.text;
    _disposeControllerLater(passCtrl);
    if (proceed != true || !context.mounted) return;
    if (password.length < 8 || password.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La contraseña debe tener al menos 8 caracteres.'),
        ),
      );
      return;
    }

    try {
      // Progreso bloqueante (UI-052): la vinculación y el respaldo tardan;
      // no se permiten acciones dobles mientras tanto.
      final recoveryCode = await _runWithProgress(context, () async {
        final connected = await drive.connectGoogleAccount();
        if (!connected) return null;
        return await drive.configureBackupPassphraseAndUpload(
          backupPassword: password,
        );
      });
      if (!context.mounted) return;
      if (recoveryCode == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No elegiste ninguna cuenta de Google. No se modificó ningún respaldo.'),
          ),
        );
        return;
      }
      // Código de recuperación no descartable: exige confirmación explícita
      // de que se guardó antes de dejar cerrar el diálogo.
      await _showRecoveryCodeDialog(
        context: context,
        recoveryCode: recoveryCode,
        introText: 'Tu respaldo ya está guardado en Google Drive.',
      );
    } on DriveBackupException catch (e) {
      _showErrorSnack(messenger, e.message);
    } catch (_) {
      _showErrorSnack(
        messenger,
        'No se pudo completar el respaldo en Google Drive. Inténtalo de nuevo.',
      );
    }
  }

  Future<void> _restoreFromDrive(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final drive = GoogleDriveBackupService(
      db: ref.read(appDatabaseProvider),
      keyManager: ref.read(localKeyManagerProvider),
      biometricLockService: ref.read(biometricLockServiceProvider),
    );

    final secretCtrl = TextEditingController();
    var useRecovery = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Restaurar desde Google Drive'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Se descargará tu respaldo más reciente de Google Drive y reemplazará el historial de este teléfono.',
                ),
                const SizedBox(height: 8),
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
    final secret = secretCtrl.text;
    _disposeControllerLater(secretCtrl);
    if (ok != true || secret.isEmpty || !context.mounted) return;

    // Confirmación de reemplazo (Fase 1): restaurar borra primero todo el
    // historial local; la usuaria debe saber exactamente qué se pierde.
    final replaceConfirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          Icons.sync_problem_rounded,
          color: LuaTokens.semanticWarningOf(Theme.of(ctx).brightness).on,
        ),
        title: const Text('Reemplazar tu historial local'),
        content: const Text(
          'El respaldo de Drive reemplazará por completo los datos de este teléfono: '
          'periodos, registros diarios, síntomas, intimidad, embarazo, anticoncepción, '
          'recordatorios y tu perfil.\n\n'
          'Lo que tengas ahora y no esté en el respaldo se perderá. ¿Deseas continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, reemplazar'),
          ),
        ],
      ),
    );
    if (replaceConfirmed != true || !context.mounted) return;

    try {
      // Progreso bloqueante (UI-052): descarga y descifrado en un solo paso.
      final restored = await _runWithProgress(context, () async {
        final connected = await drive.connectGoogleAccount();
        if (!connected) return false;
        await drive.restoreLatestFromDrive(
          secret: secret,
          useRecoveryCode: useRecovery,
        );
        return true;
      });
      if (restored != true) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No elegiste ninguna cuenta de Google. No se restauró nada.'),
            ),
          );
        }
        return;
      }

      final db = ref.read(appDatabaseProvider);
      final restoredProfile = await db.ensureDefaultProfile();
      await ScreenSecurityService.setFlagSecure(restoredProfile.pantallaSegura);
      await ReminderAlarmService(
        biometricLockService: ref.read(biometricLockServiceProvider),
      ).syncFromDatabase(db);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Historial restaurado desde Google Drive con éxito.'),
          ),
        );
      }
    } on BackupDecryptionException catch (e) {
      _showErrorSnack(messenger, e.message);
    } on DriveBackupException catch (e) {
      _showErrorSnack(messenger, e.message);
    } catch (_) {
      _showErrorSnack(
        messenger,
        'No se pudo restaurar desde Google Drive. Inténtalo de nuevo más tarde.',
      );
    }
  }

  Future<void> _disconnectDrive(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Desvincular Google Drive'),
        content: const Text(
          'Se cerrará la sesión de Google en Lúa y se desactivarán los respaldos automáticos en la nube. Tus datos en este teléfono no se borrarán.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Desvincular'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final drive = GoogleDriveBackupService(
      db: ref.read(appDatabaseProvider),
      keyManager: ref.read(localKeyManagerProvider),
      biometricLockService: ref.read(biometricLockServiceProvider),
    );
    await drive.disconnectGoogleAccount();
    await GoogleDriveBackupService.cancelBackgroundSchedule();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cuenta de Google Drive desvinculada.')),
      );
    }
  }

  Future<void> _exportSaf(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final passCtrl = TextEditingController();
    final recovery = EnvelopeBackupCrypto.generateRecoveryCode();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Guardar respaldo en un archivo'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IncognitoTextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Contraseña (mín. 8 caracteres)'),
              ),
              const SizedBox(height: 12),
              const Text('Código de recuperación (guárdalo fuera del celular):'),
              const SizedBox(height: 4),
              SelectableText(recovery, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () async {
                  await ScreenSecurityService.copySensitiveText(
                    recovery,
                    label: 'Código de recuperación Lúa',
                  );
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Código de recuperación copiado.')),
                    );
                  }
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copiar código'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Exportar')),
        ],
      ),
    );
    final password = passCtrl.text;
    _disposeControllerLater(passCtrl);
    if (ok != true || !context.mounted) return;
    if (password.length < 8 || password.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La contraseña debe tener al menos 8 caracteres.'),
        ),
      );
      return;
    }

    try {
      final db = ref.read(appDatabaseProvider);
      // Progreso bloqueante (UI-052): preparación del respaldo + selector de archivos en un solo paso.
      final uri = await _runWithProgress(
        context,
        () async {
          final payload = await BackupPayloadService(db).exportLogicalPayload();
          // DEK efímera exclusiva para el archivo exportado (no altera la DEK de Drive)
          final safDek = LocalKeyManager.generateRandomBytes(32);
          final encrypted = await EnvelopeBackupCrypto.encryptEnvelope(
            logicalPayload: payload,
            dek: safDek,
            backupPassword: password,
            recoveryCode: recovery,
          );
          return SafBackupService(
            biometricLockService: ref.read(biometricLockServiceProvider),
          ).exportEncryptedBackup(
            encryptedBytes: encrypted,
            suggestedFileName: 'lua_${LocalDateUtil.todayIso()}.luabackup',
          );
        },
      );
      if (context.mounted && uri != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Respaldo guardado correctamente.')),
        );
        // El archivo ya existe con este código: se exige confirmación
        // explícita de que se guardó antes de continuar.
        await _showRecoveryCodeDialog(
          context: context,
          recoveryCode: recovery,
          introText:
              'Tu respaldo se guardó correctamente. Este código abre tu archivo de respaldo si olvidas la contraseña.',
        );
      }
    } on PlatformException catch (e) {
      _showErrorSnack(
        messenger,
        e.code == 'SAF_UNAVAILABLE'
            ? 'Tu teléfono no tiene un explorador de archivos disponible para guardar el respaldo.'
            : 'No se pudo guardar el archivo. Revisa que haya espacio disponible e inténtalo de nuevo.',
      );
    } catch (_) {
      _showErrorSnack(
        messenger,
        'No se pudo guardar el respaldo. Inténtalo de nuevo.',
      );
    }
  }

  Future<void> _importSaf(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    Uint8List? bytes;
    try {
      bytes = await SafBackupService(
        biometricLockService: ref.read(biometricLockServiceProvider),
      ).importEncryptedBackup();
    } on PlatformException catch (e) {
      _showErrorSnack(
        messenger,
        switch (e.code) {
          'FILE_TOO_LARGE' => 'El archivo es demasiado grande para ser un respaldo de Lúa.',
          'SAF_UNAVAILABLE' =>
            'Tu teléfono no tiene un explorador de archivos disponible para abrir el respaldo.',
          _ => 'No se pudo leer el archivo seleccionado.',
        },
      );
      return;
    } catch (_) {
      _showErrorSnack(messenger, 'No se pudo leer el archivo seleccionado.');
      return;
    }
    if (bytes == null || !context.mounted) return;

    final secretCtrl = TextEditingController();
    var useRecovery = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Restaurar desde archivo'),
          content: SingleChildScrollView(
            child: Column(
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
                    labelText: useRecovery ? 'Código LUA-XXXX-...' : 'Contraseña',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restaurar')),
          ],
        ),
      ),
    );
    final secret = secretCtrl.text;
    _disposeControllerLater(secretCtrl);
    if (ok != true || secret.isEmpty || !context.mounted) return;
    final backupBytes = bytes;

    // Confirmación de reemplazo (Fase 1): restaurar borra primero todo el
    // historial local; la usuaria debe saber exactamente qué se pierde.
    final replaceConfirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          Icons.sync_problem_rounded,
          color: LuaTokens.semanticWarningOf(Theme.of(ctx).brightness).on,
        ),
        title: const Text('Reemplazar tu historial local'),
        content: const Text(
          'El archivo de respaldo reemplazará por completo los datos de este teléfono: '
          'periodos, registros diarios, síntomas, intimidad, embarazo, anticoncepción, '
          'recordatorios y tu perfil.\n\n'
          'Lo que tengas ahora y no esté en el respaldo se perderá. ¿Deseas continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, reemplazar'),
          ),
        ],
      ),
    );
    if (replaceConfirmed != true || !context.mounted) return;

    try {
      // Progreso bloqueante (UI-052): descifrado + importación + llave en un
      // solo paso; la restauración nunca ocurre en silencio.
      await _runWithProgress(
        context,
        () async {
          final res = useRecovery
              ? await EnvelopeBackupCrypto.decryptWithRecoveryCode(
                  encryptedBytes: backupBytes,
                  recoveryCode: secret,
                )
              : await EnvelopeBackupCrypto.decryptWithPassword(
                  encryptedBytes: backupBytes,
                  backupPassword: secret,
                );
          final db = ref.read(appDatabaseProvider);
          await BackupPayloadService(db).importLogicalPayload(res.payload);

          // Guardar DEK y encabezado juntos para mantener sincronía con respaldos silenciosos
          final header = EnvelopeBackupCrypto.extractHeader(backupBytes);
          await ref.read(localKeyManagerProvider).saveBackupDekAndHeader(
                dek: res.dek,
                header: header,
              );
        },
      );

      // Reaplicar configuración restaurada (FLAG_SECURE y alarmas locales)
      final db = ref.read(appDatabaseProvider);
      final restoredProfile = await db.ensureDefaultProfile();
      await ScreenSecurityService.setFlagSecure(restoredProfile.pantallaSegura);
      await ReminderAlarmService(
        biometricLockService: ref.read(biometricLockServiceProvider),
      ).syncFromDatabase(db);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Historial restaurado con éxito.')),
        );
      }
    } on BackupDecryptionException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo restaurar el respaldo. Verifica el archivo y la contraseña.'),
          ),
        );
      }
    }
  }

  Future<void> _checkUpdates(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final updater = GithubUpdaterService(
      biometricLockService: ref.read(biometricLockServiceProvider),
    );
    try {
      final info = await showLuaProgressDialog<ReleaseUpdateInfo?>(
        context: context,
        message: 'Buscando actualizaciones…',
        task: () => updater.checkForUpdate(force: true),
      );
      if (!context.mounted) return;
      if (info == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tienes la última versión disponible de Lúa.')),
        );
        return;
      }
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => UpdateSheet(release: info, updaterService: updater),
      );
    } on UpdateException catch (e) {
      _showErrorSnack(messenger, e.message);
    } catch (_) {
      _showErrorSnack(
        messenger,
        'No se pudo comprobar la versión. Inténtalo de nuevo más tarde.',
      );
    }
  }

  Future<void> _doubleConfirmedWipe(BuildContext context, WidgetRef ref) async {
    final step1 = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
        title: const Text('¿Borrar todos tus datos locales?'),
        content: const Text(
          'Esta acción eliminará todos tus periodos, síntomas, intimidad y ajustes guardados en este teléfono.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (step1 != true || !context.mounted) return;

    final confirmCtrl = TextEditingController();
    final step2 = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          scrollable: true,
          shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
          title: const Text('Confirmación final'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Escribe BORRAR para eliminar de forma permanente todos los datos locales.'),
              const SizedBox(height: 10),
              IncognitoTextField(
                controller: confirmCtrl,
                decoration: const InputDecoration(hintText: 'BORRAR'),
                onChanged: (_) => setDialog(() {}),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            // UI-057: "Eliminar todo" permanece deshabilitado hasta escribir
            // exactamente BORRAR; nunca activo por defecto.
            FilledButton(
              onPressed: confirmCtrl.text.trim().toUpperCase() == 'BORRAR'
                  ? () => Navigator.pop(ctx, true)
                  : null,
              child: const Text('Eliminar todo'),
            ),
          ],
        ),
      ),
    );
    _disposeControllerLater(confirmCtrl);
    if (step2 != true || !context.mounted) return;

    await showLuaProgressDialog<void>(
      context: context,
      message: 'Eliminando tus datos locales…',
      task: () async {
        final db = ref.read(appDatabaseProvider);
        final keyManager = ref.read(localKeyManagerProvider);
        await GoogleDriveBackupService(
          db: db,
          keyManager: keyManager,
        ).disconnectGoogleAccount();
        await GoogleDriveBackupService.cancelBackgroundSchedule();
        await db.wipeAllUserData();
        await keyManager.clearCloudAndBackupKeys();
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('lua_preconception_checklist_v1');
          await prefs.remove('lua_ota_last_check_ms');
        } catch (_) {}
        await GynecologicalPdfService.cleanupResidualPdfs();
        await ReminderAlarmService().syncFromDatabase(db);
        await AndroidWidgetService.resetToDiscreet();
        await ScreenSecurityService.setFlagSecure(true);
      },
    );
    if (context.mounted) {
      context.go('/onboarding');
    }
  }

  String _goalLabel(UserGoalMode m) {
    switch (m) {
      case UserGoalMode.ciclo:
        return 'Control del ciclo';
      case UserGoalMode.fertilidad:
        return 'Buscando embarazo';
      case UserGoalMode.hormonalConPausa:
        return 'Hormonal con pausa';
      case UserGoalMode.hormonalContinuo:
        return 'Hormonal continuo / inyectable';
      case UserGoalMode.hormonalLargaDuracion:
        return 'Implante / DIU hormonal';
      case UserGoalMode.diuCobre:
        return 'DIU de cobre';
      case UserGoalMode.irregularSop:
        return 'Ciclos irregulares / SOP';
      case UserGoalMode.embarazo:
        return 'Seguimiento de embarazo';
      case UserGoalMode.posparto:
        return 'Posparto y recuperación';
    }
  }

  String _themeLabel(String code) {
    switch (code) {
      case 'lavanda_serena':
        return 'Lavanda Serena';
      case 'bosque_menta':
        return 'Bosque Menta';
      case 'modo_nocturno':
        return 'Modo Nocturno';
      case 'sistema':
        return 'Seguir el sistema';
      default:
        return 'Lúa Clásico (dinámico por fase)';
    }
  }

  String _reminderTypeLabel(String type) {
    switch (type) {
      case 'anticonceptivo':
        return 'Anticonceptivo';
      case 'periodo':
        return 'Periodo';
      case 'acido_folico':
        return 'Ácido fólico';
      case 'hierro':
        return 'Hierro';
      case 'mamas':
        return 'Conocimiento de mamas';
      default:
        return 'Recordatorio';
    }
  }
}

/// Configuración explícita resultante del asistente de cambio de modo clínico
/// (UI-050). `method == null` significa que el nuevo modo no configura
/// anticoncepción; `deactivateCurrentMethod` indica si el asistente avisó y
/// confirmó la desactivación del método vigente.
class _GoalModeSwitchPlan {
  const _GoalModeSwitchPlan({
    required this.method,
    required this.startDateIso,
    required this.activeDays,
    required this.pauseDays,
    required this.missedWindowHours,
    required this.deactivateCurrentMethod,
    this.renewalDateIso,
  });

  final String? method;
  final String startDateIso;
  final int activeDays;
  final int pauseDays;
  final int missedWindowHours;
  final bool deactivateCurrentMethod;
  final String? renewalDateIso;
}
