import 'dart:math';

import '../../core/constants/app_config.dart';
import 'models/cycle_models.dart';

/// Motor clínico adaptativo en Dart puro (sin dependencias de Flutter ni de Drift).
/// Implementa todas las reglas descritas en PLAN_MAESTRO_LUA.md §3.
class CycleEngine {
  static const int minValidCycleLength = 15;
  static const int maxValidCycleLength = 90;

  /// Analiza el historial de hechos confirmados y devuelve el estado de hoy
  /// más las proyecciones hasta un máximo de 3 meses hacia adelante.
  CycleAnalysisSummary analyze(CycleEngineInput input) {
    final sortedPeriods = [...input.periods]
      ..sort((a, b) => LocalDateUtil.compare(a.startDateIso, b.startDateIso));

    // 1. Calcular duraciones reales de ciclos válidos y aplicar filtro de atípicos/outliers.
    final rawCycleLengths = _computeRawCycleLengths(sortedPeriods);
    final filteredCycleLengths = _filterStatisticalOutliers(rawCycleLengths);

    final estimatedCycleLength = _computeEwmaCycleLength(
      filteredCycleLengths,
      fallback: input.baseCycleLength.clamp(21, 45),
    );
    final estimatedPeriodLength = _computeAveragePeriodLength(
      sortedPeriods,
      fallback: input.basePeriodLength.clamp(2, 10),
    );

    final stdDev = _computeStdDev(filteredCycleLengths);

    // 2. Verificar calibración post-hormonal (3 ciclos tras suspender método hormonal).
    final postHormonalActive = _isPostHormonalCalibrationActive(
      input.hormonalExitDateIso,
      sortedPeriods,
      input.goalMode,
    );

    // 3. Personalizar fase lútea SOLO si hay señales LH o temperatura basal en ciclos pasados.
    final lutealResult = _computeLutealLength(
      sortedPeriods: sortedPeriods,
      signals: input.biologicalSignals,
      defaultLuteal: input.baseLutealLength.clamp(10, 16),
    );
    final effectiveLuteal = lutealResult.days;

    // 4. Determinar nivel de confianza.
    final confidence = _determineConfidence(
      goalMode: input.goalMode,
      stdDev: stdDev,
      validCount: filteredCycleLengths.length,
      hasAnyPeriod: sortedPeriods.isNotEmpty,
      postHormonalActive: postHormonalActive,
    );

    // 5. Detectar si el último periodo sigue abierto más allá de lo habitual.
    final latestPeriod = sortedPeriods.isNotEmpty ? sortedPeriods.last : null;
    final suggestCloseOpenPeriod = latestPeriod != null &&
        latestPeriod.endDateIso == null &&
        LocalDateUtil.daysBetween(latestPeriod.startDateIso, input.todayIso) >=
            estimatedPeriodLength + 2;

    // 6. Detectar señales biológicas en el ciclo actual (flujo fértil, LH positivo, ascenso BBT 3 mañanas).
    final currentCycleStart = latestPeriod?.startDateIso;
    final currentCycleSignals = currentCycleStart == null
        ? const <BiologicalSignalRecord>[]
        : (input.biologicalSignals
            .where((s) =>
                LocalDateUtil.compare(s.dateIso, currentCycleStart) >= 0 &&
                LocalDateUtil.compare(s.dateIso, input.todayIso) <= 0)
            .toList()
          ..sort((a, b) => LocalDateUtil.compare(a.dateIso, b.dateIso)));

    final bbtConfirmed = _detectSustainedBbtRise(currentCycleSignals);

    // 7. Construir ventanas del ciclo actual y hasta 3 meses futuros (máx. 90-95 días).
    final projectedCycles = _buildProjections(
      input: input,
      sortedPeriods: sortedPeriods,
      estimatedCycleLength: estimatedCycleLength,
      estimatedPeriodLength: estimatedPeriodLength,
      effectiveLuteal: effectiveLuteal,
      stdDev: stdDev,
      currentCycleSignals: currentCycleSignals,
      postHormonalActive: postHormonalActive,
    );

    final fertileExtended = _wasFertileWindowExtended(
      input: input,
      currentCycleSignals: currentCycleSignals,
      currentCycleWindow: projectedCycles.isNotEmpty ? projectedCycles.first : null,
      postHormonalActive: postHormonalActive,
    );

    // 8. Evaluar el día de hoy.
    final todayStatus = evaluateDate(
      dateIso: input.todayIso,
      input: input,
      sortedPeriods: sortedPeriods,
      projectedCycles: projectedCycles,
      estimatedCycleLength: estimatedCycleLength,
      estimatedPeriodLength: estimatedPeriodLength,
      effectiveLuteal: effectiveLuteal,
      postHormonalActive: postHormonalActive,
    );

    // 9. Calcular guía ante retraso (si aplica).
    final delayGuidance = _buildDelayGuidance(
      todayStatus: todayStatus,
      input: input,
      projectedCycles: projectedCycles,
    );

    // 10. Evaluar tarjeta discreta de anticoncepción de emergencia.
    final ecCheck = _evaluateEmergencyContraception(
      input: input,
      projectedCycles: projectedCycles,
      postHormonalActive: postHormonalActive,
    );

    // 11. Días hasta el siguiente periodo estimado (nulo durante retraso real o en modo SOP).
    int? daysUntilNext;
    if (todayStatus.kind != CycleDayKind.delay &&
        !input.goalMode.hidesFertilityAndOvulation) {
      for (final cycle in projectedCycles) {
        if (!cycle.isConfirmedPeriod) {
          final diff = LocalDateUtil.daysBetween(input.todayIso, cycle.periodStartIso);
          if (diff >= 0) {
            daysUntilNext = diff;
            break;
          }
        }
      }
    }

    return CycleAnalysisSummary(
      todayStatus: todayStatus,
      estimatedCycleLength: estimatedCycleLength,
      estimatedPeriodLength: estimatedPeriodLength,
      effectiveLutealLength: effectiveLuteal,
      lutealPersonalizedByBioSignals: lutealResult.personalized,
      standardDeviationDays: stdDev,
      confidence: confidence,
      validCycleLengths: filteredCycleLengths,
      projectedCycles: projectedCycles,
      ovulationLikelyConfirmedByBbt: bbtConfirmed,
      fertileWindowExtendedByBioSignal: fertileExtended,
      showEmergencyContraceptionCard: ecCheck.show,
      emergencyContraceptionReason: ecCheck.reason,
      delayGuidanceMessage: delayGuidance,
      postHormonalCalibrationActive: postHormonalActive,
      suggestCloseOpenPeriod: suggestCloseOpenPeriod,
      daysUntilNextPeriod: daysUntilNext,
    );
  }

  /// Evalúa una fecha específica (pasada, hoy o futura) para el calendario o el anillo táctil.
  DayCycleStatus evaluateDateForInput(CycleEngineInput input, String targetDateIso) {
    final summary = analyze(input);
    final sortedPeriods = [...input.periods]
      ..sort((a, b) => LocalDateUtil.compare(a.startDateIso, b.startDateIso));
    final postHormonalActive = summary.postHormonalCalibrationActive;
    return evaluateDate(
      dateIso: targetDateIso,
      input: input,
      sortedPeriods: sortedPeriods,
      projectedCycles: summary.projectedCycles,
      estimatedCycleLength: summary.estimatedCycleLength,
      estimatedPeriodLength: summary.estimatedPeriodLength,
      effectiveLuteal: summary.effectiveLutealLength,
      postHormonalActive: postHormonalActive,
    );
  }

