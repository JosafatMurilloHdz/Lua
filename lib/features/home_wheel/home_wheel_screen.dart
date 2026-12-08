import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/database_provider.dart';
import '../../core/router/quick_logger_request.dart';
import '../../core/security/android_widget_service.dart';
import '../../core/theme/lua_theme.dart';
import '../cloud_sync/google_drive_backup_service.dart';
import '../cycle_engine/models/cycle_models.dart';
import '../daily_logger/daily_logger_sheet.dart';
import '../github_updater/github_updater_service.dart';
import '../github_updater/update_sheet.dart';
import '../wellness/cramps_relief_screen.dart';
import '../wellness/share_mood_card_dialog.dart';
import 'widgets/cycle_ring_painter.dart';
import 'widgets/daily_stories_carousel.dart';
import 'widgets/hormone_curves_chart.dart';

/// Pantalla principal "Hoy" (v1.x) con:
/// - Anillo interactivo con giro táctil háptico para explorar días pasados/futuros
/// - Sincronización inmediata (<1 s) con los widgets nativos 2x2 y 4x1 de Android
/// - Botón rápido de periodo con onda coral animada, alivio para cólicos y compartir estado
class HomeWheelScreen extends ConsumerStatefulWidget {
  const HomeWheelScreen({
    super.key,
    this.openLoggerOnStart = false,
  });

  final bool openLoggerOnStart;

  @override
  ConsumerState<HomeWheelScreen> createState() => _HomeWheelScreenState();
}

