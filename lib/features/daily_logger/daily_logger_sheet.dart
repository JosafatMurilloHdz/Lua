import 'dart:async';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_bottom_sheet_frame.dart';
import '../../core/ui/lua_button.dart';
import '../../core/ui/lua_empty_state.dart';
import '../../core/ui/lua_status_pill.dart';
import '../../core/ui/lua_text_field.dart';
import '../../shared/widgets/incognito_text_field.dart';
import '../cycle_engine/models/cycle_models.dart';
import '../health_alerts/gynecological_pdf_service.dart';

/// Panel rápido deslizable (+) de registro diario en 10 segundos.
/// Presenta bloques visuales con iconos a color, buscador de síntomas, rebote suave y
/// guardado instantáneo en la base local cifrada sin botones repetitivos de confirmación.
class DailyLoggerSheet extends ConsumerStatefulWidget {
  const DailyLoggerSheet({super.key, this.initialDateIso});

  final String? initialDateIso;

  @override
  ConsumerState<DailyLoggerSheet> createState() => _DailyLoggerSheetState();
}

/// Fases del guardado del registro rápido (máquina de estados de confianza).
enum _SavePhase { oscioso, guardando, guardado, error }

class _DailyLoggerSheetState extends ConsumerState<DailyLoggerSheet> {
  late final AppDatabase _db;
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

  /// Estado de la máquina de guardado y de la carga inicial del registro.
  _SavePhase _savePhase = _SavePhase.oscioso;
  bool _loadingExisting = true;
  Timer? _badgeResetTimer;
  int _undoToken = 0;
  String? _undoMessage;
  VoidCallback? _undoAction;
  Timer? _undoTimer;

  /// Intensidad y categoría por síntoma seleccionado (para persistir la
  /// intensidad de cada síntoma, no solo cólicos: UI-010).
  final Map<String, int> _symptomIntensity = {};
  final Map<String, String> _symptomCategory = {};

  /// Última intensidad PERSISTIDA por síntoma (la que está en la base): es la
  /// referencia real para revertir errores y ofrecer deshacer — el valor en
  /// vivo cambia durante el arrastre del slider antes de onChangeEnd.
  final Map<String, int> _persistedSymptomIntensity = {};

  /// Sección "Avanzado" colapsada por defecto (UI-008).
  bool _advancedExpanded = false;

  /// Error inline de temperatura basal (UI-006).
  String? _tempErrorText;

  /// Estado PERSISTIDO del flag "olvido de toma": permite detectar la
  /// transición false→true y no repetir el diálogo de anticoncepción de
  /// emergencia en cada actualización de banderas.
  bool _wasMissedContraceptive = false;

  /// Controlador del buscador: permite limpiar el texto visible, no solo el
  /// estado interno de búsqueda.
  final _searchCtrl = TextEditingController();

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

  /// Explicación prudente por anomalía (sin diagnósticos ni alarmismo) y si
  /// amerita atención pronta. Se muestra al registrar la señal, no solo el
  /// "Guardado al instante" (PLAN_MAESTRO_LUA §5: señalar, no diagnosticar).
  static const _anomalyGuidance = <String, (bool priority, String text)>{
    'sangrado_cada_hora': (
      true,
      'Saturar una toalla o tampón cada hora durante varias horas seguidas es '
          'una señal de atención médica pronta, especialmente si aparece con '
          'mareo, debilidad o palidez.',
    ),
    'coagulos_grandes': (
      false,
      'Coágulos grandes (del tamaño de una moneda o más) de forma repetida '
          'pueden reflejar un flujo más abundante de lo habitual; vale la pena '
          'comentarlo en tu próxima consulta.',
    ),
    'dolor_unilateral': (
      true,
      'El dolor agudo y súbito en un solo lado del bajo vientre amerita '
          'valoración médica pronta para descartar urgencias como torsión '
          'ovárica.',
    ),
    'dolor_fuera_regla': (
      false,
      'El dolor pélvico fuera del periodo, sobre todo si se repite, merece '
          'valoración ginecológica; tener la fecha registrada ayuda a detectar '
          'patrones.',
    ),
    'dispareunia': (
      false,
      'El dolor profundo durante las relaciones no debe normalizarse; '
          'comentarlo en consulta ayuda a investigar causas tratables.',
    ),
    'sangrado_postcoital': (
      false,
      'El sangrado después de las relaciones suele relacionarse con causas '
          'benignas del cérvix, pero amerita valoración para descartar '
          'infecciones.',
    ),
    'fiebre': (
      true,
      'La fiebre acompañada de dolor pélvico o flujo alterado puede indicar '
          'una infección que requiere valoración médica pronta.',
    ),
    'ardor_orinar': (
      false,
      'El ardor al orinar suele señalar una infección urinaria; se confirma '
          'con un análisis sencillo y tiene tratamiento directo.',
    ),
  };

  static const _unusualFluidGuidance = (
    false,
    'El flujo con olor desagradable, picazón o irritación suele señalar una '
        'infección vaginal; se confirma con una valoración sencilla y tiene '
        'tratamiento directo. La señal quedó registrada para tu consulta.',
  );

  // ── Búsqueda plegada (sin acentos) y sinónimos (UI-007, PLAN.md §5.4) ────
  /// Plegado diacrítico: la búsqueda encuentra "colicos", "cólicos" y "COLICOS".
  static String _fold(String s) => s
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u')
      .replaceAll('ñ', 'n');

  /// Palabras clave por sección, ya plegadas (incluyen sinónimos del plan:
  /// "regla"→sangrado, "dolor"→cólicos/lumbar/pélvico, "sensibilidad"→senos,
  /// "flujo"→cervical).
  static const _kSangrado =
      'sangrado periodo menstruacion regla flujo manchado hemorragia';
  static const _kSintomas =
      'sintomas fisicos colicos dolor lumbar pelvico migrana hinchazon '
      'senos sensibilidad sensibles acne hormonal insomnio fatiga energia '
      'anomalias salud senales alerta toalla tampon coagulos fiebre ardor orinar';

