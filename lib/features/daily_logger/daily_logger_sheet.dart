import 'dart:async';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../../shared/widgets/incognito_text_field.dart';
import '../cycle_engine/models/cycle_models.dart';

/// Panel rápido deslizable (+) de registro diario en 10 segundos.
/// Presenta bloques visuales con iconos a color, buscador de síntomas, rebote suave y
/// guardado instantáneo en la base local cifrada sin botones repetitivos de confirmación.
class DailyLoggerSheet extends ConsumerStatefulWidget {
  const DailyLoggerSheet({super.key, this.initialDateIso});

  final String? initialDateIso;

  @override
  ConsumerState<DailyLoggerSheet> createState() => _DailyLoggerSheetState();
}

class _DailyLoggerSheetState extends ConsumerState<DailyLoggerSheet> {
  late String _dateIso;
  String _searchQuery = '';
  int _bleedingIntensity = 0;
  bool _isSpotting = false;
  String _bleedingType = 'ninguno';
  String _lhResult = 'ninguno';
  String? _selectedFluid;
  String? _selectedIntimacy;
  String _libido = 'normal';
  bool _hadOrgasm = false;
  bool _painDuringSex = false;
  bool _missedContraceptive = false;
  int _crampIntensity = 0;
  final Set<String> _selectedSymptoms = {};
  final _tempCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String? _savedBadgeText;

  static const _moodOptions = <(String code, String label, IconData icon)>[
    ('tranquila', 'Tranquila', Icons.spa_rounded),
    ('feliz', 'Feliz', Icons.sentiment_satisfied_alt_rounded),
    ('sensible', 'Sensible', Icons.favorite_border_rounded),
    ('irritable', 'Irritable', Icons.bolt_rounded),
    ('ansiosa', 'Ansiosa', Icons.waves_rounded),
    ('triste', 'Triste', Icons.cloud_outlined),
    ('energia', 'Con energía', Icons.wb_sunny_rounded),
    ('cansada', 'Cansada', Icons.bedtime_rounded),
  ];

  static const _physicalOptions = <(String code, String label, IconData icon)>[
    ('colicos', 'Cólicos', Icons.healing_rounded),
    ('dolor_lumbar', 'Dolor lumbar', Icons.accessibility_new_rounded),
    ('migrana', 'Migraña menstrual', Icons.psychology_alt_rounded),
    ('hinchazon', 'Hinchazón', Icons.bubble_chart_rounded),
    ('senos_sensibles', 'Senos sensibles', Icons.favorite_rounded),
    ('acne', 'Acné hormonal', Icons.face_retouching_natural_rounded),
    ('insomnio', 'Insomnio', Icons.nights_stay_rounded),
    ('fatiga', 'Fatiga', Icons.battery_2_bar_rounded),
  ];

  static const _anomalyOptions = <(String code, String label, IconData icon)>[
    ('sangrado_cada_hora', 'Toalla/tampón cada hora', Icons.warning_amber_rounded),
    ('coagulos_grandes', 'Coágulos grandes', Icons.water_drop_rounded),
    ('dolor_unilateral', 'Dolor agudo en un lado', Icons.priority_high_rounded),
    ('dolor_fuera_regla', 'Dolor pélvico fuera de regla', Icons.medical_information_rounded),
    ('dispareunia', 'Dolor profundo al sexo', Icons.report_gmailerrorred_rounded),
    ('sangrado_postcoital', 'Sangrado tras sexo', Icons.emergency_rounded),
    ('fiebre', 'Fiebre', Icons.thermostat_rounded),
    ('ardor_orinar', 'Ardor al orinar', Icons.local_hospital_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _dateIso = widget.initialDateIso ?? LocalDateUtil.todayIso();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadExistingForDate());
  }

