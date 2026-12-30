import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/cycle_engine/cycle_engine.dart';
import '../../features/cycle_engine/models/cycle_models.dart';
import '../constants/app_config.dart';
import '../security/biometric_lock_service.dart';
import '../security/local_key_manager.dart';
import 'app_database.dart';

/// Mantiene la fecha local de hoy (`YYYY-MM-DD`) sincronizada automáticamente al cruzar
/// la medianoche o al reanudar la aplicación desde segundo plano.
class TodayIsoNotifier extends StateNotifier<String> {
  TodayIsoNotifier() : super(LocalDateUtil.todayIso()) {
    _scheduleMidnightTick();
  }

  Timer? _midnightTimer;

  void refreshNow() {
    final current = LocalDateUtil.todayIso();
    if (state != current) {
      state = current;
    }
    _scheduleMidnightTick();
  }

  void _scheduleMidnightTick() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 2);
    final delay = nextMidnight.difference(now);
    _midnightTimer = Timer(delay.isNegative ? const Duration(minutes: 1) : delay, refreshNow);
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    super.dispose();
  }
}

final todayIsoProvider = StateNotifierProvider<TodayIsoNotifier, String>((ref) {
  return TodayIsoNotifier();
});

/// Proveedor raíz de la base de datos cifrada (inyectado al arrancar en main.dart).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider debe sobreescribirse en ProviderScope.');
});

final localKeyManagerProvider = Provider<LocalKeyManager>((ref) => LocalKeyManager());

final biometricLockServiceProvider =
    Provider<BiometricLockService>((ref) => BiometricLockService());

final cycleEngineProvider = Provider<CycleEngine>((ref) => CycleEngine());

final periodDomainServiceProvider = Provider<PeriodDomainService>((ref) {
  return PeriodDomainService(ref.watch(appDatabaseProvider));
});

/// Stream del perfil actual de la usuaria (tolerante a transiciones de borrado/restauración).
final userProfileProvider = StreamProvider<PerfilUsuariaData?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.perfilUsuaria)
        ..orderBy([(t) => OrderingTerm.asc(t.id)])
        ..limit(1))
      .watchSingleOrNull();
});

final confirmedPeriodsProvider = StreamProvider<List<PeriodosConfirmado>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.periodosConfirmados)
        ..orderBy([(t) => OrderingTerm.asc(t.fechaInicio)]))
      .watch();
});

final dailyLogsProvider = StreamProvider<List<RegistrosDiario>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.registrosDiarios)..orderBy([(t) => OrderingTerm.desc(t.fecha)]))
      .watch();
});

final fluidsProvider = StreamProvider<List<FluidosRegistrado>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.fluidosRegistrados).watch();
});

final intimacyEventsProvider = StreamProvider<List<EventosIntimidadData>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.eventosIntimidad).watch();
});

final symptomsProvider = StreamProvider<List<SintomasYAnomalia>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.sintomasYAnomalias).watch();
});

final activePregnancyProvider = StreamProvider<SeguimientoEmbarazoData?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.seguimientoEmbarazo)
        ..where((t) => t.etapa.isNotValue('perdida_archivada'))
        ..orderBy([(t) => OrderingTerm.desc(t.idEmbarazo)])
        ..limit(1))
      .watchSingleOrNull();
});

final activeContraceptiveProvider = StreamProvider<ConfiguracionAnticonceptivoData?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.configuracionAnticonceptivo)
        ..where((t) => t.activo.equals(true))
        ..orderBy([(t) => OrderingTerm.desc(t.id)])
        ..limit(1))
      .watchSingleOrNull();
});

final remindersProvider = StreamProvider<List<RecordatoriosProgramado>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.recordatoriosProgramados).watch();
});

/// Estado del respaldo en Google Drive (UI-048): muestra en Perfil la fecha
/// del último respaldo exitoso sin exponer la cuenta.
final driveBackupStateProvider = StreamProvider<EstadoRespaldoNubeData?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.estadoRespaldoNube)
        ..where((t) => t.proveedor.equals('google_drive'))
        ..limit(1))
      .watchSingleOrNull();
});