  DayCycleStatus evaluateDate({
    required String dateIso,
    required CycleEngineInput input,
    required List<ConfirmedPeriodRecord> sortedPeriods,
    required List<ProjectedCycleWindow> projectedCycles,
    required int estimatedCycleLength,
    required int estimatedPeriodLength,
    required int effectiveLuteal,
    required bool postHormonalActive,
  }) {
    // A. Modo Embarazo activo (excluye pérdida archivada y fechas previas a la FUM)
    if (input.goalMode == UserGoalMode.embarazo) {
      if (input.pregnancy != null && input.pregnancy!.stage == 'gestacion') {
        final effectiveLmp = input.pregnancy!.eddOverrideIso != null
            ? LocalDateUtil.addDays(input.pregnancy!.eddOverrideIso!, -280)
            : input.pregnancy!.lmpDateIso;
        if (LocalDateUtil.compare(dateIso, effectiveLmp) >= 0) {
          final daysGestation =
              LocalDateUtil.daysBetween(effectiveLmp, dateIso).clamp(0, 294);
          final completedWeeks = daysGestation ~/ 7; // 0..42 semanas cumplidas
          final rem = daysGestation % 7;
          final weeksLabel = completedWeeks == 1 ? 'semana' : 'semanas';
          final daysLabel = rem == 1 ? 'día' : 'días';
          final baseSubtitle = '$completedWeeks $weeksLabel y $rem $daysLabel de gestación';
          final title = completedWeeks == 0
              ? 'Inicio de embarazo (< 1 semana)'
              : 'Semana $completedWeeks de embarazo';
          return DayCycleStatus(
            dateIso: dateIso,
            kind: CycleDayKind.pregnancy,
            cycleDayNumber: daysGestation + 1,
            primaryTitle: title,
            subtitle: completedWeeks > 40
                ? '$baseSubtitle · Embarazo postérmino: mantén control obstétrico cercano.'
                : baseSubtitle,
            probabilityLabel: PregnancyProbabilityLabel.oculta,
            probabilityContext: 'Seguimiento activo de embarazo.',
            isQuietNoPendingDay: false,
            pregnancyWeek: completedWeeks,
            pregnancyDayRemainder: rem,
          );
        }
        // Fechas anteriores a la FUM: nunca caer a "retraso".
        return DayCycleStatus(
          dateIso: dateIso,
          kind: CycleDayKind.calmFollicular,
          cycleDayNumber: null,
          primaryTitle: 'Fecha anterior al embarazo',
          subtitle: 'Previo a la fecha de última menstruación registrada.',
          probabilityLabel: PregnancyProbabilityLabel.oculta,
          probabilityContext: 'Seguimiento activo de embarazo.',
          isQuietNoPendingDay: true,
        );
      }
      // Embarazo sin FUM o con pérdida archivada: nunca mostrar retraso ni
      // sugerir prueba de embarazo.
      return DayCycleStatus(
        dateIso: dateIso,
        kind: CycleDayKind.calmFollicular,
        cycleDayNumber: null,
        primaryTitle: input.pregnancy?.stage == 'perdida_archivada'
            ? 'Seguimiento en pausa'
            : 'Configura tu seguimiento',
        subtitle: input.pregnancy?.stage == 'perdida_archivada'
            ? 'Episodio archivado de forma privada. Puedes retomar tu registro cuando lo decidas.'
            : 'Agrega tu fecha de última menstruación en Ajustes para calcular tus semanas.',
        probabilityLabel: PregnancyProbabilityLabel.oculta,
        probabilityContext: 'Sin cálculo de fertilidad mientras el seguimiento esté en pausa.',
        isQuietNoPendingDay: true,
      );
    }

    // B. Modo Posparto activo: respeta periodos confirmados de retorno (>= refDate)
    // y evita caer a retraso en fechas previas al parto.
    if (input.goalMode == UserGoalMode.posparto) {
      final refDate = input.pregnancy?.stageEndDateIso ??
          input.pregnancy?.lmpDateIso ??
          input.todayIso;
      // Si ya regresó un periodo confirmado tras el parto, mostrarlo.
      for (final p in sortedPeriods) {
        if (LocalDateUtil.compare(p.startDateIso, refDate) < 0) continue;
        final end = p.endDateIso ??
            (LocalDateUtil.compare(dateIso, input.todayIso) <= 0
                ? input.todayIso
                : LocalDateUtil.addDays(p.startDateIso, estimatedPeriodLength - 1));
        if (LocalDateUtil.isBetweenInclusive(dateIso, p.startDateIso, end) &&
            LocalDateUtil.compare(dateIso, input.todayIso) <= 0) {
          final periodDay = LocalDateUtil.daysBetween(p.startDateIso, dateIso) + 1;
          return DayCycleStatus(
            dateIso: dateIso,
            kind: CycleDayKind.confirmedPeriod,
            cycleDayNumber: periodDay,
            primaryTitle: 'Periodo: Día $periodDay',
            subtitle: 'Retorno de periodo confirmado en etapa posparto.',
            probabilityLabel: PregnancyProbabilityLabel.oculta,
            probabilityContext:
                'En posparto la ovulación puede ocurrir antes de regularizarse los ciclos.',
            isQuietNoPendingDay: false,
            protectionNote: _intimacyProtectionNoteForDate(dateIso, input),
          );
        }
      }
      if (LocalDateUtil.compare(dateIso, refDate) >= 0) {
        final daysPostpartum = LocalDateUtil.daysBetween(refDate, dateIso).clamp(0, 365);
        final weeks = (daysPostpartum ~/ 7) + 1;
        return DayCycleStatus(
          dateIso: dateIso,
          kind: CycleDayKind.postpartum,
          cycleDayNumber: daysPostpartum + 1,
          primaryTitle: 'Posparto · Semana $weeks',
          subtitle: input.pregnancy?.breastfeedingActive == true
              ? 'Recuperación y lactancia. Recuerda: la primera ovulación ocurre antes del primer periodo.'
              : 'Recuperación integral posparto.',
          probabilityLabel: PregnancyProbabilityLabel.oculta,
          probabilityContext: 'En posparto la ovulación puede regresar antes del primer sangrado.',
          isQuietNoPendingDay: false,
        );
      }
      return DayCycleStatus(
        dateIso: dateIso,
        kind: CycleDayKind.calmFollicular,
        cycleDayNumber: null,
        primaryTitle: 'Fecha anterior al posparto',
        subtitle: 'Historial previo al inicio de tu etapa posparto.',
        probabilityLabel: PregnancyProbabilityLabel.oculta,
        probabilityContext: 'Seguimiento en etapa posparto.',
        isQuietNoPendingDay: true,
      );
    }

    // C. Periodo confirmado por la usuaria (siempre prevalece sobre cualquier estimación)
    final maxOpenDays = min(14, max(estimatedPeriodLength + 4, 10));
    for (var i = 0; i < sortedPeriods.length; i++) {
      final p = sortedPeriods[i];
      final isLatest = i == sortedPeriods.length - 1;
      final String effectiveEnd;
      var isFutureOpenProjection = false;
      if (p.endDateIso != null) {
        effectiveEnd = p.endDateIso!;
      } else if (!isLatest) {
        // Un periodo antiguo sin fecha de cierre nunca debe extenderse hasta hoy ni pisar ciclos posteriores
        final fallbackEnd = LocalDateUtil.addDays(p.startDateIso, estimatedPeriodLength - 1);
        final dayBeforeNext = LocalDateUtil.addDays(sortedPeriods[i + 1].startDateIso, -1);
        effectiveEnd = LocalDateUtil.compare(fallbackEnd, dayBeforeNext) <= 0
            ? fallbackEnd
            : dayBeforeNext;
      } else {
        // Último periodo aún abierto: acotado a un tope clínico razonable para no bloquear retrasos
        final maxOpenEnd = LocalDateUtil.addDays(p.startDateIso, maxOpenDays - 1);
        if (LocalDateUtil.compare(dateIso, input.todayIso) <= 0) {
          effectiveEnd = LocalDateUtil.compare(input.todayIso, maxOpenEnd) <= 0
              ? input.todayIso
              : maxOpenEnd;
        } else {
          effectiveEnd = LocalDateUtil.addDays(p.startDateIso, estimatedPeriodLength - 1);
          isFutureOpenProjection = true;
        }
      }

      if (LocalDateUtil.isBetweenInclusive(dateIso, p.startDateIso, effectiveEnd)) {
        final periodDay = LocalDateUtil.daysBetween(p.startDateIso, dateIso) + 1;
        final prob = postHormonalActive
            ? PregnancyProbabilityLabel.oculta
            : _probabilityForMenstrualDay(
                goalMode: input.goalMode,
                estimatedCycleLength: estimatedCycleLength,
              );
        if (isFutureOpenProjection) {
          return DayCycleStatus(
            dateIso: dateIso,
            kind: CycleDayKind.estimatedPeriod,
            cycleDayNumber: periodDay,
            primaryTitle: 'Periodo estimado: Día $periodDay',
            subtitle: 'Proyección orientativa mientras tu periodo actual siga abierto.',
            probabilityLabel: prob,
            probabilityContext: input.goalMode.isHormonalSuppressed
                ? 'Sangrado por deprivación o manchado en curso.'
                : 'Proyección orientativa; confirma o cierra tu periodo según tu sangrado real.',
            isQuietNoPendingDay: false,
          );
        }
        return DayCycleStatus(
          dateIso: dateIso,
          kind: CycleDayKind.confirmedPeriod,
          cycleDayNumber: periodDay,
          primaryTitle: 'Periodo: Día $periodDay',
          subtitle: p.endDateIso == null
              ? 'Sangrado activo confirmado'
              : 'Periodo confirmado (${LocalDateUtil.formatDayMonthEs(p.startDateIso)})',
          probabilityLabel: prob,
          probabilityContext: input.goalMode.isHormonalSuppressed
              ? 'Sangrado por deprivación o manchado registrado.'
              : 'Probabilidad muy reducida, aunque en ciclos cortos la ventana fértil puede acercarse al final del sangrado.',
          isQuietNoPendingDay: false,
          protectionNote: _intimacyProtectionNoteForDate(dateIso, input),
        );
      }
    }

    // D. Modos anticonceptivos hormonales (ocultan ovulación, ventana fértil y probabilidad cíclica)
    if (input.goalMode.isHormonalSuppressed) {
      return _evaluateHormonalModeDay(dateIso: dateIso, input: input);
    }

    // E. Modo irregular / SOP (oculta ventana fértil por calendario; conserva síntomas y bio-señales)
    if (input.goalMode == UserGoalMode.irregularSop) {
      final cycleDay = _cycleDayFromLatestPeriod(sortedPeriods, dateIso);
      final bioSignal = _signalForDate(dateIso, input.biologicalSignals);
      final prevSignal =
          _signalForDate(LocalDateUtil.addDays(dateIso, -1), input.biologicalSignals);
      final hasFertileBio = (bioSignal != null &&
              (bioSignal.isFertileMucus || bioSignal.isPositiveLh)) ||
          (prevSignal != null && prevSignal.isPositiveLh);
      final quietTitle = cycleDay != null
          ? 'Día $cycleDay del ciclo · Sin pendientes'
          : 'Sin pendientes';
      return DayCycleStatus(
        dateIso: dateIso,
        kind: hasFertileBio ? CycleDayKind.fertileWindow : CycleDayKind.calmFollicular,
        cycleDayNumber: cycleDay,
        primaryTitle: hasFertileBio
            ? 'Señal biológica fértil registrada'
            : quietTitle,
        subtitle: hasFertileBio
            ? 'Flujo fértil o prueba LH positiva registrada en modo SOP.'
            : 'Modo SOP activo: ventana fértil por calendario oculta para evitar estimaciones engañosas.',
        probabilityLabel: hasFertileBio
            ? PregnancyProbabilityLabel.alta
            : PregnancyProbabilityLabel.oculta,
        probabilityContext:
            'En ciclos muy irregulares o SOP la fertilidad se orienta por moco cervical y pruebas LH, no por calendario.',
        isQuietNoPendingDay: !hasFertileBio,
        protectionNote: _intimacyProtectionNoteForDate(dateIso, input),
      );
    }

    // F. Si no hay ningún periodo registrado todavía
    if (sortedPeriods.isEmpty) {
      return DayCycleStatus(
        dateIso: dateIso,
        kind: CycleDayKind.calmFollicular,
        cycleDayNumber: null,
        // Sin datos de ciclo no se inventa probabilidad (UI-025): se invita a
        // configurar el ciclo en lugar de mostrar "probabilidad baja".
        primaryTitle: 'Configura tu ciclo',
        subtitle: 'Registra tu último periodo para activar las predicciones personalizadas.',
        probabilityLabel: PregnancyProbabilityLabel.oculta,
        probabilityContext:
            'Aún no hay periodos registrados: sin datos no es posible estimar fertilidad.',
        isQuietNoPendingDay: true,
      );
    }

    // G. Día previsto de inicio y retraso real (NUNCA inicia el periodo automáticamente)
    final latestStart = sortedPeriods.last.startDateIso;
    final nextProjected = projectedCycles.cast<ProjectedCycleWindow?>().firstWhere(
          (w) => w != null && !w.isConfirmedPeriod && w.cycleIndex == 1,
          orElse: () => null,
        );
    final expectedNextStart =
        nextProjected?.periodStartIso ?? LocalDateUtil.addDays(latestStart, estimatedCycleLength);
    final todayInDelay = LocalDateUtil.compare(input.todayIso, expectedNextStart) > 0;
    if (LocalDateUtil.compare(dateIso, input.todayIso) <= 0 &&
        LocalDateUtil.compare(dateIso, expectedNextStart) == 0) {
      final cycleDay = LocalDateUtil.daysBetween(latestStart, dateIso) + 1;
      final isToday = LocalDateUtil.compare(dateIso, input.todayIso) == 0;
      return DayCycleStatus(
        dateIso: dateIso,
        kind: CycleDayKind.estimatedPeriod,
        cycleDayNumber: cycleDay,
        primaryTitle: isToday ? 'Periodo previsto hoy' : 'Periodo previsto',
        subtitle: 'Fecha estimada de inicio. Confírmalo cuando inicie el flujo.',
        probabilityLabel: postHormonalActive
            ? PregnancyProbabilityLabel.oculta
            : PregnancyProbabilityLabel.muyBaja,
        probabilityContext: postHormonalActive
            ? 'Calibración post-hormonal activa: la ovulación puede ocurrir en cualquier momento.'
            : 'Fuera de ventana estimada; sin confirmación biológica de ovulación no equivale a un día seguro.',
        isQuietNoPendingDay: false,
        protectionNote: _intimacyProtectionNoteForDate(dateIso, input),
      );
    }
    if (LocalDateUtil.compare(dateIso, input.todayIso) <= 0 &&
        LocalDateUtil.compare(dateIso, expectedNextStart) > 0) {
      final delayDays = LocalDateUtil.daysBetween(expectedNextStart, dateIso);
      final cycleDay = LocalDateUtil.daysBetween(latestStart, dateIso) + 1;
      return DayCycleStatus(
        dateIso: dateIso,
        kind: CycleDayKind.delay,
        cycleDayNumber: cycleDay,
        delayDays: delayDays,
        primaryTitle: 'Día $delayDays de retraso',
        subtitle: delayDays <= 4
            ? 'Una variación de 1 a 4 días es habitual en el ciclo.'
            : 'Esperando confirmación real de tu periodo.',
        probabilityLabel: postHormonalActive
            ? PregnancyProbabilityLabel.oculta
            : PregnancyProbabilityLabel.muyBaja,
        probabilityContext: postHormonalActive
            ? 'Calibración post-hormonal activa: la ovulación puede ocurrir en cualquier momento.'
            : 'Fuera de ventana estimada; sin confirmación biológica de ovulación no equivale a un día seguro.',
        isQuietNoPendingDay: false,
        protectionNote: _intimacyProtectionNoteForDate(dateIso, input),
      );
    }

    // Si hoy estamos en retraso real, las fechas futuras NO proyectan ventanas
    // fértiles ni periodos de un ciclo que aún no se ha confirmado.
    if (todayInDelay && LocalDateUtil.compare(dateIso, input.todayIso) > 0) {
      final cycleDay = _cycleDayFromLatestPeriod(sortedPeriods, dateIso);
      return DayCycleStatus(
        dateIso: dateIso,
        kind: CycleDayKind.calmFollicular,
        cycleDayNumber: cycleDay,
        primaryTitle: 'Esperando confirmación de periodo',
        subtitle: 'Las próximas estimaciones se activarán cuando confirmes el inicio real.',
        probabilityLabel: PregnancyProbabilityLabel.oculta,
        probabilityContext:
            'Durante un retraso no se proyecta ventana fértil hasta confirmar un nuevo ciclo.',
        isQuietNoPendingDay: true,
      );
    }

    // H. Proyecciones futuras (máximo 3 meses) y ciclo actual
    final cycleDay = _cycleDayFromLatestPeriod(sortedPeriods, dateIso);

    for (final window in projectedCycles) {
      final monthsAhead =
          (LocalDateUtil.daysBetween(input.todayIso, dateIso) / 30.0).floor().clamp(0, 3);
      final windowCycleDay = window.isConfirmedPeriod
          ? cycleDay
          : (LocalDateUtil.daysBetween(window.periodStartIso, dateIso) + 1);

      // Periodo futuro estimado (solo fechas estrictamente posteriores a hoy)
      if (!window.isConfirmedPeriod &&
          LocalDateUtil.compare(dateIso, input.todayIso) > 0 &&
          LocalDateUtil.isBetweenInclusive(
              dateIso, window.periodStartIso, window.periodEndIso)) {
        final dayOfEstimated = LocalDateUtil.daysBetween(window.periodStartIso, dateIso) + 1;
        return DayCycleStatus(
          dateIso: dateIso,
          kind: CycleDayKind.estimatedPeriod,
          cycleDayNumber: dayOfEstimated,
          primaryTitle: 'Periodo estimado: Día $dayOfEstimated',
          subtitle: postHormonalActive
              ? 'Referencia flexible durante calibración post-hormonal'
              : 'Proyección orientativa del ciclo',
          probabilityLabel: postHormonalActive
              ? PregnancyProbabilityLabel.oculta
              : PregnancyProbabilityLabel.muyBaja,
          probabilityContext: postHormonalActive
              ? 'Calibración post-hormonal activa: la ovulación puede ocurrir en cualquier momento.'
              : 'Probabilidad muy reducida, aunque en ciclos cortos la ventana fértil puede acercarse al final del sangrado.',
          isQuietNoPendingDay: false,
          isProjectedMonthFaded: monthsAhead >= 2,
          projectionMonthOffset: monthsAhead,
        );
      }

      // Día estimado de ovulación (si no estamos en calibración post-hormonal)
      if (!postHormonalActive && window.ovulationIso != null && dateIso == window.ovulationIso) {
        return DayCycleStatus(
          dateIso: dateIso,
          kind: CycleDayKind.estimatedOvulation,
          cycleDayNumber: windowCycleDay,
          primaryTitle: 'Ovulación estimada',
          subtitle: 'Día pico de fertilidad del ciclo',
          probabilityLabel: PregnancyProbabilityLabel.maxima,
          probabilityContext:
              'Días pico de mayor probabilidad biológica de embarazo dentro del ciclo.',
          isQuietNoPendingDay: false,
          protectionNote: _intimacyProtectionNoteForDate(dateIso, input),
          projectionMonthOffset: monthsAhead,
        );
      }

      // Ventana fértil completa (5 días previos + ovulación + 1 día después, o ensanchada)
      if (!postHormonalActive &&
          window.fertileStartIso != null &&
          window.fertileEndIso != null &&
          LocalDateUtil.isBetweenInclusive(
              dateIso, window.fertileStartIso!, window.fertileEndIso!)) {
        final diffToOvu = window.ovulationIso != null
            ? LocalDateUtil.daysBetween(dateIso, window.ovulationIso!)
            : 0;
        final probInfo = _probabilityInsideFertileWindow(diffToOvu);
        return DayCycleStatus(
          dateIso: dateIso,
          kind: CycleDayKind.fertileWindow,
          cycleDayNumber: windowCycleDay,
          // La probabilidad se muestra una sola vez en la pill de fertilidad
          // estimada; el título no la duplica (UI-024).
          primaryTitle: 'Día fértil',
          subtitle: 'Ventana reproductiva estimada',
          probabilityLabel: probInfo.label,
          probabilityContext: probInfo.context,
          isQuietNoPendingDay: false,
          protectionNote: _intimacyProtectionNoteForDate(dateIso, input),
          projectionMonthOffset: monthsAhead,
        );
      }
    }

    // I. Días tranquilos fuera de menstruación y ventana fértil ("Sin pendientes hoy")
    ProjectedCycleWindow? matchingWindow;
    for (final w in projectedCycles) {
      if (LocalDateUtil.compare(dateIso, w.periodStartIso) >= 0) {
        matchingWindow = w;
      }
    }
    final resolvedCycleDay = (matchingWindow != null && !matchingWindow.isConfirmedPeriod)
        ? LocalDateUtil.daysBetween(matchingWindow.periodStartIso, dateIso) + 1
        : cycleDay;
    final isAfterCycleOvulation = matchingWindow?.ovulationIso != null &&
        LocalDateUtil.compare(dateIso, matchingWindow!.ovulationIso!) > 0;

    final probLabel = postHormonalActive
        ? PregnancyProbabilityLabel.oculta
        : (isAfterCycleOvulation
            ? PregnancyProbabilityLabel.muyBaja
            : PregnancyProbabilityLabel.baja);
    final probContext = postHormonalActive
        ? 'Durante la calibración post-hormonal la ovulación puede ocurrir en cualquier momento.'
        : (isAfterCycleOvulation
            ? 'Fuera de ventana estimada; sin confirmación biológica de ovulación no equivale a un día seguro.'
            : 'Fuera de la ventana fértil estimada, con margen de precaución ante posibles adelantos de ovulación.');

    return DayCycleStatus(
      dateIso: dateIso,
      kind: isAfterCycleOvulation ? CycleDayKind.calmLuteal : CycleDayKind.calmFollicular,
      cycleDayNumber: resolvedCycleDay,
      // El día del ciclo siempre acompaña al estado (UI-026); si la fecha es
      // anterior al primer periodo registrado, evita "Día null del ciclo".
      primaryTitle: resolvedCycleDay != null
          ? 'Día $resolvedCycleDay del ciclo · Sin pendientes hoy'
          : 'Sin registros previos',
      subtitle: postHormonalActive
          ? 'Calibración post-hormonal activa (primeros 3 ciclos).'
          : 'Sin eventos ni avisos pendientes · Un día sin pendientes no es un día seguro.',
      probabilityLabel: probLabel,
      probabilityContext: probContext,
      isQuietNoPendingDay: true,
      protectionNote: _intimacyProtectionNoteForDate(dateIso, input),
    );
  }

