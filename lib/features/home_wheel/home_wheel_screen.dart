import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/database_provider.dart';
import '../../core/router/quick_logger_request.dart';
import '../../core/security/android_widget_service.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_alert_card.dart';
import '../../core/ui/lua_button.dart';
import '../../core/ui/lua_confirm_dialog.dart';
import '../../core/ui/lua_progress_dialog.dart';
import '../cloud_sync/google_drive_backup_service.dart';
import '../cycle_engine/models/cycle_models.dart';
import '../daily_logger/daily_logger_sheet.dart';
import '../github_updater/github_updater_service.dart';
import '../github_updater/update_sheet.dart';
import '../health_alerts/gynecological_pdf_service.dart';
import '../wellness/cramps_relief_screen.dart';
import '../wellness/share_mood_card_dialog.dart';
import 'cycle_summary_screen.dart';
import 'widgets/cycle_ring_painter.dart';
import 'widgets/daily_stories_carousel.dart';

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
  ReleaseUpdateInfo? _pendingUpdate;
  GithubUpdaterService? _pendingUpdater;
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
        // UI-087: se informa de forma persistente en Hoy; la usuaria decide
        // cuándo abrir la hoja de actualización.
        setState(() {
          _pendingUpdate = release;
          _pendingUpdater = updater;
        });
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

    // Movimiento reducido combinado (deuda de revisión): preferencia de la
    // usuaria O petición del sistema — antes solo se miraba el perfil.
    final reducedMotion = LuaMotion.reducedMotionOf(
      context,
      ref.read(userProfileProvider).valueOrNull?.animacionesReducidas ?? false,
    );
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

  /// CTA del estado sin datos (PLAN.md §5.1): agrega el último periodo con una
  /// fecha real elegida por la usuaria en lugar de inventar datos.
  Future<void> _addLastPeriodFromPicker() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.subtract(const Duration(days: 14)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      locale: const Locale('es'),
      helpText: 'Fecha de inicio de tu último periodo',
    );
    if (picked == null) return;
    final iso = LocalDateUtil.toIso(picked);
    await ref.read(periodDomainServiceProvider).startPeriod(startDateIso: iso);
    _triggerSilentCriticalBackup();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Periodo guardado. Lúa calculará tus proyecciones con él.'),
        ),
      );
    }
  }

  /// Acceso secundario "Informe": genera y comparte el informe ginecológico
  /// PDF offline (mismo flujo que Mi Cuerpo, con confirmación previa).
  Future<void> _openGynecologicalReport() async {
    final proceed = await showLuaConfirmDialog(
      context: context,
      title: 'Informe ginecológico',
      message:
          'Se genera en tu teléfono un PDF con tus periodos, síntomas y '
          'anomalías de los últimos 6 meses, listo para compartir con tu '
          'médica. El archivo temporal se limpia automáticamente después de compartirlo.',
      confirmLabel: 'Generar PDF',
      icon: Icons.picture_as_pdf_outlined,
    );
    if (!proceed || !mounted) return;
    try {
      await showLuaProgressDialog<void>(
        context: context,
        message: 'Generando tu informe ginecológico…',
        task: () => GynecologicalPdfService(
          biometricLockService: ref.read(biometricLockServiceProvider),
        ).exportAndShareFromDatabase(
          db: ref.read(appDatabaseProvider),
          analysis: ref.read(cycleAnalysisProvider),
          monthsRange: 6,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('No se pudo generar o compartir el informe PDF. Intenta de nuevo.'),
          ),
        );
      }
    }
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
    final goalMode = UserGoalMode.fromDb(profile?.modoObjetivo ?? 'ciclo');
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Movimiento reducido combinado (deuda de revisión): preferencia de la
    // usuaria O petición del sistema, evaluado en cada build por si cambia.
    final reducedMotion =
        LuaMotion.reducedMotionOf(context, profile?.animacionesReducidas ?? false);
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
    // Modos cuyo CTA nunca es "Agregar mi último periodo" (su flujo no se
    // calibra con periodos; el onboarding ya los omite).
    final pregnancyLikeMode = goalMode == UserGoalMode.embarazo ||
        goalMode == UserGoalMode.posparto;
    // Anillo adaptativo (PLAN.md §3.10): 248 compacto, 276 estándar, 300 grande.
    final screenWidth = MediaQuery.sizeOf(context).width;
    final ringDimension = LuaBreakpoints.isCompact(screenWidth)
        ? LuaBreakpoints.compactRing
        : (LuaBreakpoints.isLarge(screenWidth)
            ? LuaBreakpoints.largeRing
            : LuaBreakpoints.standardRing);
    // Alerta contextual prioritaria (máximo una, UI-022): se decide antes de
    // construir la lista para mantener la vista principal ligera.
    final contextualAlert = _buildContextualAlert(analysis);

    return Scaffold(
      appBar: AppBar(
        title: Text(greeting),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          LuaSpacing.xl, LuaSpacing.xs, LuaSpacing.xl, LuaSpacing.xxmega,
        ),
        children: [
          if (_pendingUpdate != null) ...[
            _buildUpdateBanner(),
            const SizedBox(height: LuaSpacing.md),
          ],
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
                  ? 'Hoy. ${inspectedStatus.primaryTitle}'
                  : 'Explorando ${LocalDateUtil.formatDayMonthEs(inspectedDateIso)}, '
                      'día ${(baseDayIndex + _ringDayOffset).clamp(1, analysis.estimatedCycleLength)} '
                      'del ciclo. Hoy es el día $baseDayIndex.',
              child: GestureDetector(
                onTapDown: (d) => _handleRingPointer(
                  d.localPosition,
                  Size(ringDimension, ringDimension),
                  analysis.estimatedCycleLength,
                  baseDayIndex,
                ),
                onPanUpdate: (d) => _handleRingPointer(
                  d.localPosition,
                  Size(ringDimension, ringDimension),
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
                          periodConfirmed:
                              currentWindow?.isConfirmedPeriod ?? true,
                          hideFertility: UserGoalMode.fromDb(
                            profile?.modoObjetivo ?? 'ciclo',
                          ).hidesFertilityAndOvulation,
                        ),
                        child: child,
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(42),
                      // El contenido central envuelve texto antes de escalar hacia
                      // abajo con texto grande (evita encoger frases largas a una línea).
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: (ringDimension - 84).clamp(140.0, 240.0),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                LocalDateUtil.formatDayMonthEs(inspectedStatus.dateIso),
                                style: theme.textTheme.labelLarge,
                              ),
                              // La línea del día solo aparece si el título no la
                              // incluye ya (los días tranquilos traen
                              // "Día X del ciclo · Sin pendientes hoy").
                              if (inspectedStatus.cycleDayNumber != null &&
                                  !inspectedStatus.primaryTitle.contains(
                                      'Día ${inspectedStatus.cycleDayNumber} del ciclo')) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Día ${inspectedStatus.cycleDayNumber} del ciclo',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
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
                                    // Fertilidad estimada en una sola pill (UI-027):
                                    // el título del anillo ya no la duplica.
                                    'Fertilidad estimada: ${inspectedStatus.probabilityLabel.displayEs.toLowerCase()}',
                                    textAlign: TextAlign.center,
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
            ),
          ),

          const SizedBox(height: LuaSpacing.xs),

          // Controles externos del anillo (UI-029): día anterior, hoy y día
          // siguiente en objetivos de 48×48; el gesto sobre el anillo es
          // complementario, no exclusivo.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Día anterior',
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: _ringDayOffset > -60
                    ? () => setState(
                          () => _ringDayOffset = (_ringDayOffset - 1).clamp(-60, 90),
                        )
                    : null,
              ),
              IconButton(
                tooltip: 'Volver a hoy',
                icon: const Icon(Icons.today_rounded),
                onPressed: _ringDayOffset == 0
                    ? null
                    : () => setState(() => _ringDayOffset = 0),
              ),
              IconButton(
                tooltip: 'Día siguiente',
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: _ringDayOffset < 90
                    ? () => setState(
                          () => _ringDayOffset = (_ringDayOffset + 1).clamp(-60, 90),
                        )
                    : null,
              ),
            ],
          ),

          const SizedBox(height: LuaSpacing.md),

          // CTA principal: siempre en el primer viewport (UI-022). Sin datos
          // de ciclo, invita a agregar el último periodo con fecha real
          // (PLAN.md §5.1) — pero nunca en embarazo/posparto.
          if (periods.isEmpty && !pregnancyLikeMode)
            LuaButton.primary(
              label: 'Agregar mi último periodo',
              icon: Icons.event_rounded,
              expanded: true,
              onPressed: _addLastPeriodFromPicker,
            )
          else
            LuaButton.primary(
              label: 'Registrar hoy',
              icon: Icons.edit_note_rounded,
              expanded: true,
              onPressed: _openLoggerSheetOnce,
            ),

          // Alerta contextual prioritaria: máximo una en la vista principal
          // (UI-022); el resto vive en "Resumen del ciclo".
          if (contextualAlert != null) ...[
            const SizedBox(height: LuaSpacing.md),
            contextualAlert,
          ],

          const SizedBox(height: LuaSpacing.lg),

          // Historias diarias contextuales (filtradas por modo y sensibilidad)
          DailyStoriesCarousel(
            activeKind: analysis.todayStatus.kind,
            recentSymptomCodes: recentSymptomCodes,
            goalMode: goalMode,
          ),

          const SizedBox(height: LuaSpacing.md),

          // Acceso al detalle: curvas hormonales, números, periodos y alertas
          // informativas salieron de la vista principal (UI-023).
          LuaButton.secondary(
            label: 'Ver resumen del ciclo',
            icon: Icons.insights_rounded,
            expanded: true,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CycleSummaryScreen(),
              ),
            ),
          ),

          const SizedBox(height: LuaSpacing.lg),

          // Accesos secundarios (UI-032): icono de compartir explícito, sin
          // corazones ambiguos, con etiqueta y objetivo táctil de 48 px.
          Wrap(
            spacing: LuaSpacing.sm,
            runSpacing: LuaSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              LuaButton.tonal(
                label: 'Alivio de cólicos',
                icon: Icons.self_improvement_rounded,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CrampsReliefScreen(),
                  ),
                ),
              ),
              LuaButton.tonal(
                label: 'Compartir mi estado',
                icon: Icons.ios_share_rounded,
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const ShareMoodCardDialog(),
                ),
              ),
              LuaButton.tonal(
                label: 'Informe ginecológico',
                icon: Icons.picture_as_pdf_outlined,
                onPressed: _openGynecologicalReport,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Banner persistente de nueva versión disponible en Hoy.
  Widget _buildUpdateBanner() {
    final release = _pendingUpdate!;
    final updater = _pendingUpdater;
    return LuaAlertCard(
      level: LuaAlertLevel.informative,
      icon: Icons.system_update_rounded,
      title: 'Nueva versión disponible',
      body: 'La versión ${release.version} de Lúa ya está lista para descargar.',
      actions: [
        LuaButton.primary(
          label: 'Ver actualización',
          icon: Icons.system_update_alt_rounded,
          onPressed: () {
            if (updater == null || !mounted) return;
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => UpdateSheet(release: release, updaterService: updater),
            );
          },
        ),
        LuaButton.text(
          label: 'Ocultar',
          onPressed: () => setState(() => _pendingUpdate = null),
        ),
      ],
    );
  }

  /// Alerta contextual prioritaria de Hoy: exactamente una, con colores
  /// exclusivamente semánticos (PLAN.md §4.10). Orden de prioridad:
  /// anticoncepción de emergencia > retraso > cierre de periodo abierto.
  Widget? _buildContextualAlert(CycleAnalysisSummary analysis) {
    if (analysis.showEmergencyContraceptionCard &&
        analysis.emergencyContraceptionReason != null) {
      return LuaAlertCard(
        level: LuaAlertLevel.consultationSuggested,
        title: 'Anticoncepción de emergencia',
        body: analysis.emergencyContraceptionReason!,
      );
    }
    if (analysis.delayGuidanceMessage != null) {
      return LuaAlertCard(
        level: LuaAlertLevel.informative,
        title: 'Orientación sobre tu retraso',
        body: analysis.delayGuidanceMessage!,
      );
    }
    if (analysis.suggestCloseOpenPeriod) {
      return LuaAlertCard(
        level: LuaAlertLevel.informative,
        title: '¿Ya terminó tu periodo actual?',
        body:
            'Superó tu duración habitual; puedes cerrarlo para mantener tus estadísticas precisas.',
        actions: [
          LuaButton.text(label: 'Cerrar hoy', onPressed: _handlePeriodButton),
        ],
      );
    }
    return null;
  }
}
