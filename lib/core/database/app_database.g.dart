// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PerfilUsuariaTable extends PerfilUsuaria
    with TableInfo<$PerfilUsuariaTable, PerfilUsuariaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfilUsuariaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreApodoMeta = const VerificationMeta(
    'nombreApodo',
  );
  @override
  late final GeneratedColumn<String> nombreApodo = GeneratedColumn<String>(
    'nombre_apodo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _anioNacimientoOpcionalMeta =
      const VerificationMeta('anioNacimientoOpcional');
  @override
  late final GeneratedColumn<int> anioNacimientoOpcional = GeneratedColumn<int>(
    'anio_nacimiento_opcional',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modoObjetivoMeta = const VerificationMeta(
    'modoObjetivo',
  );
  @override
  late final GeneratedColumn<String> modoObjetivo = GeneratedColumn<String>(
    'modo_objetivo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ciclo'),
  );
  static const VerificationMeta _duracionCicloBaseMeta = const VerificationMeta(
    'duracionCicloBase',
  );
  @override
  late final GeneratedColumn<int> duracionCicloBase = GeneratedColumn<int>(
    'duracion_ciclo_base',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(28),
  );
  static const VerificationMeta _duracionSangradoBaseMeta =
      const VerificationMeta('duracionSangradoBase');
  @override
  late final GeneratedColumn<int> duracionSangradoBase = GeneratedColumn<int>(
    'duracion_sangrado_base',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _faseLuteaBaseMeta = const VerificationMeta(
    'faseLuteaBase',
  );
  @override
  late final GeneratedColumn<int> faseLuteaBase = GeneratedColumn<int>(
    'fase_lutea_base',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(14),
  );
  static const VerificationMeta _temaVisualMeta = const VerificationMeta(
    'temaVisual',
  );
  @override
  late final GeneratedColumn<String> temaVisual = GeneratedColumn<String>(
    'tema_visual',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('lua_clasico'),
  );
  static const VerificationMeta _modoDiscretoMeta = const VerificationMeta(
    'modoDiscreto',
  );
  @override
  late final GeneratedColumn<bool> modoDiscreto = GeneratedColumn<bool>(
    'modo_discreto',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("modo_discreto" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _pantallaSeguraMeta = const VerificationMeta(
    'pantallaSegura',
  );
  @override
  late final GeneratedColumn<bool> pantallaSegura = GeneratedColumn<bool>(
    'pantalla_segura',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pantalla_segura" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _animacionesReducidasMeta =
      const VerificationMeta('animacionesReducidas');
  @override
  late final GeneratedColumn<bool> animacionesReducidas = GeneratedColumn<bool>(
    'animaciones_reducidas',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("animaciones_reducidas" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _bloqueoBiometricoMeta = const VerificationMeta(
    'bloqueoBiometrico',
  );
  @override
  late final GeneratedColumn<bool> bloqueoBiometrico = GeneratedColumn<bool>(
    'bloqueo_biometrico',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bloqueo_biometrico" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _graciaBiometriaSegundosMeta =
      const VerificationMeta('graciaBiometriaSegundos');
  @override
  late final GeneratedColumn<int> graciaBiometriaSegundos =
      GeneratedColumn<int>(
        'gracia_biometria_segundos',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(60),
      );
  static const VerificationMeta _onboardingCompletadoMeta =
      const VerificationMeta('onboardingCompletado');
  @override
  late final GeneratedColumn<bool> onboardingCompletado = GeneratedColumn<bool>(
    'onboarding_completado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _avisoMedicoAceptadoMeta =
      const VerificationMeta('avisoMedicoAceptado');
  @override
  late final GeneratedColumn<bool> avisoMedicoAceptado = GeneratedColumn<bool>(
    'aviso_medico_aceptado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aviso_medico_aceptado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fechaSalidaHormonalMeta =
      const VerificationMeta('fechaSalidaHormonal');
  @override
  late final GeneratedColumn<String> fechaSalidaHormonal =
      GeneratedColumn<String>(
        'fecha_salida_hormonal',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _textoWidgetDiscretoMeta =
      const VerificationMeta('textoWidgetDiscreto');
  @override
  late final GeneratedColumn<String> textoWidgetDiscreto =
      GeneratedColumn<String>(
        'texto_widget_discreto',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('Lúa · Bienestar diario'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombreApodo,
    anioNacimientoOpcional,
    modoObjetivo,
    duracionCicloBase,
    duracionSangradoBase,
    faseLuteaBase,
    temaVisual,
    modoDiscreto,
    pantallaSegura,
    animacionesReducidas,
    bloqueoBiometrico,
    graciaBiometriaSegundos,
    onboardingCompletado,
    avisoMedicoAceptado,
    fechaSalidaHormonal,
    textoWidgetDiscreto,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perfil_usuaria';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerfilUsuariaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre_apodo')) {
      context.handle(
        _nombreApodoMeta,
        nombreApodo.isAcceptableOrUnknown(
          data['nombre_apodo']!,
          _nombreApodoMeta,
        ),
      );
    }
    if (data.containsKey('anio_nacimiento_opcional')) {
      context.handle(
        _anioNacimientoOpcionalMeta,
        anioNacimientoOpcional.isAcceptableOrUnknown(
          data['anio_nacimiento_opcional']!,
          _anioNacimientoOpcionalMeta,
        ),
      );
    }
    if (data.containsKey('modo_objetivo')) {
      context.handle(
        _modoObjetivoMeta,
        modoObjetivo.isAcceptableOrUnknown(
          data['modo_objetivo']!,
          _modoObjetivoMeta,
        ),
      );
    }
    if (data.containsKey('duracion_ciclo_base')) {
      context.handle(
        _duracionCicloBaseMeta,
        duracionCicloBase.isAcceptableOrUnknown(
          data['duracion_ciclo_base']!,
          _duracionCicloBaseMeta,
        ),
      );
    }
    if (data.containsKey('duracion_sangrado_base')) {
      context.handle(
        _duracionSangradoBaseMeta,
        duracionSangradoBase.isAcceptableOrUnknown(
          data['duracion_sangrado_base']!,
          _duracionSangradoBaseMeta,
        ),
      );
    }
    if (data.containsKey('fase_lutea_base')) {
      context.handle(
        _faseLuteaBaseMeta,
        faseLuteaBase.isAcceptableOrUnknown(
          data['fase_lutea_base']!,
          _faseLuteaBaseMeta,
        ),
      );
    }
    if (data.containsKey('tema_visual')) {
      context.handle(
        _temaVisualMeta,
        temaVisual.isAcceptableOrUnknown(data['tema_visual']!, _temaVisualMeta),
      );
    }
    if (data.containsKey('modo_discreto')) {
      context.handle(
        _modoDiscretoMeta,
        modoDiscreto.isAcceptableOrUnknown(
          data['modo_discreto']!,
          _modoDiscretoMeta,
        ),
      );
    }
    if (data.containsKey('pantalla_segura')) {
      context.handle(
        _pantallaSeguraMeta,
        pantallaSegura.isAcceptableOrUnknown(
          data['pantalla_segura']!,
          _pantallaSeguraMeta,
        ),
      );
    }
    if (data.containsKey('animaciones_reducidas')) {
      context.handle(
        _animacionesReducidasMeta,
        animacionesReducidas.isAcceptableOrUnknown(
          data['animaciones_reducidas']!,
          _animacionesReducidasMeta,
        ),
      );
    }
    if (data.containsKey('bloqueo_biometrico')) {
      context.handle(
        _bloqueoBiometricoMeta,
        bloqueoBiometrico.isAcceptableOrUnknown(
          data['bloqueo_biometrico']!,
          _bloqueoBiometricoMeta,
        ),
      );
    }
    if (data.containsKey('gracia_biometria_segundos')) {
      context.handle(
        _graciaBiometriaSegundosMeta,
        graciaBiometriaSegundos.isAcceptableOrUnknown(
          data['gracia_biometria_segundos']!,
          _graciaBiometriaSegundosMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_completado')) {
      context.handle(
        _onboardingCompletadoMeta,
        onboardingCompletado.isAcceptableOrUnknown(
          data['onboarding_completado']!,
          _onboardingCompletadoMeta,
        ),
      );
    }
    if (data.containsKey('aviso_medico_aceptado')) {
      context.handle(
        _avisoMedicoAceptadoMeta,
        avisoMedicoAceptado.isAcceptableOrUnknown(
          data['aviso_medico_aceptado']!,
          _avisoMedicoAceptadoMeta,
        ),
      );
    }
    if (data.containsKey('fecha_salida_hormonal')) {
      context.handle(
        _fechaSalidaHormonalMeta,
        fechaSalidaHormonal.isAcceptableOrUnknown(
          data['fecha_salida_hormonal']!,
          _fechaSalidaHormonalMeta,
        ),
      );
    }
    if (data.containsKey('texto_widget_discreto')) {
      context.handle(
        _textoWidgetDiscretoMeta,
        textoWidgetDiscreto.isAcceptableOrUnknown(
          data['texto_widget_discreto']!,
          _textoWidgetDiscretoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PerfilUsuariaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerfilUsuariaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombreApodo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_apodo'],
      )!,
      anioNacimientoOpcional: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anio_nacimiento_opcional'],
      ),
      modoObjetivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modo_objetivo'],
      )!,
      duracionCicloBase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duracion_ciclo_base'],
      )!,
      duracionSangradoBase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duracion_sangrado_base'],
      )!,
      faseLuteaBase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fase_lutea_base'],
      )!,
      temaVisual: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tema_visual'],
      )!,
      modoDiscreto: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}modo_discreto'],
      )!,
      pantallaSegura: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pantalla_segura'],
      )!,
      animacionesReducidas: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}animaciones_reducidas'],
      )!,
      bloqueoBiometrico: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bloqueo_biometrico'],
      )!,
      graciaBiometriaSegundos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gracia_biometria_segundos'],
      )!,
      onboardingCompletado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completado'],
      )!,
      avisoMedicoAceptado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aviso_medico_aceptado'],
      )!,
      fechaSalidaHormonal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_salida_hormonal'],
      ),
      textoWidgetDiscreto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto_widget_discreto'],
      )!,
    );
  }

  @override
  $PerfilUsuariaTable createAlias(String alias) {
    return $PerfilUsuariaTable(attachedDatabase, alias);
  }
}