  DayCycleStatus _evaluateHormonalModeDay({
    required String dateIso,
    required CycleEngineInput input,
  }) {
    final rawConfig = input.contraceptive;
    final config = (rawConfig != null && rawConfig.active) ? rawConfig : null;
    if (input.goalMode == UserGoalMode.hormonalConPausa) {
      if (config == null) {
        return DayCycleStatus(
          dateIso: dateIso,
          kind: CycleDayKind.hormonalActive,
          cycleDayNumber: null,
          primaryTitle: 'Método hormonal con pausa',
          subtitle: 'Configura el día actual de tu blíster en Perfil para alinear tu semana de pausa.',
          probabilityLabel: PregnancyProbabilityLabel.oculta,
          probabilityContext: 'Anticonceptivo hormonal activo: etiquetas de fertilidad ocultas.',
          isQuietNoPendingDay: true,
          protectionNote: 'Protección heredada de tu método hormonal.',
        );
      }
      final offset = LocalDateUtil.daysBetween(config.startDateIso, dateIso);
      if (offset < 0) {
        return DayCycleStatus(
          dateIso: dateIso,
          kind: CycleDayKind.calmFollicular,
          cycleDayNumber: null,
          primaryTitle: 'Previo a tu método actual',
          subtitle: 'Fecha anterior al inicio configurado de tu método hormonal.',
          probabilityLabel: PregnancyProbabilityLabel.oculta,
          probabilityContext: 'Sin cálculo de blíster para fechas previas al inicio.',
          isQuietNoPendingDay: true,
        );
      }
      final totalPack = (config.activeDays + config.pauseDays).clamp(1, 365);
      final dayInPack = (offset % totalPack) + 1;
      final isPause = dayInPack > config.activeDays;
      return DayCycleStatus(
        dateIso: dateIso,
        kind: isPause ? CycleDayKind.hormonalPause : CycleDayKind.hormonalActive,
        cycleDayNumber: dayInPack,
        primaryTitle: isPause
            ? 'Semana de pausa · Día ${dayInPack - config.activeDays}'
            : 'Toma activa · Día $dayInPack de ${config.activeDays}',
        subtitle: isPause
            ? 'Posible sangrado por deprivación. Ovulación inhibida por tu método.'
            : 'Sigue tu recordatorio puntual de ${config.method.replaceAll('_', ' ')}.',
        probabilityLabel: PregnancyProbabilityLabel.oculta,
        probabilityContext: 'Anticonceptivo hormonal activo: etiquetas de fertilidad ocultas.',
        isQuietNoPendingDay: !isPause,
        protectionNote: 'Protección heredada de tu método hormonal.',
      );
    }

    if (input.goalMode == UserGoalMode.hormonalContinuo) {
      final isInjection = config != null && config.method.startsWith('inyeccion');
      final hours = config?.missedWindowHours ?? 3;
      return DayCycleStatus(
        dateIso: dateIso,
        kind: CycleDayKind.hormonalActive,
        cycleDayNumber: null,
        primaryTitle: 'Método continuo activo',
        subtitle: isInjection
            ? 'Aplicación periódica (${config.method.replaceAll('_', ' ')}). Registra manchados si aparecen.'
            : 'Tolerancia horaria de $hours h. Registra manchados si aparecen.',
        probabilityLabel: PregnancyProbabilityLabel.oculta,
        probabilityContext: 'Anticonceptivo hormonal continuo activo.',
        isQuietNoPendingDay: true,
        protectionNote: 'Protección heredada de tu método continuo.',
      );
    }

    // Dispositivo hormonal de larga duración (implante / DIU hormonal)
    final renewal = config?.renewalDateIso;
    final renewalExpired =
        renewal != null && LocalDateUtil.compare(dateIso, renewal) > 0;
    return DayCycleStatus(
      dateIso: dateIso,
      kind: CycleDayKind.hormonalActive,
      cycleDayNumber: null,
      primaryTitle: renewalExpired
          ? 'Renovación de dispositivo vencida'
          : 'Dispositivo de larga duración',
      subtitle: renewalExpired
          ? 'La fecha de renovación (${LocalDateUtil.formatShortEs(renewal)}) ya pasó. Consulta con tu médica y usa barrera mientras se confirma vigencia.'
          : (renewal != null
              ? 'Renovación prevista: ${LocalDateUtil.formatShortEs(renewal)}. Registra manchados o síntomas.'
              : 'Seguimiento de manchados irregulares y síntomas.'),
      probabilityLabel: PregnancyProbabilityLabel.oculta,
      probabilityContext: 'Anticonceptivo hormonal de larga duración activo.',
      isQuietNoPendingDay: !renewalExpired,
      protectionNote: renewalExpired
          ? 'Fecha de renovación vencida: verifica vigencia médica.'
          : 'Protección heredada de tu dispositivo hormonal.',
    );
  }

