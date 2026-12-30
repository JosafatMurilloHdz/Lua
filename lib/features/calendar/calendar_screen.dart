import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_confirm_dialog.dart';
import '../cycle_engine/models/cycle_models.dart';

import '../daily_logger/daily_logger_sheet.dart';

/// Calendario mensual con desplazamiento vertical continuo (v0.1 base; vista anual en v1.x).
/// Combina color + formas/bordes/iconos para accesibilidad total (WCAG AA y daltonismo).
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  String _selectedDateIso = LocalDateUtil.todayIso();
  bool _annualView = false;
  int _selectedYear = DateTime.now().year;

  /// Rango de meses estable durante la sesión (se recalcula al cambiar la fecha
  /// del sistema) para poder asociar claves globales y posicionar el scroll.
  late List<DateTime> _months;

  /// Controlador y claves por mes para desplazar la vista al mes correcto.
  final ScrollController _monthsScrollController = ScrollController();
  final Map<String, GlobalKey> _monthKeys = {};

  @override
  void initState() {
    super.initState();
    _months = _buildMonthsRange(DateTime.now());
    // Posiciona la vista en el mes de la fecha actual tras el primer layout:
    // el rango abarca 6 meses hacia atrás y, sin este posicionamiento, la lista
    // arrancaba en su offset 0 (p. ej. junio 2026 al abrir en diciembre 2026).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToMonthOf(_selectedDateIso),
    );
  }

  @override
  void dispose() {
    _monthsScrollController.dispose();
    super.dispose();
  }

  List<DateTime> _buildMonthsRange(DateTime now) {
    // 6 meses hacia atrás hasta 3 meses hacia adelante (proyección máxima 3 meses)
    return List<DateTime>.generate(
      10,
      (index) => DateTime(now.year, now.month - 6 + index, 1),
    );
  }

  GlobalKey _keyForMonth(DateTime monthStart) {
    return _monthKeys.putIfAbsent(
      '${monthStart.year}-${monthStart.month}',
      () => GlobalKey(),
    );
  }

  /// Desplaza el scroll hasta el mes que contiene [dateIso]: sin animación en
  /// el posicionamiento inicial o cuando está activo el movimiento reducido.
  void _scrollToMonthOf(String dateIso, {bool animated = false}) {
    final monthStart = DateTime.parse('${dateIso}T00:00:00');
    final monthContext = _keyForMonth(monthStart).currentContext;
    if (monthContext == null) return;
    final reducedMotion = mounted &&
        LuaMotion.reducedMotionOf(
          context,
          ref.read(userProfileProvider).valueOrNull?.animacionesReducidas ?? false,
        );
    Scrollable.ensureVisible(
      monthContext,
      alignment: 0.0,
      duration: (animated && !reducedMotion)
          ? const Duration(milliseconds: 350)
          : Duration.zero,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayIso = ref.watch(todayIsoProvider);
    final engine = ref.watch(cycleEngineProvider);
    final input = ref.watch(cycleEngineInputProvider);
    final summary = ref.watch(cycleAnalysisProvider);
    final intimacyEvents = ref.watch(intimacyEventsProvider).valueOrNull ?? const [];
    final fluids = ref.watch(fluidsProvider).valueOrNull ?? const [];
    final symptoms = ref.watch(symptomsProvider).valueOrNull ?? const [];

    // Pre-indexación O(n) por fecha para evitar escaneos repetidos en ~310 celdas.
    final intimacyDates = <String>{};
    final protectedDates = <String>{};
    for (final e in intimacyEvents) {
      intimacyDates.add(e.fecha);
      if (e.tipoProteccion == 'barrera' || e.tipoProteccion == 'heredada_perfil') {
        protectedDates.add(e.fecha);
      }
    }
    final fertileFluidDates = <String>{
      for (final f in fluids)
        if (f.categoriaFluido == 'clara_huevo' || f.categoriaFluido == 'acuoso')
          f.fecha,
    };
    final anomalyDates = <String>{
      for (final s in symptoms)
        if (s.categoria == 'anomalia') s.fecha,
    };

    // Sigue a "Hoy" si cambia la fecha del sistema (medianoche/reanudación),
    // pero solo cuando la usuaria tenía hoy seleccionado: si está explorando
    // otro mes, no se le desplaza la vista por la fuerza.
    ref.listen<String>(todayIsoProvider, (previous, next) {
      if (previous == null || previous == next) return;
      final hadTodaySelected = _selectedDateIso == previous;
      if (!hadTodaySelected) return;
      setState(() {
        _months = _buildMonthsRange(DateTime.now());
        _selectedDateIso = next;
        _selectedYear = DateTime.now().year;
      });
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToMonthOf(next),
      );
    });

    final sortedPeriods = [...input.periods]
      ..sort((a, b) => LocalDateUtil.compare(a.startDateIso, b.startDateIso));
    DayCycleStatus evalFast(String iso) => engine.evaluateDate(
          dateIso: iso,
          input: input,
          sortedPeriods: sortedPeriods,
          projectedCycles: summary.projectedCycles,
          estimatedCycleLength: summary.estimatedCycleLength,
          estimatedPeriodLength: summary.estimatedPeriodLength,
          effectiveLuteal: summary.effectiveLutealLength,
          postHormonalActive: summary.postHormonalCalibrationActive,
        );

    final selectedStatus = evalFast(_selectedDateIso);
    final months = _months;
    final isFutureSelected = LocalDateUtil.compare(_selectedDateIso, todayIso) > 0;
    final canConfirmPeriod = !isFutureSelected &&
        input.goalMode != UserGoalMode.embarazo &&
        input.goalMode != UserGoalMode.posparto;

    // Periodo confirmado que cubre la fecha seleccionada (UI-044): se ofrece
    // "Editar fechas de periodo" en lugar de volver a ofrecer un inicio.
    // Solo en fechas no futuras y con estado confirmado: un periodo abierto
    // no "cubre" fechas futuras (bug reportado).
    final periodRows = ref.watch(confirmedPeriodsProvider).valueOrNull ?? const [];
    final covering = periodRows
        .where((p) =>
            !isFutureSelected &&
            selectedStatus.kind == CycleDayKind.confirmedPeriod &&
            LocalDateUtil.compare(_selectedDateIso, p.fechaInicio) >= 0 &&
            (p.fechaFin == null ||
                LocalDateUtil.compare(_selectedDateIso, p.fechaFin!) <= 0))
        .toList();
    final coveredPeriod = covering.isNotEmpty ? covering.last : null;

    // Detalle en modal en compacto o texto grande (UI-046): la rejilla nunca
    // queda tapada por el detalle fijo.
    final useModalDetail =
        LuaBreakpoints.isCompact(MediaQuery.sizeOf(context).width) ||
            MediaQuery.textScalerOf(context).scale(1.0) >= 1.5;

    return Scaffold(
      appBar: AppBar(
        title: Text(_annualView ? 'Calendario $_selectedYear' : 'Calendario'),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _annualView = !_annualView),
            icon: Icon(
              _annualView ? Icons.calendar_view_month_rounded : Icons.grid_view_rounded,
              size: 18,
            ),
            label: Text(_annualView ? 'Mensual' : 'Anual'),
          ),
          TextButton.icon(
            onPressed: () {
              final today = LocalDateUtil.todayIso();
              setState(() {
                _annualView = false;
                _selectedDateIso = today;
                _selectedYear = DateTime.now().year;
                // Si la usuaria navegó a otro año, el rango visible quedó
                // recentrado lejos del mes actual: se recalcula siempre para
                // que "Hoy" vuelva de verdad (bug reportado).
                _months = _buildMonthsRange(DateTime.now());
              });
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _scrollToMonthOf(today, animated: true),
              );
            },
            icon: const Icon(Icons.today_rounded, size: 18),
            label: const Text('Hoy'),
          ),
        ],
      ),
      body: Column(
        children: [
          _LegendStrip(),
          Expanded(
            child: _annualView
                ? Column(
                    children: [
                      // Navegación de año (UI-038): todas las fechas son
                      // alcanzables desde la vista anual.
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              tooltip: 'Año anterior',
                              icon: const Icon(Icons.chevron_left_rounded),
                              onPressed: () =>
                                  setState(() => _selectedYear = _selectedYear - 1),
                            ),
                            Text(
                              '$_selectedYear',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            IconButton(
                              tooltip: 'Año siguiente',
                              icon: const Icon(Icons.chevron_right_rounded),
                              onPressed: () =>
                                  setState(() => _selectedYear = _selectedYear + 1),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _AnnualCalendarGrid(
                          year: _selectedYear,
                          evaluateDate: evalFast,
                          onTapMonth: (month) {
                            // Conserva el día seleccionado si pertenece al mes
                            // abierto; en otro caso usa el día 1 del mes.
                            final selected =
                                DateTime.parse('${_selectedDateIso}T00:00:00');
                            final keepDay = selected.year == _selectedYear &&
                                selected.month == month;
                            final targetIso = LocalDateUtil.toIso(DateTime(
                              _selectedYear,
                              month,
                              keepDay ? selected.day : 1,
                            ));
                            setState(() {
                              _selectedDateIso = targetIso;
                              _annualView = false;
                              // Si el mes objetivo queda fuera del rango visible,
                              // el rango se recentra sobre él para que exista en
                              // la lista y el scroll pueda alcanzarlo.
                              final target =
                                  DateTime(_selectedYear, month, 1);
                              final inRange = months.any((m) =>
                                  m.year == target.year && m.month == target.month);
                              if (!inRange) {
                                _months =
                                    _buildMonthsRange(DateTime(_selectedYear, month, 1));
                              }
                            });
                            WidgetsBinding.instance.addPostFrameCallback(
                              (_) => _scrollToMonthOf(targetIso, animated: true),
                            );
                          },
                        ),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    controller: _monthsScrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    // Construcción no perezosa deliberada (10 meses): con un único
                    // hijo Column todos los meses se montan desde el primer layout
                    // y el mes actual existe para posicionarlo con
                    // Scrollable.ensureVisible.
                    child: Column(
                      children: [
                        for (final monthStart in months)
                          _MonthBlock(
                            key: _keyForMonth(monthStart),
                            monthStart: monthStart,
                            selectedDateIso: _selectedDateIso,
                            onSelectDate: (iso) {
                              setState(() => _selectedDateIso = iso);
                              // Detalle en modal (UI-046): la rejilla queda libre.
                              if (useModalDetail) _showSelectedDaySheet();
                            },
                            evaluateDate: evalFast,
                            intimacyDates: intimacyDates,
                            protectedDates: protectedDates,
                            fertileFluidDates: fertileFluidDates,
                            anomalyDates: anomalyDates,
                          ),
                      ],
                    ),
                  ),
          ),
          if (!useModalDetail)
            Semantics(
              liveRegion: true,
              child: _SelectedDayDetailCard(
                dateIso: _selectedDateIso,
                status: selectedStatus,
                confidence: summary.confidence,
                canConfirmPeriod: canConfirmPeriod,
                canOpenDailyLogger: !isFutureSelected,
                confirmedPeriodStartIso: coveredPeriod?.fechaInicio,
                confirmedPeriodEndIso: coveredPeriod?.fechaFin,
                onEditPeriodDates: coveredPeriod == null
                    ? null
                    : () => _editPeriodDates(context, ref, coveredPeriod),
                onClearDay: !isFutureSelected
                    ? () => _confirmAndClearDay(context, ref, _selectedDateIso)
                    : null,
                onOpenDailyLogger: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => DailyLoggerSheet(initialDateIso: _selectedDateIso),
                  );
                },
                onConfirmPeriodStart: () async {
                  await ref
                      .read(periodDomainServiceProvider)
                      .startPeriod(startDateIso: _selectedDateIso);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Inicio de periodo guardado para ${LocalDateUtil.formatShortEs(_selectedDateIso)}.',
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  /// Detalle del día como bottom sheet modal (UI-046): compacto o texto grande.
  void _showSelectedDaySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: LuaRadius.sheetTop),
      isScrollControlled: true,
      builder: (_) => _DayDetailSheet(dateIso: _selectedDateIso),
    );
  }
}

/// Editor real de inicio/fin del periodo confirmado (UI-044): cambia la fecha
/// de inicio (nunca futura) y permite fijar o dejar abierto el fin.
Future<void> _editPeriodDates(
  BuildContext context,
  WidgetRef ref,
  PeriodosConfirmado period,
) async {
  var newStartIso = period.fechaInicio;
  String? newEndIso = period.fechaFin;
  final changed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialog) => AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
        title: const Text('Editar fechas de periodo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ajusta las fechas reales de este periodo; ninguna puede ser futura.',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final now = DateTime.now();
                final firstDate = DateTime(2000);
                var initial = LocalDateUtil.parseUtc(newStartIso);
                if (initial.isAfter(now)) initial = now;
                if (initial.isBefore(firstDate)) initial = firstDate;
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: initial,
                  firstDate: firstDate,
                  lastDate: now,
                  locale: const Locale('es'),
                  helpText: 'Fecha de inicio',
                );
                if (picked != null) {
                  setDialog(() {
                    newStartIso = LocalDateUtil.toIso(picked);
                    if (newEndIso != null &&
                        LocalDateUtil.compare(newEndIso!, newStartIso) < 0) {
                      newEndIso = null;
                    }
                  });
                }
              },
              icon: const Icon(Icons.event_rounded),
              label: Text('Inicio: ${LocalDateUtil.formatShortEs(newStartIso)}'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final now = DateTime.now();
                final startDt = LocalDateUtil.parseUtc(newStartIso);
                final safeFirst = startDt.isAfter(now) ? now : startDt;
                var initial = newEndIso == null
                    ? now
                    : LocalDateUtil.parseUtc(newEndIso!);
                if (initial.isBefore(safeFirst)) initial = safeFirst;
                if (initial.isAfter(now)) initial = now;
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: initial,
                  firstDate: safeFirst,
                  lastDate: now,
                  locale: const Locale('es'),
                  helpText: 'Fecha de fin',
                );
                if (picked != null) {
                  setDialog(() => newEndIso = LocalDateUtil.toIso(picked));
                }
              },
              icon: const Icon(Icons.event_available_rounded),
              label: Text(
                newEndIso == null
                    ? 'Fin: periodo abierto'
                    : 'Fin: ${LocalDateUtil.formatShortEs(newEndIso!)}',
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => setDialog(() => newEndIso = null),
              icon: const Icon(Icons.lock_open_rounded),
              label: const Text('Dejar el periodo abierto'),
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
            child: const Text('Guardar fechas'),
          ),
        ],
      ),
    ),
  );
  if (changed != true || !context.mounted) return;
  await ref.read(periodDomainServiceProvider).updatePeriodDates(
        periodId: period.idPeriodo,
        startDateIso: newStartIso,
        endDateIso: newEndIso,
      );
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fechas de periodo actualizadas.')),
    );
  }
}