/// Construye el estado de entrada del motor clínico en vivo a partir de hechos persistidos.
final cycleEngineInputProvider = Provider<CycleEngineInput>((ref) {
  final todayIso = ref.watch(todayIsoProvider);
  final profile = ref.watch(userProfileProvider).valueOrNull;
  final periods = ref.watch(confirmedPeriodsProvider).valueOrNull ?? const [];
  final dailyLogs = ref.watch(dailyLogsProvider).valueOrNull ?? const [];
  final fluids = ref.watch(fluidsProvider).valueOrNull ?? const [];
  final intimacy = ref.watch(intimacyEventsProvider).valueOrNull ?? const [];
  final pregnancy = ref.watch(activePregnancyProvider).valueOrNull;
  final contraceptive = ref.watch(activeContraceptiveProvider).valueOrNull;

  final fluidByDate = <String, FluidosRegistrado>{};
  for (final f in fluids) {
    fluidByDate[f.fecha] = f;
  }

  final logByDate = <String, RegistrosDiario>{};
  for (final d in dailyLogs) {
    logByDate[d.fecha] = d;
  }

  final allBioDates = {...fluidByDate.keys, ...logByDate.keys};
  final bioSignals = allBioDates.map((date) {
    final log = logByDate[date];
    final fluid = fluidByDate[date];
    return BiologicalSignalRecord(
      dateIso: date,
      fluidCategory: fluid?.categoriaFluido,
      lhResult: log?.testLhResultado,
      basalTempC: log?.temperaturaBasal,
      isSpotting: log?.esSpotting ?? false,
      bleedingIntensity: log?.intensidadSangrado ?? 0,
    );
  }).toList();

  return CycleEngineInput(
    todayIso: todayIso,
    goalMode: UserGoalMode.fromDb(profile?.modoObjetivo ?? 'ciclo'),
    baseCycleLength: profile?.duracionCicloBase ?? 28,
    basePeriodLength: profile?.duracionSangradoBase ?? 5,
    baseLutealLength: profile?.faseLuteaBase ?? 14,
    hormonalExitDateIso: profile?.fechaSalidaHormonal,
    periods: periods
        .map(
          (p) => ConfirmedPeriodRecord(
            id: p.idPeriodo,
            startDateIso: p.fechaInicio,
            endDateIso: p.fechaFin,
            isAtypical: p.esCicloAtipico,
          ),
        )
        .toList(),
    biologicalSignals: bioSignals,
    intimacyEvents: intimacy
        .map(
          (e) => IntimacySignalRecord(
            dateIso: e.fecha,
            protectionType: e.tipoProteccion,
            missedContraceptive: e.olvidoAnticonceptivo,
          ),
        )
        .toList(),
    contraceptive: contraceptive == null
        ? null
        : ContraceptiveSettingsInput(
            method: contraceptive.metodo,
            startDateIso: contraceptive.fechaInicio,
            activeDays: contraceptive.diasActivos,
            pauseDays: contraceptive.diasPausa,
            missedWindowHours: contraceptive.ventanaOlvidoHoras,
            renewalDateIso: contraceptive.fechaRenovacion,
            active: contraceptive.activo,
          ),
    pregnancy: pregnancy == null
        ? null
        : PregnancyInput(
            lmpDateIso: pregnancy.fumReferencia,
            stage: pregnancy.etapa,
            eddOverrideIso: pregnancy.fechaProbablePartoOverride,
            stageEndDateIso: pregnancy.fechaFinEtapa,
            breastfeedingActive: pregnancy.lactanciaActiva,
          ),
  );
});

/// Análisis clínico completo calculado al vuelo (nunca persistido en SQLite).
final cycleAnalysisProvider = Provider<CycleAnalysisSummary>((ref) {
  final engine = ref.watch(cycleEngineProvider);
  final input = ref.watch(cycleEngineInputProvider);
  return engine.analyze(input);
});

/// Servicio único de dominio que coordina `periodos_confirmados` y `registros_diarios`
/// garantizando una única fuente de verdad sin desincronizaciones.
class PeriodDomainService {
  PeriodDomainService(this._db);

  final AppDatabase _db;