  Future<void> _loadExistingForDate() async {
    final db = ref.read(appDatabaseProvider);
    final log = await (db.select(db.registrosDiarios)
          ..where((t) => t.fecha.equals(_dateIso)))
        .getSingleOrNull();
    final fluid = await (db.select(db.fluidosRegistrados)
          ..where((t) => t.fecha.equals(_dateIso))
          ..limit(1))
        .getSingleOrNull();
    final intimacy = await (db.select(db.eventosIntimidad)
          ..where((t) => t.fecha.equals(_dateIso))
          ..limit(1))
        .getSingleOrNull();
    final syms = await (db.select(db.sintomasYAnomalias)
          ..where((t) => t.fecha.equals(_dateIso)))
        .get();

    if (!mounted) return;
    setState(() {
      if (log != null) {
        _bleedingIntensity = log.intensidadSangrado;
        _isSpotting = log.esSpotting;
        _bleedingType = log.tipoSangrado;
        _lhResult = log.testLhResultado;
        if (log.temperaturaBasal != null) {
          _tempCtrl.text = log.temperaturaBasal!.toStringAsFixed(2);
        }
        _notesCtrl.text = log.notasPrivadas;
      }
      _selectedFluid = fluid?.categoriaFluido;
      if (intimacy != null) {
        _selectedIntimacy = intimacy.tipoProteccion;
        _libido = intimacy.nivelLibido;
        _hadOrgasm = intimacy.huboOrgasmo;
        _painDuringSex = intimacy.dolorOSangrado;
        _missedContraceptive = intimacy.olvidoAnticonceptivo;
      }
      for (final s in syms) {
        _selectedSymptoms.add(s.codigoSintoma);
        if (s.codigoSintoma == 'colicos') {
          _crampIntensity = s.intensidad1A10;
        }
      }
    });
  }

  void _flashSaved([String msg = 'Guardado al instante']) {
    HapticFeedback.selectionClick();
    if (!mounted) return;
    setState(() => _savedBadgeText = msg);
  }