  List<int> _computeRawCycleLengths(List<ConfirmedPeriodRecord> sortedPeriods) {
    final lengths = <int>[];
    for (var i = 1; i < sortedPeriods.length; i++) {
      final prev = sortedPeriods[i - 1];
      final curr = sortedPeriods[i];
      if (prev.isAtypical || curr.isAtypical) continue;
      final diff = LocalDateUtil.daysBetween(prev.startDateIso, curr.startDateIso);
      if (diff >= minValidCycleLength && diff <= maxValidCycleLength) {
        lengths.add(diff);
      }
    }
    // Últimos 12 ciclos válidos
    if (lengths.length > 12) {
      return lengths.sublist(lengths.length - 12);
    }
    return lengths;
  }

  /// Filtra únicamente un valor extremo aislado (ej. un solo ciclo de 45 días tras una
  /// enfermedad entre ciclos estables). Si existen múltiples ciclos desviados, refleja
  /// variabilidad real sostenida y no se descartan.
  List<int> _filterStatisticalOutliers(List<int> lengths) {
    if (lengths.length < 4) return lengths;
    final sorted = [...lengths]..sort();
    final mid = sorted.length ~/ 2;
    final median = sorted.length.isOdd
        ? sorted[mid].toDouble()
        : (sorted[mid - 1] + sorted[mid]) / 2.0;

    final outlierIndices = <int>[];
    for (var i = 0; i < lengths.length; i++) {
      if ((lengths[i] - median).abs() > 8.0) {
        outlierIndices.add(i);
      }
    }

    // Solo filtrar si hay un único valor aislado extremo (<= 1 en ciclos recientes)
    // y el resto de ciclos son razonablemente consistentes (stdDev <= 4.0).
    if (outlierIndices.length == 1) {
      final withoutOutlier = <int>[];
      for (var i = 0; i < lengths.length; i++) {
        if (i != outlierIndices.first) withoutOutlier.add(lengths[i]);
      }
      if (_computeStdDev(withoutOutlier) <= 4.0) {
        return withoutOutlier;
      }
    }
    return lengths;
  }