/// Confirma y elimina todos los registros de un día concreto (sangrado, flujo,
/// intimidad, síntomas y, si ese día inició un periodo, también ese periodo).
Future<bool> _confirmAndClearDay(
  BuildContext context,
  WidgetRef ref,
  String dateIso,
) async {
  final proceed = await showLuaConfirmDialog(
    context: context,
    title: 'Borrar datos del día',
    message: 'Se eliminarán el sangrado, el flujo, la intimidad, los síntomas y, '
        'si aplica, el inicio de periodo registrados en '
        '${LocalDateUtil.formatShortEs(dateIso)}. Esta acción no se puede deshacer.',
    confirmLabel: 'Borrar',
    destructive: true,
    icon: Icons.delete_outline_rounded,
  );
  if (!proceed) return false;
  await ref.read(periodDomainServiceProvider).clearDay(dateIso);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Datos de ${LocalDateUtil.formatShortEs(dateIso)} eliminados.',
        ),
      ),
    );
  }
  return true;
}

/// Detalle del día como bottom sheet modal (UI-046) para compacto/texto grande:
/// recalcula el estado de la fecha elegida con el mismo motor de la pantalla.
class _DayDetailSheet extends ConsumerWidget {
  const _DayDetailSheet({required this.dateIso});

  final String dateIso;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(cycleEngineProvider);
    final input = ref.watch(cycleEngineInputProvider);
    final summary = ref.watch(cycleAnalysisProvider);
    final todayIso = ref.watch(todayIsoProvider);
    final periodRows =
        ref.watch(confirmedPeriodsProvider).valueOrNull ?? const [];