  /// Inicia un nuevo periodo confirmado (cierra automáticamente cualquier periodo abierto anterior
  /// si la nueva fecha está separada por más de 10 días, manejando adelantos sin fricción).
  /// Nunca permite confirmar periodos en fechas futuras.
  Future<int> startPeriod({
    required String startDateIso,
    String? endDateIso,
    int bleedingIntensity = 2,
    String bleedingType = 'rojo_brillante',
    bool isAtypical = false,
  }) async {
    final todayIso = LocalDateUtil.todayIso();
    final safeStart = LocalDateUtil.compare(startDateIso, todayIso) > 0
        ? todayIso
        : startDateIso;
    String? safeEnd = endDateIso;
    if (safeEnd != null) {
      if (LocalDateUtil.compare(safeEnd, todayIso) > 0) {
        safeEnd = todayIso;
      }
      if (LocalDateUtil.compare(safeEnd, safeStart) < 0) {
        safeEnd = safeStart;
      }
    }

    final nowUtc = DateTime.now().toUtc().toIso8601String();
    return _db.transaction(() async {
      final existing = await (_db.select(_db.periodosConfirmados)
            ..orderBy([(t) => OrderingTerm.asc(t.fechaInicio)]))
          .get();

      for (final p in existing) {
        if (p.fechaInicio == safeStart) {
          await (_db.update(_db.periodosConfirmados)
                ..where((t) => t.idPeriodo.equals(p.idPeriodo)))
              .write(
            PeriodosConfirmadosCompanion(
              fechaFin: Value(safeEnd ?? p.fechaFin),
              esCicloAtipico: Value(isAtypical),
              actualizadoEn: Value(nowUtc),
            ),
          );
          await _syncDailyBleedingFact(
            dateIso: safeStart,
            intensity: bleedingIntensity,
            isSpotting: false,
            bleedingType: bleedingType,
          );
          return p.idPeriodo;
        }

        // Si había un periodo anterior abierto sin cerrar:
        if (p.fechaFin == null && LocalDateUtil.compare(p.fechaInicio, safeStart) < 0) {
          final gap = LocalDateUtil.daysBetween(p.fechaInicio, safeStart);
          if (gap <= 10) {
            // Mismo episodio menstrual (<= 10 días): evitar duplicar dos periodos abiertos
            await _syncDailyBleedingFact(
              dateIso: safeStart,
              intensity: bleedingIntensity,
              isSpotting: false,
              bleedingType: bleedingType,
            );
            return p.idPeriodo;
          }
          final autoEnd = LocalDateUtil.addDays(p.fechaInicio, 4);
          await (_db.update(_db.periodosConfirmados)
                ..where((t) => t.idPeriodo.equals(p.idPeriodo)))
              .write(
            PeriodosConfirmadosCompanion(
              fechaFin: Value(autoEnd),
              actualizadoEn: Value(nowUtc),
            ),
          );
        }
      }

      // Si se inserta un periodo histórico anterior a otro ya existente sin fechaFin, cerrarlo
      String? resolvedEnd = safeEnd;
      final nextLater = existing.cast<PeriodosConfirmado?>().firstWhere(
            (p) => p != null && LocalDateUtil.compare(p.fechaInicio, safeStart) > 0,
            orElse: () => null,
          );
      if (resolvedEnd == null && nextLater != null) {
        final defaultEnd = LocalDateUtil.addDays(safeStart, 4);
        final dayBeforeNext = LocalDateUtil.addDays(nextLater.fechaInicio, -1);
        resolvedEnd = LocalDateUtil.compare(defaultEnd, dayBeforeNext) <= 0
            ? defaultEnd
            : dayBeforeNext;
        if (LocalDateUtil.compare(resolvedEnd, safeStart) < 0) {
          resolvedEnd = safeStart;
        }
      }

      final newId = await _db.into(_db.periodosConfirmados).insert(
            PeriodosConfirmadosCompanion.insert(
              fechaInicio: safeStart,
              fechaFin: Value(resolvedEnd),
              esCicloAtipico: Value(isAtypical),
              actualizadoEn: nowUtc,
            ),
          );

      await _syncDailyBleedingFact(
        dateIso: safeStart,
        intensity: bleedingIntensity,
        isSpotting: false,
        bleedingType: bleedingType,
      );
      return newId;
    });
  }

  /// Cierra un periodo abierto en la fecha indicada (garantiza `fechaInicio <= endDateIso <= todayIso`).
  Future<void> endPeriod({
    required int periodId,
    required String endDateIso,
  }) async {
    final existing = await (_db.select(_db.periodosConfirmados)
          ..where((t) => t.idPeriodo.equals(periodId)))
        .getSingleOrNull();
    if (existing == null) return;
    final todayIso = LocalDateUtil.todayIso();
    var safeEnd = LocalDateUtil.compare(endDateIso, todayIso) > 0
        ? todayIso
        : endDateIso;
    if (LocalDateUtil.compare(safeEnd, existing.fechaInicio) < 0) {
      safeEnd = existing.fechaInicio;
    }
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await (_db.update(_db.periodosConfirmados)
          ..where((t) => t.idPeriodo.equals(periodId)))
        .write(
      PeriodosConfirmadosCompanion(
        fechaFin: Value(safeEnd),
        actualizadoEn: Value(nowUtc),
      ),
    );
  }