  /// Media móvil exponencial ponderada (los últimos 3 ciclos pesan más que los antiguos).
  int _computeEwmaCycleLength(List<int> validLengths, {required int fallback}) {
    if (validLengths.isEmpty) return fallback;
    if (validLengths.length == 1) return validLengths.first.clamp(21, 45);

    const alpha = 0.42; // Da mayor peso a los 3 ciclos más recientes
    double ewma = validLengths.first.toDouble();
    for (var i = 1; i < validLengths.length; i++) {
      ewma = alpha * validLengths[i] + (1 - alpha) * ewma;
    }
    return ewma.round().clamp(21, 45);
  }

  int _computeAveragePeriodLength(
    List<ConfirmedPeriodRecord> sortedPeriods, {
    required int fallback,
  }) {
    final closedDurations = <int>[];
    for (final p in sortedPeriods) {
      if (p.endDateIso != null) {
        final d = LocalDateUtil.daysBetween(p.startDateIso, p.endDateIso!) + 1;
        if (d >= 1 && d <= 14) closedDurations.add(d);
      }
    }
    if (closedDurations.isEmpty) return fallback;
    final recent = closedDurations.length > 6
        ? closedDurations.sublist(closedDurations.length - 6)
        : closedDurations;
    final sum = recent.fold<int>(0, (a, b) => a + b);
    return (sum / recent.length).round().clamp(2, 10);
  }