    final sortedPeriods = [...input.periods]
      ..sort((a, b) => LocalDateUtil.compare(a.startDateIso, b.startDateIso));
    final status = engine.evaluateDate(
      dateIso: dateIso,
      input: input,
      sortedPeriods: sortedPeriods,
      projectedCycles: summary.projectedCycles,
      estimatedCycleLength: summary.estimatedCycleLength,
      estimatedPeriodLength: summary.estimatedPeriodLength,
      effectiveLuteal: summary.effectiveLutealLength,
      postHormonalActive: summary.postHormonalCalibrationActive,
    );

    final isFutureSelected = LocalDateUtil.compare(dateIso, todayIso) > 0;
    final canConfirmPeriod = !isFutureSelected &&
        input.goalMode != UserGoalMode.embarazo &&
        input.goalMode != UserGoalMode.posparto;
    final covering = periodRows
        .where((p) =>
            !isFutureSelected &&
            status.kind == CycleDayKind.confirmedPeriod &&
            LocalDateUtil.compare(dateIso, p.fechaInicio) >= 0 &&
            (p.fechaFin == null ||
                LocalDateUtil.compare(dateIso, p.fechaFin!) <= 0))
        .toList();
    final coveredPeriod = covering.isNotEmpty ? covering.last : null;

    return _SelectedDayDetailCard(
      dateIso: dateIso,
      status: status,
      confidence: summary.confidence,
      canConfirmPeriod: canConfirmPeriod,
      canOpenDailyLogger: !isFutureSelected,
      inSheet: true,
      confirmedPeriodStartIso: coveredPeriod?.fechaInicio,
      confirmedPeriodEndIso: coveredPeriod?.fechaFin,
      onEditPeriodDates: coveredPeriod == null
          ? null
          : () => _editPeriodDates(context, ref, coveredPeriod),
      onClearDay: isFutureSelected
          ? null
          : () async {
              final cleared = await _confirmAndClearDay(context, ref, dateIso);
              if (cleared && context.mounted) Navigator.of(context).pop();
            },
      onOpenDailyLogger: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => DailyLoggerSheet(initialDateIso: dateIso),
        );
      },
      onConfirmPeriodStart: () async {
        await ref
            .read(periodDomainServiceProvider)
            .startPeriod(startDateIso: dateIso);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Inicio de periodo guardado para ${LocalDateUtil.formatShortEs(dateIso)}.',
              ),
            ),
          );
        }
      },
    );
  }
}