  /// Edita las fechas reales de un periodo confirmado (UI-044): ni el inicio
  /// ni el fin pueden ser futuros, el fin nunca puede ser anterior al inicio,
  /// y no se deja abierto un periodo histórico cuando ya existe uno posterior.
  Future<void> updatePeriodDates({
    required int periodId,
    required String startDateIso,
    String? endDateIso,
  }) async {
    final todayIso = LocalDateUtil.todayIso();
    final safeStart =
        LocalDateUtil.compare(startDateIso, todayIso) > 0 ? todayIso : startDateIso;
    String? safeEnd = endDateIso;
    if (safeEnd != null) {
      if (LocalDateUtil.compare(safeEnd, todayIso) > 0) {
        safeEnd = todayIso;
      }
      if (LocalDateUtil.compare(safeEnd, safeStart) < 0) {
        safeEnd = safeStart;
      }
    }
    // Si existe un periodo posterior, nunca dejar este periodo abierto ni
    // solapado sobre su fecha de inicio.
    final laterPeriods = await (_db.select(_db.periodosConfirmados)
          ..where((t) =>
              t.idPeriodo.isNotValue(periodId) &
              t.fechaInicio.isBiggerThanValue(safeStart))
          ..orderBy([(t) => OrderingTerm.asc(t.fechaInicio)])
          ..limit(1))
        .get();
    if (laterPeriods.isNotEmpty) {
      final dayBeforeNext = LocalDateUtil.addDays(laterPeriods.first.fechaInicio, -1);
      if (safeEnd == null || LocalDateUtil.compare(safeEnd, dayBeforeNext) > 0) {
        safeEnd = LocalDateUtil.compare(dayBeforeNext, safeStart) < 0
            ? safeStart
            : dayBeforeNext;
      }
    }

    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await (_db.update(_db.periodosConfirmados)
          ..where((t) => t.idPeriodo.equals(periodId)))
        .write(
      PeriodosConfirmadosCompanion(
        fechaInicio: Value(safeStart),
        fechaFin: Value(safeEnd),
        actualizadoEn: Value(nowUtc),
      ),
    );
  }

  /// Registra sangrado diario o manchado (spotting) respetando la separación clínica.
  Future<void> logDailyBleeding({
    required String dateIso,
    required int intensity, // 0 a 4
    required bool isSpotting,
    required String bleedingType,
    bool startPeriodIfFlow = false,
  }) async {
    final todayIso = LocalDateUtil.todayIso();
    final safeDate =
        LocalDateUtil.compare(dateIso, todayIso) > 0 ? todayIso : dateIso;
    await _db.transaction(() async {
      await _syncDailyBleedingFact(
        dateIso: safeDate,
        intensity: intensity,
        isSpotting: isSpotting,
        bleedingType: bleedingType,
      );

      if (!isSpotting && intensity > 0 && startPeriodIfFlow) {
        final periods = await (_db.select(_db.periodosConfirmados)
              ..orderBy([(t) => OrderingTerm.desc(t.fechaInicio)]))
            .get();
        // Respeta episodios ya cubiertos: ya sea un periodo cerrado que cubre
        // la fecha, o el periodo abierto en curso (hasta 21 días) para no partir
        // un sangrado prolongado en dos periodos falsos.
        final active = periods.cast<PeriodosConfirmado?>().firstWhere(
              (p) {
                if (p == null) return false;
                if (LocalDateUtil.compare(safeDate, p.fechaInicio) < 0) {
                  return false;
                }
                if (p.fechaFin != null) {
                  return LocalDateUtil.compare(safeDate, p.fechaFin!) <= 0;
                }
                return LocalDateUtil.daysBetween(p.fechaInicio, safeDate) <= 21;
              },
              orElse: () => null,
            );
        if (active == null) {
          await startPeriod(
            startDateIso: safeDate,
            bleedingIntensity: intensity,
            bleedingType: bleedingType,
          );
        }
      }
    });
  }

  Future<void> deletePeriod(int periodId) async {
    await (_db.delete(_db.periodosConfirmados)
          ..where((t) => t.idPeriodo.equals(periodId)))
        .go();
  }

  /// Elimina todos los registros de un día concreto (síntomas, flujo cervical,
  /// intimidad, sangrado y, si ese día inició un periodo, también ese periodo).
  /// Pensado para corregir datos cargados en días equivocados; todo en una
  /// única transacción.
  Future<void> clearDay(String dateIso) async {
    await _db.transaction(() async {
      await (_db.delete(_db.registrosDiarios)
            ..where((t) => t.fecha.equals(dateIso)))
          .go();
      await (_db.delete(_db.fluidosRegistrados)
            ..where((t) => t.fecha.equals(dateIso)))
          .go();
      await (_db.delete(_db.eventosIntimidad)
            ..where((t) => t.fecha.equals(dateIso)))
          .go();
      await (_db.delete(_db.sintomasYAnomalias)
            ..where((t) => t.fecha.equals(dateIso)))
          .go();
      await (_db.delete(_db.periodosConfirmados)
            ..where((t) => t.fechaInicio.equals(dateIso)))
          .go();
    });
  }

  Future<void> _syncDailyBleedingFact({
    required String dateIso,
    required int intensity,
    required bool isSpotting,
    required String bleedingType,
  }) async {
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await _db.into(_db.registrosDiarios).insertOnConflictUpdate(
          RegistrosDiariosCompanion(
            fecha: Value(dateIso),
            intensidadSangrado: Value(intensity.clamp(0, 4)),
            esSpotting: Value(isSpotting),
            tipoSangrado: Value(bleedingType),
            actualizadoEn: Value(nowUtc),
          ),
        );
  }
}
