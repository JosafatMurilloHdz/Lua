import '../../core/database/app_database.dart';
import '../../core/security/envelope_backup_crypto.dart';

/// Exporta e importa el conjunto completo de las 10 tablas de hechos locales
/// dentro de una única transacción consistente (compatible con SQLite WAL y WorkManager).
class BackupPayloadService {
  BackupPayloadService(this._db);

  final AppDatabase _db;

  /// Lee todas las tablas dentro de una sola transacción consistente y produce JSON versionado.
  Future<Map<String, dynamic>> exportLogicalPayload() async {
    return _db.transaction(() async {
      final profile = await _db.select(_db.perfilUsuaria).get();
      final periods = await _db.select(_db.periodosConfirmados).get();
      final logs = await _db.select(_db.registrosDiarios).get();
      final fluids = await _db.select(_db.fluidosRegistrados).get();
      final intimacy = await _db.select(_db.eventosIntimidad).get();
      final symptoms = await _db.select(_db.sintomasYAnomalias).get();
      final pregnancy = await _db.select(_db.seguimientoEmbarazo).get();
      final contraceptive = await _db.select(_db.configuracionAnticonceptivo).get();
      final reminders = await _db.select(_db.recordatoriosProgramados).get();

      // Excluimos `estado_respaldo_nube` porque almacena metadatos locales del dispositivo
      // (hash de subida y timestamp) que romperían la deduplicación determinística.
      return <String, dynamic>{
        'backup_format_version': BackupMigrator.currentFormatVersion,
        'app_schema_version': _db.schemaVersion,
        'tables': <String, dynamic>{
          'perfil_usuaria': profile.map((e) => e.toJson()).toList(),
          'periodos_confirmados': periods.map((e) => e.toJson()).toList(),
          'registros_diarios': logs.map((e) => e.toJson()).toList(),
          'fluidos_registrados': fluids.map((e) => e.toJson()).toList(),
          'eventos_intimidad': intimacy.map((e) => e.toJson()).toList(),
          'sintomas_y_anomalias': symptoms.map((e) => e.toJson()).toList(),
          'seguimiento_embarazo': pregnancy.map((e) => e.toJson()).toList(),
          'configuracion_anticonceptivo': contraceptive.map((e) => e.toJson()).toList(),
          'recordatorios_programados': reminders.map((e) => e.toJson()).toList(),
        },
      };
    });
  }

  /// Restaura de forma atómica un respaldo descifrado y migrado.
  /// Si ocurre cualquier error durante la restauración, SQLite hace rollback sin dañar datos previos.
  Future<void> importLogicalPayload(Map<String, dynamic> payload) async {
    final migrated = BackupMigrator.migrateToCurrent(payload);
    final rawTables = migrated['tables'];
    if (rawTables is! Map) {
      throw BackupDecryptionException(
        'La estructura interna del respaldo es inválida o está dañada.',
      );
    }
    final tables = Map<String, dynamic>.from(rawTables);

    await _db.transaction(() async {
      await _db.delete(_db.periodosConfirmados).go();
      await _db.delete(_db.registrosDiarios).go();
      await _db.delete(_db.fluidosRegistrados).go();
      await _db.delete(_db.eventosIntimidad).go();
      await _db.delete(_db.sintomasYAnomalias).go();
      await _db.delete(_db.seguimientoEmbarazo).go();
      await _db.delete(_db.configuracionAnticonceptivo).go();
      await _db.delete(_db.recordatoriosProgramados).go();
      await _db.delete(_db.estadoRespaldoNube).go();
      await _db.delete(_db.perfilUsuaria).go();

      for (final raw in (tables['perfil_usuaria'] as List<dynamic>? ?? const [])) {
        final data = PerfilUsuariaData.fromJson(Map<String, dynamic>.from(raw as Map));
        await _db.into(_db.perfilUsuaria).insert(data.toCompanion(true));
      }

      for (final raw in (tables['periodos_confirmados'] as List<dynamic>? ?? const [])) {
        final data = PeriodosConfirmado.fromJson(Map<String, dynamic>.from(raw as Map));
        await _db.into(_db.periodosConfirmados).insert(data.toCompanion(true));
      }

      for (final raw in (tables['registros_diarios'] as List<dynamic>? ?? const [])) {
        final data = RegistrosDiario.fromJson(Map<String, dynamic>.from(raw as Map));
        await _db.into(_db.registrosDiarios).insert(data.toCompanion(true));
      }

      for (final raw in (tables['fluidos_registrados'] as List<dynamic>? ?? const [])) {
        final data = FluidosRegistrado.fromJson(Map<String, dynamic>.from(raw as Map));
        await _db.into(_db.fluidosRegistrados).insert(data.toCompanion(true));
      }

      for (final raw in (tables['eventos_intimidad'] as List<dynamic>? ?? const [])) {
        final data = EventosIntimidadData.fromJson(Map<String, dynamic>.from(raw as Map));
        await _db.into(_db.eventosIntimidad).insert(data.toCompanion(true));
      }

      for (final raw in (tables['sintomas_y_anomalias'] as List<dynamic>? ?? const [])) {
        final data = SintomasYAnomalia.fromJson(Map<String, dynamic>.from(raw as Map));
        await _db.into(_db.sintomasYAnomalias).insert(data.toCompanion(true));
      }

      for (final raw in (tables['seguimiento_embarazo'] as List<dynamic>? ?? const [])) {
        final data = SeguimientoEmbarazoData.fromJson(Map<String, dynamic>.from(raw as Map));
        await _db.into(_db.seguimientoEmbarazo).insert(data.toCompanion(true));
      }

      for (final raw in (tables['configuracion_anticonceptivo'] as List<dynamic>? ?? const [])) {
        final data =
            ConfiguracionAnticonceptivoData.fromJson(Map<String, dynamic>.from(raw as Map));
        await _db.into(_db.configuracionAnticonceptivo).insert(data.toCompanion(true));
      }

      for (final raw in (tables['recordatorios_programados'] as List<dynamic>? ?? const [])) {
        final data =
            RecordatoriosProgramado.fromJson(Map<String, dynamic>.from(raw as Map));
        await _db.into(_db.recordatoriosProgramados).insert(data.toCompanion(true));
      }

      // No se importa `estado_respaldo_nube` de otro dispositivo para evitar arrastrar
      // un `hashContenidoLogico` o cuenta remota ajenos; se reconcilia onboarding con el historial.
      await _db.reconcileOnboardingWithExistingData();
    });
  }
}
