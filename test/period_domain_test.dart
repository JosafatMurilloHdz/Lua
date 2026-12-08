import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/core/constants/app_config.dart';
import 'package:lua_ciclo/core/database/app_database.dart';
import 'package:lua_ciclo/core/database/database_provider.dart';
import 'package:lua_ciclo/features/cloud_sync/backup_payload_service.dart';

/// Pruebas del dominio de periodos (PLAN.md Fase 6): reconciliación de
/// onboarding con historial real (nunca reenvía a una usuaria con datos) y
/// edición de fechas de periodos confirmados (acotada a hoy).
void main() {
  late AppDatabase db;
  late PeriodDomainService domain;

  setUp(() async {
    db = AppDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        // Recomendado por drift para no dejar streams abiertos tras cada test.
        closeStreamsSynchronously: true,
      ),
    );
    await db.ensureDefaultProfile();
    domain = PeriodDomainService(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('reconcileOnboardingWithExistingData', () {
    test(
      'marca el onboarding como completo cuando existe historial real '
      '(base restaurada de una versión anterior)',
      () async {
        final today = LocalDateUtil.todayIso();
        final id = await domain.startPeriod(
          startDateIso: LocalDateUtil.addDays(today, -30),
        );
        expect(id, greaterThan(0));

        final after = await db.reconcileOnboardingWithExistingData();
        expect(after.onboardingCompletado, isTrue);
      },
    );

    test(
      'sin datos reales no marca el onboarding: nunca inventa finalización',
      () async {
        final after = await db.reconcileOnboardingWithExistingData();
        expect(after.onboardingCompletado, isFalse);
      },
    );

    test(
      'es idempotente: con el onboarding ya completo devuelve el perfil tal cual',
      () async {
        final today = LocalDateUtil.todayIso();
        await domain.startPeriod(
          startDateIso: LocalDateUtil.addDays(today, -30),
        );
        final first = await db.reconcileOnboardingWithExistingData();
        expect(first.onboardingCompletado, isTrue);

        final second = await db.reconcileOnboardingWithExistingData();
        expect(second.onboardingCompletado, isTrue);
      },
    );
  });

  group('updatePeriodDates', () {
    test('acota el fin al día de hoy (nunca fechas futuras)', () async {
      final today = LocalDateUtil.todayIso();
      final start = LocalDateUtil.addDays(today, -20);
      final id = await domain.startPeriod(startDateIso: start);

      await domain.updatePeriodDates(
        periodId: id,
        startDateIso: start,
        endDateIso: LocalDateUtil.addDays(today, 5),
      );

      final row = await (db.select(db.periodosConfirmados)
            ..where((t) => t.idPeriodo.equals(id)))
          .getSingle();
      expect(row.fechaFin, today);
    });

    test('el inicio futuro se recorta a hoy y el fin null deja el periodo abierto', () async {
      final today = LocalDateUtil.todayIso();
      final start = LocalDateUtil.addDays(today, -20);
      final id = await domain.startPeriod(startDateIso: start);

      await domain.updatePeriodDates(
        periodId: id,
        startDateIso: LocalDateUtil.addDays(today, 3),
        endDateIso: null,
      );

      final row = await (db.select(db.periodosConfirmados)
            ..where((t) => t.idPeriodo.equals(id)))
          .getSingle();
      expect(row.fechaInicio, today);
      expect(row.fechaFin, isNull);
    });

    test('el fin nunca queda antes del inicio', () async {
      final today = LocalDateUtil.todayIso();
      final start = LocalDateUtil.addDays(today, -20);
      final id = await domain.startPeriod(startDateIso: start);

      await domain.updatePeriodDates(
        periodId: id,
        startDateIso: LocalDateUtil.addDays(today, -10),
        endDateIso: LocalDateUtil.addDays(today, -15),
      );

      final row = await (db.select(db.periodosConfirmados)
            ..where((t) => t.idPeriodo.equals(id)))
          .getSingle();
      final newStart = LocalDateUtil.addDays(today, -10);
      expect(row.fechaInicio, newStart);
      expect(row.fechaFin, newStart);
    });

    test('no altera otros periodos', () async {
      final today = LocalDateUtil.todayIso();
      final aStart = LocalDateUtil.addDays(today, -40);
      final aEnd = LocalDateUtil.addDays(today, -36);
      final a = await domain.startPeriod(startDateIso: aStart, endDateIso: aEnd);
      final b = await domain.startPeriod(
        startDateIso: LocalDateUtil.addDays(today, -10),
      );

      await domain.updatePeriodDates(
        periodId: b,
        startDateIso: LocalDateUtil.addDays(today, -10),
        endDateIso: today,
      );

      final rowA = await (db.select(db.periodosConfirmados)
            ..where((t) => t.idPeriodo.equals(a)))
          .getSingle();
      expect(rowA.fechaInicio, aStart);
      expect(rowA.fechaFin, aEnd, reason: 'el periodo A no se toca');

      final rowB = await (db.select(db.periodosConfirmados)
            ..where((t) => t.idPeriodo.equals(b)))
          .getSingle();
      expect(rowB.fechaFin, today);
    });
  });

  group('logDailyBleeding', () {
    test(
      'con startPeriodIfFlow crea el periodo; sin la bandera solo sincroniza '
      'el registro del día',
      () async {
        final today = LocalDateUtil.todayIso();
        await domain.logDailyBleeding(
          dateIso: today,
          intensity: 2,
          isSpotting: false,
          bleedingType: 'rojo_brillante',
          startPeriodIfFlow: true,
        );
        var periods = await db.select(db.periodosConfirmados).get();
        expect(periods, hasLength(1));
        expect(periods.first.fechaInicio, today);

        final other = LocalDateUtil.addDays(today, -20);
        await domain.logDailyBleeding(
          dateIso: other,
          intensity: 2,
          isSpotting: false,
          bleedingType: 'rojo_brillante',
          startPeriodIfFlow: false,
        );
        periods = await db.select(db.periodosConfirmados).get();
        expect(periods, hasLength(1), reason: 'sin la bandera no inicia periodo');

        // El registro diario quedó sincronizado para ambas fechas.
        final logs = await db.select(db.registrosDiarios).get();
        expect(
          logs.map((l) => l.fecha).toSet(),
          containsAll(<String>{today, other}),
        );
      },
    );

    test('spotting nunca inicia un periodo aunque la bandera venga activada', () async {
      final today = LocalDateUtil.todayIso();
      await domain.logDailyBleeding(
        dateIso: today,
        intensity: 1,
        isSpotting: true,
        bleedingType: 'rosado_spotting',
        startPeriodIfFlow: true,
      );
      final periods = await db.select(db.periodosConfirmados).get();
      expect(periods, isEmpty);
    });

    test('sangrado prolongado (día 12 de periodo abierto) no divide en un segundo periodo', () async {
      final today = LocalDateUtil.todayIso();
      final day1 = LocalDateUtil.addDays(today, -11);
      await domain.startPeriod(startDateIso: day1);

      await domain.logDailyBleeding(
        dateIso: today,
        intensity: 3,
        isSpotting: false,
        bleedingType: 'rojo_brillante',
        startPeriodIfFlow: true,
      );
      final periods = await db.select(db.periodosConfirmados).get();
      expect(periods, hasLength(1));
      expect(periods.first.fechaInicio, day1);
    });
  });

  group('BackupPayloadService — exportación e importación completa', () {
    test('export -> wipe -> import conserva periodos, síntomas y reconcilia onboarding', () async {
      final today = LocalDateUtil.todayIso();
      final start = LocalDateUtil.addDays(today, -4);
      await domain.startPeriod(startDateIso: start, endDateIso: today);
      await db.into(db.sintomasYAnomalias).insert(
            SintomasYAnomaliasCompanion.insert(
              fecha: today,
              codigoSintoma: 'colicos',
              categoria: 'fisico',
              intensidad1A10: const Value(6),
            ),
          );

      final backupSvc = BackupPayloadService(db);
      final exported = await backupSvc.exportLogicalPayload();
      expect(exported['app_schema_version'], 2);

      await db.wipeAllUserData();
      expect(await db.select(db.periodosConfirmados).get(), isEmpty);

      await backupSvc.importLogicalPayload(exported);
      final restoredPeriods = await db.select(db.periodosConfirmados).get();
      final restoredSymptoms = await db.select(db.sintomasYAnomalias).get();
      final restoredProfile = await db.ensureDefaultProfile();

      expect(restoredPeriods, hasLength(1));
      expect(restoredPeriods.first.fechaInicio, start);
      expect(restoredSymptoms, hasLength(1));
      expect(restoredSymptoms.first.codigoSintoma, 'colicos');
      expect(restoredProfile.onboardingCompletado, isTrue);
    });
  });
}