  static const _kAnimo = 'animo emociones humor emocional sensible';
  static const _kIntimidad =
      'intimidad sexo relaciones proteccion condon coito libido orgasmo';
  static const _kAvanzado =
      'avanzado temperatura basal tb prueba test lh ovulacion notas privadas '
      'cervical moco secrecion seco pegajoso cremoso acuoso clara huevo inusual '
      'picazon';

  @override
  void initState() {
    super.initState();
    // Referencia estable a la base: permite persistir pendientes en dispose
    // sin depender de `ref` cuando el widget ya se está desmontando.
    _db = ref.read(appDatabaseProvider);
    _dateIso = widget.initialDateIso ?? LocalDateUtil.todayIso();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadExistingForDate());
  }

  Future<void> _loadExistingForDate() async {
    final log = await (_db.select(_db.registrosDiarios)
          ..where((t) => t.fecha.equals(_dateIso)))
        .getSingleOrNull();
    final fluid = await (_db.select(_db.fluidosRegistrados)
          ..where((t) => t.fecha.equals(_dateIso))
          ..limit(1))
        .getSingleOrNull();
    final intimacy = await (_db.select(_db.eventosIntimidad)
          ..where((t) => t.fecha.equals(_dateIso))
          ..limit(1))
        .getSingleOrNull();
    final syms = await (_db.select(_db.sintomasYAnomalias)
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
        _wasMissedContraceptive = intimacy.olvidoAnticonceptivo;
      }
      for (final s in syms) {
        _selectedSymptoms.add(s.codigoSintoma);
        _symptomIntensity[s.codigoSintoma] = s.intensidad1A10;
        _persistedSymptomIntensity[s.codigoSintoma] = s.intensidad1A10;
        _symptomCategory[s.codigoSintoma] = s.categoria;
        if (s.codigoSintoma == 'colicos') {
          _crampIntensity = s.intensidad1A10;
        }
      }
      // La carga terminó: se desbloquean los controles del registro.
      _loadingExisting = false;
    });
  }

  /// Confirma un guardado con háptica, badge visible y regreso a `oscioso`.
  void _flashSaved([String msg = 'Guardado al instante']) {
    HapticFeedback.selectionClick();
    if (!mounted) return;
    setState(() {
      _savePhase = _SavePhase.guardado;
      _savedBadgeText = msg;
    });
    _scheduleBadgeReset();
  }

  /// Devuelve el badge a `oscioso` tras unos segundos sin actividad.
  void _scheduleBadgeReset() {
    _badgeResetTimer?.cancel();
    _badgeResetTimer = Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      setState(() {
        _savedBadgeText = null;
        if (_savePhase == _SavePhase.guardado || _savePhase == _SavePhase.error) {
          _savePhase = _SavePhase.oscioso;
        }
      });
    });
  }

  /// Ejecuta una escritura con la máquina de estados: `guardando` durante la
  /// operación, `guardado` con badge al éxito y `error` si falla (la llamada
  /// decide cómo revertir el estado optimista con el `false` devuelto).
  Future<bool> _runSave(
    Future<void> Function() write, {
    String successMsg = 'Guardado al instante',
  }) async {
    if (mounted) setState(() => _savePhase = _SavePhase.guardando);
    try {
      await write();
      _flashSaved(successMsg);
      return true;
    } catch (_) {
      if (mounted) {
        setState(() {
          _savePhase = _SavePhase.error;
          _savedBadgeText = 'No se pudo guardar · tus datos siguen aquí';
        });
        _scheduleBadgeReset();
      }
      return false;
    }
  }

  /// Ofrece deshacer una eliminación o reemplazo dentro del propio sheet
  /// (visible por encima del modal, nunca oculto detrás de un SnackBar).
  void _offerUndo({required String message, required VoidCallback onUndo}) {
    if (!mounted) return;
    _undoToken++;
    final token = _undoToken;
    _undoTimer?.cancel();
    setState(() {
      _undoMessage = message;
      _undoAction = () {
        _undoTimer?.cancel();
        if (mounted) {
          setState(() {
            _undoMessage = null;
            _undoAction = null;
          });
        }
        if (token == _undoToken) onUndo();
      };
    });
    _undoTimer = Timer(const Duration(milliseconds: 4500), () {
      if (!mounted || token != _undoToken) return;
      setState(() {
        _undoMessage = null;
        _undoAction = null;
      });
    });
  }

  String _labelForSymptomCode(String code) {
    for (final o in [..._moodOptions, ..._physicalOptions, ..._anomalyOptions]) {
      if (o.$1 == code) return o.$2;
    }
    return code;
  }

  /// Retroalimentación inmediata al registrar una anomalía o flujo inusual:
  /// nivel de atención, explicación sin diagnóstico y acciones ("Entendido" /
  /// "Preparar informe"), en lugar de limitarse a "Guardado al instante".
  Future<void> _showImmediateHealthFeedback({
    required (bool, String) guidance,
    String? title,
  }) async {
    if (!mounted) return;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final bright = Theme.of(ctx).brightness;
        final iconColor = guidance.$1
            ? LuaTokens.semanticCriticalOf(bright).on
            : LuaTokens.semanticWarningOf(bright).on;
        return AlertDialog(
          scrollable: true,
          shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
          icon: Icon(
            guidance.$1
                ? Icons.local_hospital_rounded
                : Icons.medical_information_rounded,
            color: iconColor,
          ),
          title: Text(
            title ?? (guidance.$1 ? 'Señal de atención pronta' : 'Señal registrada'),
          ),
          content: Text(guidance.$2),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'report'),
              child: const Text('Preparar informe'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'ok'),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
    if (action != 'report' || !mounted) return;
    try {
      await GynecologicalPdfService(
        biometricLockService: ref.read(biometricLockServiceProvider),
      ).exportAndShareFromDatabase(
        db: _db,
        analysis: ref.read(cycleAnalysisProvider),
        monthsRange: 6,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo generar o compartir el informe PDF. Intenta de nuevo.'),
          ),
        );
      }
    }
  }

  /// Información de anticoncepción de emergencia dentro del propio sheet cuando
  /// se registra intimidad sin protección en ventana fértil u olvido de método
  /// (UI-013). Solo si sigue siendo temporalmente relevante (≤ 5 días) y no
  /// busca embarazo/embarazo/posparto/DIU de cobre. Mismo tono prudente que
  /// `_evaluateEmergencyContraception` del motor, evaluado sin depender del
  /// stream de intimidad para evitar carreras justo después del insert.
  Future<void> _maybeShowEmergencyContraceptionInfo(String? protection) async {
    if (!mounted) return;
    final analysis = ref.read(cycleAnalysisProvider);
    final todayIso = analysis.todayStatus.dateIso;
    // Nada de información tardía ni para fechas futuras.
    if (LocalDateUtil.compare(_dateIso, todayIso) > 0) return;
    if (LocalDateUtil.daysBetween(_dateIso, todayIso).abs() > 5) return;

    final goalMode = UserGoalMode.fromDb(
      ref.read(userProfileProvider).valueOrNull?.modoObjetivo ?? 'ciclo',
    );
    if (goalMode == UserGoalMode.fertilidad ||
        goalMode == UserGoalMode.embarazo ||
        goalMode == UserGoalMode.posparto ||
        goalMode == UserGoalMode.diuCobre) {
      return;
    }

    if (_missedContraceptive) {
      await _showImmediateHealthFeedback(
        title: 'Anticoncepción de emergencia',
        guidance: (
          false,
          'Registraste un olvido de tu método anticonceptivo. Si te preocupa un '
              'embarazo no planeado, consulta en farmacia o con tu médico sobre '
              'las ventanas habituales de anticoncepción de emergencia '
              '(habitualmente hasta 72 h o 120 h según el método).',
        ),
      );
      return;
    }

    final unprotected =
        protection == 'sin_proteccion' || protection == 'coito_interrumpido';
    if (!unprotected || goalMode.isHormonalSuppressed) return;

    String? reason;
    if (analysis.postHormonalCalibrationActive) {
      reason =
          'Registraste intimidad sin barrera durante tu calibración post-hormonal, '
          'cuando la ovulación puede ocurrir en cualquier momento. Si no buscas '
          'embarazo, consulta con un profesional de la salud o en farmacia sobre '
          'opciones de anticoncepción de emergencia.';
    } else {
      for (final w in analysis.projectedCycles) {
        if (w.fertileStartIso != null &&
            w.fertileEndIso != null &&
            LocalDateUtil.isBetweenInclusive(
              _dateIso,
              w.fertileStartIso!,
              w.fertileEndIso!,
            )) {
          reason =
              'Registraste intimidad sin barrera dentro de tu ventana fértil '
              'estimada. Si no buscas embarazo, puedes consultar con un '
              'profesional de la salud o en farmacia sobre opciones de '
              'anticoncepción de emergencia dentro de los primeros días.';
          break;
        }
      }
    }
    if (reason != null) {
      await _showImmediateHealthFeedback(
        title: 'Anticoncepción de emergencia',
        guidance: (false, reason),
      );
    }
  }

  Future<void> _saveBleeding(int intensity) async {
    // Estado previo capturado para revertir si la usuaria cancela el diálogo
    // de manchado o si la escritura falla (UI-003).
    final prevIntensity = _bleedingIntensity;
    final prevSpotting = _isSpotting;
    final prevType = _bleedingType;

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
        // Diálogo cancelado: la selección visual vuelve a su valor previo.
        setState(() {
          _bleedingIntensity = prevIntensity;
          _isSpotting = prevSpotting;
          _bleedingType = prevType;
        });
        return;
      }
    }

    final profile = ref.read(userProfileProvider).valueOrNull;
    final goalMode = UserGoalMode.fromDb(profile?.modoObjetivo ?? 'ciclo');
    if (goalMode == UserGoalMode.embarazo) {
      startOfficial = false;
    }

    final ok = await _runSave(
      () => ref.read(periodDomainServiceProvider).logDailyBleeding(
            dateIso: _dateIso,
            intensity: _bleedingIntensity,
            isSpotting: _isSpotting,
            bleedingType: _bleedingType,
            startPeriodIfFlow: startOfficial,
          ),
      successMsg: startOfficial ? 'Periodo actualizado' : 'Sangrado guardado',
    );
    if (!ok && mounted) {
      // Escritura fallida: revierte el cambio optimista para no mostrar un
      // estado distinto del que realmente quedó en la base.
      setState(() {
        _bleedingIntensity = prevIntensity;
        _isSpotting = prevSpotting;
        _bleedingType = prevType;
      });
    }
  }

  Future<void> _toggleSymptom(
    String code,
    String category, {
    int intensity = 4,
    bool showHealthFeedback = true,
  }) async {
    final wasSelected = _selectedSymptoms.contains(code);

    if (wasSelected) {
      // Captura la fila antes de borrarla para deshacer con su intensidad real.
      final existing = await (_db.select(_db.sintomasYAnomalias)
            ..where((t) => t.fecha.equals(_dateIso) & t.codigoSintoma.equals(code)))
          .getSingleOrNull();
      final removedIntensity = existing?.intensidad1A10 ?? intensity;
      final removedCategory = existing?.categoria ?? category;
      if (!mounted) return;
      setState(() {
        _selectedSymptoms.remove(code);
        // El chip de cólicos y el slider permanecen sincronizados (bug de
        // desincronía): quitar el chip pone la escala en 0.
        if (code == 'colicos') {
          _crampIntensity = 0;
          _symptomIntensity.remove('colicos');
        }
      });
      final ok = await _runSave(
        () async {
          await (_db.delete(_db.sintomasYAnomalias)
                ..where((t) => t.fecha.equals(_dateIso) & t.codigoSintoma.equals(code)))
              .go();
        },
        successMsg: 'Síntoma eliminado',
      );
      if (!ok) {
        if (mounted) {
          setState(() {
            _selectedSymptoms.add(code);
            if (code == 'colicos') {
              _crampIntensity = removedIntensity;
              _symptomIntensity['colicos'] = removedIntensity;
            }
          });
        }
        return;
      }
      _persistedSymptomIntensity.remove(code);
      _offerUndo(
        message: 'Se eliminó “${_labelForSymptomCode(code)}”',
        onUndo: () => _toggleSymptom(
          code,
          removedCategory,
          intensity: removedIntensity,
          // Deshacer restaura el dato; no repite la retroalimentación de salud.
          showHealthFeedback: false,
        ),
      );
    } else {
      setState(() {
        _selectedSymptoms.add(code);
        // Registra categoría e intensidad por síntoma (UI-010): permite ajustar
        // la intensidad de cada síntoma seleccionado después del toque.
        _symptomCategory[code] = category;
        _symptomIntensity[code] = intensity;
        // El chip de cólicos y el slider permanecen sincronizados.
        if (code == 'colicos') {
          _crampIntensity = intensity;
        }
      });
      final ok = await _runSave(
        () async {
          await _db.into(_db.sintomasYAnomalias).insert(
                SintomasYAnomaliasCompanion.insert(
                  fecha: _dateIso,
                  codigoSintoma: code,
                  categoria: category,
                  intensidad1A10: Value(intensity),
                  requiereSeguimiento:
                      Value(category == 'anomalia' || intensity >= 8),
                ),
              );
        },
        successMsg: 'Guardado al instante',
      );
      if (!ok) {
        if (mounted) {
          setState(() {
            _selectedSymptoms.remove(code);
            if (code == 'colicos') {
              _crampIntensity = 0;
              _symptomIntensity.remove('colicos');
            }
          });
        }
        return;
      }
      _persistedSymptomIntensity[code] = intensity;
      // Ninguna anomalía se guarda sin retroalimentación de salud (UI-012).
      if (showHealthFeedback && category == 'anomalia') {
        final guidance = _anomalyGuidance[code];
        if (guidance != null) {
          await _showImmediateHealthFeedback(guidance: guidance);
        }
      }
    }
  }

  Future<void> _saveCrampSlider(int val) async {
    // Valor previo REAL: lo persistido en la base, no el estado en vivo que
    // ya cambió durante el arrastre (bug de reversión/deshacer).
    final prevVal = _persistedSymptomIntensity['colicos'] ?? 0;
    setState(() {
      _crampIntensity = val;
      if (val > 0) {
        _selectedSymptoms.add('colicos');
        _symptomIntensity['colicos'] = val;
      } else {
        _selectedSymptoms.remove('colicos');
        _symptomIntensity.remove('colicos');
      }
    });
    final ok = await _runSave(
      () async {
        await (_db.delete(_db.sintomasYAnomalias)
              ..where(
                  (t) => t.fecha.equals(_dateIso) & t.codigoSintoma.equals('colicos')))
            .go();
        if (val > 0) {
          await _db.into(_db.sintomasYAnomalias).insert(
                SintomasYAnomaliasCompanion.insert(
                  fecha: _dateIso,
                  codigoSintoma: 'colicos',
                  categoria: 'fisico',
                  intensidad1A10: Value(val),
                  requiereSeguimiento: Value(val >= 8),
                ),
              );
        }
      },
      successMsg: 'Intensidad de cólicos: $val/10',
    );
    if (!ok) {
      if (mounted) {
        setState(() {
          _crampIntensity = prevVal;
          if (prevVal > 0) {
            _selectedSymptoms.add('colicos');
            _symptomIntensity['colicos'] = prevVal;
          } else {
            _selectedSymptoms.remove('colicos');
            _symptomIntensity.remove('colicos');
          }
        });
      }
      return;
    }
    _persistedSymptomIntensity['colicos'] = val;
    if (prevVal > 0 && val == 0) {
      // Bajar la escala a 0 elimina el síntoma: se ofrece deshacer.
      _offerUndo(
        message: 'Cólicos eliminados',
        onUndo: () => _saveCrampSlider(prevVal),
      );
    }
  }

  /// Intensidad de cualquier síntoma seleccionado (UI-010): persiste la escala
  /// 0–10 del síntoma sin borrar su categoría. 0 lo elimina, con deshacer.
  Future<void> _saveSymptomIntensity(String code, int val) async {
    // Valor previo REAL: lo persistido, no el estado en vivo del arrastre.
    final prevVal = _persistedSymptomIntensity[code] ?? 4;
    setState(() {
      _symptomIntensity[code] = val;
      if (val > 0) {
        _selectedSymptoms.add(code);
      } else {
        _selectedSymptoms.remove(code);
      }
    });
    final category = _symptomCategory[code] ?? 'fisico';
    final ok = await _runSave(
      () async {
        await (_db.delete(_db.sintomasYAnomalias)
              ..where((t) => t.fecha.equals(_dateIso) & t.codigoSintoma.equals(code)))
            .go();
        if (val > 0) {
          await _db.into(_db.sintomasYAnomalias).insert(
                SintomasYAnomaliasCompanion.insert(
                  fecha: _dateIso,
                  codigoSintoma: code,
                  categoria: category,
                  intensidad1A10: Value(val),
                  requiereSeguimiento:
                      Value(category == 'anomalia' || val >= 8),
                ),
              );
        }
      },
      successMsg: 'Intensidad: $val/10',
    );
    if (!ok) {
      if (mounted) {
        setState(() {
          _symptomIntensity[code] = prevVal;
          if (prevVal > 0) {
            _selectedSymptoms.add(code);
          } else {
            _selectedSymptoms.remove(code);
          }
        });
      }
      return;
    }
    _persistedSymptomIntensity[code] = val;
    if (prevVal > 0 && val == 0) {
      _offerUndo(
        message: 'Intensidad en 0: síntoma eliminado',
        onUndo: () => _saveSymptomIntensity(code, prevVal),
      );
    }
  }

  Future<void> _saveIntimacy(
    String? protection, {
    String? prevLibido,
    bool? prevOrgasm,
    bool? prevPain,
    bool? prevMissed,
  }) async {
    final prevProtection = _selectedIntimacy;
    final rollbackLibido = prevLibido ?? _libido;
    final rollbackOrgasm = prevOrgasm ?? _hadOrgasm;
    final rollbackPain = prevPain ?? _painDuringSex;
    final rollbackMissed = prevMissed ?? _missedContraceptive;
    setState(() => _selectedIntimacy = protection);
    final ok = await _runSave(
      () async {
        await (_db.delete(_db.eventosIntimidad)
              ..where((t) => t.fecha.equals(_dateIso)))
            .go();
        if (protection != null) {
          await _db.into(_db.eventosIntimidad).insert(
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
      },
      successMsg: 'Intimidad guardada',
    );
    if (!ok) {
      if (mounted) {
        setState(() {
          _selectedIntimacy = prevProtection;
          _libido = rollbackLibido;
          _hadOrgasm = rollbackOrgasm;
          _painDuringSex = rollbackPain;
          _missedContraceptive = rollbackMissed;
        });
      }
      return;
    }
    // Transición del olvido capturada ANTES de actualizar el flag persistido:
    // el diálogo de emergencia no se repite en cada cambio de libido/orgasmo.
    final missedJustActivated =
        _missedContraceptive && !_wasMissedContraceptive;
    _wasMissedContraceptive = _missedContraceptive;
    if (prevProtection != null && protection != prevProtection) {
      // Se reemplazó o eliminó una protección existente: se ofrece deshacer.
      // (Las actualizaciones de banderas con la misma protección no son
      // destructivas y no muestran deshacer.)
      _offerUndo(
        message: protection == null
            ? 'Registro de intimidad eliminado'
            : 'Protección actualizada',
        onUndo: () => _saveIntimacy(prevProtection),
      );
    }
    // Anticoncepción de emergencia dentro del sheet cuando procede (UI-013):
    // solo al cambiar la protección o cuando el olvido pasa de false a true.
    final protectionChanged = protection != prevProtection;
    if (protectionChanged || missedJustActivated) {
      await _maybeShowEmergencyContraceptionInfo(protection);
    }
  }

  Future<void> _saveFluid(String category, {bool showHealthFeedback = true}) async {
    final prevFluid = _selectedFluid;
    final newFluid = _selectedFluid == category ? null : category;
    if (newFluid == prevFluid) return;
    setState(() => _selectedFluid = newFluid);
    final ok = await _runSave(
      () async {
        await (_db.delete(_db.fluidosRegistrados)
              ..where((t) => t.fecha.equals(_dateIso)))
            .go();
        if (newFluid != null) {
          await _db.into(_db.fluidosRegistrados).insert(
                FluidosRegistradosCompanion.insert(
                  fecha: _dateIso,
                  categoriaFluido: newFluid,
                  olorInusual: Value(newFluid == 'anomalo'),
                ),
              );
        }
      },
      successMsg: 'Flujo cervical guardado',
    );
    if (!ok) {
      if (mounted) setState(() => _selectedFluid = prevFluid);
      return;
    }
    if (prevFluid != null) {
      // Se reemplazó o eliminó un flujo existente: se ofrece deshacer.
      _offerUndo(
        message: newFluid == null
            ? 'Registro de flujo eliminado'
            : 'Flujo actualizado',
        // Deshacer restaura el dato; no repite la retroalimentación de salud.
        onUndo: () => _saveFluid(prevFluid, showHealthFeedback: false),
      );
    }
    // Flujo inusual: retroalimentación inmediata de salud (UI-012).
    if (showHealthFeedback && newFluid == 'anomalo') {
      await _showImmediateHealthFeedback(guidance: _unusualFluidGuidance);
    }
  }

  Timer? _bioSaveDebounce;

  /// Selector de fecha dentro del registro rápido (UI-009): permite registrar
  /// días pasados (nunca futuros) sin cerrar la hoja.
  Future<void> _pickLoggerDate() async {
    final today = DateTime.now();
    DateTime initial;
    try {
      initial = LocalDateUtil.parseUtc(_dateIso);
    } catch (_) {
      initial = today;
    }
    if (initial.isAfter(today)) initial = today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today,
      locale: const Locale('es'),
      helpText: 'Fecha del registro',
    );
    if (picked == null) return;
    final iso = LocalDateUtil.toIso(picked);
    if (iso == _dateIso || !mounted) return;

    // Si había notas o TB pendientes de guardar para la fecha anterior,
    // persistirlas ANTES de limpiar el estado y cambiar `_dateIso`.
    final hadPendingBioSave = _bioSaveDebounce?.isActive ?? false;
    _bioSaveDebounce?.cancel();
    if (hadPendingBioSave) {
      try {
        await _persistBioAndNotes();
      } catch (_) {}
    }
    if (!mounted) return;
    _undoToken++;
    _undoTimer?.cancel();

    // Resetea el estado visual antes de cargar la fecha elegida: nunca se
    // muestran datos de la fecha anterior (ni se pierden los ya guardados).
    setState(() {
      _dateIso = iso;
      _loadingExisting = true;
      _savedBadgeText = null;
      _savePhase = _SavePhase.oscioso;
      _undoMessage = null;
      _undoAction = null;
      _bleedingIntensity = 0;
      _isSpotting = false;
      _bleedingType = 'ninguno';
      _lhResult = 'ninguno';
      _selectedFluid = null;
      _selectedIntimacy = null;
      _libido = 'normal';
      _hadOrgasm = false;
      _painDuringSex = false;
      _wasMissedContraceptive = false;
      _missedContraceptive = false;
      _crampIntensity = 0;
      _tempErrorText = null;
      _selectedSymptoms.clear();
      _symptomIntensity.clear();
      _persistedSymptomIntensity.clear();
      _symptomCategory.clear();
      _tempCtrl.clear();
      _notesCtrl.clear();
    });
    await _loadExistingForDate();
  }

  /// Validación inline de temperatura basal (UI-006): error visible en el
  /// campo; la persistencia ya ignora valores fuera de rango (nunca
  /// sobrescribe con un valor inválido).
  void _validateTempField() {
    final raw = _tempCtrl.text.trim();
    String? error;
    if (raw.isNotEmpty) {
      final parsed = double.tryParse(raw.replaceAll(',', '.'));
      if (parsed == null || parsed < 34.5 || parsed > 41.0) {
        error = 'Ingresa una temperatura entre 34.5 y 41.0 °C';
      }
    }
    if (error != _tempErrorText) {
      setState(() => _tempErrorText = error);
    }
  }

  void _scheduleBioAndNotesSave() {
    _bioSaveDebounce?.cancel();
    _bioSaveDebounce = Timer(const Duration(milliseconds: 450), () {
      if (mounted) {
        _saveBioAndNotes();
      }
    });
  }

  Future<void> _saveBioAndNotes() async {
    // Si falla, los campos conservan su contenido (sin reversión): el badge
    // muestra el error y el debounce reintenta en el siguiente cambio.
    await _runSave(
      _persistBioAndNotes,
      successMsg: 'Notas y señales guardadas',
    );
  }

  /// Escritura pura de notas/TB/LH sin tocar el estado visual: se usa también
  /// desde `dispose` para vaciar el debounce al cerrar la hoja.
  Future<void> _persistBioAndNotes() async {
    final trimmedTemp = _tempCtrl.text.trim();
    // Temperatura basal: campo vacío limpia el valor; dentro de rango guarda;
    // texto no numérico o fuera de rango NO sobrescribe un valor válido previo.
    final Value<double?> tempValue;
    if (trimmedTemp.isEmpty) {
      tempValue = const Value(null);
    } else {
      final rawTemp = double.tryParse(trimmedTemp.replaceAll(',', '.'));
      if (rawTemp != null && rawTemp >= 34.5 && rawTemp <= 41.0) {
        tempValue = Value(rawTemp);
      } else {
        tempValue = const Value.absent();
      }
    }
    final nowUtc = DateTime.now().toUtc().toIso8601String();
    await _db.into(_db.registrosDiarios).insertOnConflictUpdate(
          RegistrosDiariosCompanion(
            fecha: Value(_dateIso),
            intensidadSangrado: Value(_bleedingIntensity),
            esSpotting: Value(_isSpotting),
            tipoSangrado: Value(_bleedingType),
            temperaturaBasal: tempValue,
            testLhResultado: Value(_lhResult),
            notasPrivadas: Value(_notesCtrl.text.trim()),
            actualizadoEn: Value(nowUtc),
          ),
        );
  }

  @override
  void dispose() {
    // Vacía el debounce al cerrar: si la usuaria escribe y cierra de inmediato
    // (botón o arrastre), las notas y señales se persisten igualmente (UI-002).
    final hadPendingSave = _bioSaveDebounce?.isActive ?? false;
    _bioSaveDebounce?.cancel();
    _badgeResetTimer?.cancel();
    _undoTimer?.cancel();
    if (hadPendingSave) {
      // La escritura usa la referencia estable `_db` y no depende del widget.
      unawaited(_persistBioAndNotes());
    }
    _tempCtrl.dispose();
    _notesCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final goalMode = UserGoalMode.fromDb(profile?.modoObjetivo ?? 'ciclo');
    final theme = Theme.of(context);
    // Búsqueda plegada (UI-007): "colicos" encuentra "Cólicos".
    final fq = _fold(_searchQuery);
    final saveStatusText = switch (_savePhase) {
      _SavePhase.guardando => 'Guardando…',
      _SavePhase.error => 'No se pudo guardar · tus datos siguen aquí',
      _ => _savedBadgeText ?? (_loadingExisting ? 'Cargando tu registro…' : ''),
    };

    // Visibilidad por sección: encabezado/palabras clave plegadas o etiqueta
    // de cualquier elemento (UI-007: filtra encabezados y sinónimos).
    final sangradoVisible = fq.isEmpty || _kSangrado.contains(fq);
    final sintomasVisible = fq.isEmpty ||
        _kSintomas.contains(fq) ||
        _physicalOptions.any((e) => _fold(e.$2).contains(fq)) ||
        _anomalyOptions.any((e) => _fold(e.$2).contains(fq));
    final animoVisible = fq.isEmpty ||
        _kAnimo.contains(fq) ||
        _moodOptions.any((e) => _fold(e.$2).contains(fq));
    final intimidadVisible = fq.isEmpty || _kIntimidad.contains(fq);
    final avanzadoKeywordMatch = fq.isNotEmpty && _kAvanzado.contains(fq);
    final avanzadoVisible = fq.isEmpty || avanzadoKeywordMatch;
    final anyResult = sangradoVisible ||
        sintomasVisible ||
        animoVisible ||
        intimidadVisible ||
        avanzadoVisible;

    final bright = theme.brightness;
    final menstrualColor =
        LuaTokens.phaseOf(bright, LuaVisualPhase.menstrual).accessibleText;
    final calmColor =
        LuaTokens.phaseOf(bright, LuaVisualPhase.calmFollicular).accessibleText;
    final fertileColor =
        LuaTokens.phaseOf(bright, LuaVisualPhase.fertile).accessibleText;
    final ovulationColor =
        LuaTokens.phaseOf(bright, LuaVisualPhase.ovulation).accessibleText;
    final warningColor =
        LuaTokens.phaseOf(bright, LuaVisualPhase.pregnancyPostpartum).accessibleText;
    final successPalette = LuaTokens.semanticSuccessOf(bright);
    final criticalPalette = LuaTokens.semanticCriticalOf(bright);
    final neutralPalette = LuaTokens.semanticNeutralOf(bright);

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: LuaRadius.sheetTop,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                ExcludeSemantics(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outline,
                      borderRadius: BorderRadius.circular(99),
                    ),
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
                            if (saveStatusText.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              LuaStatusPill(
                                text: saveStatusText,
                                liveRegion: true,
                                icon: _savePhase == _SavePhase.error
                                    ? Icons.error_outline_rounded
                                    : (_savePhase == _SavePhase.guardado
                                        ? Icons.check_circle_outline_rounded
                                        : null),
                                foreground: _savePhase == _SavePhase.error
                                    ? criticalPalette.on
                                    : (_savePhase == _SavePhase.guardado
                                        ? successPalette.on
                                        : neutralPalette.on),
                                background: _savePhase == _SavePhase.error
                                    ? criticalPalette.background
                                    : (_savePhase == _SavePhase.guardado
                                        ? successPalette.background
                                        : neutralPalette.background),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cambiar la fecha del registro',
                        icon: const Icon(Icons.edit_calendar_rounded),
                        onPressed: _pickLoggerDate,
                      ),
                      IconButton(
                        tooltip: 'Cerrar el registro',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: LuaTextField(
                    controller: _searchCtrl,
                    clearable: true,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    onCleared: () => setState(() => _searchQuery = ''),
                    prefixIcon: const Icon(Icons.search_rounded),
                    hint: 'Buscar síntoma, cólicos, flujo, anomalía...',
                  ),
                ),
                Expanded(
                  // Bloquea interacciones hasta cargar el registro existente de la
                  // fecha (UI-001): evita que un toque temprano pise datos aún
                  // no leídos de la base con un estado visual incompleto.
                  child: AbsorbPointer(
                    absorbing: _loadingExisting,
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                      children: [
                      if (fq.isNotEmpty && !anyResult) ...[
                        // Sin resultados (UI-007): sugerencias y limpieza, nunca
                        // una lista vacía en silencio.
                        LuaEmptyState(
                          icon: Icons.search_off_rounded,
                          title:
                              'Sin resultados para "${_searchQuery.trim()}"',
                          description:
                              'Prueba con: cólicos, flujo, dolor, intimidad o temperatura.',
                          action: LuaButton.text(
                            label: 'Limpiar búsqueda',
                            icon: Icons.clear_rounded,
                            onPressed: () => setState(() {
                              _searchQuery = '';
                              _searchCtrl.clear();
                            }),
                          ),
                          expanded: false,
                        ),
                        const SizedBox(height: 18),
                      ],
                      if (sangradoVisible) ...[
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
                              color: calmColor,
                              onTap: () => _saveBleeding(0),
                            ),
                            _bounceChip(
                              label: 'Ligero',
                              icon: Icons.water_drop_outlined,
                              selected: _bleedingIntensity == 1,
                              color: menstrualColor,
                              onTap: () => _saveBleeding(1),
                            ),
                            _bounceChip(
                              label: 'Medio',
                              icon: Icons.water_drop_rounded,
                              selected: _bleedingIntensity == 2,
                              color: menstrualColor,
                              onTap: () => _saveBleeding(2),
                            ),
                            _bounceChip(
                              label: 'Abundante',
                              icon: Icons.opacity_rounded,
                              selected: _bleedingIntensity == 3,
                              color: menstrualColor,
                              onTap: () => _saveBleeding(3),
                            ),
                            _bounceChip(
                              label: 'Muy abundante',
                              icon: Icons.waves_rounded,
                              selected: _bleedingIntensity == 4,
                              color: menstrualColor,
                              onTap: () => _saveBleeding(4),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],

                      // ── Síntomas (PLAN.md §5.4): escala de cólicos, síntomas
                      // físicos con intensidad individual y anomalías.
                      if (sintomasVisible) ...[
                        Text('Síntomas', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Cólicos (0–10)',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                                Text(
                                  '$_crampIntensity/10',
                                  style: theme.textTheme.labelLarge,
                                ),
                              ],
                            ),
                            Slider(
                              value: _crampIntensity.toDouble(),
                              min: 0,
                              max: 10,
                              divisions: 10,
                              label: '$_crampIntensity',
                              onChanged: (v) =>
                                  setState(() => _crampIntensity = v.round()),
                              onChangeEnd: (v) => _saveCrampSlider(v.round()),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final p in _physicalOptions.where(
                              (e) =>
                                  fq.isEmpty || _kSintomas.contains(fq) ||
                                  _fold(e.$2).contains(fq),
                            ))
                              _bounceChip(
                                label: p.$2,
                                icon: p.$3,
                                selected: _selectedSymptoms.contains(p.$1),
                                color: calmColor,
                                onTap: () => _toggleSymptom(p.$1, 'fisico'),
                              ),
                          ],
                        ),
                        // Intensidad por síntoma seleccionado (UI-010): disposición
                        // vertical para no comprimir el slider al 200 % de texto.
                        for (final p in _physicalOptions.where(
                          (e) =>
                              _selectedSymptoms.contains(e.$1) && e.$1 != 'colicos',
                        ))
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${p.$2} (0–10)',
                                        style: theme.textTheme.labelMedium,
                                      ),
                                    ),
                                    Text(
                                      '${_symptomIntensity[p.$1] ?? 4}/10',
                                      style: theme.textTheme.labelLarge,
                                    ),
                                  ],
                                ),
                                Slider(
                                  value:
                                      (_symptomIntensity[p.$1] ?? 4).toDouble(),
                                  min: 0,
                                  max: 10,
                                  divisions: 10,
                                  label: '${_symptomIntensity[p.$1] ?? 4}',
                                  onChanged: (v) => setState(() =>
                                      _symptomIntensity[p.$1] = v.round()),
                                  onChangeEnd: (v) =>
                                      _saveSymptomIntensity(p.$1, v.round()),
                                ),
                              ],
                            ),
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
                              (e) =>
                                  fq.isEmpty || _kSintomas.contains(fq) ||
                                  _fold(e.$2).contains(fq),
                            ))
                              _bounceChip(
                                label: a.$2,
                                icon: a.$3,
                                selected: _selectedSymptoms.contains(a.$1),
                                color: menstrualColor,
                                onTap: () =>
                                    _toggleSymptom(a.$1, 'anomalia', intensity: 8),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],

                      // ── Ánimo (PLAN.md §5.4).
                      if (animoVisible) ...[
                        Text('Estado de ánimo', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final m in _moodOptions.where(
                              (e) =>
                                  fq.isEmpty || _kAnimo.contains(fq) ||
                                  _fold(e.$2).contains(fq),
                            ))
                              _bounceChip(
                                label: m.$2,
                                icon: m.$3,
                                selected: _selectedSymptoms.contains(m.$1),
                                color: ovulationColor,
                                onTap: () => _toggleSymptom(m.$1, 'emocional'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],

                      // ── Intimidad (PLAN.md §5.4) con libido explícita.
                      if (intimidadVisible) ...[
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
                                color: fertileColor,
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
                              color: fertileColor,
                              onTap: () => _saveIntimacy(
                                _selectedIntimacy == 'barrera' ? null : 'barrera',
                              ),
                            ),
                            _bounceChip(
                              label: 'Sin protección',
                              icon: Icons.favorite_rounded,
                              selected: _selectedIntimacy == 'sin_proteccion',
                              color: menstrualColor,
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
                              color: warningColor,
                              onTap: () => _saveIntimacy(
                                _selectedIntimacy == 'coito_interrumpido'
                                    ? null
                                    : 'coito_interrumpido',
                              ),
                            ),
                          ],
                        ),
                        if (_selectedIntimacy != null) ...[
                          const SizedBox(height: 8),
                          // Libido (UI-011, PLAN.md §5.4): bajo/normal/alto/muy alto.
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: const ['bajo', 'normal', 'alto', 'muy_alto']
                                    .contains(_libido)
                                ? _libido
                                : 'normal',
                            decoration:
                                const InputDecoration(labelText: 'Nivel de libido'),
                            items: const [
                              DropdownMenuItem(value: 'bajo', child: Text('Bajo')),
                              DropdownMenuItem(value: 'normal', child: Text('Normal')),
                              DropdownMenuItem(value: 'alto', child: Text('Alto')),
                              DropdownMenuItem(
                                value: 'muy_alto',
                                child: Text('Muy alto'),
                              ),
                            ],
                            onChanged: (v) {
                              final prev = _libido;
                              setState(() => _libido = v ?? 'normal');
                              _saveIntimacy(_selectedIntimacy, prevLibido: prev);
                            },
                          ),
                        ],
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
                                  final prev = _hadOrgasm;
                                  setState(() => _hadOrgasm = v);
                                  _saveIntimacy(
                                    _selectedIntimacy ?? 'heredada_perfil',
                                    prevOrgasm: prev,
                                  );
                                },
                              ),
                              FilterChip(
                                label: const Text('Sequedad o dolor'),
                                selected: _painDuringSex,
                                onSelected: (v) {
                                  final prev = _painDuringSex;
                                  setState(() => _painDuringSex = v);
                                  _saveIntimacy(
                                    _selectedIntimacy ?? 'heredada_perfil',
                                    prevPain: prev,
                                  );
                                },
                              ),
                              if (goalMode.isHormonalSuppressed)
                                FilterChip(
                                  label: const Text('Olvido de toma'),
                                  selected: _missedContraceptive,
                                  onSelected: (v) {
                                    final prev = _missedContraceptive;
                                    setState(() => _missedContraceptive = v);
                                    _saveIntimacy(
                                      _selectedIntimacy ?? 'heredada_perfil',
                                      prevMissed: prev,
                                    );
                                  },
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 18),
                      ],
                      if (avanzadoVisible) ...[
                        // Avanzado colapsado por defecto (UI-008): flujo cervical,
                        // señales biológicas y notas viven aquí, fuera del camino
                        // del registro común. La búsqueda lo expande sola.
                        ExpansionTile(
                          key: ValueKey('avanzado-$avanzadoKeywordMatch'),
                          initiallyExpanded: _advancedExpanded || avanzadoKeywordMatch,
                          onExpansionChanged: (v) => _advancedExpanded = v,
                          title: Text('Avanzado', style: theme.textTheme.titleMedium),
                          subtitle: const Text(
                            'Flujo cervical, temperatura basal, prueba LH y notas privadas',
                          ),
                          controlAffinity: ListTileControlAffinity.trailing,
                          childrenPadding: EdgeInsets.zero,
                          tilePadding: EdgeInsets.zero,
                          children: [
                            const SizedBox(height: 8),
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
                                        ? warningColor
                                        : fertileColor,
                                    onTap: () => _saveFluid(item.$1),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text('Señales biológicas (TB y prueba LH)',
                                style: theme.textTheme.titleMedium),
                            const SizedBox(height: 8),
                            LayoutBuilder(
                              builder: (ctx, constraints) {
                                final stackVertically = constraints.maxWidth < 340 ||
                                    MediaQuery.textScalerOf(ctx).scale(14) > 19;
                                final tempField = IncognitoTextField(
                                  controller: _tempCtrl,
                                  keyboardType: const TextInputType.numberWithOptions(
                                      decimal: true),
                                  decoration: InputDecoration(
                                    labelText: 'Temp. basal (°C)',
                                    hintText: '36.45',
                                    errorText: _tempErrorText,
                                  ),
                                  onChanged: (_) {
                                    _validateTempField();
                                    _scheduleBioAndNotesSave();
                                  },
                                );
                                final lhField = DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  value: const [
                                    'ninguno',
                                    'negativo',
                                    'positivo',
                                    'pico'
                                  ].contains(_lhResult)
                                      ? _lhResult
                                      : 'ninguno',
                                  decoration: const InputDecoration(
                                      labelText: 'Test ovulación LH'),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'ninguno', child: Text('Sin prueba')),
                                    DropdownMenuItem(
                                        value: 'negativo', child: Text('Negativo')),
                                    DropdownMenuItem(
                                        value: 'positivo', child: Text('Positivo')),
                                    DropdownMenuItem(value: 'pico', child: Text('Pico LH')),
                                  ],
                                  onChanged: (v) {
                                    setState(() => _lhResult = v ?? 'ninguno');
                                    _saveBioAndNotes();
                                  },
                                );
                                if (stackVertically) {
                                  return Column(
                                    children: [
                                      tempField,
                                      const SizedBox(height: 12),
                                      lhField,
                                    ],
                                  );
                                }
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: tempField),
                                    const SizedBox(width: 12),
                                    Expanded(child: lhField),
                                  ],
                                );
                              },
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
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],
                      SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 16),
                      ],
                    ),
                  ),
                ),
                if (_undoMessage != null && _undoAction != null)
                  LuaInlineUndoBar(
                    message: _undoMessage!,
                    onUndo: _undoAction!,
                  ),
              ],
            ),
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
    final onSelectedColor =
        color.computeLuminance() > 0.45 ? LuaColors.inkPrimary : Colors.white;
    final chip = FilterChip(
      avatar: Icon(icon, size: 17, color: selected ? onSelectedColor : color),
      label: Text(label),
      selected: selected,
      selectedColor: color,
      labelStyle: TextStyle(
        color: selected ? onSelectedColor : null,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      checkmarkColor: onSelectedColor,
      onSelected: (_) => onTap(),
    );
    // Movimiento reducido (UI-014): preferencia de la usuaria O del sistema;
    // sin rebote, el chip queda plenamente funcional y accesible.
    final reducedMotion = LuaMotion.reducedMotionOf(
      context,
      ref.read(userProfileProvider).valueOrNull?.animacionesReducidas ?? false,
    );
    if (reducedMotion) {
      return chip;
    }
    return AnimatedScale(
      scale: selected ? 1.04 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      child: chip,
    );
  }
}