  Future<void> _saveBleeding(int intensity) async {
    setState(() {
      _bleedingIntensity = intensity;
      if (intensity == 0) {
        _isSpotting = false;
        _bleedingType = 'ninguno';
      } else if (intensity >= 2) {
        // Flujo medio/abundante siempre es sangrado activo, no manchado
        _isSpotting = false;
        if (_bleedingType == 'ninguno' || _bleedingType == 'rosado_spotting') {
          _bleedingType = 'rojo_brillante';
        }
      } else if (_bleedingType == 'ninguno') {
        _bleedingType = _isSpotting ? 'rosado_spotting' : 'rojo_brillante';
      }
    });

    final periods = ref.read(confirmedPeriodsProvider).valueOrNull ?? const [];
    final hasActivePeriodForDate = periods.any(
      (p) =>
          LocalDateUtil.compare(_dateIso, p.fechaInicio) >= 0 &&
          LocalDateUtil.daysBetween(p.fechaInicio, _dateIso) <= 9 &&
          (p.fechaFin == null || LocalDateUtil.compare(_dateIso, p.fechaFin!) <= 0),
    );

    // Si es flujo ligero (1) y NO está en periodo activo, preguntar si es manchado o Día 1 oficial
    var startOfficial = intensity >= 2 && !_isSpotting;
    if (intensity == 1 && !_isSpotting && !hasActivePeriodForDate && mounted) {
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('¿Manchado leve o Día 1 de periodo?'),
          content: const Text(
            'En ginecología el ciclo nuevo inicia con el primer día de flujo rojo activo. ¿Cómo deseas registrar hoy?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'spotting'),
              child: const Text('Manchado leve'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'day1'),
              child: const Text('Día 1 de periodo'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (choice == 'spotting') {
        setState(() {
          _isSpotting = true;
          _bleedingType = 'rosado_spotting';
        });
        startOfficial = false;
      } else if (choice == 'day1') {
        startOfficial = true;
      } else {
        return;
      }
    }

    final profile = ref.read(userProfileProvider).valueOrNull;
    final goalMode = UserGoalMode.fromDb(profile?.modoObjetivo ?? 'ciclo');
    if (goalMode == UserGoalMode.embarazo) {
      startOfficial = false;
    }

    await ref.read(periodDomainServiceProvider).logDailyBleeding(
          dateIso: _dateIso,
          intensity: _bleedingIntensity,
          isSpotting: _isSpotting,
          bleedingType: _bleedingType,
          startPeriodIfFlow: startOfficial,
        );
    _flashSaved(startOfficial ? 'Periodo actualizado' : 'Sangrado guardado');
  }

  Future<void> _toggleSymptom(String code, String category, {int intensity = 4}) async {
    final db = ref.read(appDatabaseProvider);
    if (_selectedSymptoms.contains(code)) {
      setState(() => _selectedSymptoms.remove(code));
      await (db.delete(db.sintomasYAnomalias)
            ..where((t) => t.fecha.equals(_dateIso) & t.codigoSintoma.equals(code)))
          .go();
    } else {
      setState(() => _selectedSymptoms.add(code));
      await db.into(db.sintomasYAnomalias).insert(
            SintomasYAnomaliasCompanion.insert(
              fecha: _dateIso,
              codigoSintoma: code,
              categoria: category,
              intensidad1A10: Value(intensity),
              requiereSeguimiento: Value(category == 'anomalia' || intensity >= 8),
            ),
          );
    }
    _flashSaved();
  }

  Future<void> _saveCrampSlider(int val) async {
    setState(() {
      _crampIntensity = val;
      if (val > 0) {
        _selectedSymptoms.add('colicos');
      } else {
        _selectedSymptoms.remove('colicos');
      }
    });
    final db = ref.read(appDatabaseProvider);
    await (db.delete(db.sintomasYAnomalias)
          ..where((t) => t.fecha.equals(_dateIso) & t.codigoSintoma.equals('colicos')))
        .go();
    if (val > 0) {
      await db.into(db.sintomasYAnomalias).insert(
            SintomasYAnomaliasCompanion.insert(
              fecha: _dateIso,
              codigoSintoma: 'colicos',
              categoria: 'fisico',
              intensidad1A10: Value(val),
              requiereSeguimiento: Value(val >= 8),
            ),
          );
    }
    _flashSaved('Intensidad de cólicos: $val/10');
  }

  Future<void> _saveIntimacy(String? protection) async {
    final db = ref.read(appDatabaseProvider);
    setState(() => _selectedIntimacy = protection);
    await (db.delete(db.eventosIntimidad)..where((t) => t.fecha.equals(_dateIso))).go();
    if (protection != null) {
      await db.into(db.eventosIntimidad).insert(
            EventosIntimidadCompanion.insert(
              fecha: _dateIso,
              tipoProteccion: protection,
              nivelLibido: Value(_libido),
              huboOrgasmo: Value(_hadOrgasm),
              dolorOSangrado: Value(_painDuringSex),
              olvidoAnticonceptivo: Value(_missedContraceptive),
            ),
          );
    }
    _flashSaved('Intimidad guardada');
  }

  Future<void> _saveFluid(String category) async {
    final db = ref.read(appDatabaseProvider);
    setState(() => _selectedFluid = _selectedFluid == category ? null : category);
    await (db.delete(db.fluidosRegistrados)..where((t) => t.fecha.equals(_dateIso))).go();
    if (_selectedFluid != null) {
      await db.into(db.fluidosRegistrados).insert(
            FluidosRegistradosCompanion.insert(
              fecha: _dateIso,
              categoriaFluido: _selectedFluid!,
              olorInusual: Value(_selectedFluid == 'anomalo'),
            ),
          );
    }
    _flashSaved('Flujo cervical guardado');
  }

  Timer? _bioSaveDebounce;

  void _scheduleBioAndNotesSave() {
    _bioSaveDebounce?.cancel();
    _bioSaveDebounce = Timer(const Duration(milliseconds: 450), () {
      if (mounted) {
        _saveBioAndNotes();
      }
    });
  }

  Future<void> _saveBioAndNotes() async {
    final db = ref.read(appDatabaseProvider);
    final rawTemp = double.tryParse(_tempCtrl.text.replaceAll(',', '.').trim());
    // Solo persistir temperatura basal dentro de rango fisiológico válido (34.5 °C - 41.0 °C)
    final temp = (rawTemp != null && rawTemp >= 34.5 && rawTemp <= 41.0) ? rawTemp : null;
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await db.into(db.registrosDiarios).insertOnConflictUpdate(
          RegistrosDiariosCompanion(
            fecha: Value(_dateIso),
            intensidadSangrado: Value(_bleedingIntensity),
            esSpotting: Value(_isSpotting),
            tipoSangrado: Value(_bleedingType),
            temperaturaBasal: Value(temp),
            testLhResultado: Value(_lhResult),
            notasPrivadas: Value(_notesCtrl.text.trim()),
            actualizadoEn: Value(nowUtc),
          ),
        );
    _flashSaved('Notas y señales guardadas');
  }

  @override
  void dispose() {
    _bioSaveDebounce?.cancel();
    _tempCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final goalMode = UserGoalMode.fromDb(profile?.modoObjetivo ?? 'ciclo');
    final theme = Theme.of(context);
    final q = _searchQuery.toLowerCase().trim();

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Registro rápido · ${LocalDateUtil.formatShortEs(_dateIso)}',
                            style: theme.textTheme.titleLarge,
                          ),
                          if (_savedBadgeText != null)
                            Text(
                              _savedBadgeText!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: LuaColors.fertile.accessibleText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: IncognitoTextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Buscar síntoma, cólicos, flujo, anomalía...',
                    isDense: true,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  children: [
                    if (q.isEmpty || 'sangrado periodo flujo manchado'.contains(q)) ...[
                      Text('Flujo menstrual y manchado', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _bounceChip(
                            label: 'Sin sangrado',
                            icon: Icons.block_rounded,
                            selected: _bleedingIntensity == 0,
                            color: LuaColors.calmFollicular.accessibleText,
                            onTap: () => _saveBleeding(0),
                          ),
                          _bounceChip(
                            label: 'Ligero',
                            icon: Icons.water_drop_outlined,
                            selected: _bleedingIntensity == 1,
                            color: LuaColors.menstrual.accessibleText,
                            onTap: () => _saveBleeding(1),
                          ),
                          _bounceChip(
                            label: 'Medio',
                            icon: Icons.water_drop_rounded,
                            selected: _bleedingIntensity == 2,
                            color: LuaColors.menstrual.accessibleText,
                            onTap: () => _saveBleeding(2),
                          ),
                          _bounceChip(
                            label: 'Abundante',
                            icon: Icons.opacity_rounded,
                            selected: _bleedingIntensity == 3,
                            color: LuaColors.menstrual.accessibleText,
                            onTap: () => _saveBleeding(3),
                          ),
                          _bounceChip(
                            label: 'Muy abundante',
                            icon: Icons.waves_rounded,
                            selected: _bleedingIntensity == 4,
                            color: LuaColors.menstrual.accessibleText,
                            onTap: () => _saveBleeding(4),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (q.isEmpty || 'intimidad sexo proteccion condon libido'.contains(q)) ...[
                      Text('Intimidad y protección', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (goalMode.inheritsContraceptiveProtection)
                            _bounceChip(
                              label: 'Protección del perfil',
                              icon: Icons.verified_user_rounded,
                              selected: _selectedIntimacy == 'heredada_perfil',
                              color: LuaColors.fertile.accessibleText,
                              onTap: () => _saveIntimacy(
                                _selectedIntimacy == 'heredada_perfil'
                                    ? null
                                    : 'heredada_perfil',
                              ),
                            ),
                          _bounceChip(
                            label: 'Con barrera (condón)',
                            icon: Icons.shield_rounded,
                            selected: _selectedIntimacy == 'barrera',
                            color: LuaColors.fertile.accessibleText,
                            onTap: () => _saveIntimacy(
                              _selectedIntimacy == 'barrera' ? null : 'barrera',
                            ),
                          ),
                          _bounceChip(
                            label: 'Sin protección',
                            icon: Icons.favorite_rounded,
                            selected: _selectedIntimacy == 'sin_proteccion',
                            color: LuaColors.menstrual.accessibleText,
                            onTap: () => _saveIntimacy(
                              _selectedIntimacy == 'sin_proteccion'
                                  ? null
                                  : 'sin_proteccion',
                            ),
                          ),
                          _bounceChip(
                            label: 'Coito interrumpido',
                            icon: Icons.info_outline_rounded,
                            selected: _selectedIntimacy == 'coito_interrumpido',
                            color: LuaColors.pregnancyPostpartum.accessibleText,
                            onTap: () => _saveIntimacy(
                              _selectedIntimacy == 'coito_interrumpido'
                                  ? null
                                  : 'coito_interrumpido',
                            ),
                          ),
                        ],
                      ),
                      if (_selectedIntimacy != null ||
                          goalMode.isHormonalSuppressed) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            FilterChip(
                              label: const Text('Orgasmo'),
                              selected: _hadOrgasm,
                              onSelected: (v) {
                                setState(() => _hadOrgasm = v);
                                if (_selectedIntimacy != null) {
                                  _saveIntimacy(_selectedIntimacy);
                                }
                              },
                            ),
                            FilterChip(
                              label: const Text('Sequedad o dolor'),
                              selected: _painDuringSex,
                              onSelected: (v) {
                                setState(() => _painDuringSex = v);
                                if (_selectedIntimacy != null) {
                                  _saveIntimacy(_selectedIntimacy);
                                }
                              },
                            ),
                            if (goalMode.isHormonalSuppressed)
                              FilterChip(
                                label: const Text('Olvido de toma'),
                                selected: _missedContraceptive,
                                onSelected: (v) {
                                  setState(() => _missedContraceptive = v);
                                  _saveIntimacy(_selectedIntimacy ?? 'heredada_perfil');
                                },
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 18),
                    ],
                    if (q.isEmpty || 'flujo moco cervical clara huevo'.contains(q)) ...[
                      Text('Flujo cervical', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final item in const [
                            ('seco', 'Seco'),
                            ('pegajoso', 'Pegajoso'),
                            ('cremoso', 'Cremoso'),
                            ('acuoso', 'Acuoso'),
                            ('clara_huevo', 'Clara de huevo'),
                            ('anomalo', 'Inusual / picazón'),
                          ])
                            _bounceChip(
                              label: item.$2,
                              icon: item.$1 == 'clara_huevo' || item.$1 == 'acuoso'
                                  ? Icons.auto_awesome_rounded
                                  : (item.$1 == 'anomalo'
                                      ? Icons.warning_amber_rounded
                                      : Icons.water_drop_outlined),
                              selected: _selectedFluid == item.$1,
                              color: item.$1 == 'anomalo'
                                  ? LuaColors.warningAmber
                                  : LuaColors.fertile.accessibleText,
                              onTap: () => _saveFluid(item.$1),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                    ],
                    Text('Estado de ánimo', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final m in _moodOptions.where(
                          (e) => q.isEmpty || e.$2.toLowerCase().contains(q),
                        ))
                          _bounceChip(
                            label: m.$2,
                            icon: m.$3,
                            selected: _selectedSymptoms.contains(m.$1),
                            color: LuaColors.ovulation.accessibleText,
                            onTap: () => _toggleSymptom(m.$1, 'emocional'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text('Síntomas físicos y escala de cólicos',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Text('Cólicos (0–10):'),
                        Expanded(
                          child: Slider(
                            value: _crampIntensity.toDouble(),
                            min: 0,
                            max: 10,
                            divisions: 10,
                            label: '$_crampIntensity',
                            onChanged: (v) => setState(() => _crampIntensity = v.round()),
                            onChangeEnd: (v) => _saveCrampSlider(v.round()),
                          ),
                        ),
                        Text('$_crampIntensity/10',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final p in _physicalOptions.where(
                          (e) => q.isEmpty || e.$2.toLowerCase().contains(q),
                        ))
                          _bounceChip(
                            label: p.$2,
                            icon: p.$3,
                            selected: _selectedSymptoms.contains(p.$1),
                            color: LuaColors.calmFollicular.accessibleText,
                            onTap: () => _toggleSymptom(p.$1, 'fisico'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text('Anomalías y señales de salud',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in _anomalyOptions.where(
                          (e) => q.isEmpty || e.$2.toLowerCase().contains(q),
                        ))
                          _bounceChip(
                            label: a.$2,
                            icon: a.$3,
                            selected: _selectedSymptoms.contains(a.$1),
                            color: LuaColors.menstrual.accessibleText,
                            onTap: () => _toggleSymptom(a.$1, 'anomalia', intensity: 8),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text('Señales biológicas (TB y prueba LH)',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: IncognitoTextField(
                            controller: _tempCtrl,
                            keyboardType:
                                const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Temp. basal (°C)',
                              hintText: '36.45',
                            ),
                            onChanged: (_) => _scheduleBioAndNotesSave(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: const ['ninguno', 'negativo', 'positivo', 'pico']
                                    .contains(_lhResult)
                                ? _lhResult
                                : 'ninguno',
                            decoration: const InputDecoration(labelText: 'Test ovulación LH'),
                            items: const [
                              DropdownMenuItem(value: 'ninguno', child: Text('Sin prueba')),
                              DropdownMenuItem(value: 'negativo', child: Text('Negativo')),
                              DropdownMenuItem(value: 'positivo', child: Text('Positivo')),
                              DropdownMenuItem(value: 'pico', child: Text('Pico LH')),
                            ],
                            onChanged: (v) {
                              setState(() => _lhResult = v ?? 'ninguno');
                              _saveBioAndNotes();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    IncognitoTextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notas privadas (teclado incógnito activo)',
                        hintText: 'Anota cualquier detalle de hoy...',
                      ),
                      onChanged: (_) => _scheduleBioAndNotesSave(),
                    ),
                    SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 16),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _bounceChip({
    required String label,
    required IconData icon,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AnimatedScale(
      scale: selected ? 1.04 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      child: FilterChip(
        avatar: Icon(icon, size: 17, color: selected ? Colors.white : color),
        label: Text(label),
        selected: selected,
        selectedColor: color,
        labelStyle: TextStyle(
          color: selected ? Colors.white : null,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
        checkmarkColor: Colors.white,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
