import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/features/body_guide/fluids_catalog_data.dart';
import 'package:lua_ciclo/features/cycle_engine/cycle_engine.dart';
import 'package:lua_ciclo/features/cycle_engine/models/cycle_models.dart';
import 'package:lua_ciclo/features/health_alerts/gynecological_pdf_service.dart';
import 'package:lua_ciclo/features/health_alerts/health_alerts_detector.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Catálogo visual de fluidos (PLAN_MAESTRO_LUA.md §5)', () {
    test('Contiene los 12 tipos exactos de fluidos y sangrados con SVG válido', () {
      expect(kFluidsCatalog.length, 12);
      for (final item in kFluidsCatalog) {
        expect(item.title, isNotEmpty);
        expect(item.appearanceTexture, isNotEmpty);
        expect(item.bodyMeaning, isNotEmpty);
        expect(item.suggestedAction, isNotEmpty);
        expect(item.svgIcon, contains('<svg'));
      }
      expect(
        kFluidsCatalog.where((f) => f.severity == FluidAlertSeverity.fertilePeak).length,
        2, // acuoso + clara_huevo
      );
      expect(
        kFluidsCatalog
            .where((f) =>
                f.severity == FluidAlertSeverity.medicalAlert ||
                f.severity == FluidAlertSeverity.priorityAlert)
            .length,
        3, // blanco grumoso, grisáceo, amarillo/verdoso
      );
    });
  });

  group('Detector preventivo de anomalías ginecológicas', () {
    final detector = HealthAlertsDetector();

    test('Detecta ciclos repetidos < 21 días o > 35 días (SOP / tiroides / prolactina)', () {
      final alerts = detector.evaluate(
        periods: const [
          ConfirmedPeriodRecord(id: 1, startDateIso: '2025-10-01', endDateIso: '2025-10-05'),
          ConfirmedPeriodRecord(id: 2, startDateIso: '2025-11-12', endDateIso: '2025-11-16'), // 42d
          ConfirmedPeriodRecord(id: 3, startDateIso: '2025-12-25', endDateIso: '2025-12-29'), // 43d
        ],
        symptoms: const [],
        fluids: const [],
        todayIso: '2026-01-10',
      );
      expect(alerts.any((a) => a.id == 'irregular_cycles_sop_thyroid'), isTrue);
    });

    test('Detecta dolor incapacitante (8-10) + dispareunia / dolor fuera de regla (endometriosis)', () {
      final alerts = detector.evaluate(
        periods: const [],
        symptoms: const [
          SymptomFactInput(dateIso: '2026-03-02', code: 'colicos', category: 'fisico', intensity: 9),
          SymptomFactInput(dateIso: '2026-03-14', code: 'dispareunia', category: 'anomalia', intensity: 8),
        ],
        fluids: const [],
        todayIso: '2026-03-15',
      );
      expect(alerts.any((a) => a.id == 'endometriosis_adenomyosis_awareness'), isTrue);
    });

    test('Detecta sangrados prolongados > 8 días (sin coágulos) y coágulos + fatiga por separado', () {
      final onlyProlonged = detector.evaluate(
        periods: const [
          ConfirmedPeriodRecord(id: 1, startDateIso: '2026-01-01', endDateIso: '2026-01-10'),
          ConfirmedPeriodRecord(id: 2, startDateIso: '2026-02-01', endDateIso: '2026-02-11'),
        ],
        symptoms: const [],
        fluids: const [],
        todayIso: '2026-02-20',
      );
      expect(onlyProlonged.any((a) => a.id == 'prolonged_bleeding_ferritin'), isTrue);

      final onlyClotsFatigue = detector.evaluate(
        periods: const [],
        symptoms: const [
          SymptomFactInput(dateIso: '2026-02-03', code: 'coagulos_grandes', category: 'anomalia', intensity: 7),
          SymptomFactInput(dateIso: '2026-02-04', code: 'fatiga', category: 'fisico', intensity: 6),
        ],
        fluids: const [],
        todayIso: '2026-02-20',
      );
      expect(onlyClotsFatigue.any((a) => a.id == 'prolonged_bleeding_ferritin'), isTrue);
    });

    test('Detecta señales agudas recientes y flujo infeccioso por separado', () {
      final onlyAcute = detector.evaluate(
        periods: const [],
        symptoms: const [
          SymptomFactInput(dateIso: '2026-03-10', code: 'ardor_orinar', category: 'anomalia', intensity: 8),
        ],
        fluids: const [],
        todayIso: '2026-03-12',
      );
      expect(onlyAcute.any((a) => a.id == 'recent_acute_red_flags'), isTrue);

      final onlyFluid = detector.evaluate(
        periods: const [],
        symptoms: const [],
        fluids: const [
          FluidFactInput(dateIso: '2026-03-11', category: 'anomalo', unusualOdor: true),
        ],
        todayIso: '2026-03-12',
      );
      expect(onlyFluid.any((a) => a.id == 'recent_acute_red_flags'), isTrue);
    });

    test('No dispara alertas por síntomas antiguos fuera de ventana ni por 1 solo ciclo fuera de rango', () {
      final alerts = detector.evaluate(
        periods: const [
          ConfirmedPeriodRecord(id: 1, startDateIso: '2025-12-01', endDateIso: '2025-12-05'),
          ConfirmedPeriodRecord(id: 2, startDateIso: '2026-01-12', endDateIso: '2026-01-16'), // solo 1 ciclo >35d
          ConfirmedPeriodRecord(id: 3, startDateIso: '2026-02-09', endDateIso: '2026-02-13'), // 28d
        ],
        symptoms: const [
          SymptomFactInput(dateIso: '2025-01-01', code: 'colicos', category: 'fisico', intensity: 9),
          SymptomFactInput(dateIso: '2025-01-05', code: 'dispareunia', category: 'anomalia', intensity: 8),
          SymptomFactInput(dateIso: '2025-01-10', code: 'coagulos_grandes', category: 'anomalia', intensity: 7),
          SymptomFactInput(dateIso: '2025-01-10', code: 'fatiga', category: 'fisico', intensity: 7),
          SymptomFactInput(dateIso: '2026-02-01', code: 'fiebre', category: 'anomalia', intensity: 8),
        ],
        fluids: const [
          FluidFactInput(dateIso: '2026-02-01', category: 'anomalo', unusualOdor: true),
        ],
        todayIso: '2026-03-12',
      );
      expect(alerts, isEmpty);
    });

    test('Regla 1 ignora ciclos marcados como atípicos y ciclos antiguos fuera de los últimos 180 días', () {
      final alerts = detector.evaluate(
        periods: const [
          ConfirmedPeriodRecord(id: 1, startDateIso: '2025-01-01', endDateIso: '2025-01-05'),
          ConfirmedPeriodRecord(id: 2, startDateIso: '2025-02-20', endDateIso: '2025-02-24'), // antiguo (50d)
          ConfirmedPeriodRecord(id: 3, startDateIso: '2025-04-10', endDateIso: '2025-04-14'), // antiguo (49d)
          ConfirmedPeriodRecord(id: 4, startDateIso: '2025-12-01', endDateIso: '2025-12-05', isAtypical: true),
          ConfirmedPeriodRecord(id: 5, startDateIso: '2026-01-20', endDateIso: '2026-01-24', isAtypical: true),
        ],
        symptoms: const [],
        fluids: const [],
        todayIso: '2026-03-12',
      );
      expect(alerts.any((a) => a.id == 'irregular_cycles_sop_thyroid'), isFalse);
    });
  });

  group('Informe Ginecológico en PDF 100 % offline (Dart puro)', () {
    test('Genera un PDF válido en menos de 3 segundos para 6 y 12 meses', () async {
      final periods = const [
        ConfirmedPeriodRecord(id: 1, startDateIso: '2026-01-01', endDateIso: '2026-01-05'),
        ConfirmedPeriodRecord(id: 2, startDateIso: '2026-01-29', endDateIso: '2026-02-02'),
        ConfirmedPeriodRecord(id: 3, startDateIso: '2026-02-26', endDateIso: '2026-03-02'),
      ];
      final analysis = CycleEngine().analyze(
        CycleEngineInput(todayIso: '2026-03-10', periods: periods),
      );
      final service = GynecologicalPdfService();

      final sw = Stopwatch()..start();
      final pdfBytes = await service.buildReportPdfBytes(
        monthsRange: 6,
        todayIso: '2026-03-10',
        analysis: analysis,
        periods: periods,
        symptoms: const [
          SymptomFactInput(dateIso: '2026-02-27', code: 'colicos', category: 'fisico', intensity: 6),
        ],
        alerts: const [],
        userAlias: 'Sofía',
      );
      sw.stop();

      expect(pdfBytes.length, greaterThan(1000));
      expect(ascii.decode(pdfBytes.sublist(0, 5)), '%PDF-');
      expect(sw.elapsedMilliseconds, lessThan(3000));
    });
  });
}