  double _computeStdDev(List<int> values) {
    if (values.length < 2) return 0.0;
    final mean = values.fold<int>(0, (a, b) => a + b) / values.length;
    final variance =
        values.fold<double>(0.0, (acc, v) => acc + pow(v - mean, 2)) / values.length;
    return sqrt(variance);
  }

  bool _isPostHormonalCalibrationActive(
    String? exitDateIso,
    List<ConfirmedPeriodRecord> sortedPeriods,
    UserGoalMode goalMode,
  ) {
    if (exitDateIso == null || exitDateIso.isEmpty) return false;
    if (goalMode.isHormonalSuppressed ||
        goalMode == UserGoalMode.embarazo ||
        goalMode == UserGoalMode.posparto) {
      return false;
    }
    final naturalPeriodsAfterExit = sortedPeriods
        .where((p) => LocalDateUtil.compare(p.startDateIso, exitDateIso) >= 0)
        .length;
    return naturalPeriodsAfterExit < 3;
  }

  ({int days, bool personalized}) _computeLutealLength({
    required List<ConfirmedPeriodRecord> sortedPeriods,
    required List<BiologicalSignalRecord> signals,
    required int defaultLuteal,
  }) {
    if (sortedPeriods.length < 2 || signals.isEmpty) {
      return (days: defaultLuteal, personalized: false);
    }

    final observedLutealLengths = <int>[];
    for (var i = 0; i < sortedPeriods.length - 1; i++) {
      final cycleStart = sortedPeriods[i].startDateIso;
      final nextStart = sortedPeriods[i + 1].startDateIso;
      final lhPositives = signals
          .where((s) =>
              s.isPositiveLh &&
              LocalDateUtil.compare(s.dateIso, cycleStart) >= 0 &&
              LocalDateUtil.compare(s.dateIso, nextStart) < 0)
          .toList()
        ..sort((a, b) => LocalDateUtil.compare(a.dateIso, b.dateIso));

      if (lhPositives.isNotEmpty) {
        // La ovulación ocurre aprox. 1 día después del primer pico LH
        final estimatedOvu = LocalDateUtil.addDays(lhPositives.first.dateIso, 1);
        final luteal = LocalDateUtil.daysBetween(estimatedOvu, nextStart);
        if (luteal >= 10 && luteal <= 17) {
          observedLutealLengths.add(luteal);
        }
      }
    }

    if (observedLutealLengths.length < 2) {
      return (days: defaultLuteal, personalized: false);
    }
    final avg =
        (observedLutealLengths.fold<int>(0, (a, b) => a + b) / observedLutealLengths.length)
            .round()
            .clamp(10, 16);
    return (days: avg, personalized: true);
  }

  ConfidenceLevel _determineConfidence({
    required UserGoalMode goalMode,
    required double stdDev,
    required int validCount,
    required bool hasAnyPeriod,
    required bool postHormonalActive,
  }) {
    if (goalMode.hidesFertilityAndOvulation || !hasAnyPeriod) {
      return ConfidenceLevel.noAplica;
    }
    if (postHormonalActive) return ConfidenceLevel.calibracionPostHormonal;
    if (stdDev > 7.0) return ConfidenceLevel.margenAmplio;
    if (validCount >= 3 && stdDev <= 3.0) return ConfidenceLevel.alta;
    return ConfidenceLevel.moderada;
  }

