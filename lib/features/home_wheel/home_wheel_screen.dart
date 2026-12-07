import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../cloud_sync/google_drive_backup_service.dart';
import '../cycle_engine/models/cycle_models.dart';
import '../daily_logger/daily_logger_sheet.dart';
import '../github_updater/github_updater_service.dart';
import '../github_updater/update_sheet.dart';
import 'widgets/cycle_ring_painter.dart';

/// Pantalla principal "Hoy" (v1.0) con anillo segmentado del ciclo,
/// botón prominente de periodo con onda coral animada, confianza estadística,
/// orientación de atrasos y tarjeta discreta de anticoncepción de emergencia.
class HomeWheelScreen extends ConsumerStatefulWidget {
  const HomeWheelScreen({super.key});

  @override
  ConsumerState<HomeWheelScreen> createState() => _HomeWheelScreenState();
}

class _HomeWheelScreenState extends ConsumerState<HomeWheelScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;
  bool _checkedOtaOnce = false;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _silentOtaCheck());
  }

  Future<void> _silentOtaCheck() async {
    if (_checkedOtaOnce) return;
    _checkedOtaOnce = true;
    try {
      final updater = GithubUpdaterService(
        biometricLockService: ref.read(biometricLockServiceProvider),
      );
      final release = await updater.checkForUpdate(force: false);
      if (release != null && mounted) {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => UpdateSheet(release: release, updaterService: updater),
        );
      }
    } catch (_) {
      // Silencioso en modo avión o sin conexión
    }
  }

  Future<void> _handlePeriodButton() async {
    final periods = ref.read(confirmedPeriodsProvider).valueOrNull ?? const [];
    final openPeriod = periods.cast<dynamic>().firstWhere(
          (p) => p.fechaFin == null,
          orElse: () => null,
        );
    final todayIso = LocalDateUtil.todayIso();

    if (openPeriod != null) {
      final choice = await showModalBottomSheet<String>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Periodo en curso', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Inició el ${LocalDateUtil.formatShortEs(openPeriod.fechaInicio as String)}.',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(ctx, 'close_today'),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: const Text('Mi periodo terminó hoy'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(ctx, 'log_flow'),
                  icon: const Icon(Icons.water_drop_outlined),
                  label: const Text('Registrar flujo o síntomas de hoy'),
                ),
              ],
            ),
          ),
        ),
      );

      if (choice == 'close_today') {
        await ref.read(periodDomainServiceProvider).endPeriod(
              periodId: openPeriod.idPeriodo as int,
              endDateIso: todayIso,
            );
        _triggerSilentCriticalBackup();
      } else if (choice == 'log_flow' && mounted) {
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => DailyLoggerSheet(initialDateIso: todayIso),
        );
      }
      return;
    }

    // Confirmar inicio de nuevo periodo hoy con onda coral animada
    final reducedMotion =
        ref.read(userProfileProvider).valueOrNull?.animacionesReducidas ?? false;
    if (!reducedMotion) {
      _waveController.forward(from: 0.0);
    }
    await ref.read(periodDomainServiceProvider).startPeriod(startDateIso: todayIso);
    _triggerSilentCriticalBackup();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Periodo confirmado para hoy. Proyecciones recalculadas.'),
        ),
      );
    }
  }

  void _triggerSilentCriticalBackup() {
    final db = ref.read(appDatabaseProvider);
    final keyMgr = ref.read(localKeyManagerProvider);
    GoogleDriveBackupService(db: db, keyManager: keyMgr).runSilentBackgroundBackup();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final analysis = ref.watch(cycleAnalysisProvider);
    final periods = ref.watch(confirmedPeriodsProvider).valueOrNull ?? const [];
    final hasOpenPeriod = periods.any((p) => p.fechaFin == null);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final today = analysis.todayStatus;
    final currentWindow =
        analysis.projectedCycles.isNotEmpty ? analysis.projectedCycles.first : null;
    int? fertileStartDay;
    int? fertileEndDay;
    int? ovuDay;
    if (currentWindow != null &&
        currentWindow.fertileStartIso != null &&
        currentWindow.fertileEndIso != null &&
        currentWindow.ovulationIso != null) {
      fertileStartDay = LocalDateUtil.daysBetween(
            currentWindow.periodStartIso,
            currentWindow.fertileStartIso!,
          ) +
          1;
      fertileEndDay = LocalDateUtil.daysBetween(
            currentWindow.periodStartIso,
            currentWindow.fertileEndIso!,
          ) +
          1;
      ovuDay = LocalDateUtil.daysBetween(
            currentWindow.periodStartIso,
            currentWindow.ovulationIso!,
          ) +
          1;
    }

    final greeting = (profile?.nombreApodo.trim().isNotEmpty ?? false)
        ? 'Hola, ${profile!.nombreApodo.trim()}'
        : 'Hoy en Lúa';

    return Scaffold(
      appBar: AppBar(
        title: Text(greeting),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              avatar: const Icon(Icons.lock_outline_rounded, size: 16),
              label: Text(
                analysis.confidence.displayEs,
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          // Anillo interactivo central del ciclo
          Center(
            child: SizedBox(
              width: 276,
              height: 276,
              child: AnimatedBuilder(
                animation: _waveController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: CycleRingPainter(
                      totalDays: analysis.estimatedCycleLength,
                      activeDayIndex: today.cycleDayNumber ?? 1,
                      periodLength: analysis.estimatedPeriodLength,
                      fertileStartDay: fertileStartDay,
                      fertileEndDay: fertileEndDay,
                      ovulationDay: ovuDay,
                      activeKind: today.kind,
                      waveProgress: _waveController.value,
                      isDark: isDark,
                      hideFertility: UserGoalMode.fromDb(
                        profile?.modoObjetivo ?? 'ciclo',
                      ).hidesFertilityAndOvulation,
                    ),
                    child: child,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(42),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        LocalDateUtil.formatDayMonthEs(today.dateIso),
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        today.primaryTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      if (today.probabilityLabel != PregnancyProbabilityLabel.oculta)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Probabilidad: ${today.probabilityLabel.displayEs}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      if (analysis.daysUntilNextPeriod != null &&
                          today.kind != CycleDayKind.confirmedPeriod) ...[
                        const SizedBox(height: 6),
                        Text(
                          analysis.daysUntilNextPeriod == 0
                              ? 'Periodo previsto hoy'
                              : 'Siguiente periodo en ${analysis.daysUntilNextPeriod} días',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Botón redondeado principal debajo del anillo
          Center(
            child: FilledButton.icon(
              onPressed: _handlePeriodButton,
              icon: Icon(
                hasOpenPeriod ? Icons.edit_calendar_rounded : Icons.water_drop_rounded,
              ),
              label: Text(
                hasOpenPeriod ? 'Editar fechas de periodo' : 'Registrar periodo',
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Tarjeta de contexto del día (separa "Sin pendientes" de "día seguro")
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resumen de hoy', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(today.subtitle, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 6),
                  Text(today.probabilityContext, style: theme.textTheme.bodyMedium),
                  if (today.protectionNote != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.shield_outlined,
                            size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            today.protectionNote!,
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          if (analysis.suggestCloseOpenPeriod) ...[
            const SizedBox(height: 12),
            Card(
              color: LuaColors.pregnancyPostpartum.surfaceTint,
              child: ListTile(
                leading: Icon(Icons.info_outline_rounded,
                    color: LuaColors.pregnancyPostpartum.accessibleText),
                title: const Text('¿Ya terminó tu periodo actual?'),
                subtitle: const Text(
                  'Superó tu duración habitual; puedes cerrarlo para mantener tus estadísticas precisas.',
                ),
                trailing: TextButton(
                  onPressed: _handlePeriodButton,
                  child: const Text('Cerrar'),
                ),
              ),
            ),
          ],

          if (analysis.delayGuidanceMessage != null) ...[
            const SizedBox(height: 12),
            Card(
              color: LuaColors.pregnancyPostpartum.background,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.schedule_rounded,
                        color: LuaColors.pregnancyPostpartum.accessibleText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Orientación sobre tu retraso',
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(analysis.delayGuidanceMessage!,
                              style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (analysis.showEmergencyContraceptionCard &&
              analysis.emergencyContraceptionReason != null) ...[
            const SizedBox(height: 12),
            Card(
              color: LuaColors.menstrual.background,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.medical_information_rounded,
                        color: LuaColors.menstrual.accessibleText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Información sobre anticoncepción de emergencia',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: LuaColors.menstrual.accessibleText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            analysis.emergencyContraceptionReason!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: LuaColors.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Estadísticas rápidas del motor adaptativo
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ciclo estimado', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 4),
                        Text(
                          '${analysis.estimatedCycleLength} días',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          'Variación ±${analysis.standardDeviationDays.toStringAsFixed(1)} d',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Fase lútea', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 4),
                        Text(
                          '${analysis.effectiveLutealLength} días',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          analysis.lutealPersonalizedByBioSignals
                              ? 'Ajustada con LH/TB'
                              : 'Estándar clínico (14 d)',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