class _HomeWheelScreenState extends ConsumerState<HomeWheelScreen>
    with TickerProviderStateMixin {
  late final AnimationController _waveController;
  late final AnimationController _todayPulseController;
  bool _checkedOtaOnce = false;
  bool _openedInitialLogger = false;
  bool _loggerSheetOpen = false;
  String? _lastWidgetSyncSignature;

  /// Desplazamiento en días respecto a hoy al girar el anillo táctilmente (0 = hoy).
  int _ringDayOffset = 0;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _todayPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _silentOtaCheck();
      _maybeOpenInitialLogger();
    });
  }

  /// Inicia o detiene el pulso del marcador de "Hoy" según la preferencia
  /// de movimiento reducido de la usuaria (sin setState: es puramente visual).
  void _syncTodayPulseAnimation(bool enabled) {
    if (enabled && !_todayPulseController.isAnimating) {
      _todayPulseController.repeat();
    } else if (!enabled && _todayPulseController.isAnimating) {
      _todayPulseController.stop();
      _todayPulseController.value = 0;
    }
  }

  @override
  void didUpdateWidget(covariant HomeWheelScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openLoggerOnStart && !oldWidget.openLoggerOnStart) {
      _openedInitialLogger = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOpenInitialLogger());
    }
  }

  void _maybeOpenInitialLogger() {
    if (!widget.openLoggerOnStart || _openedInitialLogger || !mounted) return;
    _openedInitialLogger = true;
    _openLoggerSheetOnce();
  }

  /// Abre el registro rápido una sola vez: si ya hay una hoja abierta no apila
  /// otra (apertura idempotente para deep links de widgets y reintentos).
  void _openLoggerSheetOnce() {
    if (!mounted || _loggerSheetOpen) return;
    _loggerSheetOpen = true;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DailyLoggerSheet(),
    ).whenComplete(() => _loggerSheetOpen = false);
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
      // Silencioso sin red
    }
  }

  void _handleRingPointer(
    Offset localPosition,
    Size ringSize,
    int totalDays,
    int currentDayIndex,
  ) {
    final center = Offset(ringSize.width / 2, ringSize.height / 2);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    final dist = sqrt(dx * dx + dy * dy);
    // Solo responder si el dedo está sobre la zona del borde del anillo
    if (dist < ringSize.width * 0.25) return;

    var angle = atan2(dy, dx) + pi / 2;
    if (angle < 0) angle += 2 * pi;
    final clampedTotal = totalDays.clamp(20, 45);
    final targetDay = (((angle / (2 * pi)) * clampedTotal).floor() + 1).clamp(1, clampedTotal);
    final newOffset = targetDay - currentDayIndex;
    if (newOffset != _ringDayOffset) {
      HapticFeedback.selectionClick();
      setState(() => _ringDayOffset = newOffset);
    }
  }

  Future<void> _handlePeriodButton() async {
    final periods = ref.read(confirmedPeriodsProvider).valueOrNull ?? const [];
    final openPeriods = periods.where((p) => p.fechaFin == null).toList();
    final openPeriod = openPeriods.isNotEmpty ? openPeriods.last : null;
    final todayIso = ref.read(todayIsoProvider);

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
                  'Inició el ${LocalDateUtil.formatShortEs(openPeriod.fechaInicio)}.',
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
              periodId: openPeriod.idPeriodo,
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

    final reducedMotion =
        ref.read(userProfileProvider).valueOrNull?.animacionesReducidas ?? false;
    if (!reducedMotion) {
      _waveController.forward(from: 0.0);
    }
    await ref.read(periodDomainServiceProvider).startPeriod(startDateIso: todayIso);
    if (mounted && _ringDayOffset != 0) {
      setState(() => _ringDayOffset = 0);
    }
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
    GoogleDriveBackupService(db: db, keyManager: keyMgr)
        .runSilentBackgroundBackup()
        .catchError((_) => false);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _todayPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todayIso = ref.watch(todayIsoProvider);
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final analysis = ref.watch(cycleAnalysisProvider);
    final engine = ref.watch(cycleEngineProvider);
    final input = ref.watch(cycleEngineInputProvider);
    final periods = ref.watch(confirmedPeriodsProvider).valueOrNull ?? const [];
    final symptoms = ref.watch(symptomsProvider).valueOrNull ?? const [];
    final recentSymptomCodes = symptoms
        .where((s) =>
            LocalDateUtil.compare(
              s.fecha,
              LocalDateUtil.addDays(todayIso, -3),
            ) >=
            0)
        .map((s) => s.codigoSintoma)
        .toSet();
    final hasOpenPeriod = periods.any((p) => p.fechaFin == null);
    final goalMode = UserGoalMode.fromDb(profile?.modoObjetivo ?? 'ciclo');
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final reducedMotion = profile?.animacionesReducidas ?? false;
    _syncTodayPulseAnimation(!reducedMotion);

    // Solicitudes externas del registro rápido (deep link de widgets): cada
    // evento nuevo abre la hoja una sola vez, sin apilar duplicados.
    ref.listen<int>(quickLoggerRequestProvider, (previous, next) {
      if (next > (previous ?? 0)) _openLoggerSheetOnce();
    });

    // Sincronizar widget nativo de Android solo cuando cambia el contenido real (fuera del build)
    if (profile != null) {
      final signature =
          '${analysis.todayStatus.dateIso}|${analysis.todayStatus.primaryTitle}|${analysis.daysUntilNextPeriod}|${profile.modoDiscreto}|${profile.textoWidgetDiscreto}';
      if (signature != _lastWidgetSyncSignature) {
        _lastWidgetSyncSignature = signature;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AndroidWidgetService.syncFromAnalysis(
            analysis: analysis,
            discreetMode: profile.modoDiscreto,
            discreetText: profile.textoWidgetDiscreto,
          );
        });
      }
    }

    final inspectedDateIso = _ringDayOffset == 0
        ? analysis.todayStatus.dateIso
        : LocalDateUtil.addDays(analysis.todayStatus.dateIso, _ringDayOffset);
    final inspectedStatus = _ringDayOffset == 0
        ? analysis.todayStatus
        : engine.evaluateDateForInput(input, inspectedDateIso);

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
    final baseDayIndex = analysis.todayStatus.cycleDayNumber ?? 1;
    const ringDimension = 276.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(greeting),
        actions: [
          IconButton(
            tooltip: 'Compartir mi estado de hoy',
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => const ShareMoodCardDialog(),
              );
            },
          ),
          IconButton(
            tooltip: 'Alivio rápido para cólicos',
            icon: const Icon(Icons.self_improvement_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CrampsReliefScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          Center(
            child: Chip(
              avatar: const Icon(Icons.touch_app_rounded, size: 15),
              label: Text(
                _ringDayOffset == 0
                    ? 'Hoy · ${analysis.confidence.displayEs} · Gira el anillo para explorar días'
                    : 'Explorando ${LocalDateUtil.formatDayMonthEs(inspectedDateIso)}',
                style: theme.textTheme.labelSmall,
              ),
              onDeleted: _ringDayOffset != 0
                  ? () => setState(() => _ringDayOffset = 0)
                  : null,
              deleteButtonTooltipMessage: 'Volver a hoy',
            ),
          ),
          const SizedBox(height: 8),

          // Anillo interactivo con giro táctil háptico y marcador fijo del día de hoy
          Center(
            child: Semantics(
              container: true,
              label: _ringDayOffset == 0
                  ? 'Hoy, día $baseDayIndex del ciclo. ${inspectedStatus.primaryTitle}'
                  : 'Explorando ${LocalDateUtil.formatDayMonthEs(inspectedDateIso)}, '
                      'día ${(baseDayIndex + _ringDayOffset).clamp(1, analysis.estimatedCycleLength)} '
                      'del ciclo. Hoy es el día $baseDayIndex.',
              child: GestureDetector(
                onTapDown: (d) => _handleRingPointer(
                  d.localPosition,
                  const Size(ringDimension, ringDimension),
                  analysis.estimatedCycleLength,
                  baseDayIndex,
                ),
                onPanUpdate: (d) => _handleRingPointer(
                  d.localPosition,
                  const Size(ringDimension, ringDimension),
                  analysis.estimatedCycleLength,
                  baseDayIndex,
                ),
                child: SizedBox(
                  width: ringDimension,
                  height: ringDimension,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([
                      _waveController,
                      _todayPulseController,
                    ]),
                    builder: (context, child) {
                      return CustomPaint(
                        painter: CycleRingPainter(
                          totalDays: analysis.estimatedCycleLength,
                          activeDayIndex: (baseDayIndex + _ringDayOffset)
                              .clamp(1, analysis.estimatedCycleLength),
                          periodLength: analysis.estimatedPeriodLength,
                          fertileStartDay: fertileStartDay,
                          fertileEndDay: fertileEndDay,
                          ovulationDay: ovuDay,
                          activeKind: inspectedStatus.kind,
                          waveProgress: _waveController.value,
                          isDark: isDark,
                          todayDayIndex: baseDayIndex,
                          todayKind: analysis.todayStatus.kind,
                          todayPulse: _todayPulseController.value,
                          pulseActive: _todayPulseController.isAnimating,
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
                            LocalDateUtil.formatDayMonthEs(inspectedStatus.dateIso),
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            inspectedStatus.primaryTitle,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          if (inspectedStatus.probabilityLabel !=
                              PregnancyProbabilityLabel.oculta)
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
                                'Probabilidad: ${inspectedStatus.probabilityLabel.displayEs}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          if (_ringDayOffset == 0 &&
                              analysis.daysUntilNextPeriod != null &&
                              inspectedStatus.kind != CycleDayKind.confirmedPeriod) ...[
                            const SizedBox(height: 6),
                            Text(
                              analysis.daysUntilNextPeriod == 0
                                  ? 'Periodo previsto hoy'
                                  : analysis.daysUntilNextPeriod == 1
                                      ? 'Siguiente periodo mañana'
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
            ),
          ),

          if (goalMode != UserGoalMode.embarazo && goalMode != UserGoalMode.posparto) ...[
            const SizedBox(height: 12),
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
          ],

          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _ringDayOffset == 0
                        ? 'Resumen de hoy'
                        : 'Vista previa · ${LocalDateUtil.formatShortEs(inspectedDateIso)}',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(inspectedStatus.subtitle, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 6),
                  Text(inspectedStatus.probabilityContext,
                      style: theme.textTheme.bodyMedium),
                  if (inspectedStatus.protectionNote != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.shield_outlined,
                            size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            inspectedStatus.protectionNote!,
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

          // Recordatorio suave de conocimiento habitual de mamas (días 7 a 10 del ciclo natural)
          if (!goalMode.hidesFertilityAndOvulation &&
              analysis.todayStatus.cycleDayNumber != null &&
              analysis.todayStatus.cycleDayNumber! >= 7 &&
              analysis.todayStatus.cycleDayNumber! <= 10) ...[
            const SizedBox(height: 12),
            Card(
              color: LuaColors.ovulation.background,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.favorite_rounded,
                        color: LuaColors.ovulation.accessibleText),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ventana cómoda de conocimiento de mamas (días 7–10)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: LuaColors.ovulation.accessibleText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'En estos días suele bajar la sensibilidad hormonal. Familiarizarte con el aspecto y textura habituales de tu tejido mamario ayuda a notar cualquier cambio nuevo y comentarlo en consulta.',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: LuaColors.inkPrimary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          if (analysis.suggestCloseOpenPeriod) ...[
            const SizedBox(height: 12),
            Card(
              color: LuaColors.pregnancyPostpartum.surfaceTint,
              child: ListTile(
                leading: Icon(Icons.info_outline_rounded,
                    color: LuaColors.pregnancyPostpartum.accessibleText),
                title: Text(
                  '¿Ya terminó tu periodo actual?',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: LuaColors.pregnancyPostpartum.accessibleText,
                  ),
                ),
                subtitle: Text(
                  'Superó tu duración habitual; puedes cerrarlo para mantener tus estadísticas precisas.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: LuaColors.inkPrimary,
                  ),
                ),
                trailing: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: LuaColors.pregnancyPostpartum.accessibleText,
                  ),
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
                          Text(
                            'Orientación sobre tu retraso',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: LuaColors.pregnancyPostpartum.accessibleText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            analysis.delayGuidanceMessage!,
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
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: LuaColors.inkPrimary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Historias diarias contextuales (filtradas por modo y sensibilidad)
          DailyStoriesCarousel(
            activeKind: analysis.todayStatus.kind,
            recentSymptomCodes: recentSymptomCodes,
            goalMode: goalMode,
          ),

          const SizedBox(height: 12),

          // Gráfica ilustrativa de las 4 curvas hormonales (oculta en modo anticonceptivo hormonal)
          HormoneCurvesReferenceCard(
            goalMode: goalMode,
            cycleDay: analysis.todayStatus.cycleDayNumber ?? 1,
            cycleLength: analysis.estimatedCycleLength,
          ),

          const SizedBox(height: 12),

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
