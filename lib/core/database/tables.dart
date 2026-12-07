import 'package:drift/drift.dart';

/// 1. Preferencias personales y parámetros base del motor.
/// No guarda correo electrónico en texto plano ni fecha de nacimiento exacta.
class PerfilUsuaria extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombreApodo => text().withDefault(const Constant(''))();
  IntColumn get anioNacimientoOpcional => integer().nullable()();

  /// Valores: ciclo, fertilidad, hormonal_con_pausa, hormonal_continuo,
  /// hormonal_larga_duracion, diu_cobre, irregular_sop, embarazo, posparto
  TextColumn get modoObjetivo => text().withDefault(const Constant('ciclo'))();
  IntColumn get duracionCicloBase => integer().withDefault(const Constant(28))();
  IntColumn get duracionSangradoBase => integer().withDefault(const Constant(5))();
  IntColumn get faseLuteaBase => integer().withDefault(const Constant(14))();

  /// Valores: lua_clasico, lavanda_serena, bosque_menta, modo_nocturno
  TextColumn get temaVisual => text().withDefault(const Constant('lua_clasico'))();
  BoolColumn get modoDiscreto => boolean().withDefault(const Constant(true))();
  BoolColumn get pantallaSegura => boolean().withDefault(const Constant(true))();
  BoolColumn get animacionesReducidas => boolean().withDefault(const Constant(false))();
  BoolColumn get bloqueoBiometrico => boolean().withDefault(const Constant(false))();
  IntColumn get graciaBiometriaSegundos => integer().withDefault(const Constant(60))();
  BoolColumn get onboardingCompletado => boolean().withDefault(const Constant(false))();
  BoolColumn get avisoMedicoAceptado => boolean().withDefault(const Constant(false))();

  /// Fecha YYYY-MM-DD en que dejó anticonceptivo hormonal (para calibración de 3 ciclos).
  TextColumn get fechaSalidaHormonal => text().nullable()();
  TextColumn get textoWidgetDiscreto =>
      text().withDefault(const Constant('Lúa · Bienestar diario'))();
}

/// 2. Fuente única de verdad para periodos menstruales reales confirmados.
/// Los ciclos completos, promedios y variaciones nunca se persisten: se derivan en vivo.
class PeriodosConfirmados extends Table {
  IntColumn get idPeriodo => integer().autoIncrement()();
  TextColumn get fechaInicio => text()(); // YYYY-MM-DD
  TextColumn get fechaFin => text().nullable()(); // YYYY-MM-DD, nullable si sigue activo
  BoolColumn get esCicloAtipico => boolean().withDefault(const Constant(false))();
  TextColumn get notasPeriodo => text().withDefault(const Constant(''))();
  TextColumn get actualizadoEn => text()(); // ISO-8601 UTC
}

/// 3. Hechos diarios registrados en cada casilla del calendario.
class RegistrosDiarios extends Table {
  TextColumn get fecha => text()(); // Clave única YYYY-MM-DD
  IntColumn get intensidadSangrado => integer().withDefault(const Constant(0))(); // 0 a 4
  BoolColumn get esSpotting => boolean().withDefault(const Constant(false))();

  /// rojo_brillante, rojo_oscuro, marron_oxidado, rosado_spotting, ninguno
  TextColumn get tipoSangrado => text().withDefault(const Constant('ninguno'))();
  RealColumn get temperaturaBasal => real().nullable()(); // °C
  /// negativo, positivo, pico, ninguno
  TextColumn get testLhResultado => text().withDefault(const Constant('ninguno'))();
  RealColumn get peso => real().nullable()();
  TextColumn get notasPrivadas => text().withDefault(const Constant(''))();
  TextColumn get actualizadoEn => text()();

  @override
  Set<Column<Object>> get primaryKey => {fecha};
}

/// 4. Catálogo de fluidos cervicales registrados por fecha.
class FluidosRegistrados extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fecha => text()(); // YYYY-MM-DD
  /// seco, pegajoso, cremoso, acuoso, clara_huevo, anomalo
  TextColumn get categoriaFluido => text()();
  /// transparente, blanco, marfil, rosado, marron, blanco_grumoso, grisaceo, amarillo_verdoso
  TextColumn get colorObservado => text().withDefault(const Constant(''))();
  BoolColumn get olorInusual => boolean().withDefault(const Constant(false))();
  TextColumn get molestiaAsociada => text().withDefault(const Constant(''))();
}