  /// Detecta ascenso sostenido de temperatura basal de 0.2 °C a 0.5 °C durante 3 mañanas seguidas
  /// dentro del rango fisiológico basal (35.0 °C a 37.8 °C, excluyendo fiebre o errores de captura).
  bool _detectSustainedBbtRise(List<BiologicalSignalRecord> cycleSignals) {
    final temps = cycleSignals
        .where((s) => s.basalTempC != null && s.basalTempC! >= 35.0 && s.basalTempC! <= 37.8)
        .toList()
      ..sort((a, b) => LocalDateUtil.compare(a.dateIso, b.dateIso));
    if (temps.length < 6) return false;

    const minRiseEpsilon = 0.2 - 1e-9;
    for (var i = 3; i <= temps.length - 3; i++) {
      // Exigir 3 mañanas consecutivas reales (sin huecos de varios días entre lecturas)
      final consecutive1 = LocalDateUtil.daysBetween(temps[i].dateIso, temps[i + 1].dateIso) == 1;
      final consecutive2 =
          LocalDateUtil.daysBetween(temps[i + 1].dateIso, temps[i + 2].dateIso) == 1;
      if (!consecutive1 || !consecutive2) continue;

      final baselineSlice = temps.sublist(max(0, i - 6), i);
      final baseline =
          baselineSlice.fold<double>(0.0, (acc, s) => acc + s.basalTempC!) /
              baselineSlice.length;
      final t1 = temps[i].basalTempC!;
      final t2 = temps[i + 1].basalTempC!;
      final t3 = temps[i + 2].basalTempC!;
      if ((t1 - baseline) >= minRiseEpsilon &&
          (t2 - baseline) >= minRiseEpsilon &&
          (t3 - baseline) >= minRiseEpsilon) {
        return true;
      }
    }
    return false;
  }

  List<ProjectedCycleWindow> _buildProjections({
    required CycleEngineInput input,
    required List<ConfirmedPeriodRecord> sortedPeriods,
    required int estimatedCycleLength,
    required int estimatedPeriodLength,
    required int effectiveLuteal,
    required double stdDev,
    required List<BiologicalSignalRecord> currentCycleSignals,
    required bool postHormonalActive,
  }) {
    if (sortedPeriods.isEmpty) return const [];

    final maxHorizonIso =
        LocalDateUtil.addDays(input.todayIso, AppConfig.maxProjectionMonths * 31);
    final hideFertility = input.goalMode.hidesFertilityAndOvulation || postHormonalActive;
    final extraMargin = stdDev > 7.0 ? 2 : 0; // Ensancha ventana cuando variabilidad > 7 días

    final results = <ProjectedCycleWindow>[];
    final latest = sortedPeriods.last;

    // Ciclo 0 (ciclo actual)
    var baseStart = latest.startDateIso;
    var ovuDayIndex = (estimatedCycleLength - effectiveLuteal).clamp(8, estimatedCycleLength - 8);
    var currentOvuIso = LocalDateUtil.addDays(baseStart, ovuDayIndex - 1);
    var currentFertileStart = LocalDateUtil.addDays(currentOvuIso, -(5 + extraMargin));
    var currentFertileEnd = LocalDateUtil.addDays(currentOvuIso, 1 + extraMargin);

    // Corrección prudente por señales biológicas reales (NUNCA cierra prematuramente la ventana)
    if (!hideFertility) {
      for (final signal in currentCycleSignals) {
        if (signal.isFertileMucus || signal.isPositiveLh) {
          if (LocalDateUtil.compare(signal.dateIso, currentFertileStart) < 0) {
            currentFertileStart = signal.dateIso;
          }
          final bioEnd = LocalDateUtil.addDays(signal.dateIso, signal.isPositiveLh ? 2 : 1);
          if (LocalDateUtil.compare(bioEnd, currentFertileEnd) > 0) {
            currentFertileEnd = bioEnd;
          }
          if (signal.isPositiveLh) {
            currentOvuIso = LocalDateUtil.addDays(signal.dateIso, 1);
          }
        }
      }
    }

    results.add(
      ProjectedCycleWindow(
        cycleIndex: 0,
        periodStartIso: latest.startDateIso,
        periodEndIso: latest.endDateIso ??
            LocalDateUtil.addDays(latest.startDateIso, estimatedPeriodLength - 1),
        ovulationIso: hideFertility ? null : currentOvuIso,
        fertileStartIso: hideFertility ? null : currentFertileStart,
        fertileEndIso: hideFertility ? null : currentFertileEnd,
        isConfirmedPeriod: true,
      ),
    );

    // Próximos ciclos hasta máximo 3 meses hacia adelante
    var nextStart = LocalDateUtil.addDays(currentOvuIso, effectiveLuteal);
    // Si no hubo LH positivo (o la fertilidad está oculta), alinear estrictamente a latestStart + estimatedCycleLength
    final hasPositiveLh = currentCycleSignals.any((s) => s.isPositiveLh);
    if (!hasPositiveLh || hideFertility) {
      nextStart = LocalDateUtil.addDays(baseStart, estimatedCycleLength);
    }

    for (var i = 1; i <= 4; i++) {
      if (LocalDateUtil.compare(nextStart, maxHorizonIso) > 0) break;
      final endIso = LocalDateUtil.addDays(nextStart, estimatedPeriodLength - 1);
      final ovuIso = LocalDateUtil.addDays(nextStart, ovuDayIndex - 1);
      final fStart = LocalDateUtil.addDays(ovuIso, -(5 + extraMargin));
      final fEnd = LocalDateUtil.addDays(ovuIso, 1 + extraMargin);

      results.add(
        ProjectedCycleWindow(
          cycleIndex: i,
          periodStartIso: nextStart,
          periodEndIso: endIso,
          ovulationIso: hideFertility ? null : ovuIso,
          fertileStartIso: hideFertility ? null : fStart,
          fertileEndIso: hideFertility ? null : fEnd,
          isConfirmedPeriod: false,
        ),
      );
      nextStart = LocalDateUtil.addDays(nextStart, estimatedCycleLength);
    }

    return results;
  }

  bool _wasFertileWindowExtended({
    required CycleEngineInput input,
    required List<BiologicalSignalRecord> currentCycleSignals,
    required ProjectedCycleWindow? currentCycleWindow,
    required bool postHormonalActive,
  }) {
    if (input.goalMode.hidesFertilityAndOvulation ||
        postHormonalActive ||
        currentCycleWindow == null) {
      return false;
    }
    return currentCycleSignals.any((s) => s.isFertileMucus || s.isPositiveLh);
  }

  String? _buildDelayGuidance({
    required DayCycleStatus todayStatus,
    required CycleEngineInput input,
    required List<ProjectedCycleWindow> projectedCycles,
  }) {
    if (todayStatus.kind != CycleDayKind.delay) return null;
    final delay = todayStatus.delayDays;
    if (delay <= 4) {
      return 'Una variación de 1 a 4 días entra dentro de la normalidad fisiológica.';
    }

    // Verificar si hubo relación sin protección (o coito interrumpido) en ventana fértil previa
    // o durante el ciclo actual si no hay ventana estimada (calibración post-hormonal).
    final currentWindow = projectedCycles.isNotEmpty ? projectedCycles.first : null;
    final hadRiskyIntimacy = currentWindow != null &&
        input.intimacyEvents.any((e) {
          final isRisky = e.protectionType == 'sin_proteccion' ||
              e.protectionType == 'coito_interrumpido';
          if (!isRisky) return false;
          if (currentWindow.fertileStartIso != null && currentWindow.fertileEndIso != null) {
            return LocalDateUtil.isBetweenInclusive(
              e.dateIso,
              currentWindow.fertileStartIso!,
              currentWindow.fertileEndIso!,
            );
          }
          return LocalDateUtil.compare(e.dateIso, currentWindow.periodStartIso) >= 0 &&
              LocalDateUtil.compare(e.dateIso, input.todayIso) <= 0;
        });

    if (delay >= 5 && hadRiskyIntimacy && input.goalMode != UserGoalMode.diuCobre) {
      return 'Llevas $delay días de retraso y registraste intimidad sin método de barrera en tu ventana fértil. Puedes considerar una prueba de embarazo casera para salir de dudas con tranquilidad.';
    }
    if (delay >= 10) {
      return 'Llevas $delay días de retraso. Si existe cualquier posibilidad de embarazo, considera realizar una prueba casera; también puede relacionarse con ovulación tardía por estrés, viajes, cambios de peso o factores tiroideos. Si se prolonga, coméntalo en consulta médica.';
    }
    return 'Llevas $delay días de retraso. Lúa mantendrá abierta la espera hasta que confirmes el inicio real de tu periodo.';
  }

