import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/features/cycle_engine/cycle_engine.dart';
import 'package:lua_ciclo/features/cycle_engine/models/cycle_models.dart';

void main() {
  final engine = CycleEngine();

  List<ConfirmedPeriodRecord> buildPeriods(List<String> starts, {int duration = 5}) {
    return List.generate(starts.length, (i) {
      final s = starts[i];
      final d = DateTime.utc(
        int.parse(s.substring(0, 4)),
        int.parse(s.substring(5, 7)),
        int.parse(s.substring(8, 10)),
      ).add(Duration(days: duration - 1));
      final end =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      return ConfirmedPeriodRecord(id: i + 1, startDateIso: s, endDateIso: end);
    });
  }

  group('Motor clínico del ciclo menstrual — escenarios clínicos completos', () {
    test('1. Ciclo regular de 28 días: ovulación en día 14 y ventana fértil de 7 días (días 9-15)', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29', '2026-02-26', '2026-03-26']);
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-04-08', periods: periods),
      );
      expect(summary.estimatedCycleLength, 28);
      expect(summary.effectiveLutealLength, 14);
      expect(summary.confidence, ConfidenceLevel.alta);
      expect(summary.projectedCycles.first.ovulationIso, '2026-04-08'); // Día 14
      expect(summary.projectedCycles.first.fertileStartIso, '2026-04-03'); // 5 días antes
      expect(summary.projectedCycles.first.fertileEndIso, '2026-04-09'); // 24h después
      expect(summary.todayStatus.kind, CycleDayKind.estimatedOvulation);
      expect(summary.todayStatus.probabilityLabel, PregnancyProbabilityLabel.maxima);
    });

    test('2. Ciclo corto de 22 días: ovulación en día 8 (22 - 14)', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-23', '2026-02-14', '2026-03-08']);
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-03-15', periods: periods),
      );
      expect(summary.estimatedCycleLength, 22);
      expect(summary.projectedCycles.first.ovulationIso, '2026-03-15');
      expect(summary.todayStatus.kind, CycleDayKind.estimatedOvulation);
    });

    test('3. Ciclo largo de 34 días: ovulación en día 20 (34 - 14)', () {
      final periods = buildPeriods(['2025-11-01', '2025-12-05', '2026-01-08', '2026-02-11']);
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-03-02', periods: periods),
      );
      expect(summary.estimatedCycleLength, 34);
      expect(summary.projectedCycles.first.ovulationIso, '2026-03-02');
      expect(summary.todayStatus.kind, CycleDayKind.estimatedOvulation);
    });

    test('4. Media móvil ponderada da mayor peso a los ciclos más recientes', () {
      final periods = buildPeriods([
        '2025-07-01',
        '2025-07-29', // 28
        '2025-08-26', // 28
        '2025-09-23', // 28
        '2025-10-25', // 32
        '2025-11-26', // 32
        '2025-12-28', // 32
      ]);
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-01-05', periods: periods),
      );
      expect(summary.estimatedCycleLength, greaterThanOrEqualTo(31));
    });

    test('5. Filtro estadístico ignora un valor extremo aislado (ej. 45 días tras enfermedad)', () {
      final periods = buildPeriods([
        '2025-08-01',
        '2025-08-29', // 28
        '2025-09-26', // 28
        '2025-11-10', // 45 outlier
        '2025-12-08', // 28
        '2026-01-05', // 28
      ]);
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-01-12', periods: periods),
      );
      expect(summary.estimatedCycleLength, 28);
      expect(summary.validCycleLengths.contains(45), isFalse);
    });

    test('6. Variabilidad sostenida > 7 días ensancha ventana fértil y avisa margen amplio', () {
      final periods = buildPeriods([
        '2025-06-01',
        '2025-06-22', // 21
        '2025-07-30', // 38
        '2025-08-21', // 22
        '2025-09-29', // 39
        '2025-10-22', // 23
      ]);
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2025-10-26', periods: periods),
      );
      expect(summary.standardDeviationDays, greaterThan(7.0));
      expect(summary.confidence, ConfidenceLevel.margenAmplio);
      final w = summary.projectedCycles.first;
      // Ventana estándar son 7 días (diff = 6), ensanchada son 11 días (diff = 10)
      final span = DateTime.utc(
        int.parse(w.fertileEndIso!.substring(0, 4)),
        int.parse(w.fertileEndIso!.substring(5, 7)),
        int.parse(w.fertileEndIso!.substring(8, 10)),
      )
          .difference(
            DateTime.utc(
              int.parse(w.fertileStartIso!.substring(0, 4)),
              int.parse(w.fertileStartIso!.substring(5, 7)),
              int.parse(w.fertileStartIso!.substring(8, 10)),
            ),
          )
          .inDays;
      expect(span, greaterThan(6));
    });

    test('7. Adelanto repentino del periodo desplaza proyecciones futuras de inmediato', () {
      // Venía de ciclos de 28 días, pero se adelantó 4 días (24 días)
      final periods = buildPeriods(['2026-01-01', '2026-01-29', '2026-02-22']);
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-02-22', periods: periods),
      );
      expect(summary.todayStatus.kind, CycleDayKind.confirmedPeriod);
      expect(summary.todayStatus.primaryTitle, 'Periodo: Día 1');
      expect(summary.projectedCycles.length, greaterThanOrEqualTo(3));
      expect(summary.projectedCycles[1].periodStartIso.compareTo('2026-03-26'), lessThan(0));
    });

    test('8. Retraso nunca inicia el periodo automáticamente: muestra Día X de retraso', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      // Se esperaba el 2026-02-26: ese día es previsto (no retraso); el 2026-02-28 es Día 2 de retraso
      final expectedDay = engine.analyze(
        CycleEngineInput(todayIso: '2026-02-26', periods: periods),
      );
      expect(expectedDay.todayStatus.kind, CycleDayKind.estimatedPeriod);
      expect(expectedDay.todayStatus.delayDays, 0);

      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-02-28', periods: periods),
      );
      expect(summary.todayStatus.kind, CycleDayKind.delay);
      expect(summary.todayStatus.delayDays, 2);
      expect(summary.todayStatus.primaryTitle, 'Día 2 de retraso');
      expect(summary.daysUntilNextPeriod, isNull);
      expect(summary.delayGuidanceMessage, contains('1 a 4 días'));

      // En el calendario, el día anterior (2026-02-27) también figura como Día 1 de retraso
      final day1Calendar = engine.evaluateDateForInput(
        CycleEngineInput(todayIso: '2026-02-28', periods: periods),
        '2026-02-27',
      );
      expect(day1Calendar.kind, CycleDayKind.delay);
      expect(day1Calendar.delayDays, 1);
    });

    test('9. Retraso >= 5 días con relación sin protección en ventana fértil sugiere prueba casera', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      // Ovulación estimada ~2026-02-11, ventana fértil 02-06..02-12
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-03', // Día 6 de retraso
          periods: periods,
          intimacyEvents: const [
            IntimacySignalRecord(dateIso: '2026-02-10', protectionType: 'sin_proteccion'),
          ],
        ),
      );
      expect(summary.todayStatus.kind, CycleDayKind.delay);
      expect(summary.delayGuidanceMessage, contains('prueba de embarazo'));
    });

    test('10. Retraso >= 10 días sin riesgo de embarazo ofrece causas fisiológicas tranquilas', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-03-09', periods: periods),
      );
      expect(summary.todayStatus.kind, CycleDayKind.delay);
      expect(summary.todayStatus.delayDays, greaterThanOrEqualTo(10));
      expect(summary.delayGuidanceMessage, contains('estrés'));
    });

    test('11. Ciclo atípico / anovulatorio marcado no sesga el promedio histórico', () {
      final periods = [
        const ConfirmedPeriodRecord(id: 1, startDateIso: '2025-11-01', endDateIso: '2025-11-05'),
        const ConfirmedPeriodRecord(id: 2, startDateIso: '2025-11-29', endDateIso: '2025-12-03'),
        const ConfirmedPeriodRecord(
          id: 3,
          startDateIso: '2026-01-25',
          endDateIso: '2026-01-29',
          isAtypical: true,
        ),
        const ConfirmedPeriodRecord(id: 4, startDateIso: '2026-02-22', endDateIso: '2026-02-26'),
      ];
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-03-01', periods: periods),
      );
      expect(summary.estimatedCycleLength, 28);
    });

    test('12. Transición post-hormonal activa calibración de 3 ciclos sin predicciones rígidas', () {
      final periods = buildPeriods(['2026-02-01', '2026-03-05']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-15',
          periods: periods,
          hormonalExitDateIso: '2026-01-20',
        ),
      );
      expect(summary.postHormonalCalibrationActive, isTrue);
      expect(summary.confidence, ConfidenceLevel.calibracionPostHormonal);
      expect(summary.projectedCycles.first.ovulationIso, isNull);
    });

    test('13. Modo irregular / SOP oculta ventana fértil por calendario pero detecta señal LH/moco', () {
      final periods = buildPeriods(['2026-01-01', '2026-02-20']);
      final withoutBio = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-05',
          periods: periods,
          goalMode: UserGoalMode.irregularSop,
        ),
      );
      expect(withoutBio.projectedCycles.first.fertileStartIso, isNull);
      expect(withoutBio.todayStatus.probabilityLabel, PregnancyProbabilityLabel.oculta);

      final withBio = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-05',
          periods: periods,
          goalMode: UserGoalMode.irregularSop,
          biologicalSignals: const [
            BiologicalSignalRecord(dateIso: '2026-03-05', fluidCategory: 'clara_huevo'),
          ],
        ),
      );
      expect(withBio.todayStatus.kind, CycleDayKind.fertileWindow);
      expect(withBio.todayStatus.probabilityLabel, PregnancyProbabilityLabel.alta);
    });

    test('14. Anticonceptivo hormonal con pausa oculta ovulación y calcula toma activa vs pausa', () {
      final activeDay = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-10',
          periods: const [],
          goalMode: UserGoalMode.hormonalConPausa,
          contraceptive: const ContraceptiveSettingsInput(
            method: 'pastilla_combinada',
            startDateIso: '2026-03-01',
            activeDays: 21,
            pauseDays: 7,
          ),
        ),
      );
      expect(activeDay.todayStatus.kind, CycleDayKind.hormonalActive);
      expect(activeDay.todayStatus.probabilityLabel, PregnancyProbabilityLabel.oculta);

      final pauseDay = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-24', // Día 24 -> pausa
          periods: const [],
          goalMode: UserGoalMode.hormonalConPausa,
          contraceptive: const ContraceptiveSettingsInput(
            method: 'pastilla_combinada',
            startDateIso: '2026-03-01',
            activeDays: 21,
            pauseDays: 7,
          ),
        ),
      );
      expect(pauseDay.todayStatus.kind, CycleDayKind.hormonalPause);
    });

    test('15. Minipíldora (hormonal continuo) respeta ventana horaria estrecha y oculta fertilidad', () {
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-10',
          periods: const [],
          goalMode: UserGoalMode.hormonalContinuo,
          contraceptive: const ContraceptiveSettingsInput(
            method: 'minipildora',
            startDateIso: '2026-01-01',
            missedWindowHours: 3,
          ),
        ),
      );
      expect(summary.todayStatus.probabilityLabel, PregnancyProbabilityLabel.oculta);
      expect(summary.todayStatus.subtitle, contains('3 h'));
    });

    test('16. DIU de cobre conserva ovulación natural, hereda protección y oculta tarjeta de emergencia', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29', '2026-02-26']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-11', // Día 14 (ovulación)
          periods: periods,
          goalMode: UserGoalMode.diuCobre,
          intimacyEvents: const [
            IntimacySignalRecord(dateIso: '2026-03-11', protectionType: 'heredada_perfil'),
          ],
        ),
      );
      expect(summary.todayStatus.kind, CycleDayKind.estimatedOvulation);
      expect(summary.showEmergencyContraceptionCard, isFalse);
      expect(summary.todayStatus.protectionNote, contains('heredada'));
    });

    test('17. Flujo clara de huevo temprano abre/extiende ventana fértil sin cerrarla prematuramente', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29', '2026-02-26']);
      // Día 8 del ciclo (antes del día 9 estándar): clara de huevo
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-05',
          periods: periods,
          biologicalSignals: const [
            BiologicalSignalRecord(dateIso: '2026-03-05', fluidCategory: 'clara_huevo'),
          ],
        ),
      );
      expect(summary.fertileWindowExtendedByBioSignal, isTrue);
      expect(summary.projectedCycles.first.fertileStartIso, '2026-03-05');
      // No se cerró antes del día 15 original (2026-03-12)
      expect(summary.projectedCycles.first.fertileEndIso!.compareTo('2026-03-12'), greaterThanOrEqualTo(0));
    });

    test('18. Fase lútea se personaliza SOLO cuando hay registros de LH en al menos 2 ciclos', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29', '2026-02-26']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-05',
          periods: periods,
          biologicalSignals: const [
            // Ciclo 1: LH positivo día 16 -> ovulación día 17 -> lútea = 12 días
            BiologicalSignalRecord(dateIso: '2026-01-16', lhResult: 'positivo'),
            // Ciclo 2: LH positivo día 16 -> ovulación día 17 -> lútea = 12 días
            BiologicalSignalRecord(dateIso: '2026-02-13', lhResult: 'positivo'),
          ],
        ),
      );
      expect(summary.lutealPersonalizedByBioSignals, isTrue);
      expect(summary.effectiveLutealLength, 12);
    });

    test('19. Ascenso sostenido de temperatura basal (0.2-0.5 °C por 3 días) confirma probable ovulación', () {
      final periods = buildPeriods(['2026-03-01']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-18',
          periods: periods,
          biologicalSignals: const [
            BiologicalSignalRecord(dateIso: '2026-03-10', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-11', basalTempC: 36.25),
            BiologicalSignalRecord(dateIso: '2026-03-12', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-13', basalTempC: 36.22),
            BiologicalSignalRecord(dateIso: '2026-03-15', basalTempC: 36.55),
            BiologicalSignalRecord(dateIso: '2026-03-16', basalTempC: 36.60),
            BiologicalSignalRecord(dateIso: '2026-03-17', basalTempC: 36.58),
          ],
        ),
      );
      expect(summary.ovulationLikelyConfirmedByBbt, isTrue);
    });

    test('20. Cinco etiquetas cualitativas exactas y separación entre "Sin pendientes" y "día seguro"', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      final input = CycleEngineInput(todayIso: '2026-02-05', periods: periods);

      final periodDay = engine.evaluateDateForInput(input, '2026-01-30');
      expect(periodDay.probabilityLabel, PregnancyProbabilityLabel.muyBaja);

      final earlyFollicular = engine.evaluateDateForInput(input, '2026-02-04');
      expect(earlyFollicular.probabilityLabel, PregnancyProbabilityLabel.baja);
      expect(earlyFollicular.isQuietNoPendingDay, isTrue);
      expect(earlyFollicular.primaryTitle, 'Día 7 del ciclo · Sin pendientes hoy');
      expect(earlyFollicular.subtitle, contains('no es un día seguro'));

      final fertileMinus5 = engine.evaluateDateForInput(input, '2026-02-06');
      expect(fertileMinus5.probabilityLabel, PregnancyProbabilityLabel.moderada);

      final fertileMinus3 = engine.evaluateDateForInput(input, '2026-02-08');
      expect(fertileMinus3.probabilityLabel, PregnancyProbabilityLabel.alta);

      final fertileMinus1 = engine.evaluateDateForInput(input, '2026-02-10');
      expect(fertileMinus1.probabilityLabel, PregnancyProbabilityLabel.maxima);

      final fertilePlus1 = engine.evaluateDateForInput(input, '2026-02-12');
      expect(fertilePlus1.probabilityLabel, PregnancyProbabilityLabel.moderada);

      final lutealQuiet = engine.evaluateDateForInput(input, '2026-02-18');
      expect(lutealQuiet.probabilityLabel, PregnancyProbabilityLabel.muyBaja);
    });

    test('21. Tarjeta de anticoncepción de emergencia aparece por sexo sin barrera en ventana fértil o por olvido de pastilla', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      final risky = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-02-11',
          periods: periods,
          goalMode: UserGoalMode.ciclo,
          intimacyEvents: const [
            IntimacySignalRecord(dateIso: '2026-02-10', protectionType: 'sin_proteccion'),
          ],
        ),
      );
      expect(risky.showEmergencyContraceptionCard, isTrue);

      // Si busca embarazo, NO se muestra
      final ttc = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-02-11',
          periods: periods,
          goalMode: UserGoalMode.fertilidad,
          intimacyEvents: const [
            IntimacySignalRecord(dateIso: '2026-02-10', protectionType: 'sin_proteccion'),
          ],
        ),
      );
      expect(ttc.showEmergencyContraceptionCard, isFalse);

      // Olvido de pastilla en modo hormonal SÍ muestra tarjeta
      final missedPill = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-02-11',
          periods: const [],
          goalMode: UserGoalMode.hormonalConPausa,
          intimacyEvents: const [
            IntimacySignalRecord(
              dateIso: '2026-02-10',
              protectionType: 'heredada_perfil',
              missedContraceptive: true,
            ),
          ],
        ),
      );
      expect(missedPill.showEmergencyContraceptionCard, isTrue);
    });

    test('22. Coito interrumpido conserva etiqueta fértil y muestra nota de Protección limitada', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-02-11',
          periods: periods,
          intimacyEvents: const [
            IntimacySignalRecord(dateIso: '2026-02-11', protectionType: 'coito_interrumpido'),
          ],
        ),
      );
      expect(summary.todayStatus.probabilityLabel, PregnancyProbabilityLabel.maxima);
      expect(summary.todayStatus.protectionNote, contains('Protección limitada'));
    });

    test('23. Modo embarazo calcula semanas cumplidas desde FUM y pérdida archivada detiene tarjetas', () {
      // 2026-01-01 -> 2026-04-12 = 101 días = 14 semanas y 3 días
      final pregnant = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-04-12',
          periods: const [],
          goalMode: UserGoalMode.embarazo,
          pregnancy: const PregnancyInput(lmpDateIso: '2026-01-01', stage: 'gestacion'),
        ),
      );
      expect(pregnant.todayStatus.kind, CycleDayKind.pregnancy);
      expect(pregnant.todayStatus.pregnancyWeek, 14);
      expect(pregnant.todayStatus.pregnancyDayRemainder, 3);
      expect(pregnant.todayStatus.subtitle, '14 semanas y 3 días de gestación');

      // 10 días de gestación = 1 semana y 3 días (no 2 semanas)
      final early = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-01-11',
          periods: const [],
          goalMode: UserGoalMode.embarazo,
          pregnancy: const PregnancyInput(lmpDateIso: '2026-01-01', stage: 'gestacion'),
        ),
      );
      expect(early.todayStatus.pregnancyWeek, 1);
      expect(early.todayStatus.subtitle, '1 semana y 3 días de gestación');

      // Tope máximo 294 días = 42 semanas y 0 días (nunca Semana 43) con aviso postérmino
      final postTerm = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-10-25', // > 294 días desde 2026-01-01
          periods: const [],
          goalMode: UserGoalMode.embarazo,
          pregnancy: const PregnancyInput(lmpDateIso: '2026-01-01', stage: 'gestacion'),
        ),
      );
      expect(postTerm.todayStatus.pregnancyWeek, 42);
      expect(postTerm.todayStatus.subtitle, contains('postérmino'));

      // Pérdida gestacional archivada nunca muestra semana de gestación
      final archivedLoss = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-04-12',
          periods: const [],
          goalMode: UserGoalMode.embarazo,
          pregnancy: const PregnancyInput(lmpDateIso: '2026-01-01', stage: 'perdida_archivada'),
        ),
      );
      expect(archivedLoss.todayStatus.kind, isNot(CycleDayKind.pregnancy));
      expect(archivedLoss.todayStatus.pregnancyWeek, isNull);
    });

    test('24. Modo posparto recuerda que la primera ovulación ocurre antes del primer periodo', () {
      final postpartum = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-05-15',
          periods: const [],
          goalMode: UserGoalMode.posparto,
          pregnancy: const PregnancyInput(
            lmpDateIso: '2025-07-01',
            stage: 'posparto',
            stageEndDateIso: '2026-04-10',
            breastfeedingActive: true,
          ),
        ),
      );
      expect(postpartum.todayStatus.kind, CycleDayKind.postpartum);
      expect(postpartum.todayStatus.subtitle, contains('primera ovulación'));
    });

    test('25. Proyección futura nunca excede 3 meses hacia adelante', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      final summary = engine.analyze(
        CycleEngineInput(todayIso: '2026-02-05', periods: periods),
      );
      final farDate = '2026-07-01'; // ~5 meses después
      final farStatus = engine.evaluateDateForInput(
        CycleEngineInput(todayIso: '2026-02-05', periods: periods),
        farDate,
      );
      expect(farStatus.kind, isNot(CycleDayKind.estimatedPeriod));
      expect(summary.projectedCycles.length, lessThanOrEqualTo(5));
    });

    test('26. Periodo abierto más allá de la duración habitual activa sugerencia suave de cierre', () {
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-10',
          periods: const [
            ConfirmedPeriodRecord(id: 1, startDateIso: '2026-03-01', endDateIso: null),
          ],
          basePeriodLength: 5,
        ),
      );
      expect(summary.suggestCloseOpenPeriod, isTrue);
    });

    test('27. Dispositivo hormonal de larga duración (implante/DIU hormonal) muestra renovación y oculta fertilidad', () {
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-10',
          periods: const [],
          goalMode: UserGoalMode.hormonalLargaDuracion,
          contraceptive: const ContraceptiveSettingsInput(
            method: 'implante',
            startDateIso: '2024-03-10',
            renewalDateIso: '2027-03-10',
          ),
        ),
      );
      expect(summary.todayStatus.probabilityLabel, PregnancyProbabilityLabel.oculta);
      expect(summary.todayStatus.subtitle, contains('2027'));
    });

    test('28. Método de barrera (preservativo) muestra relación protegida sin inventar porcentajes', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-02-11',
          periods: periods,
          intimacyEvents: const [
            IntimacySignalRecord(dateIso: '2026-02-11', protectionType: 'barrera'),
          ],
        ),
      );
      expect(summary.todayStatus.protectionNote, contains('protegida'));
      expect(summary.showEmergencyContraceptionCard, isFalse);
    });

    test('29. Ciclo sin periodos registrados invita a configurar el ciclo sin inventar probabilidad', () {
      final summary = engine.analyze(
        const CycleEngineInput(todayIso: '2026-03-10', periods: []),
      );
      expect(summary.todayStatus.primaryTitle, 'Configura tu ciclo');
      expect(summary.todayStatus.isQuietNoPendingDay, isTrue);
      // UI-025: sin datos de ciclo no se muestra "probabilidad baja".
      expect(summary.todayStatus.probabilityLabel, PregnancyProbabilityLabel.oculta);
    });

    test('30. Calibración post-hormonal finaliza automáticamente al registrar 3 periodos naturales', () {
      final periods = buildPeriods(['2026-02-01', '2026-03-01', '2026-03-29']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-04-10',
          periods: periods,
          hormonalExitDateIso: '2026-01-20',
        ),
      );
      expect(summary.postHormonalCalibrationActive, isFalse);
      expect(summary.projectedCycles.first.ovulationIso, isNotNull);
    });

    test('31. Prueba LH positiva extiende ventana fértil y reajusta ovulación al día siguiente', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-02-15',
          periods: periods,
          biologicalSignals: const [
            BiologicalSignalRecord(dateIso: '2026-02-15', lhResult: 'positivo'),
          ],
        ),
      );
      expect(summary.fertileWindowExtendedByBioSignal, isTrue);
      expect(summary.projectedCycles.first.ovulationIso, '2026-02-16');
    });

    test('32. Manchado intermenstrual aislado (spotting) no altera los periodos confirmados', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-02-14',
          periods: periods,
          biologicalSignals: const [
            BiologicalSignalRecord(dateIso: '2026-02-14', isSpotting: true, bleedingIntensity: 1),
          ],
        ),
      );
      expect(summary.todayStatus.kind, isNot(CycleDayKind.confirmedPeriod));
      expect(summary.estimatedCycleLength, 28);
    });

    test('33. Periodo antiguo sin fecha de fin nunca pisa ciclos posteriores ni bloquea retrasos', () {
      final periods = const [
        ConfirmedPeriodRecord(id: 1, startDateIso: '2026-01-01', endDateIso: null),
        ConfirmedPeriodRecord(id: 2, startDateIso: '2026-01-29', endDateIso: '2026-02-02'),
      ];
      final midCycle = engine.analyze(
        CycleEngineInput(todayIso: '2026-02-11', periods: periods),
      );
      expect(midCycle.todayStatus.kind, CycleDayKind.estimatedOvulation);

      final delayed = engine.analyze(
        CycleEngineInput(todayIso: '2026-02-28', periods: periods),
      );
      expect(delayed.todayStatus.kind, CycleDayKind.delay);
      expect(delayed.todayStatus.delayDays, 2);
    });

    test('34. Periodo más reciente olvidado sin cerrar no impide detectar retraso al mes siguiente', () {
      final summary = engine.analyze(
        const CycleEngineInput(
          todayIso: '2026-03-02', // 32 días después del inicio (4 días tras esperado 2026-02-26)
          periods: [
            ConfirmedPeriodRecord(id: 1, startDateIso: '2026-01-01', endDateIso: '2026-01-05'),
            ConfirmedPeriodRecord(id: 2, startDateIso: '2026-01-29', endDateIso: null),
          ],
        ),
      );
      expect(summary.todayStatus.kind, CycleDayKind.delay);
      expect(summary.todayStatus.delayDays, 4);
    });

    test('35. BBT exige 3 mañanas consecutivas reales y no dispara con lecturas dispersas', () {
      final periods = buildPeriods(['2026-03-01']);
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-22',
          periods: periods,
          biologicalSignals: const [
            BiologicalSignalRecord(dateIso: '2026-03-10', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-11', basalTempC: 36.25),
            BiologicalSignalRecord(dateIso: '2026-03-12', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-15', basalTempC: 36.55),
            BiologicalSignalRecord(dateIso: '2026-03-18', basalTempC: 36.60),
            BiologicalSignalRecord(dateIso: '2026-03-21', basalTempC: 36.58),
          ],
        ),
      );
      expect(summary.ovulationLikelyConfirmedByBbt, isFalse);
    });

    test('36. Embarazo semana 0 (< 7 días) usa texto humano y fechas previas a FUM no muestran gestación', () {
      const input = CycleEngineInput(
        todayIso: '2026-03-04',
        periods: [],
        goalMode: UserGoalMode.embarazo,
        pregnancy: PregnancyInput(lmpDateIso: '2026-03-01', stage: 'gestacion'),
      );
      final summary = engine.analyze(input);
      expect(summary.todayStatus.primaryTitle, 'Inicio de embarazo (< 1 semana)');

      final beforeLmp = engine.evaluateDateForInput(input, '2026-02-20');
      expect(beforeLmp.kind, isNot(CycleDayKind.pregnancy));
    });

    test('37. BBT detecta ascenso exacto de +0.2 °C (IEEE-754) e ignora lecturas de fiebre (>= 37.9 °C)', () {
      final periods = buildPeriods(['2026-03-01']);
      final exactTwoTenths = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-18',
          periods: periods,
          biologicalSignals: const [
            BiologicalSignalRecord(dateIso: '2026-03-10', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-11', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-12', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-15', basalTempC: 36.4),
            BiologicalSignalRecord(dateIso: '2026-03-16', basalTempC: 36.4),
            BiologicalSignalRecord(dateIso: '2026-03-17', basalTempC: 36.4),
          ],
        ),
      );
      expect(exactTwoTenths.ovulationLikelyConfirmedByBbt, isTrue);

      final feverOnly = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-18',
          periods: periods,
          biologicalSignals: const [
            BiologicalSignalRecord(dateIso: '2026-03-10', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-11', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-12', basalTempC: 36.2),
            BiologicalSignalRecord(dateIso: '2026-03-15', basalTempC: 38.5),
            BiologicalSignalRecord(dateIso: '2026-03-16', basalTempC: 38.7),
            BiologicalSignalRecord(dateIso: '2026-03-17', basalTempC: 38.6),
          ],
        ),
      );
      expect(feverOnly.ovulationLikelyConfirmedByBbt, isFalse);
    });

    test('38. Hormonal con pausa sin configuración explícita no cae en Dispositivo de larga duración', () {
      final summary = engine.analyze(
        const CycleEngineInput(
          todayIso: '2026-03-10',
          periods: [],
          goalMode: UserGoalMode.hormonalConPausa,
          contraceptive: null,
        ),
      );
      expect(summary.todayStatus.primaryTitle, isNot(contains('larga duración')));
      expect(summary.todayStatus.kind, CycleDayKind.hormonalActive);
    });

    test('39. Pico de LH desplaza la ovulación y mantiene alineado el siguiente periodo esperado', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      // Ciclo esperado normal: 2026-01-29 + 28d = 2026-02-26.
      // LH positivo en día 18 (2026-02-15) -> ovulación 2026-02-16 -> siguiente periodo 2026-03-02.
      final summary = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-02-28',
          periods: periods,
          biologicalSignals: const [
            BiologicalSignalRecord(dateIso: '2026-02-15', lhResult: 'positivo'),
          ],
        ),
      );
      expect(summary.projectedCycles[1].periodStartIso, '2026-03-02');
      expect(summary.todayStatus.kind, isNot(CycleDayKind.delay));
      expect(summary.daysUntilNextPeriod, 2);
    });

    test('40. Sin periodos en SOP y fechas previas al primer periodo nunca muestran "Día null"', () {
      final sopEmpty = engine.analyze(
        const CycleEngineInput(
          todayIso: '2026-03-10',
          periods: [],
          goalMode: UserGoalMode.irregularSop,
        ),
      );
      expect(sopEmpty.todayStatus.primaryTitle, isNot(contains('null')));
      expect(sopEmpty.confidence, ConfidenceLevel.noAplica);

      final beforeFirst = engine.evaluateDateForInput(
        CycleEngineInput(
          todayIso: '2026-03-10',
          periods: buildPeriods(['2026-03-01']),
        ),
        '2026-02-15',
      );
      expect(beforeFirst.primaryTitle, isNot(contains('null')));
    });

    test('41. Durante un retraso activo las fechas futuras no proyectan ventana fértil fantasma', () {
      final periods = buildPeriods(['2026-01-01', '2026-01-29']);
      // Siguiente esperado: 2026-02-26. Hoy es 2026-03-05 (7 días de retraso).
      final input = CycleEngineInput(todayIso: '2026-03-05', periods: periods);
      final today = engine.analyze(input).todayStatus;
      expect(today.kind, CycleDayKind.delay);

      // 2026-03-10 habría sido ventana fértil si se hubiera asumido ciclo nuevo.
      final futureDuringDelay = engine.evaluateDateForInput(input, '2026-03-10');
      expect(futureDuringDelay.kind, isNot(CycleDayKind.fertileWindow));
      expect(futureDuringDelay.kind, isNot(CycleDayKind.estimatedOvulation));
      expect(futureDuringDelay.probabilityLabel, PregnancyProbabilityLabel.oculta);
    });

    test('42. Pérdida archivada con periodos previos no cae en retraso y posparto respeta retorno de periodo', () {
      final periods = buildPeriods(['2025-10-01', '2025-10-29']);
      final archived = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-10',
          periods: periods,
          goalMode: UserGoalMode.embarazo,
          pregnancy: const PregnancyInput(
            lmpDateIso: '2025-11-10',
            stage: 'perdida_archivada',
          ),
        ),
      );
      expect(archived.todayStatus.kind, isNot(CycleDayKind.delay));
      expect(archived.delayGuidanceMessage, isNull);
      expect(archived.todayStatus.probabilityLabel, PregnancyProbabilityLabel.oculta);

      final postpartumReturn = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-05-03',
          periods: buildPeriods(['2026-05-01']),
          goalMode: UserGoalMode.posparto,
          pregnancy: const PregnancyInput(
            lmpDateIso: '2025-06-01',
            stage: 'posparto',
            stageEndDateIso: '2026-03-01',
          ),
        ),
      );
      expect(postpartumReturn.todayStatus.kind, CycleDayKind.confirmedPeriod);
    });

    test('43. Calibración post-hormonal oculta probabilidad y periodo abierto en futuro es estimado', () {
      final periods = [
        const ConfirmedPeriodRecord(id: 1, startDateIso: '2026-03-01', endDateIso: null),
      ];
      final postHormonal = engine.analyze(
        CycleEngineInput(
          todayIso: '2026-03-12',
          periods: periods,
          hormonalExitDateIso: '2026-02-20',
        ),
      );
      expect(postHormonal.postHormonalCalibrationActive, isTrue);
      expect(postHormonal.todayStatus.probabilityLabel, PregnancyProbabilityLabel.oculta);

      final openFuture = engine.evaluateDateForInput(
        CycleEngineInput(todayIso: '2026-03-02', periods: periods),
        '2026-03-04',
      );
      expect(openFuture.kind, CycleDayKind.estimatedPeriod);
    });

    test('44. Embarazo respeta eddOverrideIso ajustada por ultrasonido', () {
      // FPP 2026-10-08 -> FUM efectiva 2026-01-01 (280 días antes).
      // Al 2026-04-12 = 101 días = 14 semanas y 3 días.
      final summary = engine.analyze(
        const CycleEngineInput(
          todayIso: '2026-04-12',
          periods: [],
          goalMode: UserGoalMode.embarazo,
          pregnancy: PregnancyInput(
            lmpDateIso: '2025-12-15',
            eddOverrideIso: '2026-10-08',
            stage: 'gestacion',
          ),
        ),
      );
      expect(summary.todayStatus.kind, CycleDayKind.pregnancy);
      expect(summary.todayStatus.pregnancyWeek, 14);
      expect(summary.todayStatus.pregnancyDayRemainder, 3);
    });
  });
}
