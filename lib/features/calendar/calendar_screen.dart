import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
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

  List<DateTime> _buildMonthsRange() {
    final now = DateTime.now();
    // 6 meses hacia atrás hasta 3 meses hacia adelante (proyección máxima 3 meses)
    return List<DateTime>.generate(
      10,
      (index) => DateTime(now.year, now.month - 6 + index, 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayIso = ref.watch(todayIsoProvider);
    final engine = ref.watch(cycleEngineProvider);
    final input = ref.watch(cycleEngineInputProvider);
    final summary = ref.watch(cycleAnalysisProvider);
    final dailyLogs = ref.watch(dailyLogsProvider).valueOrNull ?? const [];
    final intimacyEvents = ref.watch(intimacyEventsProvider).valueOrNull ?? const [];
    final fluids = ref.watch(fluidsProvider).valueOrNull ?? const [];
    final symptoms = ref.watch(symptomsProvider).valueOrNull ?? const [];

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
    final months = _buildMonthsRange();
    final isFutureSelected = LocalDateUtil.compare(_selectedDateIso, todayIso) > 0;
    final canConfirmPeriod = !isFutureSelected &&
        input.goalMode != UserGoalMode.embarazo &&
        input.goalMode != UserGoalMode.posparto;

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
              setState(() {
                _selectedDateIso = todayIso;
                _selectedYear = DateTime.now().year;
              });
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
                ? _AnnualCalendarGrid(
                    year: _selectedYear,
                    evaluateDate: evalFast,
                    onTapMonth: (month) {
                      setState(() {
                        _selectedDateIso =
                            LocalDateUtil.toIso(DateTime(_selectedYear, month, 1));
                        _annualView = false;
                      });
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: months.length,
                    itemBuilder: (context, index) {
                      return _MonthBlock(
                        monthStart: months[index],
                        selectedDateIso: _selectedDateIso,
                        onSelectDate: (iso) => setState(() => _selectedDateIso = iso),
                        evaluateDate: evalFast,
                        dailyLogs: dailyLogs,
                        intimacyEvents: intimacyEvents,
                        fluids: fluids,
                        symptoms: symptoms,
                      );
                    },
                  ),
          ),
          _SelectedDayDetailCard(
            dateIso: _selectedDateIso,
            status: selectedStatus,
            confidence: summary.confidence,
            canConfirmPeriod: canConfirmPeriod,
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
        ],
      ),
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
                        Color? dotColor;
                        if (st.kind == CycleDayKind.confirmedPeriod) {
                          dotColor = LuaColors.menstrual.decorative;
                        } else if (st.kind == CycleDayKind.estimatedPeriod) {
                          dotColor = LuaColors.menstrual.decorative.withValues(alpha: 0.45);
                        } else if (st.kind == CycleDayKind.estimatedOvulation) {
                          dotColor = LuaColors.ovulation.decorative;
                        } else if (st.kind == CycleDayKind.fertileWindow) {
                          dotColor = LuaColors.fertile.decorative.withValues(alpha: 0.55);
                        }
                        return Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$day',
                            style: TextStyle(
                              fontSize: 9,
                              color: st.kind == CycleDayKind.confirmedPeriod ||
                                      st.kind == CycleDayKind.estimatedOvulation
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          _LegendChip(
            icon: Icons.water_drop_rounded,
            color: LuaColors.menstrual.decorative,
            label: 'Confirmado',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.water_drop_outlined,
            color: LuaColors.menstrual.accessibleText,
            label: 'Estimado (3m)',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.auto_awesome_rounded,
            color: LuaColors.fertile.accessibleText,
            label: 'Fértil',
          ),
          const SizedBox(width: 8),
          _LegendChip(
            icon: Icons.adjust_rounded,
            color: LuaColors.ovulation.accessibleText,
            label: 'Ovulación',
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
    required this.monthStart,
    required this.selectedDateIso,
    required this.onSelectDate,
    required this.evaluateDate,
    required this.dailyLogs,
    required this.intimacyEvents,
    required this.fluids,
    required this.symptoms,
  });

  final DateTime monthStart;
  final String selectedDateIso;
  final ValueChanged<String> onSelectDate;
  final DayCycleStatus Function(String iso) evaluateDate;
  final List<dynamic> dailyLogs;
  final List<dynamic> intimacyEvents;
  final List<dynamic> fluids;
  final List<dynamic> symptoms;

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

                final hasIntimacy = intimacyEvents.any((e) => e.fecha == iso);
                final hasProtected = intimacyEvents
                    .any((e) => e.fecha == iso && e.tipoProteccion == 'barrera');
                final hasFertileFluid = fluids.any(
                  (f) =>
                      f.fecha == iso &&
                      (f.categoriaFluido == 'clara_huevo' || f.categoriaFluido == 'acuoso'),
                );
                final hasAnomaly =
                    symptoms.any((s) => s.fecha == iso && s.categoria == 'anomalia');

                return _CalendarDayCell(
                  dayNumber: dayNum,
                  status: status,
                  isSelected: isSelected,
                  isToday: isToday,
                  hasIntimacy: hasIntimacy,
                  hasProtectedIntimacy: hasProtected,
                  hasFertileFluid: hasFertileFluid,
                  hasAnomaly: hasAnomaly,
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
  final DayCycleStatus status;
  final bool isSelected;
  final bool isToday;
  final bool hasIntimacy;
  final bool hasProtectedIntimacy;
  final bool hasFertileFluid;
  final bool hasAnomaly;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color? fill;
    Border? border;
    Color textColor = Theme.of(context).colorScheme.onSurface;
    IconData? topShape;

    switch (status.kind) {
      case CycleDayKind.confirmedPeriod:
        fill = LuaColors.menstrual.accessibleText;
        textColor = Colors.white;
        topShape = Icons.water_drop_rounded;
        break;
      case CycleDayKind.estimatedPeriod:
        final alpha = status.projectionMonthOffset >= 2 ? 0.5 : 0.85;
        fill = LuaColors.menstrual.background.withValues(alpha: alpha);
        border = Border.all(
          color: LuaColors.menstrual.decorative.withValues(alpha: alpha),
          width: 1.5,
        );
        textColor = LuaColors.menstrual.accessibleText;
        topShape = Icons.water_drop_outlined;
        break;
      case CycleDayKind.fertileWindow:
        fill = LuaColors.fertile.surfaceTint;
        textColor = LuaColors.fertile.accessibleText;
        topShape = Icons.auto_awesome_rounded;
        break;
      case CycleDayKind.estimatedOvulation:
        fill = LuaColors.ovulation.surfaceTint;
        border = Border.all(color: LuaColors.ovulation.accessibleText, width: 2);
        textColor = LuaColors.ovulation.accessibleText;
        topShape = Icons.adjust_rounded;
        break;
      case CycleDayKind.delay:
        fill = LuaColors.pregnancyPostpartum.surfaceTint;
        border = Border.all(color: LuaColors.pregnancyPostpartum.accessibleText);
        textColor = LuaColors.pregnancyPostpartum.accessibleText;
        break;
      default:
        break;
    }

    if (isSelected) {
      border = Border.all(color: Theme.of(context).colorScheme.primary, width: 2.2);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          border: border ??
              (isToday
                  ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 1.2)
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
                      ? Colors.white.withValues(alpha: 0.9)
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
                            ? Colors.white
                            : LuaColors.menstrual.accessibleText,
                      ),
                    if (hasFertileFluid)
                      Icon(
                        Icons.star_rounded,
                        size: 9,
                        color: LuaColors.fertile.accessibleText,
                      ),
                    if (hasAnomaly)
                      const Icon(
                        Icons.circle,
                        size: 6,
                        color: LuaColors.warningAmber,
                      ),
                  ],
                ),
              ),
          ],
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
    required this.onOpenDailyLogger,
    required this.onConfirmPeriodStart,
  });

  final String dateIso;
  final DayCycleStatus status;
  final ConfidenceLevel confidence;
  final bool canConfirmPeriod;
  final VoidCallback onOpenDailyLogger;
  final VoidCallback onConfirmPeriodStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              LocalDateUtil.formatShortEs(dateIso),
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 2),
            Text(status.primaryTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(status.subtitle, style: theme.textTheme.bodyMedium),
            if (status.probabilityLabel != PregnancyProbabilityLabel.oculta) ...[
              const SizedBox(height: 6),
              Text(
                'Probabilidad de embarazo: ${status.probabilityLabel.displayEs} · ${confidence.displayEs}',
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
                  onPressed: onOpenDailyLogger,
                  icon: const Icon(Icons.edit_note_rounded, size: 18),
                  label: const Text('Registrar día'),
                ),
                if (canConfirmPeriod)
                  FilledButton.tonalIcon(
                    onPressed: onConfirmPeriodStart,
                    icon: const Icon(Icons.water_drop_rounded, size: 18),
                    label: const Text('Inicio de periodo'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