  ({bool show, String? reason}) _evaluateEmergencyContraception({
    required CycleEngineInput input,
    required List<ProjectedCycleWindow> projectedCycles,
    required bool postHormonalActive,
  }) {
    // Nunca mostrar si busca embarazo, está embarazada, posparto o usa DIU de cobre vigente
    if (input.goalMode == UserGoalMode.fertilidad ||
        input.goalMode == UserGoalMode.embarazo ||
        input.goalMode == UserGoalMode.posparto ||
        input.goalMode == UserGoalMode.diuCobre) {
      return (show: false, reason: null);
    }

    // Revisar últimos 5 días (ventana habitual de consulta para anticoncepción de emergencia)
    final fiveDaysAgo = LocalDateUtil.addDays(input.todayIso, -5);
    final recentEvents = input.intimacyEvents.where(
      (e) =>
          LocalDateUtil.compare(e.dateIso, fiveDaysAgo) >= 0 &&
          LocalDateUtil.compare(e.dateIso, input.todayIso) <= 0,
    );

    for (final e in recentEvents) {
      if (e.missedContraceptive) {
        return (
          show: true,
          reason:
              'Registraste un olvido reciente de tu método anticonceptivo. Si te preocupa un embarazo no planeado, consulta en farmacia o con tu médico sobre las ventanas habituales de anticoncepción de emergencia (habitualmente hasta 72 h o 120 h según el método).',
        );
      }

      if (!input.goalMode.isHormonalSuppressed &&
          (e.protectionType == 'sin_proteccion' ||
              e.protectionType == 'coito_interrumpido')) {
        if (postHormonalActive) {
          return (
            show: true,
            reason:
                'Registraste intimidad sin barrera durante tu calibración post-hormonal, cuando la ovulación puede ocurrir en cualquier momento. Si no buscas embarazo, consulta con un profesional de la salud o en farmacia sobre opciones de anticoncepción de emergencia.',
          );
        }
        if (input.goalMode == UserGoalMode.irregularSop) {
          final hasFertileBioNear = input.biologicalSignals.any(
            (s) =>
                (s.isFertileMucus || s.isPositiveLh) &&
                LocalDateUtil.daysBetween(s.dateIso, e.dateIso).abs() <= 2,
          );
          if (hasFertileBioNear) {
            return (
              show: true,
              reason:
                  'Registraste intimidad sin barrera junto con una señal biológica fértil reciente. Si no buscas embarazo, consulta con un profesional de la salud o en farmacia sobre opciones de anticoncepción de emergencia.',
            );
          }
        }
        for (final w in projectedCycles) {
          if (w.fertileStartIso != null &&
              w.fertileEndIso != null &&
              LocalDateUtil.isBetweenInclusive(
                  e.dateIso, w.fertileStartIso!, w.fertileEndIso!)) {
            return (
              show: true,
              reason:
                  'Registraste intimidad sin barrera dentro de tu ventana fértil estimada. Si no buscas embarazo, puedes consultar con un profesional de la salud o en farmacia sobre opciones de anticoncepción de emergencia dentro de los primeros días.',
            );
          }
        }
      }
    }

    return (show: false, reason: null);
  }

  PregnancyProbabilityLabel _probabilityForMenstrualDay({
    required UserGoalMode goalMode,
    required int estimatedCycleLength,
  }) {
    if (goalMode.isHormonalSuppressed) return PregnancyProbabilityLabel.oculta;
    return estimatedCycleLength < 25
        ? PregnancyProbabilityLabel.baja
        : PregnancyProbabilityLabel.muyBaja;
  }

  ({PregnancyProbabilityLabel label, String context}) _probabilityInsideFertileWindow(
    int daysBeforeOvulation,
  ) {
    if (daysBeforeOvulation >= 4) {
      return (
        label: PregnancyProbabilityLabel.moderada,
        context:
            'Inicio estimado de la ventana fértil por la supervivencia de espermatozoides en moco cervical fértil.',
      );
    }
    if (daysBeforeOvulation == 3) {
      return (
        label: PregnancyProbabilityLabel.alta,
        context: 'Entorno cervical favorable para la concepción.',
      );
    }
    if (daysBeforeOvulation >= 0 && daysBeforeOvulation <= 2) {
      return (
        label: PregnancyProbabilityLabel.maxima,
        context: 'Días pico de mayor probabilidad biológica de embarazo dentro del ciclo.',
      );
    }
    // 1 día después de la ovulación
    return (
      label: PregnancyProbabilityLabel.moderada,
      context: 'Últimas horas de viabilidad del óvulo y cierre gradual de la ventana fértil.',
    );
  }

  String? _intimacyProtectionNoteForDate(String dateIso, CycleEngineInput input) {
    final matching = input.intimacyEvents.where((e) => e.dateIso == dateIso).toList();
    if (matching.isEmpty) {
      if (input.goalMode == UserGoalMode.diuCobre) {
        return 'Protección heredada de tu DIU de cobre vigente.';
      }
      return null;
    }
    final latest = matching.last;
    switch (latest.protectionType) {
      case 'barrera':
        return 'Relación protegida (método de barrera).';
      case 'coito_interrumpido':
        return 'Protección limitada (coito interrumpido).';
      case 'heredada_perfil':
        return 'Protección heredada del método configurado en tu perfil.';
      default:
        return 'Registrada sin protección.';
    }
  }

  int? _cycleDayFromLatestPeriod(
    List<ConfirmedPeriodRecord> sortedPeriods,
    String dateIso,
  ) {
    if (sortedPeriods.isEmpty) return null;
    ConfirmedPeriodRecord? active;
    for (final p in sortedPeriods) {
      if (LocalDateUtil.compare(p.startDateIso, dateIso) <= 0) {
        active = p;
      } else {
        break;
      }
    }
    if (active == null) return null;
    return LocalDateUtil.daysBetween(active.startDateIso, dateIso) + 1;
  }

  BiologicalSignalRecord? _signalForDate(
    String dateIso,
    List<BiologicalSignalRecord> signals,
  ) {
    for (final s in signals) {
      if (s.dateIso == dateIso) return s;
    }
    return null;
  }
}