/// 5. Registro privado de intimidad y actividad sexual.
class EventosIntimidad extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fecha => text()(); // YYYY-MM-DD
  TextColumn get horaOpcional => text().nullable()();
  /// sin_proteccion, barrera, heredada_perfil, coito_interrumpido
  TextColumn get tipoProteccion => text()();
  /// bajo, normal, alto, muy_alto
  TextColumn get nivelLibido => text().withDefault(const Constant('normal'))();
  BoolColumn get huboOrgasmo => boolean().withDefault(const Constant(false))();
  BoolColumn get dolorOSangrado => boolean().withDefault(const Constant(false))();
  BoolColumn get olvidoAnticonceptivo => boolean().withDefault(const Constant(false))();
}

/// 6. Síntomas físicos, emocionales y anomalías clínicas con escala de intensidad.
class SintomasYAnomalias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fecha => text()(); // YYYY-MM-DD
  TextColumn get codigoSintoma => text()();
  /// fisico, emocional, anomalia
  TextColumn get categoria => text()();
  IntColumn get intensidad1A10 => integer().withDefault(const Constant(3))();
  BoolColumn get requiereSeguimiento => boolean().withDefault(const Constant(false))();
}

/// 7. Hitos de embarazo, posparto o pérdida gestacional archivada.
/// La semana de gestación nunca se guarda fija: se calcula en vivo desde fumReferencia.
class SeguimientoEmbarazo extends Table {
  IntColumn get idEmbarazo => integer().autoIncrement()();
  TextColumn get fumReferencia => text()(); // YYYY-MM-DD
  TextColumn get fechaProbablePartoOverride => text().nullable()(); // YYYY-MM-DD
  /// gestacion, posparto, perdida_archivada
  TextColumn get etapa => text().withDefault(const Constant('gestacion'))();
  TextColumn get fechaFinEtapa => text().nullable()(); // YYYY-MM-DD
  BoolColumn get lactanciaActiva => boolean().withDefault(const Constant(false))();
  TextColumn get notasControlMedico => text().withDefault(const Constant(''))();
}

/// 8. Configuración del método anticonceptivo activo.
class ConfiguracionAnticonceptivo extends Table {
  IntColumn get id => integer().autoIncrement()();
  /// pastilla_combinada, minipildora, parche, anillo,
  /// inyeccion_mensual, inyeccion_trimestral, implante, diu_hormonal, diu_cobre
  TextColumn get metodo => text()();
  TextColumn get fechaInicio => text()(); // YYYY-MM-DD
  IntColumn get diasActivos => integer().withDefault(const Constant(21))();
  IntColumn get diasPausa => integer().withDefault(const Constant(7))();
  IntColumn get ventanaOlvidoHoras => integer().withDefault(const Constant(12))();
  TextColumn get horaRecordatorio => text().withDefault(const Constant('21:00'))();
  TextColumn get fechaRenovacion => text().nullable()(); // YYYY-MM-DD
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
}

/// 9. Recordatorios y alarmas programadas con texto discreto personalizable.
class RecordatoriosProgramados extends Table {
  IntColumn get id => integer().autoIncrement()();
  /// anticonceptivo, periodo, acido_folico, hierro, mamas
  TextColumn get tipo => text()();
  TextColumn get horaLocal => text()(); // HH:mm
  TextColumn get diasSemana => text().withDefault(const Constant('1,2,3,4,5,6,7'))();
  TextColumn get textoDiscreto =>
      text().withDefault(const Constant('Lúa: tienes una nota nueva'))();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
}

/// 10. Estado de respaldos cifrados (sin guardar correo en texto plano).
class EstadoRespaldoNube extends Table {
  IntColumn get id => integer().autoIncrement()();
  /// google_drive, local_saf
  TextColumn get proveedor => text()();
  TextColumn get ultimoRespaldoExitoso => text().nullable()(); // ISO-8601 UTC
  TextColumn get hashContenidoLogico => text().withDefault(const Constant(''))();
  TextColumn get idCuentaOpaco => text().withDefault(const Constant(''))();
  BoolColumn get respaldoAutomaticoWifi => boolean().withDefault(const Constant(true))();
}