/// Vista anual compacta (12 meses) para planificar citas médicas, viajes o eventos.
class _AnnualCalendarGrid extends StatelessWidget {
  const _AnnualCalendarGrid({
    required this.year,
    required this.evaluateDate,
    required this.onTapMonth,
  });

  final int year;
  final DayCycleStatus Function(String iso) evaluateDate;
  final ValueChanged<int> onTapMonth;

  static const _shortMonths = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final menstrualPal = LuaTokens.phaseOf(bright, LuaVisualPhase.menstrual);
    final fertilePal = LuaTokens.phaseOf(bright, LuaVisualPhase.fertile);
    final ovuPal = LuaTokens.phaseOf(bright, LuaVisualPhase.ovulation);
    final onMenstrualFill = menstrualPal.accessibleText.computeLuminance() > 0.45
        ? LuaColors.inkPrimary
        : Colors.white;
    final onOvuFill = ovuPal.accessibleText.computeLuminance() > 0.45
        ? LuaColors.inkPrimary
        : Colors.white;
    final todayIso = LocalDateUtil.todayIso();

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
      itemCount: 12,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        final month = index + 1;
        final daysInMonth = DateTime(year, month + 1, 0).day;
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onTapMonth(month),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${_shortMonths[index]} $year',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Expanded(
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: daysInMonth,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 2,
                        crossAxisSpacing: 2,
                      ),
                      itemBuilder: (context, dIdx) {
                        final day = dIdx + 1;
                        final iso = LocalDateUtil.toIso(DateTime(year, month, day));
                        final st = evaluateDate(iso);
                        final isTodayCell = iso == todayIso;
                        Color? dotColor;
                        Color dayTextColor = theme.colorScheme.onSurface;
                        BoxBorder? dotBorder;
                        if (st.kind == CycleDayKind.confirmedPeriod) {
                          dotColor = menstrualPal.accessibleText;
                          dayTextColor = onMenstrualFill;
                        } else if (st.kind == CycleDayKind.estimatedPeriod) {
                          dotColor = menstrualPal.background;
                          dotBorder = Border.all(
                            color: menstrualPal.decorative,
                            width: 1,
                          );
                          dayTextColor = menstrualPal.accessibleText;
                        } else if (st.kind == CycleDayKind.estimatedOvulation) {
                          dotColor = ovuPal.accessibleText;
                          dayTextColor = onOvuFill;
                        } else if (st.kind == CycleDayKind.fertileWindow) {
                          dotColor = fertilePal.surfaceTint;
                          dayTextColor = fertilePal.accessibleText;
                        }
                        return Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                            border: dotBorder ??
                                (isTodayCell
                                    ? Border.all(
                                        color: theme.colorScheme.primary,
                                        width: 1.5,
                                      )
                                    : null),
                          ),
                          child: Text(
                            '$day',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: isTodayCell ? FontWeight.w700 : FontWeight.w500,
                              color: dayTextColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LegendStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final bright = Theme.of(context).brightness;
    final menstrual = LuaTokens.phaseOf(bright, LuaVisualPhase.menstrual);
    final fertile = LuaTokens.phaseOf(bright, LuaVisualPhase.fertile);
    final ovulation = LuaTokens.phaseOf(bright, LuaVisualPhase.ovulation);
    final warning = LuaTokens.phaseOf(bright, LuaVisualPhase.pregnancyPostpartum);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          _LegendChip(
            icon: Icons.water_drop_rounded,
            color: menstrual.decorative,
            label: 'Confirmado',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.water_drop_outlined,
            color: menstrual.accessibleText,
            label: 'Estimado (3m)',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.auto_awesome_rounded,
            color: fertile.accessibleText,
            label: 'Fértil',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.adjust_rounded,
            color: ovulation.accessibleText,
            label: 'Ovulación',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.schedule_rounded,
            color: warning.accessibleText,
            label: 'Retraso',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.favorite_rounded,
            color: menstrual.accessibleText,
            label: 'Intimidad',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.star_rounded,
            color: fertile.accessibleText,
            label: 'Flujo fértil',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.circle,
            color: warning.accessibleText,
            label: 'Anomalía',
          ),
        ],
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _MonthBlock extends StatelessWidget {
  const _MonthBlock({
    super.key,
    required this.monthStart,
    required this.selectedDateIso,
    required this.onSelectDate,
    required this.evaluateDate,
    required this.intimacyDates,
    required this.protectedDates,
    required this.fertileFluidDates,
    required this.anomalyDates,
  });

  final DateTime monthStart;
  final String selectedDateIso;
  final ValueChanged<String> onSelectDate;
  final DayCycleStatus Function(String iso) evaluateDate;
  final Set<String> intimacyDates;
  final Set<String> protectedDates;
  final Set<String> fertileFluidDates;
  final Set<String> anomalyDates;

  static const _monthNames = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(monthStart.year, monthStart.month + 1, 0).day;
    final leadingBlanks = monthStart.weekday - 1; // Lunes = 0
    final totalCells = leadingBlanks + daysInMonth;
    final todayIso = LocalDateUtil.todayIso();

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_monthNames[monthStart.month - 1]} ${monthStart.year}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('L'),
                Text('M'),
                Text('X'),
                Text('J'),
                Text('V'),
                Text('S'),
                Text('D'),
              ],
            ),
            const SizedBox(height: 6),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 4,
                childAspectRatio: 0.92,
              ),
              itemBuilder: (context, idx) {
                if (idx < leadingBlanks) return const SizedBox.shrink();
                final dayNum = idx - leadingBlanks + 1;
                final iso = LocalDateUtil.toIso(
                  DateTime(monthStart.year, monthStart.month, dayNum),
                );
                final status = evaluateDate(iso);
                final isSelected = iso == selectedDateIso;
                final isToday = iso == todayIso;

                return _CalendarDayCell(
                  dayNumber: dayNum,
                  monthLabel: '${_monthNames[monthStart.month - 1]} ${monthStart.year}',
                  status: status,
                  isSelected: isSelected,
                  isToday: isToday,
                  hasIntimacy: intimacyDates.contains(iso),
                  hasProtectedIntimacy: protectedDates.contains(iso),
                  hasFertileFluid: fertileFluidDates.contains(iso),
                  hasAnomaly: anomalyDates.contains(iso),
                  onTap: () => onSelectDate(iso),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.dayNumber,
    required this.monthLabel,
    required this.status,
    required this.isSelected,
    required this.isToday,
    required this.hasIntimacy,
    required this.hasProtectedIntimacy,
    required this.hasFertileFluid,
    required this.hasAnomaly,
    required this.onTap,
  });

  final int dayNumber;

  /// "Diciembre 2026": completa la fecha en la semántica de la celda (UI-041).
  final String monthLabel;
  final DayCycleStatus status;
  final bool isSelected;
  final bool isToday;
  final bool hasIntimacy;
  final bool hasProtectedIntimacy;
  final bool hasFertileFluid;
  final bool hasAnomaly;
  final VoidCallback onTap;

  String get _kindLabel => switch (status.kind) {
        CycleDayKind.confirmedPeriod => 'periodo confirmado',
        CycleDayKind.estimatedPeriod => 'periodo estimado',
        CycleDayKind.fertileWindow => 'ventana fértil',
        CycleDayKind.estimatedOvulation => 'ovulación estimada',
        CycleDayKind.delay => 'día de retraso',
        CycleDayKind.hormonalActive => 'método hormonal activo',
        CycleDayKind.hormonalPause => 'semana de pausa hormonal',
        CycleDayKind.pregnancy => 'embarazo en curso',
        CycleDayKind.postpartum => 'posparto',
        _ => 'sin estado especial',
      };

  /// Etiqueta semántica completa (UI-041): fecha, estado del ciclo, hoy,
  /// selección y registros asociados; el día nunca depende solo del color.
  String get _semanticLabel {
    final buffer = StringBuffer('$dayNumber de $monthLabel, $_kindLabel');
    if (isToday) buffer.write(', hoy');
    if (isSelected) buffer.write(', seleccionado');
    if (hasIntimacy) {
      buffer.write(
          hasProtectedIntimacy ? ', intimidad protegida' : ', intimidad sin protección');
    }
    if (hasFertileFluid) buffer.write(', flujo fértil registrado');
    if (hasAnomaly) buffer.write(', anomalía registrada');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final menstrual = LuaTokens.phaseOf(bright, LuaVisualPhase.menstrual);
    final fertile = LuaTokens.phaseOf(bright, LuaVisualPhase.fertile);
    final ovulation = LuaTokens.phaseOf(bright, LuaVisualPhase.ovulation);
    final warning = LuaTokens.phaseOf(bright, LuaVisualPhase.pregnancyPostpartum);
    final onConfirmedPeriod = menstrual.accessibleText.computeLuminance() > 0.45
        ? LuaColors.inkPrimary
        : Colors.white;

    Color? fill;
    Border? border;
    Color textColor = theme.colorScheme.onSurface;
    IconData? topShape;

    switch (status.kind) {
      case CycleDayKind.confirmedPeriod:
        fill = menstrual.accessibleText;
        textColor = onConfirmedPeriod;
        topShape = Icons.water_drop_rounded;
        break;
      case CycleDayKind.estimatedPeriod:
        final alpha = status.projectionMonthOffset >= 2 ? 0.55 : 0.88;
        fill = menstrual.background.withValues(alpha: alpha);
        border = Border.all(
          color: menstrual.decorative.withValues(alpha: alpha),
          width: 1.5,
        );
        textColor = menstrual.accessibleText;
        topShape = Icons.water_drop_outlined;
        break;
      case CycleDayKind.fertileWindow:
        fill = fertile.surfaceTint;
        textColor = fertile.accessibleText;
        topShape = Icons.auto_awesome_rounded;
        break;
      case CycleDayKind.estimatedOvulation:
        fill = ovulation.surfaceTint;
        border = Border.all(color: ovulation.accessibleText, width: 2);
        textColor = ovulation.accessibleText;
        topShape = Icons.adjust_rounded;
        break;
      case CycleDayKind.delay:
        fill = warning.surfaceTint;
        border = Border.all(color: warning.accessibleText);
        textColor = warning.accessibleText;
        break;
      default:
        break;
    }

    if (isSelected) {
      border = Border.all(color: theme.colorScheme.primary, width: 2.2);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Semantics(
        label: _semanticLabel,
        selected: isSelected,
        excludeSemantics: true,
        child: Container(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(12),
            border: border ??
                (isToday
                    ? Border.all(color: theme.colorScheme.onSurface, width: 1.2)
                    : null),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '$dayNumber',
                style: TextStyle(
                  fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                  color: textColor,
                ),
              ),
              if (topShape != null)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Icon(
                    topShape,
                    size: 9,
                    color: status.kind == CycleDayKind.confirmedPeriod
                        ? onConfirmedPeriod.withValues(alpha: 0.9)
                        : textColor,
                  ),
                ),
              if (hasIntimacy || hasFertileFluid || hasAnomaly)
                Positioned(
                  bottom: 2,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasIntimacy)
                        Icon(
                          hasProtectedIntimacy ? Icons.shield_rounded : Icons.favorite_rounded,
                          size: 9,
                          color: status.kind == CycleDayKind.confirmedPeriod
                              ? onConfirmedPeriod
                              : menstrual.accessibleText,
                        ),
                      if (hasFertileFluid)
                        Icon(
                          Icons.star_rounded,
                          size: 9,
                          color: status.kind == CycleDayKind.confirmedPeriod
                              ? onConfirmedPeriod
                              : fertile.accessibleText,
                        ),
                      if (hasAnomaly)
                        Icon(
                          Icons.circle,
                          size: 6,
                          color: status.kind == CycleDayKind.confirmedPeriod
                              ? onConfirmedPeriod
                              : warning.accessibleText,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedDayDetailCard extends StatelessWidget {
  const _SelectedDayDetailCard({
    required this.dateIso,
    required this.status,
    required this.confidence,
    required this.canConfirmPeriod,
    required this.canOpenDailyLogger,
    required this.onOpenDailyLogger,
    required this.onConfirmPeriodStart,
    this.inSheet = false,
    this.confirmedPeriodStartIso,
    this.confirmedPeriodEndIso,
    this.onEditPeriodDates,
    this.onClearDay,
  });

  final String dateIso;
  final DayCycleStatus status;
  final ConfidenceLevel confidence;
  final bool canConfirmPeriod;

  /// Falso para fechas futuras (UI-043): no se registran síntomas ni intimidad.
  final bool canOpenDailyLogger;
  final VoidCallback onOpenDailyLogger;
  final VoidCallback onConfirmPeriodStart;
  final bool inSheet;

  /// Inicio del periodo confirmado que cubre esta fecha (UI-044): muestra
  /// "Periodo confirmado" y ofrece editar fechas en vez de un nuevo inicio.
  final String? confirmedPeriodStartIso;
  final String? confirmedPeriodEndIso;
  final VoidCallback? onEditPeriodDates;
  final VoidCallback? onClearDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final successColor = LuaTokens.semanticSuccessOf(bright).on;
    final warningColor = LuaTokens.semanticWarningOf(bright).on;
    final isFuture = !canOpenDailyLogger;

    return Container(
      padding: inSheet
          ? const EdgeInsets.fromLTRB(20, 12, 20, 20)
          : const EdgeInsets.fromLTRB(16, 12, 16, 36),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: inSheet
            ? null
            : Border(top: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (inSheet) ...[
                Center(
                  child: ExcludeSemantics(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: LuaTokens.borderSubtleOf(bright),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                LocalDateUtil.formatShortEs(dateIso),
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 2),
              Text(status.primaryTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(status.subtitle, style: theme.textTheme.bodyMedium),
              if (confirmedPeriodStartIso != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.task_alt_rounded,
                      size: 16,
                      color: successColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        confirmedPeriodEndIso == null
                            ? 'Periodo confirmado desde ${LocalDateUtil.formatShortEs(confirmedPeriodStartIso!)}'
                            : 'Periodo confirmado del ${LocalDateUtil.formatShortEs(confirmedPeriodStartIso!)} '
                                'al ${LocalDateUtil.formatShortEs(confirmedPeriodEndIso!)}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: successColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else if (status.probabilityLabel !=
                  PregnancyProbabilityLabel.oculta) ...[
                const SizedBox(height: 6),
                Text(
                  'Fertilidad estimada: ${status.probabilityLabel.displayEs.toLowerCase()} · ${confidence.displayEs}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: canOpenDailyLogger ? onOpenDailyLogger : null,
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: const Text('Registrar día'),
                  ),
                  if (confirmedPeriodStartIso != null && onEditPeriodDates != null)
                    FilledButton.tonalIcon(
                      onPressed: onEditPeriodDates,
                      icon: const Icon(Icons.edit_calendar_rounded, size: 18),
                      label: const Text('Editar fechas de periodo'),
                    )
                  else if (canConfirmPeriod)
                    FilledButton.tonalIcon(
                      onPressed: onConfirmPeriodStart,
                      icon: const Icon(Icons.water_drop_rounded, size: 18),
                      label: const Text('Inicio de periodo'),
                    ),
                  if (onClearDay != null)
                    OutlinedButton.icon(
                      onPressed: onClearDay,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Borrar datos del día'),
                    ),
                ],
              ),
              if (isFuture)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'No se pueden registrar síntomas o intimidad en fechas futuras.',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: warningColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