class PerfilUsuariaData extends DataClass
    implements Insertable<PerfilUsuariaData> {
  final int id;
  final String nombreApodo;
  final int? anioNacimientoOpcional;

  /// Valores: ciclo, fertilidad, hormonal_con_pausa, hormonal_continuo,
  /// hormonal_larga_duracion, diu_cobre, irregular_sop, embarazo, posparto
  final String modoObjetivo;
  final int duracionCicloBase;
  final int duracionSangradoBase;
  final int faseLuteaBase;

  /// Valores: lua_clasico, lavanda_serena, bosque_menta, modo_nocturno
  final String temaVisual;
  final bool modoDiscreto;
  final bool pantallaSegura;
  final bool animacionesReducidas;
  final bool bloqueoBiometrico;
  final int graciaBiometriaSegundos;
  final bool onboardingCompletado;
  final bool avisoMedicoAceptado;

  /// Fecha YYYY-MM-DD en que dejó anticonceptivo hormonal (para calibración de 3 ciclos).
  final String? fechaSalidaHormonal;
  final String textoWidgetDiscreto;
  const PerfilUsuariaData({
    required this.id,
    required this.nombreApodo,
    this.anioNacimientoOpcional,
    required this.modoObjetivo,
    required this.duracionCicloBase,
    required this.duracionSangradoBase,
    required this.faseLuteaBase,
    required this.temaVisual,
    required this.modoDiscreto,
    required this.pantallaSegura,
    required this.animacionesReducidas,
    required this.bloqueoBiometrico,
    required this.graciaBiometriaSegundos,
    required this.onboardingCompletado,
    required this.avisoMedicoAceptado,
    this.fechaSalidaHormonal,
    required this.textoWidgetDiscreto,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre_apodo'] = Variable<String>(nombreApodo);
    if (!nullToAbsent || anioNacimientoOpcional != null) {
      map['anio_nacimiento_opcional'] = Variable<int>(anioNacimientoOpcional);
    }
    map['modo_objetivo'] = Variable<String>(modoObjetivo);
    map['duracion_ciclo_base'] = Variable<int>(duracionCicloBase);
    map['duracion_sangrado_base'] = Variable<int>(duracionSangradoBase);
    map['fase_lutea_base'] = Variable<int>(faseLuteaBase);
    map['tema_visual'] = Variable<String>(temaVisual);
    map['modo_discreto'] = Variable<bool>(modoDiscreto);
    map['pantalla_segura'] = Variable<bool>(pantallaSegura);
    map['animaciones_reducidas'] = Variable<bool>(animacionesReducidas);
    map['bloqueo_biometrico'] = Variable<bool>(bloqueoBiometrico);
    map['gracia_biometria_segundos'] = Variable<int>(graciaBiometriaSegundos);
    map['onboarding_completado'] = Variable<bool>(onboardingCompletado);
    map['aviso_medico_aceptado'] = Variable<bool>(avisoMedicoAceptado);
    if (!nullToAbsent || fechaSalidaHormonal != null) {
      map['fecha_salida_hormonal'] = Variable<String>(fechaSalidaHormonal);
    }
    map['texto_widget_discreto'] = Variable<String>(textoWidgetDiscreto);
    return map;
  }

  PerfilUsuariaCompanion toCompanion(bool nullToAbsent) {
    return PerfilUsuariaCompanion(
      id: Value(id),
      nombreApodo: Value(nombreApodo),
      anioNacimientoOpcional: anioNacimientoOpcional == null && nullToAbsent
          ? const Value.absent()
          : Value(anioNacimientoOpcional),
      modoObjetivo: Value(modoObjetivo),
      duracionCicloBase: Value(duracionCicloBase),
      duracionSangradoBase: Value(duracionSangradoBase),
      faseLuteaBase: Value(faseLuteaBase),
      temaVisual: Value(temaVisual),
      modoDiscreto: Value(modoDiscreto),
      pantallaSegura: Value(pantallaSegura),
      animacionesReducidas: Value(animacionesReducidas),
      bloqueoBiometrico: Value(bloqueoBiometrico),
      graciaBiometriaSegundos: Value(graciaBiometriaSegundos),
      onboardingCompletado: Value(onboardingCompletado),
      avisoMedicoAceptado: Value(avisoMedicoAceptado),
      fechaSalidaHormonal: fechaSalidaHormonal == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaSalidaHormonal),
      textoWidgetDiscreto: Value(textoWidgetDiscreto),
    );
  }

  factory PerfilUsuariaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerfilUsuariaData(
      id: serializer.fromJson<int>(json['id']),
      nombreApodo: serializer.fromJson<String>(json['nombreApodo']),
      anioNacimientoOpcional: serializer.fromJson<int?>(
        json['anioNacimientoOpcional'],
      ),
      modoObjetivo: serializer.fromJson<String>(json['modoObjetivo']),
      duracionCicloBase: serializer.fromJson<int>(json['duracionCicloBase']),
      duracionSangradoBase: serializer.fromJson<int>(
        json['duracionSangradoBase'],
      ),
      faseLuteaBase: serializer.fromJson<int>(json['faseLuteaBase']),
      temaVisual: serializer.fromJson<String>(json['temaVisual']),
      modoDiscreto: serializer.fromJson<bool>(json['modoDiscreto']),
      pantallaSegura: serializer.fromJson<bool>(json['pantallaSegura']),
      animacionesReducidas: serializer.fromJson<bool>(
        json['animacionesReducidas'],
      ),
      bloqueoBiometrico: serializer.fromJson<bool>(json['bloqueoBiometrico']),
      graciaBiometriaSegundos: serializer.fromJson<int>(
        json['graciaBiometriaSegundos'],
      ),
      onboardingCompletado: serializer.fromJson<bool>(
        json['onboardingCompletado'],
      ),
      avisoMedicoAceptado: serializer.fromJson<bool>(
        json['avisoMedicoAceptado'],
      ),
      fechaSalidaHormonal: serializer.fromJson<String?>(
        json['fechaSalidaHormonal'],
      ),
      textoWidgetDiscreto: serializer.fromJson<String>(
        json['textoWidgetDiscreto'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombreApodo': serializer.toJson<String>(nombreApodo),
      'anioNacimientoOpcional': serializer.toJson<int?>(anioNacimientoOpcional),
      'modoObjetivo': serializer.toJson<String>(modoObjetivo),
      'duracionCicloBase': serializer.toJson<int>(duracionCicloBase),
      'duracionSangradoBase': serializer.toJson<int>(duracionSangradoBase),
      'faseLuteaBase': serializer.toJson<int>(faseLuteaBase),
      'temaVisual': serializer.toJson<String>(temaVisual),
      'modoDiscreto': serializer.toJson<bool>(modoDiscreto),
      'pantallaSegura': serializer.toJson<bool>(pantallaSegura),
      'animacionesReducidas': serializer.toJson<bool>(animacionesReducidas),
      'bloqueoBiometrico': serializer.toJson<bool>(bloqueoBiometrico),
      'graciaBiometriaSegundos': serializer.toJson<int>(
        graciaBiometriaSegundos,
      ),
      'onboardingCompletado': serializer.toJson<bool>(onboardingCompletado),
      'avisoMedicoAceptado': serializer.toJson<bool>(avisoMedicoAceptado),
      'fechaSalidaHormonal': serializer.toJson<String?>(fechaSalidaHormonal),
      'textoWidgetDiscreto': serializer.toJson<String>(textoWidgetDiscreto),
    };
  }

  PerfilUsuariaData copyWith({
    int? id,
    String? nombreApodo,
    Value<int?> anioNacimientoOpcional = const Value.absent(),
    String? modoObjetivo,
    int? duracionCicloBase,
    int? duracionSangradoBase,
    int? faseLuteaBase,
    String? temaVisual,
    bool? modoDiscreto,
    bool? pantallaSegura,
    bool? animacionesReducidas,
    bool? bloqueoBiometrico,
    int? graciaBiometriaSegundos,
    bool? onboardingCompletado,
    bool? avisoMedicoAceptado,
    Value<String?> fechaSalidaHormonal = const Value.absent(),
    String? textoWidgetDiscreto,
  }) => PerfilUsuariaData(
    id: id ?? this.id,
    nombreApodo: nombreApodo ?? this.nombreApodo,
    anioNacimientoOpcional: anioNacimientoOpcional.present
        ? anioNacimientoOpcional.value
        : this.anioNacimientoOpcional,
    modoObjetivo: modoObjetivo ?? this.modoObjetivo,
    duracionCicloBase: duracionCicloBase ?? this.duracionCicloBase,
    duracionSangradoBase: duracionSangradoBase ?? this.duracionSangradoBase,
    faseLuteaBase: faseLuteaBase ?? this.faseLuteaBase,
    temaVisual: temaVisual ?? this.temaVisual,
    modoDiscreto: modoDiscreto ?? this.modoDiscreto,
    pantallaSegura: pantallaSegura ?? this.pantallaSegura,
    animacionesReducidas: animacionesReducidas ?? this.animacionesReducidas,
    bloqueoBiometrico: bloqueoBiometrico ?? this.bloqueoBiometrico,
    graciaBiometriaSegundos:
        graciaBiometriaSegundos ?? this.graciaBiometriaSegundos,
    onboardingCompletado: onboardingCompletado ?? this.onboardingCompletado,
    avisoMedicoAceptado: avisoMedicoAceptado ?? this.avisoMedicoAceptado,
    fechaSalidaHormonal: fechaSalidaHormonal.present
        ? fechaSalidaHormonal.value
        : this.fechaSalidaHormonal,
    textoWidgetDiscreto: textoWidgetDiscreto ?? this.textoWidgetDiscreto,
  );
  PerfilUsuariaData copyWithCompanion(PerfilUsuariaCompanion data) {
    return PerfilUsuariaData(
      id: data.id.present ? data.id.value : this.id,
      nombreApodo: data.nombreApodo.present
          ? data.nombreApodo.value
          : this.nombreApodo,
      anioNacimientoOpcional: data.anioNacimientoOpcional.present
          ? data.anioNacimientoOpcional.value
          : this.anioNacimientoOpcional,
      modoObjetivo: data.modoObjetivo.present
          ? data.modoObjetivo.value
          : this.modoObjetivo,
      duracionCicloBase: data.duracionCicloBase.present
          ? data.duracionCicloBase.value
          : this.duracionCicloBase,
      duracionSangradoBase: data.duracionSangradoBase.present
          ? data.duracionSangradoBase.value
          : this.duracionSangradoBase,
      faseLuteaBase: data.faseLuteaBase.present
          ? data.faseLuteaBase.value
          : this.faseLuteaBase,
      temaVisual: data.temaVisual.present
          ? data.temaVisual.value
          : this.temaVisual,
      modoDiscreto: data.modoDiscreto.present
          ? data.modoDiscreto.value
          : this.modoDiscreto,
      pantallaSegura: data.pantallaSegura.present
          ? data.pantallaSegura.value
          : this.pantallaSegura,
      animacionesReducidas: data.animacionesReducidas.present
          ? data.animacionesReducidas.value
          : this.animacionesReducidas,
      bloqueoBiometrico: data.bloqueoBiometrico.present
          ? data.bloqueoBiometrico.value
          : this.bloqueoBiometrico,
      graciaBiometriaSegundos: data.graciaBiometriaSegundos.present
          ? data.graciaBiometriaSegundos.value
          : this.graciaBiometriaSegundos,
      onboardingCompletado: data.onboardingCompletado.present
          ? data.onboardingCompletado.value
          : this.onboardingCompletado,
      avisoMedicoAceptado: data.avisoMedicoAceptado.present
          ? data.avisoMedicoAceptado.value
          : this.avisoMedicoAceptado,
      fechaSalidaHormonal: data.fechaSalidaHormonal.present
          ? data.fechaSalidaHormonal.value
          : this.fechaSalidaHormonal,
      textoWidgetDiscreto: data.textoWidgetDiscreto.present
          ? data.textoWidgetDiscreto.value
          : this.textoWidgetDiscreto,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerfilUsuariaData(')
          ..write('id: $id, ')
          ..write('nombreApodo: $nombreApodo, ')
          ..write('anioNacimientoOpcional: $anioNacimientoOpcional, ')
          ..write('modoObjetivo: $modoObjetivo, ')
          ..write('duracionCicloBase: $duracionCicloBase, ')
          ..write('duracionSangradoBase: $duracionSangradoBase, ')
          ..write('faseLuteaBase: $faseLuteaBase, ')
          ..write('temaVisual: $temaVisual, ')
          ..write('modoDiscreto: $modoDiscreto, ')
          ..write('pantallaSegura: $pantallaSegura, ')
          ..write('animacionesReducidas: $animacionesReducidas, ')
          ..write('bloqueoBiometrico: $bloqueoBiometrico, ')
          ..write('graciaBiometriaSegundos: $graciaBiometriaSegundos, ')
          ..write('onboardingCompletado: $onboardingCompletado, ')
          ..write('avisoMedicoAceptado: $avisoMedicoAceptado, ')
          ..write('fechaSalidaHormonal: $fechaSalidaHormonal, ')
          ..write('textoWidgetDiscreto: $textoWidgetDiscreto')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombreApodo,
    anioNacimientoOpcional,
    modoObjetivo,
    duracionCicloBase,
    duracionSangradoBase,
    faseLuteaBase,
    temaVisual,
    modoDiscreto,
    pantallaSegura,
    animacionesReducidas,
    bloqueoBiometrico,
    graciaBiometriaSegundos,
    onboardingCompletado,
    avisoMedicoAceptado,
    fechaSalidaHormonal,
    textoWidgetDiscreto,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerfilUsuariaData &&
          other.id == this.id &&
          other.nombreApodo == this.nombreApodo &&
          other.anioNacimientoOpcional == this.anioNacimientoOpcional &&
          other.modoObjetivo == this.modoObjetivo &&
          other.duracionCicloBase == this.duracionCicloBase &&
          other.duracionSangradoBase == this.duracionSangradoBase &&
          other.faseLuteaBase == this.faseLuteaBase &&
          other.temaVisual == this.temaVisual &&
          other.modoDiscreto == this.modoDiscreto &&
          other.pantallaSegura == this.pantallaSegura &&
          other.animacionesReducidas == this.animacionesReducidas &&
          other.bloqueoBiometrico == this.bloqueoBiometrico &&
          other.graciaBiometriaSegundos == this.graciaBiometriaSegundos &&
          other.onboardingCompletado == this.onboardingCompletado &&
          other.avisoMedicoAceptado == this.avisoMedicoAceptado &&
          other.fechaSalidaHormonal == this.fechaSalidaHormonal &&
          other.textoWidgetDiscreto == this.textoWidgetDiscreto);
}

class PerfilUsuariaCompanion extends UpdateCompanion<PerfilUsuariaData> {
  final Value<int> id;
  final Value<String> nombreApodo;
  final Value<int?> anioNacimientoOpcional;
  final Value<String> modoObjetivo;
  final Value<int> duracionCicloBase;
  final Value<int> duracionSangradoBase;
  final Value<int> faseLuteaBase;
  final Value<String> temaVisual;
  final Value<bool> modoDiscreto;
  final Value<bool> pantallaSegura;
  final Value<bool> animacionesReducidas;
  final Value<bool> bloqueoBiometrico;
  final Value<int> graciaBiometriaSegundos;
  final Value<bool> onboardingCompletado;
  final Value<bool> avisoMedicoAceptado;
  final Value<String?> fechaSalidaHormonal;
  final Value<String> textoWidgetDiscreto;
  const PerfilUsuariaCompanion({
    this.id = const Value.absent(),
    this.nombreApodo = const Value.absent(),
    this.anioNacimientoOpcional = const Value.absent(),
    this.modoObjetivo = const Value.absent(),
    this.duracionCicloBase = const Value.absent(),
    this.duracionSangradoBase = const Value.absent(),
    this.faseLuteaBase = const Value.absent(),
    this.temaVisual = const Value.absent(),
    this.modoDiscreto = const Value.absent(),
    this.pantallaSegura = const Value.absent(),
    this.animacionesReducidas = const Value.absent(),
    this.bloqueoBiometrico = const Value.absent(),
    this.graciaBiometriaSegundos = const Value.absent(),
    this.onboardingCompletado = const Value.absent(),
    this.avisoMedicoAceptado = const Value.absent(),
    this.fechaSalidaHormonal = const Value.absent(),
    this.textoWidgetDiscreto = const Value.absent(),
  });
  PerfilUsuariaCompanion.insert({
    this.id = const Value.absent(),
    this.nombreApodo = const Value.absent(),
    this.anioNacimientoOpcional = const Value.absent(),
    this.modoObjetivo = const Value.absent(),
    this.duracionCicloBase = const Value.absent(),
    this.duracionSangradoBase = const Value.absent(),
    this.faseLuteaBase = const Value.absent(),
    this.temaVisual = const Value.absent(),
    this.modoDiscreto = const Value.absent(),
    this.pantallaSegura = const Value.absent(),
    this.animacionesReducidas = const Value.absent(),
    this.bloqueoBiometrico = const Value.absent(),
    this.graciaBiometriaSegundos = const Value.absent(),
    this.onboardingCompletado = const Value.absent(),
    this.avisoMedicoAceptado = const Value.absent(),
    this.fechaSalidaHormonal = const Value.absent(),
    this.textoWidgetDiscreto = const Value.absent(),
  });
  static Insertable<PerfilUsuariaData> custom({
    Expression<int>? id,
    Expression<String>? nombreApodo,
    Expression<int>? anioNacimientoOpcional,
    Expression<String>? modoObjetivo,
    Expression<int>? duracionCicloBase,
    Expression<int>? duracionSangradoBase,
    Expression<int>? faseLuteaBase,
    Expression<String>? temaVisual,
    Expression<bool>? modoDiscreto,
    Expression<bool>? pantallaSegura,
    Expression<bool>? animacionesReducidas,
    Expression<bool>? bloqueoBiometrico,
    Expression<int>? graciaBiometriaSegundos,
    Expression<bool>? onboardingCompletado,
    Expression<bool>? avisoMedicoAceptado,
    Expression<String>? fechaSalidaHormonal,
    Expression<String>? textoWidgetDiscreto,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombreApodo != null) 'nombre_apodo': nombreApodo,
      if (anioNacimientoOpcional != null)
        'anio_nacimiento_opcional': anioNacimientoOpcional,
      if (modoObjetivo != null) 'modo_objetivo': modoObjetivo,
      if (duracionCicloBase != null) 'duracion_ciclo_base': duracionCicloBase,
      if (duracionSangradoBase != null)
        'duracion_sangrado_base': duracionSangradoBase,
      if (faseLuteaBase != null) 'fase_lutea_base': faseLuteaBase,
      if (temaVisual != null) 'tema_visual': temaVisual,
      if (modoDiscreto != null) 'modo_discreto': modoDiscreto,
      if (pantallaSegura != null) 'pantalla_segura': pantallaSegura,
      if (animacionesReducidas != null)
        'animaciones_reducidas': animacionesReducidas,
      if (bloqueoBiometrico != null) 'bloqueo_biometrico': bloqueoBiometrico,
      if (graciaBiometriaSegundos != null)
        'gracia_biometria_segundos': graciaBiometriaSegundos,
      if (onboardingCompletado != null)
        'onboarding_completado': onboardingCompletado,
      if (avisoMedicoAceptado != null)
        'aviso_medico_aceptado': avisoMedicoAceptado,
      if (fechaSalidaHormonal != null)
        'fecha_salida_hormonal': fechaSalidaHormonal,
      if (textoWidgetDiscreto != null)
        'texto_widget_discreto': textoWidgetDiscreto,
    });
  }

  PerfilUsuariaCompanion copyWith({
    Value<int>? id,
    Value<String>? nombreApodo,
    Value<int?>? anioNacimientoOpcional,
    Value<String>? modoObjetivo,
    Value<int>? duracionCicloBase,
    Value<int>? duracionSangradoBase,
    Value<int>? faseLuteaBase,
    Value<String>? temaVisual,
    Value<bool>? modoDiscreto,
    Value<bool>? pantallaSegura,
    Value<bool>? animacionesReducidas,
    Value<bool>? bloqueoBiometrico,
    Value<int>? graciaBiometriaSegundos,
    Value<bool>? onboardingCompletado,
    Value<bool>? avisoMedicoAceptado,
    Value<String?>? fechaSalidaHormonal,
    Value<String>? textoWidgetDiscreto,
  }) {
    return PerfilUsuariaCompanion(
      id: id ?? this.id,
      nombreApodo: nombreApodo ?? this.nombreApodo,
      anioNacimientoOpcional:
          anioNacimientoOpcional ?? this.anioNacimientoOpcional,
      modoObjetivo: modoObjetivo ?? this.modoObjetivo,
      duracionCicloBase: duracionCicloBase ?? this.duracionCicloBase,
      duracionSangradoBase: duracionSangradoBase ?? this.duracionSangradoBase,
      faseLuteaBase: faseLuteaBase ?? this.faseLuteaBase,
      temaVisual: temaVisual ?? this.temaVisual,
      modoDiscreto: modoDiscreto ?? this.modoDiscreto,
      pantallaSegura: pantallaSegura ?? this.pantallaSegura,
      animacionesReducidas: animacionesReducidas ?? this.animacionesReducidas,
      bloqueoBiometrico: bloqueoBiometrico ?? this.bloqueoBiometrico,
      graciaBiometriaSegundos:
          graciaBiometriaSegundos ?? this.graciaBiometriaSegundos,
      onboardingCompletado: onboardingCompletado ?? this.onboardingCompletado,
      avisoMedicoAceptado: avisoMedicoAceptado ?? this.avisoMedicoAceptado,
      fechaSalidaHormonal: fechaSalidaHormonal ?? this.fechaSalidaHormonal,
      textoWidgetDiscreto: textoWidgetDiscreto ?? this.textoWidgetDiscreto,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombreApodo.present) {
      map['nombre_apodo'] = Variable<String>(nombreApodo.value);
    }
    if (anioNacimientoOpcional.present) {
      map['anio_nacimiento_opcional'] = Variable<int>(
        anioNacimientoOpcional.value,
      );
    }
    if (modoObjetivo.present) {
      map['modo_objetivo'] = Variable<String>(modoObjetivo.value);
    }
    if (duracionCicloBase.present) {
      map['duracion_ciclo_base'] = Variable<int>(duracionCicloBase.value);
    }
    if (duracionSangradoBase.present) {
      map['duracion_sangrado_base'] = Variable<int>(duracionSangradoBase.value);
    }
    if (faseLuteaBase.present) {
      map['fase_lutea_base'] = Variable<int>(faseLuteaBase.value);
    }
    if (temaVisual.present) {
      map['tema_visual'] = Variable<String>(temaVisual.value);
    }
    if (modoDiscreto.present) {
      map['modo_discreto'] = Variable<bool>(modoDiscreto.value);
    }
    if (pantallaSegura.present) {
      map['pantalla_segura'] = Variable<bool>(pantallaSegura.value);
    }
    if (animacionesReducidas.present) {
      map['animaciones_reducidas'] = Variable<bool>(animacionesReducidas.value);
    }
    if (bloqueoBiometrico.present) {
      map['bloqueo_biometrico'] = Variable<bool>(bloqueoBiometrico.value);
    }
    if (graciaBiometriaSegundos.present) {
      map['gracia_biometria_segundos'] = Variable<int>(
        graciaBiometriaSegundos.value,
      );
    }
    if (onboardingCompletado.present) {
      map['onboarding_completado'] = Variable<bool>(onboardingCompletado.value);
    }
    if (avisoMedicoAceptado.present) {
      map['aviso_medico_aceptado'] = Variable<bool>(avisoMedicoAceptado.value);
    }
    if (fechaSalidaHormonal.present) {
      map['fecha_salida_hormonal'] = Variable<String>(
        fechaSalidaHormonal.value,
      );
    }
    if (textoWidgetDiscreto.present) {
      map['texto_widget_discreto'] = Variable<String>(
        textoWidgetDiscreto.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfilUsuariaCompanion(')
          ..write('id: $id, ')
          ..write('nombreApodo: $nombreApodo, ')
          ..write('anioNacimientoOpcional: $anioNacimientoOpcional, ')
          ..write('modoObjetivo: $modoObjetivo, ')
          ..write('duracionCicloBase: $duracionCicloBase, ')
          ..write('duracionSangradoBase: $duracionSangradoBase, ')
          ..write('faseLuteaBase: $faseLuteaBase, ')
          ..write('temaVisual: $temaVisual, ')
          ..write('modoDiscreto: $modoDiscreto, ')
          ..write('pantallaSegura: $pantallaSegura, ')
          ..write('animacionesReducidas: $animacionesReducidas, ')
          ..write('bloqueoBiometrico: $bloqueoBiometrico, ')
          ..write('graciaBiometriaSegundos: $graciaBiometriaSegundos, ')
          ..write('onboardingCompletado: $onboardingCompletado, ')
          ..write('avisoMedicoAceptado: $avisoMedicoAceptado, ')
          ..write('fechaSalidaHormonal: $fechaSalidaHormonal, ')
          ..write('textoWidgetDiscreto: $textoWidgetDiscreto')
          ..write(')'))
        .toString();
  }
}

class $PeriodosConfirmadosTable extends PeriodosConfirmados
    with TableInfo<$PeriodosConfirmadosTable, PeriodosConfirmado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeriodosConfirmadosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idPeriodoMeta = const VerificationMeta(
    'idPeriodo',
  );
  @override
  late final GeneratedColumn<int> idPeriodo = GeneratedColumn<int>(
    'id_periodo',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _fechaInicioMeta = const VerificationMeta(
    'fechaInicio',
  );
  @override
  late final GeneratedColumn<String> fechaInicio = GeneratedColumn<String>(
    'fecha_inicio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaFinMeta = const VerificationMeta(
    'fechaFin',
  );
  @override
  late final GeneratedColumn<String> fechaFin = GeneratedColumn<String>(
    'fecha_fin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _esCicloAtipicoMeta = const VerificationMeta(
    'esCicloAtipico',
  );
  @override
  late final GeneratedColumn<bool> esCicloAtipico = GeneratedColumn<bool>(
    'es_ciclo_atipico',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("es_ciclo_atipico" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notasPeriodoMeta = const VerificationMeta(
    'notasPeriodo',
  );
  @override
  late final GeneratedColumn<String> notasPeriodo = GeneratedColumn<String>(
    'notas_periodo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<String> actualizadoEn = GeneratedColumn<String>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idPeriodo,
    fechaInicio,
    fechaFin,
    esCicloAtipico,
    notasPeriodo,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'periodos_confirmados';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeriodosConfirmado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_periodo')) {
      context.handle(
        _idPeriodoMeta,
        idPeriodo.isAcceptableOrUnknown(data['id_periodo']!, _idPeriodoMeta),
      );
    }
    if (data.containsKey('fecha_inicio')) {
      context.handle(
        _fechaInicioMeta,
        fechaInicio.isAcceptableOrUnknown(
          data['fecha_inicio']!,
          _fechaInicioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaInicioMeta);
    }
    if (data.containsKey('fecha_fin')) {
      context.handle(
        _fechaFinMeta,
        fechaFin.isAcceptableOrUnknown(data['fecha_fin']!, _fechaFinMeta),
      );
    }
    if (data.containsKey('es_ciclo_atipico')) {
      context.handle(
        _esCicloAtipicoMeta,
        esCicloAtipico.isAcceptableOrUnknown(
          data['es_ciclo_atipico']!,
          _esCicloAtipicoMeta,
        ),
      );
    }
    if (data.containsKey('notas_periodo')) {
      context.handle(
        _notasPeriodoMeta,
        notasPeriodo.isAcceptableOrUnknown(
          data['notas_periodo']!,
          _notasPeriodoMeta,
        ),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idPeriodo};
  @override
  PeriodosConfirmado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeriodosConfirmado(
      idPeriodo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id_periodo'],
      )!,
      fechaInicio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_inicio'],
      )!,
      fechaFin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_fin'],
      ),
      esCicloAtipico: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_ciclo_atipico'],
      )!,
      notasPeriodo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas_periodo'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $PeriodosConfirmadosTable createAlias(String alias) {
    return $PeriodosConfirmadosTable(attachedDatabase, alias);
  }
}

class PeriodosConfirmado extends DataClass
    implements Insertable<PeriodosConfirmado> {
  final int idPeriodo;
  final String fechaInicio;
  final String? fechaFin;
  final bool esCicloAtipico;
  final String notasPeriodo;
  final String actualizadoEn;
  const PeriodosConfirmado({
    required this.idPeriodo,
    required this.fechaInicio,
    this.fechaFin,
    required this.esCicloAtipico,
    required this.notasPeriodo,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id_periodo'] = Variable<int>(idPeriodo);
    map['fecha_inicio'] = Variable<String>(fechaInicio);
    if (!nullToAbsent || fechaFin != null) {
      map['fecha_fin'] = Variable<String>(fechaFin);
    }
    map['es_ciclo_atipico'] = Variable<bool>(esCicloAtipico);
    map['notas_periodo'] = Variable<String>(notasPeriodo);
    map['actualizado_en'] = Variable<String>(actualizadoEn);
    return map;
  }

  PeriodosConfirmadosCompanion toCompanion(bool nullToAbsent) {
    return PeriodosConfirmadosCompanion(
      idPeriodo: Value(idPeriodo),
      fechaInicio: Value(fechaInicio),
      fechaFin: fechaFin == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaFin),
      esCicloAtipico: Value(esCicloAtipico),
      notasPeriodo: Value(notasPeriodo),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory PeriodosConfirmado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeriodosConfirmado(
      idPeriodo: serializer.fromJson<int>(json['idPeriodo']),
      fechaInicio: serializer.fromJson<String>(json['fechaInicio']),
      fechaFin: serializer.fromJson<String?>(json['fechaFin']),
      esCicloAtipico: serializer.fromJson<bool>(json['esCicloAtipico']),
      notasPeriodo: serializer.fromJson<String>(json['notasPeriodo']),
      actualizadoEn: serializer.fromJson<String>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idPeriodo': serializer.toJson<int>(idPeriodo),
      'fechaInicio': serializer.toJson<String>(fechaInicio),
      'fechaFin': serializer.toJson<String?>(fechaFin),
      'esCicloAtipico': serializer.toJson<bool>(esCicloAtipico),
      'notasPeriodo': serializer.toJson<String>(notasPeriodo),
      'actualizadoEn': serializer.toJson<String>(actualizadoEn),
    };
  }

  PeriodosConfirmado copyWith({
    int? idPeriodo,
    String? fechaInicio,
    Value<String?> fechaFin = const Value.absent(),
    bool? esCicloAtipico,
    String? notasPeriodo,
    String? actualizadoEn,
  }) => PeriodosConfirmado(
    idPeriodo: idPeriodo ?? this.idPeriodo,
    fechaInicio: fechaInicio ?? this.fechaInicio,
    fechaFin: fechaFin.present ? fechaFin.value : this.fechaFin,
    esCicloAtipico: esCicloAtipico ?? this.esCicloAtipico,
    notasPeriodo: notasPeriodo ?? this.notasPeriodo,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  PeriodosConfirmado copyWithCompanion(PeriodosConfirmadosCompanion data) {
    return PeriodosConfirmado(
      idPeriodo: data.idPeriodo.present ? data.idPeriodo.value : this.idPeriodo,
      fechaInicio: data.fechaInicio.present
          ? data.fechaInicio.value
          : this.fechaInicio,
      fechaFin: data.fechaFin.present ? data.fechaFin.value : this.fechaFin,
      esCicloAtipico: data.esCicloAtipico.present
          ? data.esCicloAtipico.value
          : this.esCicloAtipico,
      notasPeriodo: data.notasPeriodo.present
          ? data.notasPeriodo.value
          : this.notasPeriodo,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeriodosConfirmado(')
          ..write('idPeriodo: $idPeriodo, ')
          ..write('fechaInicio: $fechaInicio, ')
          ..write('fechaFin: $fechaFin, ')
          ..write('esCicloAtipico: $esCicloAtipico, ')
          ..write('notasPeriodo: $notasPeriodo, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idPeriodo,
    fechaInicio,
    fechaFin,
    esCicloAtipico,
    notasPeriodo,
    actualizadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeriodosConfirmado &&
          other.idPeriodo == this.idPeriodo &&
          other.fechaInicio == this.fechaInicio &&
          other.fechaFin == this.fechaFin &&
          other.esCicloAtipico == this.esCicloAtipico &&
          other.notasPeriodo == this.notasPeriodo &&
          other.actualizadoEn == this.actualizadoEn);
}

class PeriodosConfirmadosCompanion extends UpdateCompanion<PeriodosConfirmado> {
  final Value<int> idPeriodo;
  final Value<String> fechaInicio;
  final Value<String?> fechaFin;
  final Value<bool> esCicloAtipico;
  final Value<String> notasPeriodo;
  final Value<String> actualizadoEn;
  const PeriodosConfirmadosCompanion({
    this.idPeriodo = const Value.absent(),
    this.fechaInicio = const Value.absent(),
    this.fechaFin = const Value.absent(),
    this.esCicloAtipico = const Value.absent(),
    this.notasPeriodo = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
  });
  PeriodosConfirmadosCompanion.insert({
    this.idPeriodo = const Value.absent(),
    required String fechaInicio,
    this.fechaFin = const Value.absent(),
    this.esCicloAtipico = const Value.absent(),
    this.notasPeriodo = const Value.absent(),
    required String actualizadoEn,
  }) : fechaInicio = Value(fechaInicio),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<PeriodosConfirmado> custom({
    Expression<int>? idPeriodo,
    Expression<String>? fechaInicio,
    Expression<String>? fechaFin,
    Expression<bool>? esCicloAtipico,
    Expression<String>? notasPeriodo,
    Expression<String>? actualizadoEn,
  }) {
    return RawValuesInsertable({
      if (idPeriodo != null) 'id_periodo': idPeriodo,
      if (fechaInicio != null) 'fecha_inicio': fechaInicio,
      if (fechaFin != null) 'fecha_fin': fechaFin,
      if (esCicloAtipico != null) 'es_ciclo_atipico': esCicloAtipico,
      if (notasPeriodo != null) 'notas_periodo': notasPeriodo,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
    });
  }

  PeriodosConfirmadosCompanion copyWith({
    Value<int>? idPeriodo,
    Value<String>? fechaInicio,
    Value<String?>? fechaFin,
    Value<bool>? esCicloAtipico,
    Value<String>? notasPeriodo,
    Value<String>? actualizadoEn,
  }) {
    return PeriodosConfirmadosCompanion(
      idPeriodo: idPeriodo ?? this.idPeriodo,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
      esCicloAtipico: esCicloAtipico ?? this.esCicloAtipico,
      notasPeriodo: notasPeriodo ?? this.notasPeriodo,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idPeriodo.present) {
      map['id_periodo'] = Variable<int>(idPeriodo.value);
    }
    if (fechaInicio.present) {
      map['fecha_inicio'] = Variable<String>(fechaInicio.value);
    }
    if (fechaFin.present) {
      map['fecha_fin'] = Variable<String>(fechaFin.value);
    }
    if (esCicloAtipico.present) {
      map['es_ciclo_atipico'] = Variable<bool>(esCicloAtipico.value);
    }
    if (notasPeriodo.present) {
      map['notas_periodo'] = Variable<String>(notasPeriodo.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<String>(actualizadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeriodosConfirmadosCompanion(')
          ..write('idPeriodo: $idPeriodo, ')
          ..write('fechaInicio: $fechaInicio, ')
          ..write('fechaFin: $fechaFin, ')
          ..write('esCicloAtipico: $esCicloAtipico, ')
          ..write('notasPeriodo: $notasPeriodo, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }
}

class $RegistrosDiariosTable extends RegistrosDiarios
    with TableInfo<$RegistrosDiariosTable, RegistrosDiario> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistrosDiariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intensidadSangradoMeta =
      const VerificationMeta('intensidadSangrado');
  @override
  late final GeneratedColumn<int> intensidadSangrado = GeneratedColumn<int>(
    'intensidad_sangrado',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _esSpottingMeta = const VerificationMeta(
    'esSpotting',
  );
  @override
  late final GeneratedColumn<bool> esSpotting = GeneratedColumn<bool>(
    'es_spotting',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("es_spotting" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tipoSangradoMeta = const VerificationMeta(
    'tipoSangrado',
  );
  @override
  late final GeneratedColumn<String> tipoSangrado = GeneratedColumn<String>(
    'tipo_sangrado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ninguno'),
  );
  static const VerificationMeta _temperaturaBasalMeta = const VerificationMeta(
    'temperaturaBasal',
  );
  @override
  late final GeneratedColumn<double> temperaturaBasal = GeneratedColumn<double>(
    'temperatura_basal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _testLhResultadoMeta = const VerificationMeta(
    'testLhResultado',
  );
  @override
  late final GeneratedColumn<String> testLhResultado = GeneratedColumn<String>(
    'test_lh_resultado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ninguno'),
  );
  static const VerificationMeta _pesoMeta = const VerificationMeta('peso');
  @override
  late final GeneratedColumn<double> peso = GeneratedColumn<double>(
    'peso',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notasPrivadasMeta = const VerificationMeta(
    'notasPrivadas',
  );
  @override
  late final GeneratedColumn<String> notasPrivadas = GeneratedColumn<String>(
    'notas_privadas',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<String> actualizadoEn = GeneratedColumn<String>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    fecha,
    intensidadSangrado,
    esSpotting,
    tipoSangrado,
    temperaturaBasal,
    testLhResultado,
    peso,
    notasPrivadas,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registros_diarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegistrosDiario> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('intensidad_sangrado')) {
      context.handle(
        _intensidadSangradoMeta,
        intensidadSangrado.isAcceptableOrUnknown(
          data['intensidad_sangrado']!,
          _intensidadSangradoMeta,
        ),
      );
    }
    if (data.containsKey('es_spotting')) {
      context.handle(
        _esSpottingMeta,
        esSpotting.isAcceptableOrUnknown(data['es_spotting']!, _esSpottingMeta),
      );
    }
    if (data.containsKey('tipo_sangrado')) {
      context.handle(
        _tipoSangradoMeta,
        tipoSangrado.isAcceptableOrUnknown(
          data['tipo_sangrado']!,
          _tipoSangradoMeta,
        ),
      );
    }
    if (data.containsKey('temperatura_basal')) {
      context.handle(
        _temperaturaBasalMeta,
        temperaturaBasal.isAcceptableOrUnknown(
          data['temperatura_basal']!,
          _temperaturaBasalMeta,
        ),
      );
    }
    if (data.containsKey('test_lh_resultado')) {
      context.handle(
        _testLhResultadoMeta,
        testLhResultado.isAcceptableOrUnknown(
          data['test_lh_resultado']!,
          _testLhResultadoMeta,
        ),
      );
    }
    if (data.containsKey('peso')) {
      context.handle(
        _pesoMeta,
        peso.isAcceptableOrUnknown(data['peso']!, _pesoMeta),
      );
    }
    if (data.containsKey('notas_privadas')) {
      context.handle(
        _notasPrivadasMeta,
        notasPrivadas.isAcceptableOrUnknown(
          data['notas_privadas']!,
          _notasPrivadasMeta,
        ),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fecha};
  @override
  RegistrosDiario map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegistrosDiario(
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      intensidadSangrado: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intensidad_sangrado'],
      )!,
      esSpotting: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_spotting'],
      )!,
      tipoSangrado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_sangrado'],
      )!,
      temperaturaBasal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperatura_basal'],
      ),
      testLhResultado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}test_lh_resultado'],
      )!,
      peso: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peso'],
      ),
      notasPrivadas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas_privadas'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $RegistrosDiariosTable createAlias(String alias) {
    return $RegistrosDiariosTable(attachedDatabase, alias);
  }
}

class RegistrosDiario extends DataClass implements Insertable<RegistrosDiario> {
  final String fecha;
  final int intensidadSangrado;
  final bool esSpotting;

  /// rojo_brillante, rojo_oscuro, marron_oxidado, rosado_spotting, ninguno
  final String tipoSangrado;
  final double? temperaturaBasal;

  /// negativo, positivo, pico, ninguno
  final String testLhResultado;
  final double? peso;
  final String notasPrivadas;
  final String actualizadoEn;
  const RegistrosDiario({
    required this.fecha,
    required this.intensidadSangrado,
    required this.esSpotting,
    required this.tipoSangrado,
    this.temperaturaBasal,
    required this.testLhResultado,
    this.peso,
    required this.notasPrivadas,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['fecha'] = Variable<String>(fecha);
    map['intensidad_sangrado'] = Variable<int>(intensidadSangrado);
    map['es_spotting'] = Variable<bool>(esSpotting);
    map['tipo_sangrado'] = Variable<String>(tipoSangrado);
    if (!nullToAbsent || temperaturaBasal != null) {
      map['temperatura_basal'] = Variable<double>(temperaturaBasal);
    }
    map['test_lh_resultado'] = Variable<String>(testLhResultado);
    if (!nullToAbsent || peso != null) {
      map['peso'] = Variable<double>(peso);
    }
    map['notas_privadas'] = Variable<String>(notasPrivadas);
    map['actualizado_en'] = Variable<String>(actualizadoEn);
    return map;
  }

  RegistrosDiariosCompanion toCompanion(bool nullToAbsent) {
    return RegistrosDiariosCompanion(
      fecha: Value(fecha),
      intensidadSangrado: Value(intensidadSangrado),
      esSpotting: Value(esSpotting),
      tipoSangrado: Value(tipoSangrado),
      temperaturaBasal: temperaturaBasal == null && nullToAbsent
          ? const Value.absent()
          : Value(temperaturaBasal),
      testLhResultado: Value(testLhResultado),
      peso: peso == null && nullToAbsent ? const Value.absent() : Value(peso),
      notasPrivadas: Value(notasPrivadas),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory RegistrosDiario.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegistrosDiario(
      fecha: serializer.fromJson<String>(json['fecha']),
      intensidadSangrado: serializer.fromJson<int>(json['intensidadSangrado']),
      esSpotting: serializer.fromJson<bool>(json['esSpotting']),
      tipoSangrado: serializer.fromJson<String>(json['tipoSangrado']),
      temperaturaBasal: serializer.fromJson<double?>(json['temperaturaBasal']),
      testLhResultado: serializer.fromJson<String>(json['testLhResultado']),
      peso: serializer.fromJson<double?>(json['peso']),
      notasPrivadas: serializer.fromJson<String>(json['notasPrivadas']),
      actualizadoEn: serializer.fromJson<String>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fecha': serializer.toJson<String>(fecha),
      'intensidadSangrado': serializer.toJson<int>(intensidadSangrado),
      'esSpotting': serializer.toJson<bool>(esSpotting),
      'tipoSangrado': serializer.toJson<String>(tipoSangrado),
      'temperaturaBasal': serializer.toJson<double?>(temperaturaBasal),
      'testLhResultado': serializer.toJson<String>(testLhResultado),
      'peso': serializer.toJson<double?>(peso),
      'notasPrivadas': serializer.toJson<String>(notasPrivadas),
      'actualizadoEn': serializer.toJson<String>(actualizadoEn),
    };
  }

  RegistrosDiario copyWith({
    String? fecha,
    int? intensidadSangrado,
    bool? esSpotting,
    String? tipoSangrado,
    Value<double?> temperaturaBasal = const Value.absent(),
    String? testLhResultado,
    Value<double?> peso = const Value.absent(),
    String? notasPrivadas,
    String? actualizadoEn,
  }) => RegistrosDiario(
    fecha: fecha ?? this.fecha,
    intensidadSangrado: intensidadSangrado ?? this.intensidadSangrado,
    esSpotting: esSpotting ?? this.esSpotting,
    tipoSangrado: tipoSangrado ?? this.tipoSangrado,
    temperaturaBasal: temperaturaBasal.present
        ? temperaturaBasal.value
        : this.temperaturaBasal,
    testLhResultado: testLhResultado ?? this.testLhResultado,
    peso: peso.present ? peso.value : this.peso,
    notasPrivadas: notasPrivadas ?? this.notasPrivadas,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  RegistrosDiario copyWithCompanion(RegistrosDiariosCompanion data) {
    return RegistrosDiario(
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      intensidadSangrado: data.intensidadSangrado.present
          ? data.intensidadSangrado.value
          : this.intensidadSangrado,
      esSpotting: data.esSpotting.present
          ? data.esSpotting.value
          : this.esSpotting,
      tipoSangrado: data.tipoSangrado.present
          ? data.tipoSangrado.value
          : this.tipoSangrado,
      temperaturaBasal: data.temperaturaBasal.present
          ? data.temperaturaBasal.value
          : this.temperaturaBasal,
      testLhResultado: data.testLhResultado.present
          ? data.testLhResultado.value
          : this.testLhResultado,
      peso: data.peso.present ? data.peso.value : this.peso,
      notasPrivadas: data.notasPrivadas.present
          ? data.notasPrivadas.value
          : this.notasPrivadas,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegistrosDiario(')
          ..write('fecha: $fecha, ')
          ..write('intensidadSangrado: $intensidadSangrado, ')
          ..write('esSpotting: $esSpotting, ')
          ..write('tipoSangrado: $tipoSangrado, ')
          ..write('temperaturaBasal: $temperaturaBasal, ')
          ..write('testLhResultado: $testLhResultado, ')
          ..write('peso: $peso, ')
          ..write('notasPrivadas: $notasPrivadas, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    fecha,
    intensidadSangrado,
    esSpotting,
    tipoSangrado,
    temperaturaBasal,
    testLhResultado,
    peso,
    notasPrivadas,
    actualizadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegistrosDiario &&
          other.fecha == this.fecha &&
          other.intensidadSangrado == this.intensidadSangrado &&
          other.esSpotting == this.esSpotting &&
          other.tipoSangrado == this.tipoSangrado &&
          other.temperaturaBasal == this.temperaturaBasal &&
          other.testLhResultado == this.testLhResultado &&
          other.peso == this.peso &&
          other.notasPrivadas == this.notasPrivadas &&
          other.actualizadoEn == this.actualizadoEn);
}

class RegistrosDiariosCompanion extends UpdateCompanion<RegistrosDiario> {
  final Value<String> fecha;
  final Value<int> intensidadSangrado;
  final Value<bool> esSpotting;
  final Value<String> tipoSangrado;
  final Value<double?> temperaturaBasal;
  final Value<String> testLhResultado;
  final Value<double?> peso;
  final Value<String> notasPrivadas;
  final Value<String> actualizadoEn;
  final Value<int> rowid;
  const RegistrosDiariosCompanion({
    this.fecha = const Value.absent(),
    this.intensidadSangrado = const Value.absent(),
    this.esSpotting = const Value.absent(),
    this.tipoSangrado = const Value.absent(),
    this.temperaturaBasal = const Value.absent(),
    this.testLhResultado = const Value.absent(),
    this.peso = const Value.absent(),
    this.notasPrivadas = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RegistrosDiariosCompanion.insert({
    required String fecha,
    this.intensidadSangrado = const Value.absent(),
    this.esSpotting = const Value.absent(),
    this.tipoSangrado = const Value.absent(),
    this.temperaturaBasal = const Value.absent(),
    this.testLhResultado = const Value.absent(),
    this.peso = const Value.absent(),
    this.notasPrivadas = const Value.absent(),
    required String actualizadoEn,
    this.rowid = const Value.absent(),
  }) : fecha = Value(fecha),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<RegistrosDiario> custom({
    Expression<String>? fecha,
    Expression<int>? intensidadSangrado,
    Expression<bool>? esSpotting,
    Expression<String>? tipoSangrado,
    Expression<double>? temperaturaBasal,
    Expression<String>? testLhResultado,
    Expression<double>? peso,
    Expression<String>? notasPrivadas,
    Expression<String>? actualizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fecha != null) 'fecha': fecha,
      if (intensidadSangrado != null) 'intensidad_sangrado': intensidadSangrado,
      if (esSpotting != null) 'es_spotting': esSpotting,
      if (tipoSangrado != null) 'tipo_sangrado': tipoSangrado,
      if (temperaturaBasal != null) 'temperatura_basal': temperaturaBasal,
      if (testLhResultado != null) 'test_lh_resultado': testLhResultado,
      if (peso != null) 'peso': peso,
      if (notasPrivadas != null) 'notas_privadas': notasPrivadas,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RegistrosDiariosCompanion copyWith({
    Value<String>? fecha,
    Value<int>? intensidadSangrado,
    Value<bool>? esSpotting,
    Value<String>? tipoSangrado,
    Value<double?>? temperaturaBasal,
    Value<String>? testLhResultado,
    Value<double?>? peso,
    Value<String>? notasPrivadas,
    Value<String>? actualizadoEn,
    Value<int>? rowid,
  }) {
    return RegistrosDiariosCompanion(
      fecha: fecha ?? this.fecha,
      intensidadSangrado: intensidadSangrado ?? this.intensidadSangrado,
      esSpotting: esSpotting ?? this.esSpotting,
      tipoSangrado: tipoSangrado ?? this.tipoSangrado,
      temperaturaBasal: temperaturaBasal ?? this.temperaturaBasal,
      testLhResultado: testLhResultado ?? this.testLhResultado,
      peso: peso ?? this.peso,
      notasPrivadas: notasPrivadas ?? this.notasPrivadas,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (intensidadSangrado.present) {
      map['intensidad_sangrado'] = Variable<int>(intensidadSangrado.value);
    }
    if (esSpotting.present) {
      map['es_spotting'] = Variable<bool>(esSpotting.value);
    }
    if (tipoSangrado.present) {
      map['tipo_sangrado'] = Variable<String>(tipoSangrado.value);
    }
    if (temperaturaBasal.present) {
      map['temperatura_basal'] = Variable<double>(temperaturaBasal.value);
    }
    if (testLhResultado.present) {
      map['test_lh_resultado'] = Variable<String>(testLhResultado.value);
    }
    if (peso.present) {
      map['peso'] = Variable<double>(peso.value);
    }
    if (notasPrivadas.present) {
      map['notas_privadas'] = Variable<String>(notasPrivadas.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<String>(actualizadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistrosDiariosCompanion(')
          ..write('fecha: $fecha, ')
          ..write('intensidadSangrado: $intensidadSangrado, ')
          ..write('esSpotting: $esSpotting, ')
          ..write('tipoSangrado: $tipoSangrado, ')
          ..write('temperaturaBasal: $temperaturaBasal, ')
          ..write('testLhResultado: $testLhResultado, ')
          ..write('peso: $peso, ')
          ..write('notasPrivadas: $notasPrivadas, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FluidosRegistradosTable extends FluidosRegistrados
    with TableInfo<$FluidosRegistradosTable, FluidosRegistrado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FluidosRegistradosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaFluidoMeta = const VerificationMeta(
    'categoriaFluido',
  );
  @override
  late final GeneratedColumn<String> categoriaFluido = GeneratedColumn<String>(
    'categoria_fluido',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorObservadoMeta = const VerificationMeta(
    'colorObservado',
  );
  @override
  late final GeneratedColumn<String> colorObservado = GeneratedColumn<String>(
    'color_observado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _olorInusualMeta = const VerificationMeta(
    'olorInusual',
  );
  @override
  late final GeneratedColumn<bool> olorInusual = GeneratedColumn<bool>(
    'olor_inusual',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("olor_inusual" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _molestiaAsociadaMeta = const VerificationMeta(
    'molestiaAsociada',
  );
  @override
  late final GeneratedColumn<String> molestiaAsociada = GeneratedColumn<String>(
    'molestia_asociada',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fecha,
    categoriaFluido,
    colorObservado,
    olorInusual,
    molestiaAsociada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fluidos_registrados';
  @override
  VerificationContext validateIntegrity(
    Insertable<FluidosRegistrado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('categoria_fluido')) {
      context.handle(
        _categoriaFluidoMeta,
        categoriaFluido.isAcceptableOrUnknown(
          data['categoria_fluido']!,
          _categoriaFluidoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoriaFluidoMeta);
    }
    if (data.containsKey('color_observado')) {
      context.handle(
        _colorObservadoMeta,
        colorObservado.isAcceptableOrUnknown(
          data['color_observado']!,
          _colorObservadoMeta,
        ),
      );
    }
    if (data.containsKey('olor_inusual')) {
      context.handle(
        _olorInusualMeta,
        olorInusual.isAcceptableOrUnknown(
          data['olor_inusual']!,
          _olorInusualMeta,
        ),
      );
    }
    if (data.containsKey('molestia_asociada')) {
      context.handle(
        _molestiaAsociadaMeta,
        molestiaAsociada.isAcceptableOrUnknown(
          data['molestia_asociada']!,
          _molestiaAsociadaMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FluidosRegistrado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FluidosRegistrado(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      categoriaFluido: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_fluido'],
      )!,
      colorObservado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_observado'],
      )!,
      olorInusual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}olor_inusual'],
      )!,
      molestiaAsociada: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}molestia_asociada'],
      )!,
    );
  }

  @override
  $FluidosRegistradosTable createAlias(String alias) {
    return $FluidosRegistradosTable(attachedDatabase, alias);
  }
}

class FluidosRegistrado extends DataClass
    implements Insertable<FluidosRegistrado> {
  final int id;
  final String fecha;

  /// seco, pegajoso, cremoso, acuoso, clara_huevo, anomalo
  final String categoriaFluido;

  /// transparente, blanco, marfil, rosado, marron, blanco_grumoso, grisaceo, amarillo_verdoso
  final String colorObservado;
  final bool olorInusual;
  final String molestiaAsociada;
  const FluidosRegistrado({
    required this.id,
    required this.fecha,
    required this.categoriaFluido,
    required this.colorObservado,
    required this.olorInusual,
    required this.molestiaAsociada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fecha'] = Variable<String>(fecha);
    map['categoria_fluido'] = Variable<String>(categoriaFluido);
    map['color_observado'] = Variable<String>(colorObservado);
    map['olor_inusual'] = Variable<bool>(olorInusual);
    map['molestia_asociada'] = Variable<String>(molestiaAsociada);
    return map;
  }

  FluidosRegistradosCompanion toCompanion(bool nullToAbsent) {
    return FluidosRegistradosCompanion(
      id: Value(id),
      fecha: Value(fecha),
      categoriaFluido: Value(categoriaFluido),
      colorObservado: Value(colorObservado),
      olorInusual: Value(olorInusual),
      molestiaAsociada: Value(molestiaAsociada),
    );
  }

  factory FluidosRegistrado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FluidosRegistrado(
      id: serializer.fromJson<int>(json['id']),
      fecha: serializer.fromJson<String>(json['fecha']),
      categoriaFluido: serializer.fromJson<String>(json['categoriaFluido']),
      colorObservado: serializer.fromJson<String>(json['colorObservado']),
      olorInusual: serializer.fromJson<bool>(json['olorInusual']),
      molestiaAsociada: serializer.fromJson<String>(json['molestiaAsociada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fecha': serializer.toJson<String>(fecha),
      'categoriaFluido': serializer.toJson<String>(categoriaFluido),
      'colorObservado': serializer.toJson<String>(colorObservado),
      'olorInusual': serializer.toJson<bool>(olorInusual),
      'molestiaAsociada': serializer.toJson<String>(molestiaAsociada),
    };
  }

  FluidosRegistrado copyWith({
    int? id,
    String? fecha,
    String? categoriaFluido,
    String? colorObservado,
    bool? olorInusual,
    String? molestiaAsociada,
  }) => FluidosRegistrado(
    id: id ?? this.id,
    fecha: fecha ?? this.fecha,
    categoriaFluido: categoriaFluido ?? this.categoriaFluido,
    colorObservado: colorObservado ?? this.colorObservado,
    olorInusual: olorInusual ?? this.olorInusual,
    molestiaAsociada: molestiaAsociada ?? this.molestiaAsociada,
  );
  FluidosRegistrado copyWithCompanion(FluidosRegistradosCompanion data) {
    return FluidosRegistrado(
      id: data.id.present ? data.id.value : this.id,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      categoriaFluido: data.categoriaFluido.present
          ? data.categoriaFluido.value
          : this.categoriaFluido,
      colorObservado: data.colorObservado.present
          ? data.colorObservado.value
          : this.colorObservado,
      olorInusual: data.olorInusual.present
          ? data.olorInusual.value
          : this.olorInusual,
      molestiaAsociada: data.molestiaAsociada.present
          ? data.molestiaAsociada.value
          : this.molestiaAsociada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FluidosRegistrado(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('categoriaFluido: $categoriaFluido, ')
          ..write('colorObservado: $colorObservado, ')
          ..write('olorInusual: $olorInusual, ')
          ..write('molestiaAsociada: $molestiaAsociada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fecha,
    categoriaFluido,
    colorObservado,
    olorInusual,
    molestiaAsociada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FluidosRegistrado &&
          other.id == this.id &&
          other.fecha == this.fecha &&
          other.categoriaFluido == this.categoriaFluido &&
          other.colorObservado == this.colorObservado &&
          other.olorInusual == this.olorInusual &&
          other.molestiaAsociada == this.molestiaAsociada);
}

class FluidosRegistradosCompanion extends UpdateCompanion<FluidosRegistrado> {
  final Value<int> id;
  final Value<String> fecha;
  final Value<String> categoriaFluido;
  final Value<String> colorObservado;
  final Value<bool> olorInusual;
  final Value<String> molestiaAsociada;
  const FluidosRegistradosCompanion({
    this.id = const Value.absent(),
    this.fecha = const Value.absent(),
    this.categoriaFluido = const Value.absent(),
    this.colorObservado = const Value.absent(),
    this.olorInusual = const Value.absent(),
    this.molestiaAsociada = const Value.absent(),
  });
  FluidosRegistradosCompanion.insert({
    this.id = const Value.absent(),
    required String fecha,
    required String categoriaFluido,
    this.colorObservado = const Value.absent(),
    this.olorInusual = const Value.absent(),
    this.molestiaAsociada = const Value.absent(),
  }) : fecha = Value(fecha),
       categoriaFluido = Value(categoriaFluido);
  static Insertable<FluidosRegistrado> custom({
    Expression<int>? id,
    Expression<String>? fecha,
    Expression<String>? categoriaFluido,
    Expression<String>? colorObservado,
    Expression<bool>? olorInusual,
    Expression<String>? molestiaAsociada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fecha != null) 'fecha': fecha,
      if (categoriaFluido != null) 'categoria_fluido': categoriaFluido,
      if (colorObservado != null) 'color_observado': colorObservado,
      if (olorInusual != null) 'olor_inusual': olorInusual,
      if (molestiaAsociada != null) 'molestia_asociada': molestiaAsociada,
    });
  }

  FluidosRegistradosCompanion copyWith({
    Value<int>? id,
    Value<String>? fecha,
    Value<String>? categoriaFluido,
    Value<String>? colorObservado,
    Value<bool>? olorInusual,
    Value<String>? molestiaAsociada,
  }) {
    return FluidosRegistradosCompanion(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      categoriaFluido: categoriaFluido ?? this.categoriaFluido,
      colorObservado: colorObservado ?? this.colorObservado,
      olorInusual: olorInusual ?? this.olorInusual,
      molestiaAsociada: molestiaAsociada ?? this.molestiaAsociada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (categoriaFluido.present) {
      map['categoria_fluido'] = Variable<String>(categoriaFluido.value);
    }
    if (colorObservado.present) {
      map['color_observado'] = Variable<String>(colorObservado.value);
    }
    if (olorInusual.present) {
      map['olor_inusual'] = Variable<bool>(olorInusual.value);
    }
    if (molestiaAsociada.present) {
      map['molestia_asociada'] = Variable<String>(molestiaAsociada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FluidosRegistradosCompanion(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('categoriaFluido: $categoriaFluido, ')
          ..write('colorObservado: $colorObservado, ')
          ..write('olorInusual: $olorInusual, ')
          ..write('molestiaAsociada: $molestiaAsociada')
          ..write(')'))
        .toString();
  }
}

class $EventosIntimidadTable extends EventosIntimidad
    with TableInfo<$EventosIntimidadTable, EventosIntimidadData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosIntimidadTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _horaOpcionalMeta = const VerificationMeta(
    'horaOpcional',
  );
  @override
  late final GeneratedColumn<String> horaOpcional = GeneratedColumn<String>(
    'hora_opcional',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tipoProteccionMeta = const VerificationMeta(
    'tipoProteccion',
  );
  @override
  late final GeneratedColumn<String> tipoProteccion = GeneratedColumn<String>(
    'tipo_proteccion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nivelLibidoMeta = const VerificationMeta(
    'nivelLibido',
  );
  @override
  late final GeneratedColumn<String> nivelLibido = GeneratedColumn<String>(
    'nivel_libido',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _huboOrgasmoMeta = const VerificationMeta(
    'huboOrgasmo',
  );
  @override
  late final GeneratedColumn<bool> huboOrgasmo = GeneratedColumn<bool>(
    'hubo_orgasmo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hubo_orgasmo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dolorOSangradoMeta = const VerificationMeta(
    'dolorOSangrado',
  );
  @override
  late final GeneratedColumn<bool> dolorOSangrado = GeneratedColumn<bool>(
    'dolor_o_sangrado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dolor_o_sangrado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _olvidoAnticonceptivoMeta =
      const VerificationMeta('olvidoAnticonceptivo');
  @override
  late final GeneratedColumn<bool> olvidoAnticonceptivo = GeneratedColumn<bool>(
    'olvido_anticonceptivo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("olvido_anticonceptivo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fecha,
    horaOpcional,
    tipoProteccion,
    nivelLibido,
    huboOrgasmo,
    dolorOSangrado,
    olvidoAnticonceptivo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos_intimidad';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventosIntimidadData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('hora_opcional')) {
      context.handle(
        _horaOpcionalMeta,
        horaOpcional.isAcceptableOrUnknown(
          data['hora_opcional']!,
          _horaOpcionalMeta,
        ),
      );
    }
    if (data.containsKey('tipo_proteccion')) {
      context.handle(
        _tipoProteccionMeta,
        tipoProteccion.isAcceptableOrUnknown(
          data['tipo_proteccion']!,
          _tipoProteccionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tipoProteccionMeta);
    }
    if (data.containsKey('nivel_libido')) {
      context.handle(
        _nivelLibidoMeta,
        nivelLibido.isAcceptableOrUnknown(
          data['nivel_libido']!,
          _nivelLibidoMeta,
        ),
      );
    }
    if (data.containsKey('hubo_orgasmo')) {
      context.handle(
        _huboOrgasmoMeta,
        huboOrgasmo.isAcceptableOrUnknown(
          data['hubo_orgasmo']!,
          _huboOrgasmoMeta,
        ),
      );
    }
    if (data.containsKey('dolor_o_sangrado')) {
      context.handle(
        _dolorOSangradoMeta,
        dolorOSangrado.isAcceptableOrUnknown(
          data['dolor_o_sangrado']!,
          _dolorOSangradoMeta,
        ),
      );
    }
    if (data.containsKey('olvido_anticonceptivo')) {
      context.handle(
        _olvidoAnticonceptivoMeta,
        olvidoAnticonceptivo.isAcceptableOrUnknown(
          data['olvido_anticonceptivo']!,
          _olvidoAnticonceptivoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventosIntimidadData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventosIntimidadData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      horaOpcional: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hora_opcional'],
      ),
      tipoProteccion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_proteccion'],
      )!,
      nivelLibido: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nivel_libido'],
      )!,
      huboOrgasmo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hubo_orgasmo'],
      )!,
      dolorOSangrado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dolor_o_sangrado'],
      )!,
      olvidoAnticonceptivo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}olvido_anticonceptivo'],
      )!,
    );
  }

  @override
  $EventosIntimidadTable createAlias(String alias) {
    return $EventosIntimidadTable(attachedDatabase, alias);
  }
}

class EventosIntimidadData extends DataClass
    implements Insertable<EventosIntimidadData> {
  final int id;
  final String fecha;
  final String? horaOpcional;

  /// sin_proteccion, barrera, heredada_perfil, coito_interrumpido
  final String tipoProteccion;

  /// bajo, normal, alto, muy_alto
  final String nivelLibido;
  final bool huboOrgasmo;
  final bool dolorOSangrado;
  final bool olvidoAnticonceptivo;
  const EventosIntimidadData({
    required this.id,
    required this.fecha,
    this.horaOpcional,
    required this.tipoProteccion,
    required this.nivelLibido,
    required this.huboOrgasmo,
    required this.dolorOSangrado,
    required this.olvidoAnticonceptivo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fecha'] = Variable<String>(fecha);
    if (!nullToAbsent || horaOpcional != null) {
      map['hora_opcional'] = Variable<String>(horaOpcional);
    }
    map['tipo_proteccion'] = Variable<String>(tipoProteccion);
    map['nivel_libido'] = Variable<String>(nivelLibido);
    map['hubo_orgasmo'] = Variable<bool>(huboOrgasmo);
    map['dolor_o_sangrado'] = Variable<bool>(dolorOSangrado);
    map['olvido_anticonceptivo'] = Variable<bool>(olvidoAnticonceptivo);
    return map;
  }

  EventosIntimidadCompanion toCompanion(bool nullToAbsent) {
    return EventosIntimidadCompanion(
      id: Value(id),
      fecha: Value(fecha),
      horaOpcional: horaOpcional == null && nullToAbsent
          ? const Value.absent()
          : Value(horaOpcional),
      tipoProteccion: Value(tipoProteccion),
      nivelLibido: Value(nivelLibido),
      huboOrgasmo: Value(huboOrgasmo),
      dolorOSangrado: Value(dolorOSangrado),
      olvidoAnticonceptivo: Value(olvidoAnticonceptivo),
    );
  }

  factory EventosIntimidadData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventosIntimidadData(
      id: serializer.fromJson<int>(json['id']),
      fecha: serializer.fromJson<String>(json['fecha']),
      horaOpcional: serializer.fromJson<String?>(json['horaOpcional']),
      tipoProteccion: serializer.fromJson<String>(json['tipoProteccion']),
      nivelLibido: serializer.fromJson<String>(json['nivelLibido']),
      huboOrgasmo: serializer.fromJson<bool>(json['huboOrgasmo']),
      dolorOSangrado: serializer.fromJson<bool>(json['dolorOSangrado']),
      olvidoAnticonceptivo: serializer.fromJson<bool>(
        json['olvidoAnticonceptivo'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fecha': serializer.toJson<String>(fecha),
      'horaOpcional': serializer.toJson<String?>(horaOpcional),
      'tipoProteccion': serializer.toJson<String>(tipoProteccion),
      'nivelLibido': serializer.toJson<String>(nivelLibido),
      'huboOrgasmo': serializer.toJson<bool>(huboOrgasmo),
      'dolorOSangrado': serializer.toJson<bool>(dolorOSangrado),
      'olvidoAnticonceptivo': serializer.toJson<bool>(olvidoAnticonceptivo),
    };
  }

  EventosIntimidadData copyWith({
    int? id,
    String? fecha,
    Value<String?> horaOpcional = const Value.absent(),
    String? tipoProteccion,
    String? nivelLibido,
    bool? huboOrgasmo,
    bool? dolorOSangrado,
    bool? olvidoAnticonceptivo,
  }) => EventosIntimidadData(
    id: id ?? this.id,
    fecha: fecha ?? this.fecha,
    horaOpcional: horaOpcional.present ? horaOpcional.value : this.horaOpcional,
    tipoProteccion: tipoProteccion ?? this.tipoProteccion,
    nivelLibido: nivelLibido ?? this.nivelLibido,
    huboOrgasmo: huboOrgasmo ?? this.huboOrgasmo,
    dolorOSangrado: dolorOSangrado ?? this.dolorOSangrado,
    olvidoAnticonceptivo: olvidoAnticonceptivo ?? this.olvidoAnticonceptivo,
  );
  EventosIntimidadData copyWithCompanion(EventosIntimidadCompanion data) {
    return EventosIntimidadData(
      id: data.id.present ? data.id.value : this.id,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      horaOpcional: data.horaOpcional.present
          ? data.horaOpcional.value
          : this.horaOpcional,
      tipoProteccion: data.tipoProteccion.present
          ? data.tipoProteccion.value
          : this.tipoProteccion,
      nivelLibido: data.nivelLibido.present
          ? data.nivelLibido.value
          : this.nivelLibido,
      huboOrgasmo: data.huboOrgasmo.present
          ? data.huboOrgasmo.value
          : this.huboOrgasmo,
      dolorOSangrado: data.dolorOSangrado.present
          ? data.dolorOSangrado.value
          : this.dolorOSangrado,
      olvidoAnticonceptivo: data.olvidoAnticonceptivo.present
          ? data.olvidoAnticonceptivo.value
          : this.olvidoAnticonceptivo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventosIntimidadData(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('horaOpcional: $horaOpcional, ')
          ..write('tipoProteccion: $tipoProteccion, ')
          ..write('nivelLibido: $nivelLibido, ')
          ..write('huboOrgasmo: $huboOrgasmo, ')
          ..write('dolorOSangrado: $dolorOSangrado, ')
          ..write('olvidoAnticonceptivo: $olvidoAnticonceptivo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fecha,
    horaOpcional,
    tipoProteccion,
    nivelLibido,
    huboOrgasmo,
    dolorOSangrado,
    olvidoAnticonceptivo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventosIntimidadData &&
          other.id == this.id &&
          other.fecha == this.fecha &&
          other.horaOpcional == this.horaOpcional &&
          other.tipoProteccion == this.tipoProteccion &&
          other.nivelLibido == this.nivelLibido &&
          other.huboOrgasmo == this.huboOrgasmo &&
          other.dolorOSangrado == this.dolorOSangrado &&
          other.olvidoAnticonceptivo == this.olvidoAnticonceptivo);
}

class EventosIntimidadCompanion extends UpdateCompanion<EventosIntimidadData> {
  final Value<int> id;
  final Value<String> fecha;
  final Value<String?> horaOpcional;
  final Value<String> tipoProteccion;
  final Value<String> nivelLibido;
  final Value<bool> huboOrgasmo;
  final Value<bool> dolorOSangrado;
  final Value<bool> olvidoAnticonceptivo;
  const EventosIntimidadCompanion({
    this.id = const Value.absent(),
    this.fecha = const Value.absent(),
    this.horaOpcional = const Value.absent(),
    this.tipoProteccion = const Value.absent(),
    this.nivelLibido = const Value.absent(),
    this.huboOrgasmo = const Value.absent(),
    this.dolorOSangrado = const Value.absent(),
    this.olvidoAnticonceptivo = const Value.absent(),
  });
  EventosIntimidadCompanion.insert({
    this.id = const Value.absent(),
    required String fecha,
    this.horaOpcional = const Value.absent(),
    required String tipoProteccion,
    this.nivelLibido = const Value.absent(),
    this.huboOrgasmo = const Value.absent(),
    this.dolorOSangrado = const Value.absent(),
    this.olvidoAnticonceptivo = const Value.absent(),
  }) : fecha = Value(fecha),
       tipoProteccion = Value(tipoProteccion);
  static Insertable<EventosIntimidadData> custom({
    Expression<int>? id,
    Expression<String>? fecha,
    Expression<String>? horaOpcional,
    Expression<String>? tipoProteccion,
    Expression<String>? nivelLibido,
    Expression<bool>? huboOrgasmo,
    Expression<bool>? dolorOSangrado,
    Expression<bool>? olvidoAnticonceptivo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fecha != null) 'fecha': fecha,
      if (horaOpcional != null) 'hora_opcional': horaOpcional,
      if (tipoProteccion != null) 'tipo_proteccion': tipoProteccion,
      if (nivelLibido != null) 'nivel_libido': nivelLibido,
      if (huboOrgasmo != null) 'hubo_orgasmo': huboOrgasmo,
      if (dolorOSangrado != null) 'dolor_o_sangrado': dolorOSangrado,
      if (olvidoAnticonceptivo != null)
        'olvido_anticonceptivo': olvidoAnticonceptivo,
    });
  }

  EventosIntimidadCompanion copyWith({
    Value<int>? id,
    Value<String>? fecha,
    Value<String?>? horaOpcional,
    Value<String>? tipoProteccion,
    Value<String>? nivelLibido,
    Value<bool>? huboOrgasmo,
    Value<bool>? dolorOSangrado,
    Value<bool>? olvidoAnticonceptivo,
  }) {
    return EventosIntimidadCompanion(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      horaOpcional: horaOpcional ?? this.horaOpcional,
      tipoProteccion: tipoProteccion ?? this.tipoProteccion,
      nivelLibido: nivelLibido ?? this.nivelLibido,
      huboOrgasmo: huboOrgasmo ?? this.huboOrgasmo,
      dolorOSangrado: dolorOSangrado ?? this.dolorOSangrado,
      olvidoAnticonceptivo: olvidoAnticonceptivo ?? this.olvidoAnticonceptivo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (horaOpcional.present) {
      map['hora_opcional'] = Variable<String>(horaOpcional.value);
    }
    if (tipoProteccion.present) {
      map['tipo_proteccion'] = Variable<String>(tipoProteccion.value);
    }
    if (nivelLibido.present) {
      map['nivel_libido'] = Variable<String>(nivelLibido.value);
    }
    if (huboOrgasmo.present) {
      map['hubo_orgasmo'] = Variable<bool>(huboOrgasmo.value);
    }
    if (dolorOSangrado.present) {
      map['dolor_o_sangrado'] = Variable<bool>(dolorOSangrado.value);
    }
    if (olvidoAnticonceptivo.present) {
      map['olvido_anticonceptivo'] = Variable<bool>(olvidoAnticonceptivo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventosIntimidadCompanion(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('horaOpcional: $horaOpcional, ')
          ..write('tipoProteccion: $tipoProteccion, ')
          ..write('nivelLibido: $nivelLibido, ')
          ..write('huboOrgasmo: $huboOrgasmo, ')
          ..write('dolorOSangrado: $dolorOSangrado, ')
          ..write('olvidoAnticonceptivo: $olvidoAnticonceptivo')
          ..write(')'))
        .toString();
  }
}

class $SintomasYAnomaliasTable extends SintomasYAnomalias
    with TableInfo<$SintomasYAnomaliasTable, SintomasYAnomalia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SintomasYAnomaliasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codigoSintomaMeta = const VerificationMeta(
    'codigoSintoma',
  );
  @override
  late final GeneratedColumn<String> codigoSintoma = GeneratedColumn<String>(
    'codigo_sintoma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaMeta = const VerificationMeta(
    'categoria',
  );
  @override
  late final GeneratedColumn<String> categoria = GeneratedColumn<String>(
    'categoria',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intensidad1A10Meta = const VerificationMeta(
    'intensidad1A10',
  );
  @override
  late final GeneratedColumn<int> intensidad1A10 = GeneratedColumn<int>(
    'intensidad1_a10',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _requiereSeguimientoMeta =
      const VerificationMeta('requiereSeguimiento');
  @override
  late final GeneratedColumn<bool> requiereSeguimiento = GeneratedColumn<bool>(
    'requiere_seguimiento',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("requiere_seguimiento" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fecha,
    codigoSintoma,
    categoria,
    intensidad1A10,
    requiereSeguimiento,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sintomas_y_anomalias';
  @override
  VerificationContext validateIntegrity(
    Insertable<SintomasYAnomalia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('codigo_sintoma')) {
      context.handle(
        _codigoSintomaMeta,
        codigoSintoma.isAcceptableOrUnknown(
          data['codigo_sintoma']!,
          _codigoSintomaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_codigoSintomaMeta);
    }
    if (data.containsKey('categoria')) {
      context.handle(
        _categoriaMeta,
        categoria.isAcceptableOrUnknown(data['categoria']!, _categoriaMeta),
      );
    } else if (isInserting) {
      context.missing(_categoriaMeta);
    }
    if (data.containsKey('intensidad1_a10')) {
      context.handle(
        _intensidad1A10Meta,
        intensidad1A10.isAcceptableOrUnknown(
          data['intensidad1_a10']!,
          _intensidad1A10Meta,
        ),
      );
    }
    if (data.containsKey('requiere_seguimiento')) {
      context.handle(
        _requiereSeguimientoMeta,
        requiereSeguimiento.isAcceptableOrUnknown(
          data['requiere_seguimiento']!,
          _requiereSeguimientoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SintomasYAnomalia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SintomasYAnomalia(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      codigoSintoma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo_sintoma'],
      )!,
      categoria: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria'],
      )!,
      intensidad1A10: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intensidad1_a10'],
      )!,
      requiereSeguimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}requiere_seguimiento'],
      )!,
    );
  }

  @override
  $SintomasYAnomaliasTable createAlias(String alias) {
    return $SintomasYAnomaliasTable(attachedDatabase, alias);
  }
}

class SintomasYAnomalia extends DataClass
    implements Insertable<SintomasYAnomalia> {
  final int id;
  final String fecha;
  final String codigoSintoma;

  /// fisico, emocional, anomalia
  final String categoria;
  final int intensidad1A10;
  final bool requiereSeguimiento;
  const SintomasYAnomalia({
    required this.id,
    required this.fecha,
    required this.codigoSintoma,
    required this.categoria,
    required this.intensidad1A10,
    required this.requiereSeguimiento,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fecha'] = Variable<String>(fecha);
    map['codigo_sintoma'] = Variable<String>(codigoSintoma);
    map['categoria'] = Variable<String>(categoria);
    map['intensidad1_a10'] = Variable<int>(intensidad1A10);
    map['requiere_seguimiento'] = Variable<bool>(requiereSeguimiento);
    return map;
  }

  SintomasYAnomaliasCompanion toCompanion(bool nullToAbsent) {
    return SintomasYAnomaliasCompanion(
      id: Value(id),
      fecha: Value(fecha),
      codigoSintoma: Value(codigoSintoma),
      categoria: Value(categoria),
      intensidad1A10: Value(intensidad1A10),
      requiereSeguimiento: Value(requiereSeguimiento),
    );
  }

  factory SintomasYAnomalia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SintomasYAnomalia(
      id: serializer.fromJson<int>(json['id']),
      fecha: serializer.fromJson<String>(json['fecha']),
      codigoSintoma: serializer.fromJson<String>(json['codigoSintoma']),
      categoria: serializer.fromJson<String>(json['categoria']),
      intensidad1A10: serializer.fromJson<int>(json['intensidad1A10']),
      requiereSeguimiento: serializer.fromJson<bool>(
        json['requiereSeguimiento'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fecha': serializer.toJson<String>(fecha),
      'codigoSintoma': serializer.toJson<String>(codigoSintoma),
      'categoria': serializer.toJson<String>(categoria),
      'intensidad1A10': serializer.toJson<int>(intensidad1A10),
      'requiereSeguimiento': serializer.toJson<bool>(requiereSeguimiento),
    };
  }

  SintomasYAnomalia copyWith({
    int? id,
    String? fecha,
    String? codigoSintoma,
    String? categoria,
    int? intensidad1A10,
    bool? requiereSeguimiento,
  }) => SintomasYAnomalia(
    id: id ?? this.id,
    fecha: fecha ?? this.fecha,
    codigoSintoma: codigoSintoma ?? this.codigoSintoma,
    categoria: categoria ?? this.categoria,
    intensidad1A10: intensidad1A10 ?? this.intensidad1A10,
    requiereSeguimiento: requiereSeguimiento ?? this.requiereSeguimiento,
  );
  SintomasYAnomalia copyWithCompanion(SintomasYAnomaliasCompanion data) {
    return SintomasYAnomalia(
      id: data.id.present ? data.id.value : this.id,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      codigoSintoma: data.codigoSintoma.present
          ? data.codigoSintoma.value
          : this.codigoSintoma,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      intensidad1A10: data.intensidad1A10.present
          ? data.intensidad1A10.value
          : this.intensidad1A10,
      requiereSeguimiento: data.requiereSeguimiento.present
          ? data.requiereSeguimiento.value
          : this.requiereSeguimiento,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SintomasYAnomalia(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('codigoSintoma: $codigoSintoma, ')
          ..write('categoria: $categoria, ')
          ..write('intensidad1A10: $intensidad1A10, ')
          ..write('requiereSeguimiento: $requiereSeguimiento')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fecha,
    codigoSintoma,
    categoria,
    intensidad1A10,
    requiereSeguimiento,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SintomasYAnomalia &&
          other.id == this.id &&
          other.fecha == this.fecha &&
          other.codigoSintoma == this.codigoSintoma &&
          other.categoria == this.categoria &&
          other.intensidad1A10 == this.intensidad1A10 &&
          other.requiereSeguimiento == this.requiereSeguimiento);
}

class SintomasYAnomaliasCompanion extends UpdateCompanion<SintomasYAnomalia> {
  final Value<int> id;
  final Value<String> fecha;
  final Value<String> codigoSintoma;
  final Value<String> categoria;
  final Value<int> intensidad1A10;
  final Value<bool> requiereSeguimiento;
  const SintomasYAnomaliasCompanion({
    this.id = const Value.absent(),
    this.fecha = const Value.absent(),
    this.codigoSintoma = const Value.absent(),
    this.categoria = const Value.absent(),
    this.intensidad1A10 = const Value.absent(),
    this.requiereSeguimiento = const Value.absent(),
  });
  SintomasYAnomaliasCompanion.insert({
    this.id = const Value.absent(),
    required String fecha,
    required String codigoSintoma,
    required String categoria,
    this.intensidad1A10 = const Value.absent(),
    this.requiereSeguimiento = const Value.absent(),
  }) : fecha = Value(fecha),
       codigoSintoma = Value(codigoSintoma),
       categoria = Value(categoria);
  static Insertable<SintomasYAnomalia> custom({
    Expression<int>? id,
    Expression<String>? fecha,
    Expression<String>? codigoSintoma,
    Expression<String>? categoria,
    Expression<int>? intensidad1A10,
    Expression<bool>? requiereSeguimiento,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fecha != null) 'fecha': fecha,
      if (codigoSintoma != null) 'codigo_sintoma': codigoSintoma,
      if (categoria != null) 'categoria': categoria,
      if (intensidad1A10 != null) 'intensidad1_a10': intensidad1A10,
      if (requiereSeguimiento != null)
        'requiere_seguimiento': requiereSeguimiento,
    });
  }

  SintomasYAnomaliasCompanion copyWith({
    Value<int>? id,
    Value<String>? fecha,
    Value<String>? codigoSintoma,
    Value<String>? categoria,
    Value<int>? intensidad1A10,
    Value<bool>? requiereSeguimiento,
  }) {
    return SintomasYAnomaliasCompanion(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      codigoSintoma: codigoSintoma ?? this.codigoSintoma,
      categoria: categoria ?? this.categoria,
      intensidad1A10: intensidad1A10 ?? this.intensidad1A10,
      requiereSeguimiento: requiereSeguimiento ?? this.requiereSeguimiento,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (codigoSintoma.present) {
      map['codigo_sintoma'] = Variable<String>(codigoSintoma.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(categoria.value);
    }
    if (intensidad1A10.present) {
      map['intensidad1_a10'] = Variable<int>(intensidad1A10.value);
    }
    if (requiereSeguimiento.present) {
      map['requiere_seguimiento'] = Variable<bool>(requiereSeguimiento.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SintomasYAnomaliasCompanion(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('codigoSintoma: $codigoSintoma, ')
          ..write('categoria: $categoria, ')
          ..write('intensidad1A10: $intensidad1A10, ')
          ..write('requiereSeguimiento: $requiereSeguimiento')
          ..write(')'))
        .toString();
  }
}

class $SeguimientoEmbarazoTable extends SeguimientoEmbarazo
    with TableInfo<$SeguimientoEmbarazoTable, SeguimientoEmbarazoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeguimientoEmbarazoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idEmbarazoMeta = const VerificationMeta(
    'idEmbarazo',
  );
  @override
  late final GeneratedColumn<int> idEmbarazo = GeneratedColumn<int>(
    'id_embarazo',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _fumReferenciaMeta = const VerificationMeta(
    'fumReferencia',
  );
  @override
  late final GeneratedColumn<String> fumReferencia = GeneratedColumn<String>(
    'fum_referencia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaProbablePartoOverrideMeta =
      const VerificationMeta('fechaProbablePartoOverride');
  @override
  late final GeneratedColumn<String> fechaProbablePartoOverride =
      GeneratedColumn<String>(
        'fecha_probable_parto_override',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _etapaMeta = const VerificationMeta('etapa');
  @override
  late final GeneratedColumn<String> etapa = GeneratedColumn<String>(
    'etapa',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('gestacion'),
  );
  static const VerificationMeta _fechaFinEtapaMeta = const VerificationMeta(
    'fechaFinEtapa',
  );
  @override
  late final GeneratedColumn<String> fechaFinEtapa = GeneratedColumn<String>(
    'fecha_fin_etapa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lactanciaActivaMeta = const VerificationMeta(
    'lactanciaActiva',
  );
  @override
  late final GeneratedColumn<bool> lactanciaActiva = GeneratedColumn<bool>(
    'lactancia_activa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("lactancia_activa" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notasControlMedicoMeta =
      const VerificationMeta('notasControlMedico');
  @override
  late final GeneratedColumn<String> notasControlMedico =
      GeneratedColumn<String>(
        'notas_control_medico',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  @override
  List<GeneratedColumn> get $columns => [
    idEmbarazo,
    fumReferencia,
    fechaProbablePartoOverride,
    etapa,
    fechaFinEtapa,
    lactanciaActiva,
    notasControlMedico,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seguimiento_embarazo';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeguimientoEmbarazoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id_embarazo')) {
      context.handle(
        _idEmbarazoMeta,
        idEmbarazo.isAcceptableOrUnknown(data['id_embarazo']!, _idEmbarazoMeta),
      );
    }
    if (data.containsKey('fum_referencia')) {
      context.handle(
        _fumReferenciaMeta,
        fumReferencia.isAcceptableOrUnknown(
          data['fum_referencia']!,
          _fumReferenciaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fumReferenciaMeta);
    }
    if (data.containsKey('fecha_probable_parto_override')) {
      context.handle(
        _fechaProbablePartoOverrideMeta,
        fechaProbablePartoOverride.isAcceptableOrUnknown(
          data['fecha_probable_parto_override']!,
          _fechaProbablePartoOverrideMeta,
        ),
      );
    }
    if (data.containsKey('etapa')) {
      context.handle(
        _etapaMeta,
        etapa.isAcceptableOrUnknown(data['etapa']!, _etapaMeta),
      );
    }
    if (data.containsKey('fecha_fin_etapa')) {
      context.handle(
        _fechaFinEtapaMeta,
        fechaFinEtapa.isAcceptableOrUnknown(
          data['fecha_fin_etapa']!,
          _fechaFinEtapaMeta,
        ),
      );
    }
    if (data.containsKey('lactancia_activa')) {
      context.handle(
        _lactanciaActivaMeta,
        lactanciaActiva.isAcceptableOrUnknown(
          data['lactancia_activa']!,
          _lactanciaActivaMeta,
        ),
      );
    }
    if (data.containsKey('notas_control_medico')) {
      context.handle(
        _notasControlMedicoMeta,
        notasControlMedico.isAcceptableOrUnknown(
          data['notas_control_medico']!,
          _notasControlMedicoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idEmbarazo};
  @override
  SeguimientoEmbarazoData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeguimientoEmbarazoData(
      idEmbarazo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id_embarazo'],
      )!,
      fumReferencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fum_referencia'],
      )!,
      fechaProbablePartoOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_probable_parto_override'],
      ),
      etapa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etapa'],
      )!,
      fechaFinEtapa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_fin_etapa'],
      ),
      lactanciaActiva: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}lactancia_activa'],
      )!,
      notasControlMedico: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas_control_medico'],
      )!,
    );
  }

  @override
  $SeguimientoEmbarazoTable createAlias(String alias) {
    return $SeguimientoEmbarazoTable(attachedDatabase, alias);
  }
}

class SeguimientoEmbarazoData extends DataClass
    implements Insertable<SeguimientoEmbarazoData> {
  final int idEmbarazo;
  final String fumReferencia;
  final String? fechaProbablePartoOverride;

  /// gestacion, posparto, perdida_archivada
  final String etapa;
  final String? fechaFinEtapa;
  final bool lactanciaActiva;
  final String notasControlMedico;
  const SeguimientoEmbarazoData({
    required this.idEmbarazo,
    required this.fumReferencia,
    this.fechaProbablePartoOverride,
    required this.etapa,
    this.fechaFinEtapa,
    required this.lactanciaActiva,
    required this.notasControlMedico,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id_embarazo'] = Variable<int>(idEmbarazo);
    map['fum_referencia'] = Variable<String>(fumReferencia);
    if (!nullToAbsent || fechaProbablePartoOverride != null) {
      map['fecha_probable_parto_override'] = Variable<String>(
        fechaProbablePartoOverride,
      );
    }
    map['etapa'] = Variable<String>(etapa);
    if (!nullToAbsent || fechaFinEtapa != null) {
      map['fecha_fin_etapa'] = Variable<String>(fechaFinEtapa);
    }
    map['lactancia_activa'] = Variable<bool>(lactanciaActiva);
    map['notas_control_medico'] = Variable<String>(notasControlMedico);
    return map;
  }

  SeguimientoEmbarazoCompanion toCompanion(bool nullToAbsent) {
    return SeguimientoEmbarazoCompanion(
      idEmbarazo: Value(idEmbarazo),
      fumReferencia: Value(fumReferencia),
      fechaProbablePartoOverride:
          fechaProbablePartoOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaProbablePartoOverride),
      etapa: Value(etapa),
      fechaFinEtapa: fechaFinEtapa == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaFinEtapa),
      lactanciaActiva: Value(lactanciaActiva),
      notasControlMedico: Value(notasControlMedico),
    );
  }

  factory SeguimientoEmbarazoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeguimientoEmbarazoData(
      idEmbarazo: serializer.fromJson<int>(json['idEmbarazo']),
      fumReferencia: serializer.fromJson<String>(json['fumReferencia']),
      fechaProbablePartoOverride: serializer.fromJson<String?>(
        json['fechaProbablePartoOverride'],
      ),
      etapa: serializer.fromJson<String>(json['etapa']),
      fechaFinEtapa: serializer.fromJson<String?>(json['fechaFinEtapa']),
      lactanciaActiva: serializer.fromJson<bool>(json['lactanciaActiva']),
      notasControlMedico: serializer.fromJson<String>(
        json['notasControlMedico'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idEmbarazo': serializer.toJson<int>(idEmbarazo),
      'fumReferencia': serializer.toJson<String>(fumReferencia),
      'fechaProbablePartoOverride': serializer.toJson<String?>(
        fechaProbablePartoOverride,
      ),
      'etapa': serializer.toJson<String>(etapa),
      'fechaFinEtapa': serializer.toJson<String?>(fechaFinEtapa),
      'lactanciaActiva': serializer.toJson<bool>(lactanciaActiva),
      'notasControlMedico': serializer.toJson<String>(notasControlMedico),
    };
  }

  SeguimientoEmbarazoData copyWith({
    int? idEmbarazo,
    String? fumReferencia,
    Value<String?> fechaProbablePartoOverride = const Value.absent(),
    String? etapa,
    Value<String?> fechaFinEtapa = const Value.absent(),
    bool? lactanciaActiva,
    String? notasControlMedico,
  }) => SeguimientoEmbarazoData(
    idEmbarazo: idEmbarazo ?? this.idEmbarazo,
    fumReferencia: fumReferencia ?? this.fumReferencia,
    fechaProbablePartoOverride: fechaProbablePartoOverride.present
        ? fechaProbablePartoOverride.value
        : this.fechaProbablePartoOverride,
    etapa: etapa ?? this.etapa,
    fechaFinEtapa: fechaFinEtapa.present
        ? fechaFinEtapa.value
        : this.fechaFinEtapa,
    lactanciaActiva: lactanciaActiva ?? this.lactanciaActiva,
    notasControlMedico: notasControlMedico ?? this.notasControlMedico,
  );
  SeguimientoEmbarazoData copyWithCompanion(SeguimientoEmbarazoCompanion data) {
    return SeguimientoEmbarazoData(
      idEmbarazo: data.idEmbarazo.present
          ? data.idEmbarazo.value
          : this.idEmbarazo,
      fumReferencia: data.fumReferencia.present
          ? data.fumReferencia.value
          : this.fumReferencia,
      fechaProbablePartoOverride: data.fechaProbablePartoOverride.present
          ? data.fechaProbablePartoOverride.value
          : this.fechaProbablePartoOverride,
      etapa: data.etapa.present ? data.etapa.value : this.etapa,
      fechaFinEtapa: data.fechaFinEtapa.present
          ? data.fechaFinEtapa.value
          : this.fechaFinEtapa,
      lactanciaActiva: data.lactanciaActiva.present
          ? data.lactanciaActiva.value
          : this.lactanciaActiva,
      notasControlMedico: data.notasControlMedico.present
          ? data.notasControlMedico.value
          : this.notasControlMedico,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeguimientoEmbarazoData(')
          ..write('idEmbarazo: $idEmbarazo, ')
          ..write('fumReferencia: $fumReferencia, ')
          ..write('fechaProbablePartoOverride: $fechaProbablePartoOverride, ')
          ..write('etapa: $etapa, ')
          ..write('fechaFinEtapa: $fechaFinEtapa, ')
          ..write('lactanciaActiva: $lactanciaActiva, ')
          ..write('notasControlMedico: $notasControlMedico')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idEmbarazo,
    fumReferencia,
    fechaProbablePartoOverride,
    etapa,
    fechaFinEtapa,
    lactanciaActiva,
    notasControlMedico,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeguimientoEmbarazoData &&
          other.idEmbarazo == this.idEmbarazo &&
          other.fumReferencia == this.fumReferencia &&
          other.fechaProbablePartoOverride == this.fechaProbablePartoOverride &&
          other.etapa == this.etapa &&
          other.fechaFinEtapa == this.fechaFinEtapa &&
          other.lactanciaActiva == this.lactanciaActiva &&
          other.notasControlMedico == this.notasControlMedico);
}

class SeguimientoEmbarazoCompanion
    extends UpdateCompanion<SeguimientoEmbarazoData> {
  final Value<int> idEmbarazo;
  final Value<String> fumReferencia;
  final Value<String?> fechaProbablePartoOverride;
  final Value<String> etapa;
  final Value<String?> fechaFinEtapa;
  final Value<bool> lactanciaActiva;
  final Value<String> notasControlMedico;
  const SeguimientoEmbarazoCompanion({
    this.idEmbarazo = const Value.absent(),
    this.fumReferencia = const Value.absent(),
    this.fechaProbablePartoOverride = const Value.absent(),
    this.etapa = const Value.absent(),
    this.fechaFinEtapa = const Value.absent(),
    this.lactanciaActiva = const Value.absent(),
    this.notasControlMedico = const Value.absent(),
  });
  SeguimientoEmbarazoCompanion.insert({
    this.idEmbarazo = const Value.absent(),
    required String fumReferencia,
    this.fechaProbablePartoOverride = const Value.absent(),
    this.etapa = const Value.absent(),
    this.fechaFinEtapa = const Value.absent(),
    this.lactanciaActiva = const Value.absent(),
    this.notasControlMedico = const Value.absent(),
  }) : fumReferencia = Value(fumReferencia);
  static Insertable<SeguimientoEmbarazoData> custom({
    Expression<int>? idEmbarazo,
    Expression<String>? fumReferencia,
    Expression<String>? fechaProbablePartoOverride,
    Expression<String>? etapa,
    Expression<String>? fechaFinEtapa,
    Expression<bool>? lactanciaActiva,
    Expression<String>? notasControlMedico,
  }) {
    return RawValuesInsertable({
      if (idEmbarazo != null) 'id_embarazo': idEmbarazo,
      if (fumReferencia != null) 'fum_referencia': fumReferencia,
      if (fechaProbablePartoOverride != null)
        'fecha_probable_parto_override': fechaProbablePartoOverride,
      if (etapa != null) 'etapa': etapa,
      if (fechaFinEtapa != null) 'fecha_fin_etapa': fechaFinEtapa,
      if (lactanciaActiva != null) 'lactancia_activa': lactanciaActiva,
      if (notasControlMedico != null)
        'notas_control_medico': notasControlMedico,
    });
  }

  SeguimientoEmbarazoCompanion copyWith({
    Value<int>? idEmbarazo,
    Value<String>? fumReferencia,
    Value<String?>? fechaProbablePartoOverride,
    Value<String>? etapa,
    Value<String?>? fechaFinEtapa,
    Value<bool>? lactanciaActiva,
    Value<String>? notasControlMedico,
  }) {
    return SeguimientoEmbarazoCompanion(
      idEmbarazo: idEmbarazo ?? this.idEmbarazo,
      fumReferencia: fumReferencia ?? this.fumReferencia,
      fechaProbablePartoOverride:
          fechaProbablePartoOverride ?? this.fechaProbablePartoOverride,
      etapa: etapa ?? this.etapa,
      fechaFinEtapa: fechaFinEtapa ?? this.fechaFinEtapa,
      lactanciaActiva: lactanciaActiva ?? this.lactanciaActiva,
      notasControlMedico: notasControlMedico ?? this.notasControlMedico,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idEmbarazo.present) {
      map['id_embarazo'] = Variable<int>(idEmbarazo.value);
    }
    if (fumReferencia.present) {
      map['fum_referencia'] = Variable<String>(fumReferencia.value);
    }
    if (fechaProbablePartoOverride.present) {
      map['fecha_probable_parto_override'] = Variable<String>(
        fechaProbablePartoOverride.value,
      );
    }
    if (etapa.present) {
      map['etapa'] = Variable<String>(etapa.value);
    }
    if (fechaFinEtapa.present) {
      map['fecha_fin_etapa'] = Variable<String>(fechaFinEtapa.value);
    }
    if (lactanciaActiva.present) {
      map['lactancia_activa'] = Variable<bool>(lactanciaActiva.value);
    }
    if (notasControlMedico.present) {
      map['notas_control_medico'] = Variable<String>(notasControlMedico.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeguimientoEmbarazoCompanion(')
          ..write('idEmbarazo: $idEmbarazo, ')
          ..write('fumReferencia: $fumReferencia, ')
          ..write('fechaProbablePartoOverride: $fechaProbablePartoOverride, ')
          ..write('etapa: $etapa, ')
          ..write('fechaFinEtapa: $fechaFinEtapa, ')
          ..write('lactanciaActiva: $lactanciaActiva, ')
          ..write('notasControlMedico: $notasControlMedico')
          ..write(')'))
        .toString();
  }
}

class $ConfiguracionAnticonceptivoTable extends ConfiguracionAnticonceptivo
    with
        TableInfo<
          $ConfiguracionAnticonceptivoTable,
          ConfiguracionAnticonceptivoData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConfiguracionAnticonceptivoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _metodoMeta = const VerificationMeta('metodo');
  @override
  late final GeneratedColumn<String> metodo = GeneratedColumn<String>(
    'metodo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaInicioMeta = const VerificationMeta(
    'fechaInicio',
  );
  @override
  late final GeneratedColumn<String> fechaInicio = GeneratedColumn<String>(
    'fecha_inicio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diasActivosMeta = const VerificationMeta(
    'diasActivos',
  );
  @override
  late final GeneratedColumn<int> diasActivos = GeneratedColumn<int>(
    'dias_activos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(21),
  );
  static const VerificationMeta _diasPausaMeta = const VerificationMeta(
    'diasPausa',
  );
  @override
  late final GeneratedColumn<int> diasPausa = GeneratedColumn<int>(
    'dias_pausa',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _ventanaOlvidoHorasMeta =
      const VerificationMeta('ventanaOlvidoHoras');
  @override
  late final GeneratedColumn<int> ventanaOlvidoHoras = GeneratedColumn<int>(
    'ventana_olvido_horas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(12),
  );
  static const VerificationMeta _horaRecordatorioMeta = const VerificationMeta(
    'horaRecordatorio',
  );
  @override
  late final GeneratedColumn<String> horaRecordatorio = GeneratedColumn<String>(
    'hora_recordatorio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('21:00'),
  );
  static const VerificationMeta _fechaRenovacionMeta = const VerificationMeta(
    'fechaRenovacion',
  );
  @override
  late final GeneratedColumn<String> fechaRenovacion = GeneratedColumn<String>(
    'fecha_renovacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    metodo,
    fechaInicio,
    diasActivos,
    diasPausa,
    ventanaOlvidoHoras,
    horaRecordatorio,
    fechaRenovacion,
    activo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'configuracion_anticonceptivo';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConfiguracionAnticonceptivoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('metodo')) {
      context.handle(
        _metodoMeta,
        metodo.isAcceptableOrUnknown(data['metodo']!, _metodoMeta),
      );
    } else if (isInserting) {
      context.missing(_metodoMeta);
    }
    if (data.containsKey('fecha_inicio')) {
      context.handle(
        _fechaInicioMeta,
        fechaInicio.isAcceptableOrUnknown(
          data['fecha_inicio']!,
          _fechaInicioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaInicioMeta);
    }
    if (data.containsKey('dias_activos')) {
      context.handle(
        _diasActivosMeta,
        diasActivos.isAcceptableOrUnknown(
          data['dias_activos']!,
          _diasActivosMeta,
        ),
      );
    }
    if (data.containsKey('dias_pausa')) {
      context.handle(
        _diasPausaMeta,
        diasPausa.isAcceptableOrUnknown(data['dias_pausa']!, _diasPausaMeta),
      );
    }
    if (data.containsKey('ventana_olvido_horas')) {
      context.handle(
        _ventanaOlvidoHorasMeta,
        ventanaOlvidoHoras.isAcceptableOrUnknown(
          data['ventana_olvido_horas']!,
          _ventanaOlvidoHorasMeta,
        ),
      );
    }
    if (data.containsKey('hora_recordatorio')) {
      context.handle(
        _horaRecordatorioMeta,
        horaRecordatorio.isAcceptableOrUnknown(
          data['hora_recordatorio']!,
          _horaRecordatorioMeta,
        ),
      );
    }
    if (data.containsKey('fecha_renovacion')) {
      context.handle(
        _fechaRenovacionMeta,
        fechaRenovacion.isAcceptableOrUnknown(
          data['fecha_renovacion']!,
          _fechaRenovacionMeta,
        ),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConfiguracionAnticonceptivoData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConfiguracionAnticonceptivoData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      metodo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metodo'],
      )!,
      fechaInicio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_inicio'],
      )!,
      diasActivos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dias_activos'],
      )!,
      diasPausa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dias_pausa'],
      )!,
      ventanaOlvidoHoras: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ventana_olvido_horas'],
      )!,
      horaRecordatorio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hora_recordatorio'],
      )!,
      fechaRenovacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_renovacion'],
      ),
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
    );
  }

  @override
  $ConfiguracionAnticonceptivoTable createAlias(String alias) {
    return $ConfiguracionAnticonceptivoTable(attachedDatabase, alias);
  }
}

class ConfiguracionAnticonceptivoData extends DataClass
    implements Insertable<ConfiguracionAnticonceptivoData> {
  final int id;

  /// pastilla_combinada, minipildora, parche, anillo,
  /// inyeccion_mensual, inyeccion_trimestral, implante, diu_hormonal, diu_cobre
  final String metodo;
  final String fechaInicio;
  final int diasActivos;
  final int diasPausa;
  final int ventanaOlvidoHoras;
  final String horaRecordatorio;
  final String? fechaRenovacion;
  final bool activo;
  const ConfiguracionAnticonceptivoData({
    required this.id,
    required this.metodo,
    required this.fechaInicio,
    required this.diasActivos,
    required this.diasPausa,
    required this.ventanaOlvidoHoras,
    required this.horaRecordatorio,
    this.fechaRenovacion,
    required this.activo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['metodo'] = Variable<String>(metodo);
    map['fecha_inicio'] = Variable<String>(fechaInicio);
    map['dias_activos'] = Variable<int>(diasActivos);
    map['dias_pausa'] = Variable<int>(diasPausa);
    map['ventana_olvido_horas'] = Variable<int>(ventanaOlvidoHoras);
    map['hora_recordatorio'] = Variable<String>(horaRecordatorio);
    if (!nullToAbsent || fechaRenovacion != null) {
      map['fecha_renovacion'] = Variable<String>(fechaRenovacion);
    }
    map['activo'] = Variable<bool>(activo);
    return map;
  }

  ConfiguracionAnticonceptivoCompanion toCompanion(bool nullToAbsent) {
    return ConfiguracionAnticonceptivoCompanion(
      id: Value(id),
      metodo: Value(metodo),
      fechaInicio: Value(fechaInicio),
      diasActivos: Value(diasActivos),
      diasPausa: Value(diasPausa),
      ventanaOlvidoHoras: Value(ventanaOlvidoHoras),
      horaRecordatorio: Value(horaRecordatorio),
      fechaRenovacion: fechaRenovacion == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaRenovacion),
      activo: Value(activo),
    );
  }

  factory ConfiguracionAnticonceptivoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConfiguracionAnticonceptivoData(
      id: serializer.fromJson<int>(json['id']),
      metodo: serializer.fromJson<String>(json['metodo']),
      fechaInicio: serializer.fromJson<String>(json['fechaInicio']),
      diasActivos: serializer.fromJson<int>(json['diasActivos']),
      diasPausa: serializer.fromJson<int>(json['diasPausa']),
      ventanaOlvidoHoras: serializer.fromJson<int>(json['ventanaOlvidoHoras']),
      horaRecordatorio: serializer.fromJson<String>(json['horaRecordatorio']),
      fechaRenovacion: serializer.fromJson<String?>(json['fechaRenovacion']),
      activo: serializer.fromJson<bool>(json['activo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'metodo': serializer.toJson<String>(metodo),
      'fechaInicio': serializer.toJson<String>(fechaInicio),
      'diasActivos': serializer.toJson<int>(diasActivos),
      'diasPausa': serializer.toJson<int>(diasPausa),
      'ventanaOlvidoHoras': serializer.toJson<int>(ventanaOlvidoHoras),
      'horaRecordatorio': serializer.toJson<String>(horaRecordatorio),
      'fechaRenovacion': serializer.toJson<String?>(fechaRenovacion),
      'activo': serializer.toJson<bool>(activo),
    };
  }

  ConfiguracionAnticonceptivoData copyWith({
    int? id,
    String? metodo,
    String? fechaInicio,
    int? diasActivos,
    int? diasPausa,
    int? ventanaOlvidoHoras,
    String? horaRecordatorio,
    Value<String?> fechaRenovacion = const Value.absent(),
    bool? activo,
  }) => ConfiguracionAnticonceptivoData(
    id: id ?? this.id,
    metodo: metodo ?? this.metodo,
    fechaInicio: fechaInicio ?? this.fechaInicio,
    diasActivos: diasActivos ?? this.diasActivos,
    diasPausa: diasPausa ?? this.diasPausa,
    ventanaOlvidoHoras: ventanaOlvidoHoras ?? this.ventanaOlvidoHoras,
    horaRecordatorio: horaRecordatorio ?? this.horaRecordatorio,
    fechaRenovacion: fechaRenovacion.present
        ? fechaRenovacion.value
        : this.fechaRenovacion,
    activo: activo ?? this.activo,
  );
  ConfiguracionAnticonceptivoData copyWithCompanion(
    ConfiguracionAnticonceptivoCompanion data,
  ) {
    return ConfiguracionAnticonceptivoData(
      id: data.id.present ? data.id.value : this.id,
      metodo: data.metodo.present ? data.metodo.value : this.metodo,
      fechaInicio: data.fechaInicio.present
          ? data.fechaInicio.value
          : this.fechaInicio,
      diasActivos: data.diasActivos.present
          ? data.diasActivos.value
          : this.diasActivos,
      diasPausa: data.diasPausa.present ? data.diasPausa.value : this.diasPausa,
      ventanaOlvidoHoras: data.ventanaOlvidoHoras.present
          ? data.ventanaOlvidoHoras.value
          : this.ventanaOlvidoHoras,
      horaRecordatorio: data.horaRecordatorio.present
          ? data.horaRecordatorio.value
          : this.horaRecordatorio,
      fechaRenovacion: data.fechaRenovacion.present
          ? data.fechaRenovacion.value
          : this.fechaRenovacion,
      activo: data.activo.present ? data.activo.value : this.activo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConfiguracionAnticonceptivoData(')
          ..write('id: $id, ')
          ..write('metodo: $metodo, ')
          ..write('fechaInicio: $fechaInicio, ')
          ..write('diasActivos: $diasActivos, ')
          ..write('diasPausa: $diasPausa, ')
          ..write('ventanaOlvidoHoras: $ventanaOlvidoHoras, ')
          ..write('horaRecordatorio: $horaRecordatorio, ')
          ..write('fechaRenovacion: $fechaRenovacion, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    metodo,
    fechaInicio,
    diasActivos,
    diasPausa,
    ventanaOlvidoHoras,
    horaRecordatorio,
    fechaRenovacion,
    activo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConfiguracionAnticonceptivoData &&
          other.id == this.id &&
          other.metodo == this.metodo &&
          other.fechaInicio == this.fechaInicio &&
          other.diasActivos == this.diasActivos &&
          other.diasPausa == this.diasPausa &&
          other.ventanaOlvidoHoras == this.ventanaOlvidoHoras &&
          other.horaRecordatorio == this.horaRecordatorio &&
          other.fechaRenovacion == this.fechaRenovacion &&
          other.activo == this.activo);
}

class ConfiguracionAnticonceptivoCompanion
    extends UpdateCompanion<ConfiguracionAnticonceptivoData> {
  final Value<int> id;
  final Value<String> metodo;
  final Value<String> fechaInicio;
  final Value<int> diasActivos;
  final Value<int> diasPausa;
  final Value<int> ventanaOlvidoHoras;
  final Value<String> horaRecordatorio;
  final Value<String?> fechaRenovacion;
  final Value<bool> activo;
  const ConfiguracionAnticonceptivoCompanion({
    this.id = const Value.absent(),
    this.metodo = const Value.absent(),
    this.fechaInicio = const Value.absent(),
    this.diasActivos = const Value.absent(),
    this.diasPausa = const Value.absent(),
    this.ventanaOlvidoHoras = const Value.absent(),
    this.horaRecordatorio = const Value.absent(),
    this.fechaRenovacion = const Value.absent(),
    this.activo = const Value.absent(),
  });
  ConfiguracionAnticonceptivoCompanion.insert({
    this.id = const Value.absent(),
    required String metodo,
    required String fechaInicio,
    this.diasActivos = const Value.absent(),
    this.diasPausa = const Value.absent(),
    this.ventanaOlvidoHoras = const Value.absent(),
    this.horaRecordatorio = const Value.absent(),
    this.fechaRenovacion = const Value.absent(),
    this.activo = const Value.absent(),
  }) : metodo = Value(metodo),
       fechaInicio = Value(fechaInicio);
  static Insertable<ConfiguracionAnticonceptivoData> custom({
    Expression<int>? id,
    Expression<String>? metodo,
    Expression<String>? fechaInicio,
    Expression<int>? diasActivos,
    Expression<int>? diasPausa,
    Expression<int>? ventanaOlvidoHoras,
    Expression<String>? horaRecordatorio,
    Expression<String>? fechaRenovacion,
    Expression<bool>? activo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (metodo != null) 'metodo': metodo,
      if (fechaInicio != null) 'fecha_inicio': fechaInicio,
      if (diasActivos != null) 'dias_activos': diasActivos,
      if (diasPausa != null) 'dias_pausa': diasPausa,
      if (ventanaOlvidoHoras != null)
        'ventana_olvido_horas': ventanaOlvidoHoras,
      if (horaRecordatorio != null) 'hora_recordatorio': horaRecordatorio,
      if (fechaRenovacion != null) 'fecha_renovacion': fechaRenovacion,
      if (activo != null) 'activo': activo,
    });
  }

  ConfiguracionAnticonceptivoCompanion copyWith({
    Value<int>? id,
    Value<String>? metodo,
    Value<String>? fechaInicio,
    Value<int>? diasActivos,
    Value<int>? diasPausa,
    Value<int>? ventanaOlvidoHoras,
    Value<String>? horaRecordatorio,
    Value<String?>? fechaRenovacion,
    Value<bool>? activo,
  }) {
    return ConfiguracionAnticonceptivoCompanion(
      id: id ?? this.id,
      metodo: metodo ?? this.metodo,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      diasActivos: diasActivos ?? this.diasActivos,
      diasPausa: diasPausa ?? this.diasPausa,
      ventanaOlvidoHoras: ventanaOlvidoHoras ?? this.ventanaOlvidoHoras,
      horaRecordatorio: horaRecordatorio ?? this.horaRecordatorio,
      fechaRenovacion: fechaRenovacion ?? this.fechaRenovacion,
      activo: activo ?? this.activo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (metodo.present) {
      map['metodo'] = Variable<String>(metodo.value);
    }
    if (fechaInicio.present) {
      map['fecha_inicio'] = Variable<String>(fechaInicio.value);
    }
    if (diasActivos.present) {
      map['dias_activos'] = Variable<int>(diasActivos.value);
    }
    if (diasPausa.present) {
      map['dias_pausa'] = Variable<int>(diasPausa.value);
    }
    if (ventanaOlvidoHoras.present) {
      map['ventana_olvido_horas'] = Variable<int>(ventanaOlvidoHoras.value);
    }
    if (horaRecordatorio.present) {
      map['hora_recordatorio'] = Variable<String>(horaRecordatorio.value);
    }
    if (fechaRenovacion.present) {
      map['fecha_renovacion'] = Variable<String>(fechaRenovacion.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfiguracionAnticonceptivoCompanion(')
          ..write('id: $id, ')
          ..write('metodo: $metodo, ')
          ..write('fechaInicio: $fechaInicio, ')
          ..write('diasActivos: $diasActivos, ')
          ..write('diasPausa: $diasPausa, ')
          ..write('ventanaOlvidoHoras: $ventanaOlvidoHoras, ')
          ..write('horaRecordatorio: $horaRecordatorio, ')
          ..write('fechaRenovacion: $fechaRenovacion, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }
}

class $RecordatoriosProgramadosTable extends RecordatoriosProgramados
    with TableInfo<$RecordatoriosProgramadosTable, RecordatoriosProgramado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordatoriosProgramadosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _horaLocalMeta = const VerificationMeta(
    'horaLocal',
  );
  @override
  late final GeneratedColumn<String> horaLocal = GeneratedColumn<String>(
    'hora_local',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diasSemanaMeta = const VerificationMeta(
    'diasSemana',
  );
  @override
  late final GeneratedColumn<String> diasSemana = GeneratedColumn<String>(
    'dias_semana',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('1,2,3,4,5,6,7'),
  );
  static const VerificationMeta _textoDiscretoMeta = const VerificationMeta(
    'textoDiscreto',
  );
  @override
  late final GeneratedColumn<String> textoDiscreto = GeneratedColumn<String>(
    'texto_discreto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Lúa: tienes una nota nueva'),
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tipo,
    horaLocal,
    diasSemana,
    textoDiscreto,
    activo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recordatorios_programados';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecordatoriosProgramado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('hora_local')) {
      context.handle(
        _horaLocalMeta,
        horaLocal.isAcceptableOrUnknown(data['hora_local']!, _horaLocalMeta),
      );
    } else if (isInserting) {
      context.missing(_horaLocalMeta);
    }
    if (data.containsKey('dias_semana')) {
      context.handle(
        _diasSemanaMeta,
        diasSemana.isAcceptableOrUnknown(data['dias_semana']!, _diasSemanaMeta),
      );
    }
    if (data.containsKey('texto_discreto')) {
      context.handle(
        _textoDiscretoMeta,
        textoDiscreto.isAcceptableOrUnknown(
          data['texto_discreto']!,
          _textoDiscretoMeta,
        ),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecordatoriosProgramado map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecordatoriosProgramado(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      horaLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hora_local'],
      )!,
      diasSemana: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dias_semana'],
      )!,
      textoDiscreto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto_discreto'],
      )!,
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
    );
  }

  @override
  $RecordatoriosProgramadosTable createAlias(String alias) {
    return $RecordatoriosProgramadosTable(attachedDatabase, alias);
  }
}

class RecordatoriosProgramado extends DataClass
    implements Insertable<RecordatoriosProgramado> {
  final int id;

  /// anticonceptivo, periodo, acido_folico, hierro, mamas
  final String tipo;
  final String horaLocal;
  final String diasSemana;
  final String textoDiscreto;
  final bool activo;
  const RecordatoriosProgramado({
    required this.id,
    required this.tipo,
    required this.horaLocal,
    required this.diasSemana,
    required this.textoDiscreto,
    required this.activo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tipo'] = Variable<String>(tipo);
    map['hora_local'] = Variable<String>(horaLocal);
    map['dias_semana'] = Variable<String>(diasSemana);
    map['texto_discreto'] = Variable<String>(textoDiscreto);
    map['activo'] = Variable<bool>(activo);
    return map;
  }

  RecordatoriosProgramadosCompanion toCompanion(bool nullToAbsent) {
    return RecordatoriosProgramadosCompanion(
      id: Value(id),
      tipo: Value(tipo),
      horaLocal: Value(horaLocal),
      diasSemana: Value(diasSemana),
      textoDiscreto: Value(textoDiscreto),
      activo: Value(activo),
    );
  }

  factory RecordatoriosProgramado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecordatoriosProgramado(
      id: serializer.fromJson<int>(json['id']),
      tipo: serializer.fromJson<String>(json['tipo']),
      horaLocal: serializer.fromJson<String>(json['horaLocal']),
      diasSemana: serializer.fromJson<String>(json['diasSemana']),
      textoDiscreto: serializer.fromJson<String>(json['textoDiscreto']),
      activo: serializer.fromJson<bool>(json['activo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tipo': serializer.toJson<String>(tipo),
      'horaLocal': serializer.toJson<String>(horaLocal),
      'diasSemana': serializer.toJson<String>(diasSemana),
      'textoDiscreto': serializer.toJson<String>(textoDiscreto),
      'activo': serializer.toJson<bool>(activo),
    };
  }

  RecordatoriosProgramado copyWith({
    int? id,
    String? tipo,
    String? horaLocal,
    String? diasSemana,
    String? textoDiscreto,
    bool? activo,
  }) => RecordatoriosProgramado(
    id: id ?? this.id,
    tipo: tipo ?? this.tipo,
    horaLocal: horaLocal ?? this.horaLocal,
    diasSemana: diasSemana ?? this.diasSemana,
    textoDiscreto: textoDiscreto ?? this.textoDiscreto,
    activo: activo ?? this.activo,
  );
  RecordatoriosProgramado copyWithCompanion(
    RecordatoriosProgramadosCompanion data,
  ) {
    return RecordatoriosProgramado(
      id: data.id.present ? data.id.value : this.id,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      horaLocal: data.horaLocal.present ? data.horaLocal.value : this.horaLocal,
      diasSemana: data.diasSemana.present
          ? data.diasSemana.value
          : this.diasSemana,
      textoDiscreto: data.textoDiscreto.present
          ? data.textoDiscreto.value
          : this.textoDiscreto,
      activo: data.activo.present ? data.activo.value : this.activo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecordatoriosProgramado(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('horaLocal: $horaLocal, ')
          ..write('diasSemana: $diasSemana, ')
          ..write('textoDiscreto: $textoDiscreto, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, tipo, horaLocal, diasSemana, textoDiscreto, activo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecordatoriosProgramado &&
          other.id == this.id &&
          other.tipo == this.tipo &&
          other.horaLocal == this.horaLocal &&
          other.diasSemana == this.diasSemana &&
          other.textoDiscreto == this.textoDiscreto &&
          other.activo == this.activo);
}

class RecordatoriosProgramadosCompanion
    extends UpdateCompanion<RecordatoriosProgramado> {
  final Value<int> id;
  final Value<String> tipo;
  final Value<String> horaLocal;
  final Value<String> diasSemana;
  final Value<String> textoDiscreto;
  final Value<bool> activo;
  const RecordatoriosProgramadosCompanion({
    this.id = const Value.absent(),
    this.tipo = const Value.absent(),
    this.horaLocal = const Value.absent(),
    this.diasSemana = const Value.absent(),
    this.textoDiscreto = const Value.absent(),
    this.activo = const Value.absent(),
  });
  RecordatoriosProgramadosCompanion.insert({
    this.id = const Value.absent(),
    required String tipo,
    required String horaLocal,
    this.diasSemana = const Value.absent(),
    this.textoDiscreto = const Value.absent(),
    this.activo = const Value.absent(),
  }) : tipo = Value(tipo),
       horaLocal = Value(horaLocal);
  static Insertable<RecordatoriosProgramado> custom({
    Expression<int>? id,
    Expression<String>? tipo,
    Expression<String>? horaLocal,
    Expression<String>? diasSemana,
    Expression<String>? textoDiscreto,
    Expression<bool>? activo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tipo != null) 'tipo': tipo,
      if (horaLocal != null) 'hora_local': horaLocal,
      if (diasSemana != null) 'dias_semana': diasSemana,
      if (textoDiscreto != null) 'texto_discreto': textoDiscreto,
      if (activo != null) 'activo': activo,
    });
  }

  RecordatoriosProgramadosCompanion copyWith({
    Value<int>? id,
    Value<String>? tipo,
    Value<String>? horaLocal,
    Value<String>? diasSemana,
    Value<String>? textoDiscreto,
    Value<bool>? activo,
  }) {
    return RecordatoriosProgramadosCompanion(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      horaLocal: horaLocal ?? this.horaLocal,
      diasSemana: diasSemana ?? this.diasSemana,
      textoDiscreto: textoDiscreto ?? this.textoDiscreto,
      activo: activo ?? this.activo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (horaLocal.present) {
      map['hora_local'] = Variable<String>(horaLocal.value);
    }
    if (diasSemana.present) {
      map['dias_semana'] = Variable<String>(diasSemana.value);
    }
    if (textoDiscreto.present) {
      map['texto_discreto'] = Variable<String>(textoDiscreto.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordatoriosProgramadosCompanion(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('horaLocal: $horaLocal, ')
          ..write('diasSemana: $diasSemana, ')
          ..write('textoDiscreto: $textoDiscreto, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }
}

class $EstadoRespaldoNubeTable extends EstadoRespaldoNube
    with TableInfo<$EstadoRespaldoNubeTable, EstadoRespaldoNubeData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EstadoRespaldoNubeTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _proveedorMeta = const VerificationMeta(
    'proveedor',
  );
  @override
  late final GeneratedColumn<String> proveedor = GeneratedColumn<String>(
    'proveedor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ultimoRespaldoExitosoMeta =
      const VerificationMeta('ultimoRespaldoExitoso');
  @override
  late final GeneratedColumn<String> ultimoRespaldoExitoso =
      GeneratedColumn<String>(
        'ultimo_respaldo_exitoso',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _hashContenidoLogicoMeta =
      const VerificationMeta('hashContenidoLogico');
  @override
  late final GeneratedColumn<String> hashContenidoLogico =
      GeneratedColumn<String>(
        'hash_contenido_logico',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _idCuentaOpacoMeta = const VerificationMeta(
    'idCuentaOpaco',
  );
  @override
  late final GeneratedColumn<String> idCuentaOpaco = GeneratedColumn<String>(
    'id_cuenta_opaco',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _respaldoAutomaticoWifiMeta =
      const VerificationMeta('respaldoAutomaticoWifi');
  @override
  late final GeneratedColumn<bool> respaldoAutomaticoWifi =
      GeneratedColumn<bool>(
        'respaldo_automatico_wifi',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("respaldo_automatico_wifi" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    proveedor,
    ultimoRespaldoExitoso,
    hashContenidoLogico,
    idCuentaOpaco,
    respaldoAutomaticoWifi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'estado_respaldo_nube';
  @override
  VerificationContext validateIntegrity(
    Insertable<EstadoRespaldoNubeData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('proveedor')) {
      context.handle(
        _proveedorMeta,
        proveedor.isAcceptableOrUnknown(data['proveedor']!, _proveedorMeta),
      );
    } else if (isInserting) {
      context.missing(_proveedorMeta);
    }
    if (data.containsKey('ultimo_respaldo_exitoso')) {
      context.handle(
        _ultimoRespaldoExitosoMeta,
        ultimoRespaldoExitoso.isAcceptableOrUnknown(
          data['ultimo_respaldo_exitoso']!,
          _ultimoRespaldoExitosoMeta,
        ),
      );
    }
    if (data.containsKey('hash_contenido_logico')) {
      context.handle(
        _hashContenidoLogicoMeta,
        hashContenidoLogico.isAcceptableOrUnknown(
          data['hash_contenido_logico']!,
          _hashContenidoLogicoMeta,
        ),
      );
    }
    if (data.containsKey('id_cuenta_opaco')) {
      context.handle(
        _idCuentaOpacoMeta,
        idCuentaOpaco.isAcceptableOrUnknown(
          data['id_cuenta_opaco']!,
          _idCuentaOpacoMeta,
        ),
      );
    }
    if (data.containsKey('respaldo_automatico_wifi')) {
      context.handle(
        _respaldoAutomaticoWifiMeta,
        respaldoAutomaticoWifi.isAcceptableOrUnknown(
          data['respaldo_automatico_wifi']!,
          _respaldoAutomaticoWifiMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EstadoRespaldoNubeData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EstadoRespaldoNubeData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      proveedor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proveedor'],
      )!,
      ultimoRespaldoExitoso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultimo_respaldo_exitoso'],
      ),
      hashContenidoLogico: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash_contenido_logico'],
      )!,
      idCuentaOpaco: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id_cuenta_opaco'],
      )!,
      respaldoAutomaticoWifi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}respaldo_automatico_wifi'],
      )!,
    );
  }

  @override
  $EstadoRespaldoNubeTable createAlias(String alias) {
    return $EstadoRespaldoNubeTable(attachedDatabase, alias);
  }
}

class EstadoRespaldoNubeData extends DataClass
    implements Insertable<EstadoRespaldoNubeData> {
  final int id;

  /// google_drive, local_saf
  final String proveedor;
  final String? ultimoRespaldoExitoso;
  final String hashContenidoLogico;
  final String idCuentaOpaco;
  final bool respaldoAutomaticoWifi;
  const EstadoRespaldoNubeData({
    required this.id,
    required this.proveedor,
    this.ultimoRespaldoExitoso,
    required this.hashContenidoLogico,
    required this.idCuentaOpaco,
    required this.respaldoAutomaticoWifi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['proveedor'] = Variable<String>(proveedor);
    if (!nullToAbsent || ultimoRespaldoExitoso != null) {
      map['ultimo_respaldo_exitoso'] = Variable<String>(ultimoRespaldoExitoso);
    }
    map['hash_contenido_logico'] = Variable<String>(hashContenidoLogico);
    map['id_cuenta_opaco'] = Variable<String>(idCuentaOpaco);
    map['respaldo_automatico_wifi'] = Variable<bool>(respaldoAutomaticoWifi);
    return map;
  }

  EstadoRespaldoNubeCompanion toCompanion(bool nullToAbsent) {
    return EstadoRespaldoNubeCompanion(
      id: Value(id),
      proveedor: Value(proveedor),
      ultimoRespaldoExitoso: ultimoRespaldoExitoso == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoRespaldoExitoso),
      hashContenidoLogico: Value(hashContenidoLogico),
      idCuentaOpaco: Value(idCuentaOpaco),
      respaldoAutomaticoWifi: Value(respaldoAutomaticoWifi),
    );
  }

  factory EstadoRespaldoNubeData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EstadoRespaldoNubeData(
      id: serializer.fromJson<int>(json['id']),
      proveedor: serializer.fromJson<String>(json['proveedor']),
      ultimoRespaldoExitoso: serializer.fromJson<String?>(
        json['ultimoRespaldoExitoso'],
      ),
      hashContenidoLogico: serializer.fromJson<String>(
        json['hashContenidoLogico'],
      ),
      idCuentaOpaco: serializer.fromJson<String>(json['idCuentaOpaco']),
      respaldoAutomaticoWifi: serializer.fromJson<bool>(
        json['respaldoAutomaticoWifi'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'proveedor': serializer.toJson<String>(proveedor),
      'ultimoRespaldoExitoso': serializer.toJson<String?>(
        ultimoRespaldoExitoso,
      ),
      'hashContenidoLogico': serializer.toJson<String>(hashContenidoLogico),
      'idCuentaOpaco': serializer.toJson<String>(idCuentaOpaco),
      'respaldoAutomaticoWifi': serializer.toJson<bool>(respaldoAutomaticoWifi),
    };
  }

  EstadoRespaldoNubeData copyWith({
    int? id,
    String? proveedor,
    Value<String?> ultimoRespaldoExitoso = const Value.absent(),
    String? hashContenidoLogico,
    String? idCuentaOpaco,
    bool? respaldoAutomaticoWifi,
  }) => EstadoRespaldoNubeData(
    id: id ?? this.id,
    proveedor: proveedor ?? this.proveedor,
    ultimoRespaldoExitoso: ultimoRespaldoExitoso.present
        ? ultimoRespaldoExitoso.value
        : this.ultimoRespaldoExitoso,
    hashContenidoLogico: hashContenidoLogico ?? this.hashContenidoLogico,
    idCuentaOpaco: idCuentaOpaco ?? this.idCuentaOpaco,
    respaldoAutomaticoWifi:
        respaldoAutomaticoWifi ?? this.respaldoAutomaticoWifi,
  );
  EstadoRespaldoNubeData copyWithCompanion(EstadoRespaldoNubeCompanion data) {
    return EstadoRespaldoNubeData(
      id: data.id.present ? data.id.value : this.id,
      proveedor: data.proveedor.present ? data.proveedor.value : this.proveedor,
      ultimoRespaldoExitoso: data.ultimoRespaldoExitoso.present
          ? data.ultimoRespaldoExitoso.value
          : this.ultimoRespaldoExitoso,
      hashContenidoLogico: data.hashContenidoLogico.present
          ? data.hashContenidoLogico.value
          : this.hashContenidoLogico,
      idCuentaOpaco: data.idCuentaOpaco.present
          ? data.idCuentaOpaco.value
          : this.idCuentaOpaco,
      respaldoAutomaticoWifi: data.respaldoAutomaticoWifi.present
          ? data.respaldoAutomaticoWifi.value
          : this.respaldoAutomaticoWifi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EstadoRespaldoNubeData(')
          ..write('id: $id, ')
          ..write('proveedor: $proveedor, ')
          ..write('ultimoRespaldoExitoso: $ultimoRespaldoExitoso, ')
          ..write('hashContenidoLogico: $hashContenidoLogico, ')
          ..write('idCuentaOpaco: $idCuentaOpaco, ')
          ..write('respaldoAutomaticoWifi: $respaldoAutomaticoWifi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    proveedor,
    ultimoRespaldoExitoso,
    hashContenidoLogico,
    idCuentaOpaco,
    respaldoAutomaticoWifi,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EstadoRespaldoNubeData &&
          other.id == this.id &&
          other.proveedor == this.proveedor &&
          other.ultimoRespaldoExitoso == this.ultimoRespaldoExitoso &&
          other.hashContenidoLogico == this.hashContenidoLogico &&
          other.idCuentaOpaco == this.idCuentaOpaco &&
          other.respaldoAutomaticoWifi == this.respaldoAutomaticoWifi);
}

class EstadoRespaldoNubeCompanion
    extends UpdateCompanion<EstadoRespaldoNubeData> {
  final Value<int> id;
  final Value<String> proveedor;
  final Value<String?> ultimoRespaldoExitoso;
  final Value<String> hashContenidoLogico;
  final Value<String> idCuentaOpaco;
  final Value<bool> respaldoAutomaticoWifi;
  const EstadoRespaldoNubeCompanion({
    this.id = const Value.absent(),
    this.proveedor = const Value.absent(),
    this.ultimoRespaldoExitoso = const Value.absent(),
    this.hashContenidoLogico = const Value.absent(),
    this.idCuentaOpaco = const Value.absent(),
    this.respaldoAutomaticoWifi = const Value.absent(),
  });
  EstadoRespaldoNubeCompanion.insert({
    this.id = const Value.absent(),
    required String proveedor,
    this.ultimoRespaldoExitoso = const Value.absent(),
    this.hashContenidoLogico = const Value.absent(),
    this.idCuentaOpaco = const Value.absent(),
    this.respaldoAutomaticoWifi = const Value.absent(),
  }) : proveedor = Value(proveedor);
  static Insertable<EstadoRespaldoNubeData> custom({
    Expression<int>? id,
    Expression<String>? proveedor,
    Expression<String>? ultimoRespaldoExitoso,
    Expression<String>? hashContenidoLogico,
    Expression<String>? idCuentaOpaco,
    Expression<bool>? respaldoAutomaticoWifi,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (proveedor != null) 'proveedor': proveedor,
      if (ultimoRespaldoExitoso != null)
        'ultimo_respaldo_exitoso': ultimoRespaldoExitoso,
      if (hashContenidoLogico != null)
        'hash_contenido_logico': hashContenidoLogico,
      if (idCuentaOpaco != null) 'id_cuenta_opaco': idCuentaOpaco,
      if (respaldoAutomaticoWifi != null)
        'respaldo_automatico_wifi': respaldoAutomaticoWifi,
    });
  }

  EstadoRespaldoNubeCompanion copyWith({
    Value<int>? id,
    Value<String>? proveedor,
    Value<String?>? ultimoRespaldoExitoso,
    Value<String>? hashContenidoLogico,
    Value<String>? idCuentaOpaco,
    Value<bool>? respaldoAutomaticoWifi,
  }) {
    return EstadoRespaldoNubeCompanion(
      id: id ?? this.id,
      proveedor: proveedor ?? this.proveedor,
      ultimoRespaldoExitoso:
          ultimoRespaldoExitoso ?? this.ultimoRespaldoExitoso,
      hashContenidoLogico: hashContenidoLogico ?? this.hashContenidoLogico,
      idCuentaOpaco: idCuentaOpaco ?? this.idCuentaOpaco,
      respaldoAutomaticoWifi:
          respaldoAutomaticoWifi ?? this.respaldoAutomaticoWifi,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (proveedor.present) {
      map['proveedor'] = Variable<String>(proveedor.value);
    }
    if (ultimoRespaldoExitoso.present) {
      map['ultimo_respaldo_exitoso'] = Variable<String>(
        ultimoRespaldoExitoso.value,
      );
    }
    if (hashContenidoLogico.present) {
      map['hash_contenido_logico'] = Variable<String>(
        hashContenidoLogico.value,
      );
    }
    if (idCuentaOpaco.present) {
      map['id_cuenta_opaco'] = Variable<String>(idCuentaOpaco.value);
    }
    if (respaldoAutomaticoWifi.present) {
      map['respaldo_automatico_wifi'] = Variable<bool>(
        respaldoAutomaticoWifi.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EstadoRespaldoNubeCompanion(')
          ..write('id: $id, ')
          ..write('proveedor: $proveedor, ')
          ..write('ultimoRespaldoExitoso: $ultimoRespaldoExitoso, ')
          ..write('hashContenidoLogico: $hashContenidoLogico, ')
          ..write('idCuentaOpaco: $idCuentaOpaco, ')
          ..write('respaldoAutomaticoWifi: $respaldoAutomaticoWifi')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PerfilUsuariaTable perfilUsuaria = $PerfilUsuariaTable(this);
  late final $PeriodosConfirmadosTable periodosConfirmados =
      $PeriodosConfirmadosTable(this);
  late final $RegistrosDiariosTable registrosDiarios = $RegistrosDiariosTable(
    this,
  );
  late final $FluidosRegistradosTable fluidosRegistrados =
      $FluidosRegistradosTable(this);
  late final $EventosIntimidadTable eventosIntimidad = $EventosIntimidadTable(
    this,
  );
  late final $SintomasYAnomaliasTable sintomasYAnomalias =
      $SintomasYAnomaliasTable(this);
  late final $SeguimientoEmbarazoTable seguimientoEmbarazo =
      $SeguimientoEmbarazoTable(this);
  late final $ConfiguracionAnticonceptivoTable configuracionAnticonceptivo =
      $ConfiguracionAnticonceptivoTable(this);
  late final $RecordatoriosProgramadosTable recordatoriosProgramados =
      $RecordatoriosProgramadosTable(this);
  late final $EstadoRespaldoNubeTable estadoRespaldoNube =
      $EstadoRespaldoNubeTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    perfilUsuaria,
    periodosConfirmados,
    registrosDiarios,
    fluidosRegistrados,
    eventosIntimidad,
    sintomasYAnomalias,
    seguimientoEmbarazo,
    configuracionAnticonceptivo,
    recordatoriosProgramados,
    estadoRespaldoNube,
  ];
}

typedef $$PerfilUsuariaTableCreateCompanionBuilder =
    PerfilUsuariaCompanion Function({
      Value<int> id,
      Value<String> nombreApodo,
      Value<int?> anioNacimientoOpcional,
      Value<String> modoObjetivo,
      Value<int> duracionCicloBase,
      Value<int> duracionSangradoBase,
      Value<int> faseLuteaBase,
      Value<String> temaVisual,
      Value<bool> modoDiscreto,
      Value<bool> pantallaSegura,
      Value<bool> animacionesReducidas,
      Value<bool> bloqueoBiometrico,
      Value<int> graciaBiometriaSegundos,
      Value<bool> onboardingCompletado,
      Value<bool> avisoMedicoAceptado,
      Value<String?> fechaSalidaHormonal,
      Value<String> textoWidgetDiscreto,
    });
typedef $$PerfilUsuariaTableUpdateCompanionBuilder =
    PerfilUsuariaCompanion Function({
      Value<int> id,
      Value<String> nombreApodo,
      Value<int?> anioNacimientoOpcional,
      Value<String> modoObjetivo,
      Value<int> duracionCicloBase,
      Value<int> duracionSangradoBase,
      Value<int> faseLuteaBase,
      Value<String> temaVisual,
      Value<bool> modoDiscreto,
      Value<bool> pantallaSegura,
      Value<bool> animacionesReducidas,
      Value<bool> bloqueoBiometrico,
      Value<int> graciaBiometriaSegundos,
      Value<bool> onboardingCompletado,
      Value<bool> avisoMedicoAceptado,
      Value<String?> fechaSalidaHormonal,
      Value<String> textoWidgetDiscreto,
    });

class $$PerfilUsuariaTableFilterComposer
    extends Composer<_$AppDatabase, $PerfilUsuariaTable> {
  $$PerfilUsuariaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombreApodo => $composableBuilder(
    column: $table.nombreApodo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anioNacimientoOpcional => $composableBuilder(
    column: $table.anioNacimientoOpcional,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modoObjetivo => $composableBuilder(
    column: $table.modoObjetivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get duracionCicloBase => $composableBuilder(
    column: $table.duracionCicloBase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get duracionSangradoBase => $composableBuilder(
    column: $table.duracionSangradoBase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get faseLuteaBase => $composableBuilder(
    column: $table.faseLuteaBase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get temaVisual => $composableBuilder(
    column: $table.temaVisual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get modoDiscreto => $composableBuilder(
    column: $table.modoDiscreto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pantallaSegura => $composableBuilder(
    column: $table.pantallaSegura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get animacionesReducidas => $composableBuilder(
    column: $table.animacionesReducidas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bloqueoBiometrico => $composableBuilder(
    column: $table.bloqueoBiometrico,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get graciaBiometriaSegundos => $composableBuilder(
    column: $table.graciaBiometriaSegundos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompletado => $composableBuilder(
    column: $table.onboardingCompletado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get avisoMedicoAceptado => $composableBuilder(
    column: $table.avisoMedicoAceptado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaSalidaHormonal => $composableBuilder(
    column: $table.fechaSalidaHormonal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textoWidgetDiscreto => $composableBuilder(
    column: $table.textoWidgetDiscreto,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PerfilUsuariaTableOrderingComposer
    extends Composer<_$AppDatabase, $PerfilUsuariaTable> {
  $$PerfilUsuariaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombreApodo => $composableBuilder(
    column: $table.nombreApodo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anioNacimientoOpcional => $composableBuilder(
    column: $table.anioNacimientoOpcional,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modoObjetivo => $composableBuilder(
    column: $table.modoObjetivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duracionCicloBase => $composableBuilder(
    column: $table.duracionCicloBase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duracionSangradoBase => $composableBuilder(
    column: $table.duracionSangradoBase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get faseLuteaBase => $composableBuilder(
    column: $table.faseLuteaBase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get temaVisual => $composableBuilder(
    column: $table.temaVisual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get modoDiscreto => $composableBuilder(
    column: $table.modoDiscreto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pantallaSegura => $composableBuilder(
    column: $table.pantallaSegura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get animacionesReducidas => $composableBuilder(
    column: $table.animacionesReducidas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bloqueoBiometrico => $composableBuilder(
    column: $table.bloqueoBiometrico,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get graciaBiometriaSegundos => $composableBuilder(
    column: $table.graciaBiometriaSegundos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompletado => $composableBuilder(
    column: $table.onboardingCompletado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get avisoMedicoAceptado => $composableBuilder(
    column: $table.avisoMedicoAceptado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaSalidaHormonal => $composableBuilder(
    column: $table.fechaSalidaHormonal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textoWidgetDiscreto => $composableBuilder(
    column: $table.textoWidgetDiscreto,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PerfilUsuariaTableAnnotationComposer
    extends Composer<_$AppDatabase, $PerfilUsuariaTable> {
  $$PerfilUsuariaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombreApodo => $composableBuilder(
    column: $table.nombreApodo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get anioNacimientoOpcional => $composableBuilder(
    column: $table.anioNacimientoOpcional,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modoObjetivo => $composableBuilder(
    column: $table.modoObjetivo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get duracionCicloBase => $composableBuilder(
    column: $table.duracionCicloBase,
    builder: (column) => column,
  );

  GeneratedColumn<int> get duracionSangradoBase => $composableBuilder(
    column: $table.duracionSangradoBase,
    builder: (column) => column,
  );

  GeneratedColumn<int> get faseLuteaBase => $composableBuilder(
    column: $table.faseLuteaBase,
    builder: (column) => column,
  );

  GeneratedColumn<String> get temaVisual => $composableBuilder(
    column: $table.temaVisual,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get modoDiscreto => $composableBuilder(
    column: $table.modoDiscreto,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pantallaSegura => $composableBuilder(
    column: $table.pantallaSegura,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get animacionesReducidas => $composableBuilder(
    column: $table.animacionesReducidas,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get bloqueoBiometrico => $composableBuilder(
    column: $table.bloqueoBiometrico,
    builder: (column) => column,
  );

  GeneratedColumn<int> get graciaBiometriaSegundos => $composableBuilder(
    column: $table.graciaBiometriaSegundos,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingCompletado => $composableBuilder(
    column: $table.onboardingCompletado,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get avisoMedicoAceptado => $composableBuilder(
    column: $table.avisoMedicoAceptado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fechaSalidaHormonal => $composableBuilder(
    column: $table.fechaSalidaHormonal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textoWidgetDiscreto => $composableBuilder(
    column: $table.textoWidgetDiscreto,
    builder: (column) => column,
  );
}

class $$PerfilUsuariaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PerfilUsuariaTable,
          PerfilUsuariaData,
          $$PerfilUsuariaTableFilterComposer,
          $$PerfilUsuariaTableOrderingComposer,
          $$PerfilUsuariaTableAnnotationComposer,
          $$PerfilUsuariaTableCreateCompanionBuilder,
          $$PerfilUsuariaTableUpdateCompanionBuilder,
          (
            PerfilUsuariaData,
            BaseReferences<
              _$AppDatabase,
              $PerfilUsuariaTable,
              PerfilUsuariaData
            >,
          ),
          PerfilUsuariaData,
          PrefetchHooks Function()
        > {
  $$PerfilUsuariaTableTableManager(_$AppDatabase db, $PerfilUsuariaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerfilUsuariaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerfilUsuariaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfilUsuariaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombreApodo = const Value.absent(),
                Value<int?> anioNacimientoOpcional = const Value.absent(),
                Value<String> modoObjetivo = const Value.absent(),
                Value<int> duracionCicloBase = const Value.absent(),
                Value<int> duracionSangradoBase = const Value.absent(),
                Value<int> faseLuteaBase = const Value.absent(),
                Value<String> temaVisual = const Value.absent(),
                Value<bool> modoDiscreto = const Value.absent(),
                Value<bool> pantallaSegura = const Value.absent(),
                Value<bool> animacionesReducidas = const Value.absent(),
                Value<bool> bloqueoBiometrico = const Value.absent(),
                Value<int> graciaBiometriaSegundos = const Value.absent(),
                Value<bool> onboardingCompletado = const Value.absent(),
                Value<bool> avisoMedicoAceptado = const Value.absent(),
                Value<String?> fechaSalidaHormonal = const Value.absent(),
                Value<String> textoWidgetDiscreto = const Value.absent(),
              }) => PerfilUsuariaCompanion(
                id: id,
                nombreApodo: nombreApodo,
                anioNacimientoOpcional: anioNacimientoOpcional,
                modoObjetivo: modoObjetivo,
                duracionCicloBase: duracionCicloBase,
                duracionSangradoBase: duracionSangradoBase,
                faseLuteaBase: faseLuteaBase,
                temaVisual: temaVisual,
                modoDiscreto: modoDiscreto,
                pantallaSegura: pantallaSegura,
                animacionesReducidas: animacionesReducidas,
                bloqueoBiometrico: bloqueoBiometrico,
                graciaBiometriaSegundos: graciaBiometriaSegundos,
                onboardingCompletado: onboardingCompletado,
                avisoMedicoAceptado: avisoMedicoAceptado,
                fechaSalidaHormonal: fechaSalidaHormonal,
                textoWidgetDiscreto: textoWidgetDiscreto,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombreApodo = const Value.absent(),
                Value<int?> anioNacimientoOpcional = const Value.absent(),
                Value<String> modoObjetivo = const Value.absent(),
                Value<int> duracionCicloBase = const Value.absent(),
                Value<int> duracionSangradoBase = const Value.absent(),
                Value<int> faseLuteaBase = const Value.absent(),
                Value<String> temaVisual = const Value.absent(),
                Value<bool> modoDiscreto = const Value.absent(),
                Value<bool> pantallaSegura = const Value.absent(),
                Value<bool> animacionesReducidas = const Value.absent(),
                Value<bool> bloqueoBiometrico = const Value.absent(),
                Value<int> graciaBiometriaSegundos = const Value.absent(),
                Value<bool> onboardingCompletado = const Value.absent(),
                Value<bool> avisoMedicoAceptado = const Value.absent(),
                Value<String?> fechaSalidaHormonal = const Value.absent(),
                Value<String> textoWidgetDiscreto = const Value.absent(),
              }) => PerfilUsuariaCompanion.insert(
                id: id,
                nombreApodo: nombreApodo,
                anioNacimientoOpcional: anioNacimientoOpcional,
                modoObjetivo: modoObjetivo,
                duracionCicloBase: duracionCicloBase,
                duracionSangradoBase: duracionSangradoBase,
                faseLuteaBase: faseLuteaBase,
                temaVisual: temaVisual,
                modoDiscreto: modoDiscreto,
                pantallaSegura: pantallaSegura,
                animacionesReducidas: animacionesReducidas,
                bloqueoBiometrico: bloqueoBiometrico,
                graciaBiometriaSegundos: graciaBiometriaSegundos,
                onboardingCompletado: onboardingCompletado,
                avisoMedicoAceptado: avisoMedicoAceptado,
                fechaSalidaHormonal: fechaSalidaHormonal,
                textoWidgetDiscreto: textoWidgetDiscreto,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PerfilUsuariaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PerfilUsuariaTable,
      PerfilUsuariaData,
      $$PerfilUsuariaTableFilterComposer,
      $$PerfilUsuariaTableOrderingComposer,
      $$PerfilUsuariaTableAnnotationComposer,
      $$PerfilUsuariaTableCreateCompanionBuilder,
      $$PerfilUsuariaTableUpdateCompanionBuilder,
      (
        PerfilUsuariaData,
        BaseReferences<_$AppDatabase, $PerfilUsuariaTable, PerfilUsuariaData>,
      ),
      PerfilUsuariaData,
      PrefetchHooks Function()
    >;
typedef $$PeriodosConfirmadosTableCreateCompanionBuilder =
    PeriodosConfirmadosCompanion Function({
      Value<int> idPeriodo,
      required String fechaInicio,
      Value<String?> fechaFin,
      Value<bool> esCicloAtipico,
      Value<String> notasPeriodo,
      required String actualizadoEn,
    });
typedef $$PeriodosConfirmadosTableUpdateCompanionBuilder =
    PeriodosConfirmadosCompanion Function({
      Value<int> idPeriodo,
      Value<String> fechaInicio,
      Value<String?> fechaFin,
      Value<bool> esCicloAtipico,
      Value<String> notasPeriodo,
      Value<String> actualizadoEn,
    });

class $$PeriodosConfirmadosTableFilterComposer
    extends Composer<_$AppDatabase, $PeriodosConfirmadosTable> {
  $$PeriodosConfirmadosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get idPeriodo => $composableBuilder(
    column: $table.idPeriodo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaFin => $composableBuilder(
    column: $table.fechaFin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get esCicloAtipico => $composableBuilder(
    column: $table.esCicloAtipico,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notasPeriodo => $composableBuilder(
    column: $table.notasPeriodo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PeriodosConfirmadosTableOrderingComposer
    extends Composer<_$AppDatabase, $PeriodosConfirmadosTable> {
  $$PeriodosConfirmadosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get idPeriodo => $composableBuilder(
    column: $table.idPeriodo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaFin => $composableBuilder(
    column: $table.fechaFin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esCicloAtipico => $composableBuilder(
    column: $table.esCicloAtipico,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notasPeriodo => $composableBuilder(
    column: $table.notasPeriodo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeriodosConfirmadosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeriodosConfirmadosTable> {
  $$PeriodosConfirmadosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get idPeriodo =>
      $composableBuilder(column: $table.idPeriodo, builder: (column) => column);

  GeneratedColumn<String> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fechaFin =>
      $composableBuilder(column: $table.fechaFin, builder: (column) => column);

  GeneratedColumn<bool> get esCicloAtipico => $composableBuilder(
    column: $table.esCicloAtipico,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notasPeriodo => $composableBuilder(
    column: $table.notasPeriodo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );
}

class $$PeriodosConfirmadosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeriodosConfirmadosTable,
          PeriodosConfirmado,
          $$PeriodosConfirmadosTableFilterComposer,
          $$PeriodosConfirmadosTableOrderingComposer,
          $$PeriodosConfirmadosTableAnnotationComposer,
          $$PeriodosConfirmadosTableCreateCompanionBuilder,
          $$PeriodosConfirmadosTableUpdateCompanionBuilder,
          (
            PeriodosConfirmado,
            BaseReferences<
              _$AppDatabase,
              $PeriodosConfirmadosTable,
              PeriodosConfirmado
            >,
          ),
          PeriodosConfirmado,
          PrefetchHooks Function()
        > {
  $$PeriodosConfirmadosTableTableManager(
    _$AppDatabase db,
    $PeriodosConfirmadosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeriodosConfirmadosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeriodosConfirmadosTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PeriodosConfirmadosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> idPeriodo = const Value.absent(),
                Value<String> fechaInicio = const Value.absent(),
                Value<String?> fechaFin = const Value.absent(),
                Value<bool> esCicloAtipico = const Value.absent(),
                Value<String> notasPeriodo = const Value.absent(),
                Value<String> actualizadoEn = const Value.absent(),
              }) => PeriodosConfirmadosCompanion(
                idPeriodo: idPeriodo,
                fechaInicio: fechaInicio,
                fechaFin: fechaFin,
                esCicloAtipico: esCicloAtipico,
                notasPeriodo: notasPeriodo,
                actualizadoEn: actualizadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> idPeriodo = const Value.absent(),
                required String fechaInicio,
                Value<String?> fechaFin = const Value.absent(),
                Value<bool> esCicloAtipico = const Value.absent(),
                Value<String> notasPeriodo = const Value.absent(),
                required String actualizadoEn,
              }) => PeriodosConfirmadosCompanion.insert(
                idPeriodo: idPeriodo,
                fechaInicio: fechaInicio,
                fechaFin: fechaFin,
                esCicloAtipico: esCicloAtipico,
                notasPeriodo: notasPeriodo,
                actualizadoEn: actualizadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PeriodosConfirmadosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeriodosConfirmadosTable,
      PeriodosConfirmado,
      $$PeriodosConfirmadosTableFilterComposer,
      $$PeriodosConfirmadosTableOrderingComposer,
      $$PeriodosConfirmadosTableAnnotationComposer,
      $$PeriodosConfirmadosTableCreateCompanionBuilder,
      $$PeriodosConfirmadosTableUpdateCompanionBuilder,
      (
        PeriodosConfirmado,
        BaseReferences<
          _$AppDatabase,
          $PeriodosConfirmadosTable,
          PeriodosConfirmado
        >,
      ),
      PeriodosConfirmado,
      PrefetchHooks Function()
    >;
typedef $$RegistrosDiariosTableCreateCompanionBuilder =
    RegistrosDiariosCompanion Function({
      required String fecha,
      Value<int> intensidadSangrado,
      Value<bool> esSpotting,
      Value<String> tipoSangrado,
      Value<double?> temperaturaBasal,
      Value<String> testLhResultado,
      Value<double?> peso,
      Value<String> notasPrivadas,
      required String actualizadoEn,
      Value<int> rowid,
    });
typedef $$RegistrosDiariosTableUpdateCompanionBuilder =
    RegistrosDiariosCompanion Function({
      Value<String> fecha,
      Value<int> intensidadSangrado,
      Value<bool> esSpotting,
      Value<String> tipoSangrado,
      Value<double?> temperaturaBasal,
      Value<String> testLhResultado,
      Value<double?> peso,
      Value<String> notasPrivadas,
      Value<String> actualizadoEn,
      Value<int> rowid,
    });

class $$RegistrosDiariosTableFilterComposer
    extends Composer<_$AppDatabase, $RegistrosDiariosTable> {
  $$RegistrosDiariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intensidadSangrado => $composableBuilder(
    column: $table.intensidadSangrado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get esSpotting => $composableBuilder(
    column: $table.esSpotting,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoSangrado => $composableBuilder(
    column: $table.tipoSangrado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperaturaBasal => $composableBuilder(
    column: $table.temperaturaBasal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get testLhResultado => $composableBuilder(
    column: $table.testLhResultado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get peso => $composableBuilder(
    column: $table.peso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notasPrivadas => $composableBuilder(
    column: $table.notasPrivadas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RegistrosDiariosTableOrderingComposer
    extends Composer<_$AppDatabase, $RegistrosDiariosTable> {
  $$RegistrosDiariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intensidadSangrado => $composableBuilder(
    column: $table.intensidadSangrado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esSpotting => $composableBuilder(
    column: $table.esSpotting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoSangrado => $composableBuilder(
    column: $table.tipoSangrado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperaturaBasal => $composableBuilder(
    column: $table.temperaturaBasal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get testLhResultado => $composableBuilder(
    column: $table.testLhResultado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get peso => $composableBuilder(
    column: $table.peso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notasPrivadas => $composableBuilder(
    column: $table.notasPrivadas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RegistrosDiariosTableAnnotationComposer
    extends Composer<_$AppDatabase, $RegistrosDiariosTable> {
  $$RegistrosDiariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<int> get intensidadSangrado => $composableBuilder(
    column: $table.intensidadSangrado,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get esSpotting => $composableBuilder(
    column: $table.esSpotting,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipoSangrado => $composableBuilder(
    column: $table.tipoSangrado,
    builder: (column) => column,
  );

  GeneratedColumn<double> get temperaturaBasal => $composableBuilder(
    column: $table.temperaturaBasal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get testLhResultado => $composableBuilder(
    column: $table.testLhResultado,
    builder: (column) => column,
  );

  GeneratedColumn<double> get peso =>
      $composableBuilder(column: $table.peso, builder: (column) => column);

  GeneratedColumn<String> get notasPrivadas => $composableBuilder(
    column: $table.notasPrivadas,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );
}

class $$RegistrosDiariosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RegistrosDiariosTable,
          RegistrosDiario,
          $$RegistrosDiariosTableFilterComposer,
          $$RegistrosDiariosTableOrderingComposer,
          $$RegistrosDiariosTableAnnotationComposer,
          $$RegistrosDiariosTableCreateCompanionBuilder,
          $$RegistrosDiariosTableUpdateCompanionBuilder,
          (
            RegistrosDiario,
            BaseReferences<
              _$AppDatabase,
              $RegistrosDiariosTable,
              RegistrosDiario
            >,
          ),
          RegistrosDiario,
          PrefetchHooks Function()
        > {
  $$RegistrosDiariosTableTableManager(
    _$AppDatabase db,
    $RegistrosDiariosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistrosDiariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistrosDiariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistrosDiariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fecha = const Value.absent(),
                Value<int> intensidadSangrado = const Value.absent(),
                Value<bool> esSpotting = const Value.absent(),
                Value<String> tipoSangrado = const Value.absent(),
                Value<double?> temperaturaBasal = const Value.absent(),
                Value<String> testLhResultado = const Value.absent(),
                Value<double?> peso = const Value.absent(),
                Value<String> notasPrivadas = const Value.absent(),
                Value<String> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegistrosDiariosCompanion(
                fecha: fecha,
                intensidadSangrado: intensidadSangrado,
                esSpotting: esSpotting,
                tipoSangrado: tipoSangrado,
                temperaturaBasal: temperaturaBasal,
                testLhResultado: testLhResultado,
                peso: peso,
                notasPrivadas: notasPrivadas,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fecha,
                Value<int> intensidadSangrado = const Value.absent(),
                Value<bool> esSpotting = const Value.absent(),
                Value<String> tipoSangrado = const Value.absent(),
                Value<double?> temperaturaBasal = const Value.absent(),
                Value<String> testLhResultado = const Value.absent(),
                Value<double?> peso = const Value.absent(),
                Value<String> notasPrivadas = const Value.absent(),
                required String actualizadoEn,
                Value<int> rowid = const Value.absent(),
              }) => RegistrosDiariosCompanion.insert(
                fecha: fecha,
                intensidadSangrado: intensidadSangrado,
                esSpotting: esSpotting,
                tipoSangrado: tipoSangrado,
                temperaturaBasal: temperaturaBasal,
                testLhResultado: testLhResultado,
                peso: peso,
                notasPrivadas: notasPrivadas,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RegistrosDiariosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RegistrosDiariosTable,
      RegistrosDiario,
      $$RegistrosDiariosTableFilterComposer,
      $$RegistrosDiariosTableOrderingComposer,
      $$RegistrosDiariosTableAnnotationComposer,
      $$RegistrosDiariosTableCreateCompanionBuilder,
      $$RegistrosDiariosTableUpdateCompanionBuilder,
      (
        RegistrosDiario,
        BaseReferences<_$AppDatabase, $RegistrosDiariosTable, RegistrosDiario>,
      ),
      RegistrosDiario,
      PrefetchHooks Function()
    >;
typedef $$FluidosRegistradosTableCreateCompanionBuilder =
    FluidosRegistradosCompanion Function({
      Value<int> id,
      required String fecha,
      required String categoriaFluido,
      Value<String> colorObservado,
      Value<bool> olorInusual,
      Value<String> molestiaAsociada,
    });
typedef $$FluidosRegistradosTableUpdateCompanionBuilder =
    FluidosRegistradosCompanion Function({
      Value<int> id,
      Value<String> fecha,
      Value<String> categoriaFluido,
      Value<String> colorObservado,
      Value<bool> olorInusual,
      Value<String> molestiaAsociada,
    });

class $$FluidosRegistradosTableFilterComposer
    extends Composer<_$AppDatabase, $FluidosRegistradosTable> {
  $$FluidosRegistradosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoriaFluido => $composableBuilder(
    column: $table.categoriaFluido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorObservado => $composableBuilder(
    column: $table.colorObservado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get olorInusual => $composableBuilder(
    column: $table.olorInusual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get molestiaAsociada => $composableBuilder(
    column: $table.molestiaAsociada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FluidosRegistradosTableOrderingComposer
    extends Composer<_$AppDatabase, $FluidosRegistradosTable> {
  $$FluidosRegistradosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoriaFluido => $composableBuilder(
    column: $table.categoriaFluido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorObservado => $composableBuilder(
    column: $table.colorObservado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get olorInusual => $composableBuilder(
    column: $table.olorInusual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get molestiaAsociada => $composableBuilder(
    column: $table.molestiaAsociada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FluidosRegistradosTableAnnotationComposer
    extends Composer<_$AppDatabase, $FluidosRegistradosTable> {
  $$FluidosRegistradosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get categoriaFluido => $composableBuilder(
    column: $table.categoriaFluido,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorObservado => $composableBuilder(
    column: $table.colorObservado,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get olorInusual => $composableBuilder(
    column: $table.olorInusual,
    builder: (column) => column,
  );

  GeneratedColumn<String> get molestiaAsociada => $composableBuilder(
    column: $table.molestiaAsociada,
    builder: (column) => column,
  );
}

class $$FluidosRegistradosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FluidosRegistradosTable,
          FluidosRegistrado,
          $$FluidosRegistradosTableFilterComposer,
          $$FluidosRegistradosTableOrderingComposer,
          $$FluidosRegistradosTableAnnotationComposer,
          $$FluidosRegistradosTableCreateCompanionBuilder,
          $$FluidosRegistradosTableUpdateCompanionBuilder,
          (
            FluidosRegistrado,
            BaseReferences<
              _$AppDatabase,
              $FluidosRegistradosTable,
              FluidosRegistrado
            >,
          ),
          FluidosRegistrado,
          PrefetchHooks Function()
        > {
  $$FluidosRegistradosTableTableManager(
    _$AppDatabase db,
    $FluidosRegistradosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FluidosRegistradosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FluidosRegistradosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FluidosRegistradosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fecha = const Value.absent(),
                Value<String> categoriaFluido = const Value.absent(),
                Value<String> colorObservado = const Value.absent(),
                Value<bool> olorInusual = const Value.absent(),
                Value<String> molestiaAsociada = const Value.absent(),
              }) => FluidosRegistradosCompanion(
                id: id,
                fecha: fecha,
                categoriaFluido: categoriaFluido,
                colorObservado: colorObservado,
                olorInusual: olorInusual,
                molestiaAsociada: molestiaAsociada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fecha,
                required String categoriaFluido,
                Value<String> colorObservado = const Value.absent(),
                Value<bool> olorInusual = const Value.absent(),
                Value<String> molestiaAsociada = const Value.absent(),
              }) => FluidosRegistradosCompanion.insert(
                id: id,
                fecha: fecha,
                categoriaFluido: categoriaFluido,
                colorObservado: colorObservado,
                olorInusual: olorInusual,
                molestiaAsociada: molestiaAsociada,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FluidosRegistradosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FluidosRegistradosTable,
      FluidosRegistrado,
      $$FluidosRegistradosTableFilterComposer,
      $$FluidosRegistradosTableOrderingComposer,
      $$FluidosRegistradosTableAnnotationComposer,
      $$FluidosRegistradosTableCreateCompanionBuilder,
      $$FluidosRegistradosTableUpdateCompanionBuilder,
      (
        FluidosRegistrado,
        BaseReferences<
          _$AppDatabase,
          $FluidosRegistradosTable,
          FluidosRegistrado
        >,
      ),
      FluidosRegistrado,
      PrefetchHooks Function()
    >;
typedef $$EventosIntimidadTableCreateCompanionBuilder =
    EventosIntimidadCompanion Function({
      Value<int> id,
      required String fecha,
      Value<String?> horaOpcional,
      required String tipoProteccion,
      Value<String> nivelLibido,
      Value<bool> huboOrgasmo,
      Value<bool> dolorOSangrado,
      Value<bool> olvidoAnticonceptivo,
    });
typedef $$EventosIntimidadTableUpdateCompanionBuilder =
    EventosIntimidadCompanion Function({
      Value<int> id,
      Value<String> fecha,
      Value<String?> horaOpcional,
      Value<String> tipoProteccion,
      Value<String> nivelLibido,
      Value<bool> huboOrgasmo,
      Value<bool> dolorOSangrado,
      Value<bool> olvidoAnticonceptivo,
    });

class $$EventosIntimidadTableFilterComposer
    extends Composer<_$AppDatabase, $EventosIntimidadTable> {
  $$EventosIntimidadTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horaOpcional => $composableBuilder(
    column: $table.horaOpcional,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoProteccion => $composableBuilder(
    column: $table.tipoProteccion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nivelLibido => $composableBuilder(
    column: $table.nivelLibido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get huboOrgasmo => $composableBuilder(
    column: $table.huboOrgasmo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dolorOSangrado => $composableBuilder(
    column: $table.dolorOSangrado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get olvidoAnticonceptivo => $composableBuilder(
    column: $table.olvidoAnticonceptivo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventosIntimidadTableOrderingComposer
    extends Composer<_$AppDatabase, $EventosIntimidadTable> {
  $$EventosIntimidadTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horaOpcional => $composableBuilder(
    column: $table.horaOpcional,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoProteccion => $composableBuilder(
    column: $table.tipoProteccion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nivelLibido => $composableBuilder(
    column: $table.nivelLibido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get huboOrgasmo => $composableBuilder(
    column: $table.huboOrgasmo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dolorOSangrado => $composableBuilder(
    column: $table.dolorOSangrado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get olvidoAnticonceptivo => $composableBuilder(
    column: $table.olvidoAnticonceptivo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventosIntimidadTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventosIntimidadTable> {
  $$EventosIntimidadTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get horaOpcional => $composableBuilder(
    column: $table.horaOpcional,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipoProteccion => $composableBuilder(
    column: $table.tipoProteccion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nivelLibido => $composableBuilder(
    column: $table.nivelLibido,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get huboOrgasmo => $composableBuilder(
    column: $table.huboOrgasmo,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dolorOSangrado => $composableBuilder(
    column: $table.dolorOSangrado,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get olvidoAnticonceptivo => $composableBuilder(
    column: $table.olvidoAnticonceptivo,
    builder: (column) => column,
  );
}

class $$EventosIntimidadTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventosIntimidadTable,
          EventosIntimidadData,
          $$EventosIntimidadTableFilterComposer,
          $$EventosIntimidadTableOrderingComposer,
          $$EventosIntimidadTableAnnotationComposer,
          $$EventosIntimidadTableCreateCompanionBuilder,
          $$EventosIntimidadTableUpdateCompanionBuilder,
          (
            EventosIntimidadData,
            BaseReferences<
              _$AppDatabase,
              $EventosIntimidadTable,
              EventosIntimidadData
            >,
          ),
          EventosIntimidadData,
          PrefetchHooks Function()
        > {
  $$EventosIntimidadTableTableManager(
    _$AppDatabase db,
    $EventosIntimidadTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventosIntimidadTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventosIntimidadTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventosIntimidadTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fecha = const Value.absent(),
                Value<String?> horaOpcional = const Value.absent(),
                Value<String> tipoProteccion = const Value.absent(),
                Value<String> nivelLibido = const Value.absent(),
                Value<bool> huboOrgasmo = const Value.absent(),
                Value<bool> dolorOSangrado = const Value.absent(),
                Value<bool> olvidoAnticonceptivo = const Value.absent(),
              }) => EventosIntimidadCompanion(
                id: id,
                fecha: fecha,
                horaOpcional: horaOpcional,
                tipoProteccion: tipoProteccion,
                nivelLibido: nivelLibido,
                huboOrgasmo: huboOrgasmo,
                dolorOSangrado: dolorOSangrado,
                olvidoAnticonceptivo: olvidoAnticonceptivo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fecha,
                Value<String?> horaOpcional = const Value.absent(),
                required String tipoProteccion,
                Value<String> nivelLibido = const Value.absent(),
                Value<bool> huboOrgasmo = const Value.absent(),
                Value<bool> dolorOSangrado = const Value.absent(),
                Value<bool> olvidoAnticonceptivo = const Value.absent(),
              }) => EventosIntimidadCompanion.insert(
                id: id,
                fecha: fecha,
                horaOpcional: horaOpcional,
                tipoProteccion: tipoProteccion,
                nivelLibido: nivelLibido,
                huboOrgasmo: huboOrgasmo,
                dolorOSangrado: dolorOSangrado,
                olvidoAnticonceptivo: olvidoAnticonceptivo,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventosIntimidadTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventosIntimidadTable,
      EventosIntimidadData,
      $$EventosIntimidadTableFilterComposer,
      $$EventosIntimidadTableOrderingComposer,
      $$EventosIntimidadTableAnnotationComposer,
      $$EventosIntimidadTableCreateCompanionBuilder,
      $$EventosIntimidadTableUpdateCompanionBuilder,
      (
        EventosIntimidadData,
        BaseReferences<
          _$AppDatabase,
          $EventosIntimidadTable,
          EventosIntimidadData
        >,
      ),
      EventosIntimidadData,
      PrefetchHooks Function()
    >;
typedef $$SintomasYAnomaliasTableCreateCompanionBuilder =
    SintomasYAnomaliasCompanion Function({
      Value<int> id,
      required String fecha,
      required String codigoSintoma,
      required String categoria,
      Value<int> intensidad1A10,
      Value<bool> requiereSeguimiento,
    });
typedef $$SintomasYAnomaliasTableUpdateCompanionBuilder =
    SintomasYAnomaliasCompanion Function({
      Value<int> id,
      Value<String> fecha,
      Value<String> codigoSintoma,
      Value<String> categoria,
      Value<int> intensidad1A10,
      Value<bool> requiereSeguimiento,
    });

class $$SintomasYAnomaliasTableFilterComposer
    extends Composer<_$AppDatabase, $SintomasYAnomaliasTable> {
  $$SintomasYAnomaliasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codigoSintoma => $composableBuilder(
    column: $table.codigoSintoma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intensidad1A10 => $composableBuilder(
    column: $table.intensidad1A10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get requiereSeguimiento => $composableBuilder(
    column: $table.requiereSeguimiento,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SintomasYAnomaliasTableOrderingComposer
    extends Composer<_$AppDatabase, $SintomasYAnomaliasTable> {
  $$SintomasYAnomaliasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codigoSintoma => $composableBuilder(
    column: $table.codigoSintoma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intensidad1A10 => $composableBuilder(
    column: $table.intensidad1A10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get requiereSeguimiento => $composableBuilder(
    column: $table.requiereSeguimiento,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SintomasYAnomaliasTableAnnotationComposer
    extends Composer<_$AppDatabase, $SintomasYAnomaliasTable> {
  $$SintomasYAnomaliasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get codigoSintoma => $composableBuilder(
    column: $table.codigoSintoma,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<int> get intensidad1A10 => $composableBuilder(
    column: $table.intensidad1A10,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get requiereSeguimiento => $composableBuilder(
    column: $table.requiereSeguimiento,
    builder: (column) => column,
  );
}

class $$SintomasYAnomaliasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SintomasYAnomaliasTable,
          SintomasYAnomalia,
          $$SintomasYAnomaliasTableFilterComposer,
          $$SintomasYAnomaliasTableOrderingComposer,
          $$SintomasYAnomaliasTableAnnotationComposer,
          $$SintomasYAnomaliasTableCreateCompanionBuilder,
          $$SintomasYAnomaliasTableUpdateCompanionBuilder,
          (
            SintomasYAnomalia,
            BaseReferences<
              _$AppDatabase,
              $SintomasYAnomaliasTable,
              SintomasYAnomalia
            >,
          ),
          SintomasYAnomalia,
          PrefetchHooks Function()
        > {
  $$SintomasYAnomaliasTableTableManager(
    _$AppDatabase db,
    $SintomasYAnomaliasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SintomasYAnomaliasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SintomasYAnomaliasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SintomasYAnomaliasTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fecha = const Value.absent(),
                Value<String> codigoSintoma = const Value.absent(),
                Value<String> categoria = const Value.absent(),
                Value<int> intensidad1A10 = const Value.absent(),
                Value<bool> requiereSeguimiento = const Value.absent(),
              }) => SintomasYAnomaliasCompanion(
                id: id,
                fecha: fecha,
                codigoSintoma: codigoSintoma,
                categoria: categoria,
                intensidad1A10: intensidad1A10,
                requiereSeguimiento: requiereSeguimiento,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fecha,
                required String codigoSintoma,
                required String categoria,
                Value<int> intensidad1A10 = const Value.absent(),
                Value<bool> requiereSeguimiento = const Value.absent(),
              }) => SintomasYAnomaliasCompanion.insert(
                id: id,
                fecha: fecha,
                codigoSintoma: codigoSintoma,
                categoria: categoria,
                intensidad1A10: intensidad1A10,
                requiereSeguimiento: requiereSeguimiento,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SintomasYAnomaliasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SintomasYAnomaliasTable,
      SintomasYAnomalia,
      $$SintomasYAnomaliasTableFilterComposer,
      $$SintomasYAnomaliasTableOrderingComposer,
      $$SintomasYAnomaliasTableAnnotationComposer,
      $$SintomasYAnomaliasTableCreateCompanionBuilder,
      $$SintomasYAnomaliasTableUpdateCompanionBuilder,
      (
        SintomasYAnomalia,
        BaseReferences<
          _$AppDatabase,
          $SintomasYAnomaliasTable,
          SintomasYAnomalia
        >,
      ),
      SintomasYAnomalia,
      PrefetchHooks Function()
    >;
typedef $$SeguimientoEmbarazoTableCreateCompanionBuilder =
    SeguimientoEmbarazoCompanion Function({
      Value<int> idEmbarazo,
      required String fumReferencia,
      Value<String?> fechaProbablePartoOverride,
      Value<String> etapa,
      Value<String?> fechaFinEtapa,
      Value<bool> lactanciaActiva,
      Value<String> notasControlMedico,
    });
typedef $$SeguimientoEmbarazoTableUpdateCompanionBuilder =
    SeguimientoEmbarazoCompanion Function({
      Value<int> idEmbarazo,
      Value<String> fumReferencia,
      Value<String?> fechaProbablePartoOverride,
      Value<String> etapa,
      Value<String?> fechaFinEtapa,
      Value<bool> lactanciaActiva,
      Value<String> notasControlMedico,
    });

class $$SeguimientoEmbarazoTableFilterComposer
    extends Composer<_$AppDatabase, $SeguimientoEmbarazoTable> {
  $$SeguimientoEmbarazoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get idEmbarazo => $composableBuilder(
    column: $table.idEmbarazo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fumReferencia => $composableBuilder(
    column: $table.fumReferencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaProbablePartoOverride => $composableBuilder(
    column: $table.fechaProbablePartoOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etapa => $composableBuilder(
    column: $table.etapa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaFinEtapa => $composableBuilder(
    column: $table.fechaFinEtapa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lactanciaActiva => $composableBuilder(
    column: $table.lactanciaActiva,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notasControlMedico => $composableBuilder(
    column: $table.notasControlMedico,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeguimientoEmbarazoTableOrderingComposer
    extends Composer<_$AppDatabase, $SeguimientoEmbarazoTable> {
  $$SeguimientoEmbarazoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get idEmbarazo => $composableBuilder(
    column: $table.idEmbarazo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fumReferencia => $composableBuilder(
    column: $table.fumReferencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaProbablePartoOverride => $composableBuilder(
    column: $table.fechaProbablePartoOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etapa => $composableBuilder(
    column: $table.etapa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaFinEtapa => $composableBuilder(
    column: $table.fechaFinEtapa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lactanciaActiva => $composableBuilder(
    column: $table.lactanciaActiva,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notasControlMedico => $composableBuilder(
    column: $table.notasControlMedico,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeguimientoEmbarazoTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeguimientoEmbarazoTable> {
  $$SeguimientoEmbarazoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get idEmbarazo => $composableBuilder(
    column: $table.idEmbarazo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fumReferencia => $composableBuilder(
    column: $table.fumReferencia,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fechaProbablePartoOverride => $composableBuilder(
    column: $table.fechaProbablePartoOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get etapa =>
      $composableBuilder(column: $table.etapa, builder: (column) => column);

  GeneratedColumn<String> get fechaFinEtapa => $composableBuilder(
    column: $table.fechaFinEtapa,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lactanciaActiva => $composableBuilder(
    column: $table.lactanciaActiva,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notasControlMedico => $composableBuilder(
    column: $table.notasControlMedico,
    builder: (column) => column,
  );
}

class $$SeguimientoEmbarazoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeguimientoEmbarazoTable,
          SeguimientoEmbarazoData,
          $$SeguimientoEmbarazoTableFilterComposer,
          $$SeguimientoEmbarazoTableOrderingComposer,
          $$SeguimientoEmbarazoTableAnnotationComposer,
          $$SeguimientoEmbarazoTableCreateCompanionBuilder,
          $$SeguimientoEmbarazoTableUpdateCompanionBuilder,
          (
            SeguimientoEmbarazoData,
            BaseReferences<
              _$AppDatabase,
              $SeguimientoEmbarazoTable,
              SeguimientoEmbarazoData
            >,
          ),
          SeguimientoEmbarazoData,
          PrefetchHooks Function()
        > {
  $$SeguimientoEmbarazoTableTableManager(
    _$AppDatabase db,
    $SeguimientoEmbarazoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeguimientoEmbarazoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeguimientoEmbarazoTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SeguimientoEmbarazoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> idEmbarazo = const Value.absent(),
                Value<String> fumReferencia = const Value.absent(),
                Value<String?> fechaProbablePartoOverride =
                    const Value.absent(),
                Value<String> etapa = const Value.absent(),
                Value<String?> fechaFinEtapa = const Value.absent(),
                Value<bool> lactanciaActiva = const Value.absent(),
                Value<String> notasControlMedico = const Value.absent(),
              }) => SeguimientoEmbarazoCompanion(
                idEmbarazo: idEmbarazo,
                fumReferencia: fumReferencia,
                fechaProbablePartoOverride: fechaProbablePartoOverride,
                etapa: etapa,
                fechaFinEtapa: fechaFinEtapa,
                lactanciaActiva: lactanciaActiva,
                notasControlMedico: notasControlMedico,
              ),
          createCompanionCallback:
              ({
                Value<int> idEmbarazo = const Value.absent(),
                required String fumReferencia,
                Value<String?> fechaProbablePartoOverride =
                    const Value.absent(),
                Value<String> etapa = const Value.absent(),
                Value<String?> fechaFinEtapa = const Value.absent(),
                Value<bool> lactanciaActiva = const Value.absent(),
                Value<String> notasControlMedico = const Value.absent(),
              }) => SeguimientoEmbarazoCompanion.insert(
                idEmbarazo: idEmbarazo,
                fumReferencia: fumReferencia,
                fechaProbablePartoOverride: fechaProbablePartoOverride,
                etapa: etapa,
                fechaFinEtapa: fechaFinEtapa,
                lactanciaActiva: lactanciaActiva,
                notasControlMedico: notasControlMedico,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeguimientoEmbarazoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeguimientoEmbarazoTable,
      SeguimientoEmbarazoData,
      $$SeguimientoEmbarazoTableFilterComposer,
      $$SeguimientoEmbarazoTableOrderingComposer,
      $$SeguimientoEmbarazoTableAnnotationComposer,
      $$SeguimientoEmbarazoTableCreateCompanionBuilder,
      $$SeguimientoEmbarazoTableUpdateCompanionBuilder,
      (
        SeguimientoEmbarazoData,
        BaseReferences<
          _$AppDatabase,
          $SeguimientoEmbarazoTable,
          SeguimientoEmbarazoData
        >,
      ),
      SeguimientoEmbarazoData,
      PrefetchHooks Function()
    >;
typedef $$ConfiguracionAnticonceptivoTableCreateCompanionBuilder =
    ConfiguracionAnticonceptivoCompanion Function({
      Value<int> id,
      required String metodo,
      required String fechaInicio,
      Value<int> diasActivos,
      Value<int> diasPausa,
      Value<int> ventanaOlvidoHoras,
      Value<String> horaRecordatorio,
      Value<String?> fechaRenovacion,
      Value<bool> activo,
    });
typedef $$ConfiguracionAnticonceptivoTableUpdateCompanionBuilder =
    ConfiguracionAnticonceptivoCompanion Function({
      Value<int> id,
      Value<String> metodo,
      Value<String> fechaInicio,
      Value<int> diasActivos,
      Value<int> diasPausa,
      Value<int> ventanaOlvidoHoras,
      Value<String> horaRecordatorio,
      Value<String?> fechaRenovacion,
      Value<bool> activo,
    });

class $$ConfiguracionAnticonceptivoTableFilterComposer
    extends Composer<_$AppDatabase, $ConfiguracionAnticonceptivoTable> {
  $$ConfiguracionAnticonceptivoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metodo => $composableBuilder(
    column: $table.metodo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diasActivos => $composableBuilder(
    column: $table.diasActivos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diasPausa => $composableBuilder(
    column: $table.diasPausa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ventanaOlvidoHoras => $composableBuilder(
    column: $table.ventanaOlvidoHoras,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horaRecordatorio => $composableBuilder(
    column: $table.horaRecordatorio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaRenovacion => $composableBuilder(
    column: $table.fechaRenovacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConfiguracionAnticonceptivoTableOrderingComposer
    extends Composer<_$AppDatabase, $ConfiguracionAnticonceptivoTable> {
  $$ConfiguracionAnticonceptivoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metodo => $composableBuilder(
    column: $table.metodo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diasActivos => $composableBuilder(
    column: $table.diasActivos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diasPausa => $composableBuilder(
    column: $table.diasPausa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ventanaOlvidoHoras => $composableBuilder(
    column: $table.ventanaOlvidoHoras,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horaRecordatorio => $composableBuilder(
    column: $table.horaRecordatorio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaRenovacion => $composableBuilder(
    column: $table.fechaRenovacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConfiguracionAnticonceptivoTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConfiguracionAnticonceptivoTable> {
  $$ConfiguracionAnticonceptivoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get metodo =>
      $composableBuilder(column: $table.metodo, builder: (column) => column);

  GeneratedColumn<String> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diasActivos => $composableBuilder(
    column: $table.diasActivos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diasPausa =>
      $composableBuilder(column: $table.diasPausa, builder: (column) => column);

  GeneratedColumn<int> get ventanaOlvidoHoras => $composableBuilder(
    column: $table.ventanaOlvidoHoras,
    builder: (column) => column,
  );

  GeneratedColumn<String> get horaRecordatorio => $composableBuilder(
    column: $table.horaRecordatorio,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fechaRenovacion => $composableBuilder(
    column: $table.fechaRenovacion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);
}

class $$ConfiguracionAnticonceptivoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConfiguracionAnticonceptivoTable,
          ConfiguracionAnticonceptivoData,
          $$ConfiguracionAnticonceptivoTableFilterComposer,
          $$ConfiguracionAnticonceptivoTableOrderingComposer,
          $$ConfiguracionAnticonceptivoTableAnnotationComposer,
          $$ConfiguracionAnticonceptivoTableCreateCompanionBuilder,
          $$ConfiguracionAnticonceptivoTableUpdateCompanionBuilder,
          (
            ConfiguracionAnticonceptivoData,
            BaseReferences<
              _$AppDatabase,
              $ConfiguracionAnticonceptivoTable,
              ConfiguracionAnticonceptivoData
            >,
          ),
          ConfiguracionAnticonceptivoData,
          PrefetchHooks Function()
        > {
  $$ConfiguracionAnticonceptivoTableTableManager(
    _$AppDatabase db,
    $ConfiguracionAnticonceptivoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConfiguracionAnticonceptivoTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ConfiguracionAnticonceptivoTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ConfiguracionAnticonceptivoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> metodo = const Value.absent(),
                Value<String> fechaInicio = const Value.absent(),
                Value<int> diasActivos = const Value.absent(),
                Value<int> diasPausa = const Value.absent(),
                Value<int> ventanaOlvidoHoras = const Value.absent(),
                Value<String> horaRecordatorio = const Value.absent(),
                Value<String?> fechaRenovacion = const Value.absent(),
                Value<bool> activo = const Value.absent(),
              }) => ConfiguracionAnticonceptivoCompanion(
                id: id,
                metodo: metodo,
                fechaInicio: fechaInicio,
                diasActivos: diasActivos,
                diasPausa: diasPausa,
                ventanaOlvidoHoras: ventanaOlvidoHoras,
                horaRecordatorio: horaRecordatorio,
                fechaRenovacion: fechaRenovacion,
                activo: activo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String metodo,
                required String fechaInicio,
                Value<int> diasActivos = const Value.absent(),
                Value<int> diasPausa = const Value.absent(),
                Value<int> ventanaOlvidoHoras = const Value.absent(),
                Value<String> horaRecordatorio = const Value.absent(),
                Value<String?> fechaRenovacion = const Value.absent(),
                Value<bool> activo = const Value.absent(),
              }) => ConfiguracionAnticonceptivoCompanion.insert(
                id: id,
                metodo: metodo,
                fechaInicio: fechaInicio,
                diasActivos: diasActivos,
                diasPausa: diasPausa,
                ventanaOlvidoHoras: ventanaOlvidoHoras,
                horaRecordatorio: horaRecordatorio,
                fechaRenovacion: fechaRenovacion,
                activo: activo,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConfiguracionAnticonceptivoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConfiguracionAnticonceptivoTable,
      ConfiguracionAnticonceptivoData,
      $$ConfiguracionAnticonceptivoTableFilterComposer,
      $$ConfiguracionAnticonceptivoTableOrderingComposer,
      $$ConfiguracionAnticonceptivoTableAnnotationComposer,
      $$ConfiguracionAnticonceptivoTableCreateCompanionBuilder,
      $$ConfiguracionAnticonceptivoTableUpdateCompanionBuilder,
      (
        ConfiguracionAnticonceptivoData,
        BaseReferences<
          _$AppDatabase,
          $ConfiguracionAnticonceptivoTable,
          ConfiguracionAnticonceptivoData
        >,
      ),
      ConfiguracionAnticonceptivoData,
      PrefetchHooks Function()
    >;
typedef $$RecordatoriosProgramadosTableCreateCompanionBuilder =
    RecordatoriosProgramadosCompanion Function({
      Value<int> id,
      required String tipo,
      required String horaLocal,
      Value<String> diasSemana,
      Value<String> textoDiscreto,
      Value<bool> activo,
    });
typedef $$RecordatoriosProgramadosTableUpdateCompanionBuilder =
    RecordatoriosProgramadosCompanion Function({
      Value<int> id,
      Value<String> tipo,
      Value<String> horaLocal,
      Value<String> diasSemana,
      Value<String> textoDiscreto,
      Value<bool> activo,
    });

class $$RecordatoriosProgramadosTableFilterComposer
    extends Composer<_$AppDatabase, $RecordatoriosProgramadosTable> {
  $$RecordatoriosProgramadosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horaLocal => $composableBuilder(
    column: $table.horaLocal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diasSemana => $composableBuilder(
    column: $table.diasSemana,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textoDiscreto => $composableBuilder(
    column: $table.textoDiscreto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecordatoriosProgramadosTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordatoriosProgramadosTable> {
  $$RecordatoriosProgramadosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horaLocal => $composableBuilder(
    column: $table.horaLocal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diasSemana => $composableBuilder(
    column: $table.diasSemana,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textoDiscreto => $composableBuilder(
    column: $table.textoDiscreto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecordatoriosProgramadosTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordatoriosProgramadosTable> {
  $$RecordatoriosProgramadosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get horaLocal =>
      $composableBuilder(column: $table.horaLocal, builder: (column) => column);

  GeneratedColumn<String> get diasSemana => $composableBuilder(
    column: $table.diasSemana,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textoDiscreto => $composableBuilder(
    column: $table.textoDiscreto,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);
}

class $$RecordatoriosProgramadosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordatoriosProgramadosTable,
          RecordatoriosProgramado,
          $$RecordatoriosProgramadosTableFilterComposer,
          $$RecordatoriosProgramadosTableOrderingComposer,
          $$RecordatoriosProgramadosTableAnnotationComposer,
          $$RecordatoriosProgramadosTableCreateCompanionBuilder,
          $$RecordatoriosProgramadosTableUpdateCompanionBuilder,
          (
            RecordatoriosProgramado,
            BaseReferences<
              _$AppDatabase,
              $RecordatoriosProgramadosTable,
              RecordatoriosProgramado
            >,
          ),
          RecordatoriosProgramado,
          PrefetchHooks Function()
        > {
  $$RecordatoriosProgramadosTableTableManager(
    _$AppDatabase db,
    $RecordatoriosProgramadosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordatoriosProgramadosTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RecordatoriosProgramadosTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RecordatoriosProgramadosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> horaLocal = const Value.absent(),
                Value<String> diasSemana = const Value.absent(),
                Value<String> textoDiscreto = const Value.absent(),
                Value<bool> activo = const Value.absent(),
              }) => RecordatoriosProgramadosCompanion(
                id: id,
                tipo: tipo,
                horaLocal: horaLocal,
                diasSemana: diasSemana,
                textoDiscreto: textoDiscreto,
                activo: activo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tipo,
                required String horaLocal,
                Value<String> diasSemana = const Value.absent(),
                Value<String> textoDiscreto = const Value.absent(),
                Value<bool> activo = const Value.absent(),
              }) => RecordatoriosProgramadosCompanion.insert(
                id: id,
                tipo: tipo,
                horaLocal: horaLocal,
                diasSemana: diasSemana,
                textoDiscreto: textoDiscreto,
                activo: activo,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecordatoriosProgramadosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordatoriosProgramadosTable,
      RecordatoriosProgramado,
      $$RecordatoriosProgramadosTableFilterComposer,
      $$RecordatoriosProgramadosTableOrderingComposer,
      $$RecordatoriosProgramadosTableAnnotationComposer,
      $$RecordatoriosProgramadosTableCreateCompanionBuilder,
      $$RecordatoriosProgramadosTableUpdateCompanionBuilder,
      (
        RecordatoriosProgramado,
        BaseReferences<
          _$AppDatabase,
          $RecordatoriosProgramadosTable,
          RecordatoriosProgramado
        >,
      ),
      RecordatoriosProgramado,
      PrefetchHooks Function()
    >;
typedef $$EstadoRespaldoNubeTableCreateCompanionBuilder =
    EstadoRespaldoNubeCompanion Function({
      Value<int> id,
      required String proveedor,
      Value<String?> ultimoRespaldoExitoso,
      Value<String> hashContenidoLogico,
      Value<String> idCuentaOpaco,
      Value<bool> respaldoAutomaticoWifi,
    });
typedef $$EstadoRespaldoNubeTableUpdateCompanionBuilder =
    EstadoRespaldoNubeCompanion Function({
      Value<int> id,
      Value<String> proveedor,
      Value<String?> ultimoRespaldoExitoso,
      Value<String> hashContenidoLogico,
      Value<String> idCuentaOpaco,
      Value<bool> respaldoAutomaticoWifi,
    });

class $$EstadoRespaldoNubeTableFilterComposer
    extends Composer<_$AppDatabase, $EstadoRespaldoNubeTable> {
  $$EstadoRespaldoNubeTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proveedor => $composableBuilder(
    column: $table.proveedor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimoRespaldoExitoso => $composableBuilder(
    column: $table.ultimoRespaldoExitoso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hashContenidoLogico => $composableBuilder(
    column: $table.hashContenidoLogico,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idCuentaOpaco => $composableBuilder(
    column: $table.idCuentaOpaco,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get respaldoAutomaticoWifi => $composableBuilder(
    column: $table.respaldoAutomaticoWifi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EstadoRespaldoNubeTableOrderingComposer
    extends Composer<_$AppDatabase, $EstadoRespaldoNubeTable> {
  $$EstadoRespaldoNubeTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proveedor => $composableBuilder(
    column: $table.proveedor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimoRespaldoExitoso => $composableBuilder(
    column: $table.ultimoRespaldoExitoso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hashContenidoLogico => $composableBuilder(
    column: $table.hashContenidoLogico,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idCuentaOpaco => $composableBuilder(
    column: $table.idCuentaOpaco,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get respaldoAutomaticoWifi => $composableBuilder(
    column: $table.respaldoAutomaticoWifi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EstadoRespaldoNubeTableAnnotationComposer
    extends Composer<_$AppDatabase, $EstadoRespaldoNubeTable> {
  $$EstadoRespaldoNubeTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get proveedor =>
      $composableBuilder(column: $table.proveedor, builder: (column) => column);

  GeneratedColumn<String> get ultimoRespaldoExitoso => $composableBuilder(
    column: $table.ultimoRespaldoExitoso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hashContenidoLogico => $composableBuilder(
    column: $table.hashContenidoLogico,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idCuentaOpaco => $composableBuilder(
    column: $table.idCuentaOpaco,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get respaldoAutomaticoWifi => $composableBuilder(
    column: $table.respaldoAutomaticoWifi,
    builder: (column) => column,
  );
}

class $$EstadoRespaldoNubeTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EstadoRespaldoNubeTable,
          EstadoRespaldoNubeData,
          $$EstadoRespaldoNubeTableFilterComposer,
          $$EstadoRespaldoNubeTableOrderingComposer,
          $$EstadoRespaldoNubeTableAnnotationComposer,
          $$EstadoRespaldoNubeTableCreateCompanionBuilder,
          $$EstadoRespaldoNubeTableUpdateCompanionBuilder,
          (
            EstadoRespaldoNubeData,
            BaseReferences<
              _$AppDatabase,
              $EstadoRespaldoNubeTable,
              EstadoRespaldoNubeData
            >,
          ),
          EstadoRespaldoNubeData,
          PrefetchHooks Function()
        > {
  $$EstadoRespaldoNubeTableTableManager(
    _$AppDatabase db,
    $EstadoRespaldoNubeTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EstadoRespaldoNubeTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EstadoRespaldoNubeTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EstadoRespaldoNubeTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> proveedor = const Value.absent(),
                Value<String?> ultimoRespaldoExitoso = const Value.absent(),
                Value<String> hashContenidoLogico = const Value.absent(),
                Value<String> idCuentaOpaco = const Value.absent(),
                Value<bool> respaldoAutomaticoWifi = const Value.absent(),
              }) => EstadoRespaldoNubeCompanion(
                id: id,
                proveedor: proveedor,
                ultimoRespaldoExitoso: ultimoRespaldoExitoso,
                hashContenidoLogico: hashContenidoLogico,
                idCuentaOpaco: idCuentaOpaco,
                respaldoAutomaticoWifi: respaldoAutomaticoWifi,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String proveedor,
                Value<String?> ultimoRespaldoExitoso = const Value.absent(),
                Value<String> hashContenidoLogico = const Value.absent(),
                Value<String> idCuentaOpaco = const Value.absent(),
                Value<bool> respaldoAutomaticoWifi = const Value.absent(),
              }) => EstadoRespaldoNubeCompanion.insert(
                id: id,
                proveedor: proveedor,
                ultimoRespaldoExitoso: ultimoRespaldoExitoso,
                hashContenidoLogico: hashContenidoLogico,
                idCuentaOpaco: idCuentaOpaco,
                respaldoAutomaticoWifi: respaldoAutomaticoWifi,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EstadoRespaldoNubeTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EstadoRespaldoNubeTable,
      EstadoRespaldoNubeData,
      $$EstadoRespaldoNubeTableFilterComposer,
      $$EstadoRespaldoNubeTableOrderingComposer,
      $$EstadoRespaldoNubeTableAnnotationComposer,
      $$EstadoRespaldoNubeTableCreateCompanionBuilder,
      $$EstadoRespaldoNubeTableUpdateCompanionBuilder,
      (
        EstadoRespaldoNubeData,
        BaseReferences<
          _$AppDatabase,
          $EstadoRespaldoNubeTable,
          EstadoRespaldoNubeData
        >,
      ),
      EstadoRespaldoNubeData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PerfilUsuariaTableTableManager get perfilUsuaria =>
      $$PerfilUsuariaTableTableManager(_db, _db.perfilUsuaria);
  $$PeriodosConfirmadosTableTableManager get periodosConfirmados =>
      $$PeriodosConfirmadosTableTableManager(_db, _db.periodosConfirmados);
  $$RegistrosDiariosTableTableManager get registrosDiarios =>
      $$RegistrosDiariosTableTableManager(_db, _db.registrosDiarios);
  $$FluidosRegistradosTableTableManager get fluidosRegistrados =>
      $$FluidosRegistradosTableTableManager(_db, _db.fluidosRegistrados);
  $$EventosIntimidadTableTableManager get eventosIntimidad =>
      $$EventosIntimidadTableTableManager(_db, _db.eventosIntimidad);
  $$SintomasYAnomaliasTableTableManager get sintomasYAnomalias =>
      $$SintomasYAnomaliasTableTableManager(_db, _db.sintomasYAnomalias);
  $$SeguimientoEmbarazoTableTableManager get seguimientoEmbarazo =>
      $$SeguimientoEmbarazoTableTableManager(_db, _db.seguimientoEmbarazo);
  $$ConfiguracionAnticonceptivoTableTableManager
  get configuracionAnticonceptivo =>
      $$ConfiguracionAnticonceptivoTableTableManager(
        _db,
        _db.configuracionAnticonceptivo,
      );
  $$RecordatoriosProgramadosTableTableManager get recordatoriosProgramados =>
      $$RecordatoriosProgramadosTableTableManager(
        _db,
        _db.recordatoriosProgramados,
      );
  $$EstadoRespaldoNubeTableTableManager get estadoRespaldoNube =>
      $$EstadoRespaldoNubeTableTableManager(_db, _db.estadoRespaldoNube);
}
