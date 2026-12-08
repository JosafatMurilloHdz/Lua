import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';

import 'tables.dart';

part 'app_database.g.dart';

void _setupSqlCipherIsolate() {
  if (Platform.isAndroid) {
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
  }
}

/// Excepción crítica lanzada si SQLCipher no está activo al abrir la base.
class SqlCipherUnavailableException implements Exception {
  SqlCipherUnavailableException(this.message);
  final String message;

  @override
  String toString() => 'SqlCipherUnavailableException: $message';
}

@DriftDatabase(
  tables: [
    PerfilUsuaria,
    PeriodosConfirmados,
    RegistrosDiarios,
    FluidosRegistrados,
    EventosIntimidad,
    SintomasYAnomalias,
    SeguimientoEmbarazo,
    ConfiguracionAnticonceptivo,
    RecordatoriosProgramados,
    EstadoRespaldoNube,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  static const String defaultDbFileName = 'lua_ciclo_encrypted.db';

  /// Comprueba si ya existe un archivo de base de datos en disco.
  static Future<bool> databaseFileExists({
    String dbFileName = defaultDbFileName,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, dbFileName));
    return dbFile.exists();
  }

  /// Elimina los archivos locales de la base de datos (`.db`, `-wal`, `-shm`, `-journal`) tras confirmación explícita.
  static Future<void> deleteDatabaseFiles({
    String dbFileName = defaultDbFileName,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    for (final suffix in const ['', '-wal', '-shm', '-journal']) {
      final f = File(p.join(docsDir.path, '$dbFileName$suffix'));
      if (await f.exists()) {
        await f.delete();
      }
    }
  }

  static final RegExp _hex64KeyRegex = RegExp(r'^[0-9a-fA-F]{64}$');

  /// Abre la base de datos cifrada con SQLCipher (AES-256) y modo WAL en Android.
  /// Configura `openCipherOnAndroid` dentro del isolate en segundo plano de Drift y
  /// verifica `PRAGMA cipher_version;` antes de permitir lecturas o escrituras.
  static Future<AppDatabase> openEncrypted({
    required String encryptionKeyHex,
    String dbFileName = defaultDbFileName,
  }) async {
    if (!_hex64KeyRegex.hasMatch(encryptionKeyHex)) {
      throw ArgumentError(
        'La llave de cifrado debe medir exactamente 64 caracteres hexadecimales (256 bits).',
      );
    }
    if (Platform.isAndroid) {
      open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
      await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, dbFileName));

    final executor = NativeDatabase.createInBackground(
      dbFile,
      isolateSetup: _setupSqlCipherIsolate,
      setup: (rawDb) {
        // 1. Aplicar la llave criptográfica de 256 bits PRIMERO (requisito de SQLCipher)
        rawDb.execute("PRAGMA key = \"x'$encryptionKeyHex'\";");

        // 2. Verificación activa obligatoria de SQLCipher
        final versionResult = rawDb.select('PRAGMA cipher_version;');
        final cipherVersion =
            versionResult.isNotEmpty ? versionResult.first.values.first : null;
        if (cipherVersion == null || cipherVersion.toString().trim().isEmpty) {
          throw SqlCipherUnavailableException(
            'Lúa no pudo activar la protección de tus datos en este teléfono, así que no abrió la app '
            'para no dejarlos expuestos. Cierra Lúa e inténtalo de nuevo; si el problema continúa, '
            'actualiza la app.',
          );
        }

        // 3. Concurrencia segura para WorkManager + UI (WAL + busy_timeout)
        rawDb.execute('PRAGMA journal_mode = WAL;');
        rawDb.execute('PRAGMA busy_timeout = 5000;');
        rawDb.execute('PRAGMA foreign_keys = ON;');
      },
    );

    final db = AppDatabase(executor);
    try {
      // Forzar ejecución del setup en el arranque para validar cipher_version de inmediato.
      await db.customSelect('SELECT 1').get();
      await db.ensureDefaultProfile();
      return db;
    } catch (_) {
      await db.close();
      rethrow;
    }
  }

  /// Constructor para pruebas unitarias en memoria (solo tests en Dart).
  factory AppDatabase.forTesting(QueryExecutor executor) => AppDatabase(executor);

  @override
  int get schemaVersion => 2;

  /// Índices de consulta y unicidad lógica introducidos en v2.
  /// 100 % retrocompatible con OTA y respaldos JSON v1 (no altera columnas).
  Future<void> _createV2Indexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_periodos_fecha_inicio '
      'ON periodos_confirmados(fecha_inicio)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_fluidos_fecha '
      'ON fluidos_registrados(fecha)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_intimidad_fecha '
      'ON eventos_intimidad(fecha)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sintomas_fecha_codigo '
      'ON sintomas_y_anomalias(fecha, codigo_sintoma)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_estado_respaldo_proveedor '
      'ON estado_respaldo_nube(proveedor)',
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createV2Indexes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Deduplicar posibles filas repetidas antes de crear índice único
            // por proveedor en estado_respaldo_nube (conservando la más reciente).
            await customStatement(
              'DELETE FROM estado_respaldo_nube '
              'WHERE id NOT IN ('
              '  SELECT MAX(id) FROM estado_respaldo_nube GROUP BY proveedor'
              ')',
            );
            // Deduplicar fluidos repetidos en la misma fecha (conservando el último).
            await customStatement(
              'DELETE FROM fluidos_registrados '
              'WHERE id NOT IN ('
              '  SELECT MAX(id) FROM fluidos_registrados GROUP BY fecha'
              ')',
            );
            await _createV2Indexes();
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  /// Garantiza que siempre exista una fila base en `perfil_usuaria`.
  Future<PerfilUsuariaData> ensureDefaultProfile() async {
    return transaction(() async {
      final existing = await (select(perfilUsuaria)
            ..orderBy([(t) => OrderingTerm.asc(t.id)])
            ..limit(1))
          .getSingleOrNull();
      if (existing != null) return existing;
      final id = await into(perfilUsuaria).insert(const PerfilUsuariaCompanion());
      return (select(perfilUsuaria)..where((t) => t.id.equals(id))).getSingle();
    });
  }

  /// Devuelve true si existe al menos un hecho clínico de la usuaria
  /// (periodos, registros diarios, fluidos, intimidad, síntomas/anomalías,
  /// embarazo o anticoncepción). Solo lectura: no crea datos ficticios.
  Future<bool> hasAnyUserData() async {
    final row = await customSelect(
      'SELECT (SELECT COUNT(*) FROM periodos_confirmados) + '
      '(SELECT COUNT(*) FROM registros_diarios) + '
      '(SELECT COUNT(*) FROM fluidos_registrados) + '
      '(SELECT COUNT(*) FROM eventos_intimidad) + '
      '(SELECT COUNT(*) FROM sintomas_y_anomalias) + '
      '(SELECT COUNT(*) FROM seguimiento_embarazo) + '
      '(SELECT COUNT(*) FROM configuracion_anticonceptivo) AS total',
    ).getSingle();
    return row.read<int>('total') > 0;
  }

  /// Reconcilia el flag de onboarding con los datos existentes: una base
  /// restaurada de una versión anterior puede tener historial clínico real con
  /// `onboarding_completado = 0`, lo que reenviaba a una usuaria con registros
  /// de vuelta al asistente inicial (incluido al tocar los widgets de Android).
  Future<PerfilUsuariaData> reconcileOnboardingWithExistingData() async {
    final profile = await ensureDefaultProfile();
    if (profile.onboardingCompletado) return profile;
    if (!await hasAnyUserData()) return profile;
    final updated = await (update(perfilUsuaria)
          ..where((t) => t.id.equals(profile.id)))
        .write(const PerfilUsuariaCompanion(onboardingCompletado: Value(true)));
    if (updated == 0) return profile;
    return profile.copyWith(onboardingCompletado: true);
  }

  /// Borra todos los datos locales de la usuaria dentro de una sola transacción atómica,
  /// recreando el perfil base antes de cerrar la transacción para que ningún stream quede en 0 filas.
  Future<void> wipeAllUserData() async {
    await transaction(() async {
      await delete(periodosConfirmados).go();
      await delete(registrosDiarios).go();
      await delete(fluidosRegistrados).go();
      await delete(eventosIntimidad).go();
      await delete(sintomasYAnomalias).go();
      await delete(seguimientoEmbarazo).go();
      await delete(configuracionAnticonceptivo).go();
      await delete(recordatoriosProgramados).go();
      await delete(estadoRespaldoNube).go();
      await delete(perfilUsuaria).go();
      await ensureDefaultProfile();
    });
  }
}
