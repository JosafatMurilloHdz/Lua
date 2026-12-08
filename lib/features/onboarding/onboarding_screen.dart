import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_button.dart';
import '../../core/ui/lua_text_field.dart';
import '../cycle_engine/models/cycle_models.dart';

/// Asistente inicial rápido (< 2 minutos) optimizado para usuarias que migran desde Flo.
/// Orden lógico: Bienvenida/Privacidad -> Objetivo actual (incluyendo posparto) ->
/// Periodos anteriores y duración del ciclo (omitidos en embarazo y posparto).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.finishOpensLogger = false});

  /// Cuando el asistente proviene de un deep link de widget
  /// ('/onboarding?openLogger=1'), abre el registro rápido al terminar.
  final bool finishOpensLogger;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  final _nameCtrl = TextEditingController();
  bool _disclaimerAccepted = false;

  /// Fechas YYYY-MM-DD de inicio de los últimos periodos (1 a 6) para calibración inmediata.
  /// Sin periodo ficticio precargado: una fecha inventada corrompería las
  /// proyecciones desde el primer día (UI-015).
  final List<String> _selectedPeriodStarts = [];

  /// Permite continuar sin fechas cuando la usuaria no las recuerda; podrá
  /// agregar su último periodo desde "Hoy" en cualquier momento.
  bool _skippedPeriodDates = false;

  int _periodDuration = 5;
  int _cycleDuration = 28;
  bool _unsureCycleLength = false;
  UserGoalMode _goalMode = UserGoalMode.ciclo;
  String _contraceptiveMethod = 'pastilla_combinada';
  int _packCurrentDay = 1; // Día actual del blíster/paquete (1..28)
  String _pregnancyLmpIso = LocalDateUtil.addDays(LocalDateUtil.todayIso(), -42);

  /// La FUM del embarazo debe elegirse explícitamente: no se persiste una
  /// fecha ficticia como edad gestacional real.
  bool _pregnancyLmpConfirmed = false;

  /// Fecha opcional de parto cuando se elige modo Posparto desde el onboarding.
  String? _postpartumDeliveryIso;

  /// Bloqueo de reentrada (UI-017): un doble toque no duplica periodos,
  /// embarazos ni configuraciones anticonceptivas.
  bool _finishing = false;

  bool get _skipsCycleSteps =>
      _goalMode == UserGoalMode.embarazo || _goalMode == UserGoalMode.posparto;

  int get _totalSteps => _skipsCycleSteps ? 2 : 4;

  int get _lastStepIndex => _totalSteps - 1;

  bool get _hasPeriodOverlapWarning {
    if (_selectedPeriodStarts.length < 2) return false;
    final sorted = [..._selectedPeriodStarts]..sort();
    for (var i = 1; i < sorted.length; i++) {
      if (LocalDateUtil.daysBetween(sorted[i - 1], sorted[i]) < _periodDuration) {
        return true;
      }
    }
    return false;
  }

  Future<void> _pickPeriodDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.subtract(const Duration(days: 28)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      locale: const Locale('es'),
    );
    if (picked == null) return;
    final iso = LocalDateUtil.toIso(picked);
    if (_selectedPeriodStarts.contains(iso)) return;
    final overlaps = _selectedPeriodStarts.any(
      (existing) => LocalDateUtil.daysBetween(existing, iso).abs() < _periodDuration,
    );
    if (overlaps) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Elige una fecha separada al menos $_periodDuration días de otro periodo ya agregado.',
            ),
          ),
        );
      }
      return;
    }
    setState(() {
      _skippedPeriodDates = false;
      _selectedPeriodStarts.add(iso);
      _selectedPeriodStarts.sort();
    });
  }

  Future<void> _finishOnboarding() async {
    // Bloqueo de reentrada: mientras se guarda no se acepta otro toque ni el
    // botón reenvía la escritura (UI-017).
    if (_finishing) return;
    _finishing = true;
    setState(() {});

    final db = ref.read(appDatabaseProvider);
    final domain = ref.read(periodDomainServiceProvider);

    try {
      final profile = await db.ensureDefaultProfile();
      final todayIso = LocalDateUtil.todayIso();

      // Guardado final transaccional (UI-016): perfil, periodos, método
      // anticonceptivo y embarazo se confirman juntos o no se confirma nada.
      await db.transaction(() async {
        await (db.update(db.perfilUsuaria)
                ..where((t) => t.id.equals(profile.id)))
            .write(
          PerfilUsuariaCompanion(
            nombreApodo: Value(_nameCtrl.text.trim()),
            modoObjetivo: Value(_goalMode.toDb()),
            duracionCicloBase: Value(_unsureCycleLength ? 28 : _cycleDuration),
            duracionSangradoBase: Value(_periodDuration),
            onboardingCompletado: const Value(true),
            avisoMedicoAceptado: const Value(true),
          ),
        );

        if (!_skipsCycleSteps && !_skippedPeriodDates) {
          final sortedStarts = [..._selectedPeriodStarts]..sort();
          for (var i = 0; i < sortedStarts.length; i++) {
            final startIso = sortedStarts[i];
            var endIso = LocalDateUtil.addDays(startIso, _periodDuration - 1);
            // Evitar solape con el siguiente periodo si se subió el slider después
            if (i + 1 < sortedStarts.length) {
              final maxEnd = LocalDateUtil.addDays(sortedStarts[i + 1], -1);
              if (LocalDateUtil.compare(endIso, maxEnd) > 0) {
                endIso = maxEnd;
              }
            }
            final isFutureEnd = LocalDateUtil.compare(endIso, todayIso) > 0;
            await domain.startPeriod(
              startDateIso: startIso,
              endDateIso: isFutureEnd ? null : endIso,
            );
          }
        }

        if (_goalMode.inheritsContraceptiveProtection) {
          final packStartIso = _goalMode == UserGoalMode.hormonalConPausa
              ? LocalDateUtil.addDays(todayIso, -(_packCurrentDay - 1))
              : todayIso;
          await db.into(db.configuracionAnticonceptivo).insert(
                ConfiguracionAnticonceptivoCompanion.insert(
                  metodo: _goalMode == UserGoalMode.diuCobre
                      ? 'diu_cobre'
                      : _contraceptiveMethod,
                  fechaInicio: packStartIso,
                  diasActivos:
                      Value(_goalMode == UserGoalMode.hormonalConPausa ? 21 : 28),
                  diasPausa:
                      Value(_goalMode == UserGoalMode.hormonalConPausa ? 7 : 0),
                  ventanaOlvidoHoras:
                      Value(_contraceptiveMethod == 'minipildora' ? 3 : 24),
                ),
              );
        }

        if (_goalMode == UserGoalMode.embarazo) {
          await db.into(db.seguimientoEmbarazo).insert(
                SeguimientoEmbarazoCompanion.insert(
                  fumReferencia: _pregnancyLmpIso,
                  etapa: const Value('gestacion'),
                ),
              );
        } else if (_goalMode == UserGoalMode.posparto) {
          final deliveryIso = _postpartumDeliveryIso ?? todayIso;
          await db.into(db.seguimientoEmbarazo).insert(
                SeguimientoEmbarazoCompanion.insert(
                  fumReferencia: deliveryIso,
                  etapa: const Value('posparto'),
                  fechaFinEtapa: Value(deliveryIso),
                ),
              );
        }
      });

      if (mounted) {
        // Si la usuaria llegó desde un toque de widget, conserva la intención:
        // abre el registro rápido justo después de completar el asistente.
        context.go(widget.finishOpensLogger ? '/hoy?openLogger=1' : '/hoy');
      }
    } catch (_) {
      // Sin estados a medias: la transacción revirtió y el flag de onboarding
      // sigue en false, así que la usuaria puede reintentar sin duplicados.
      _finishing = false;
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo completar tu configuración. Tus datos no quedaron a medias; inténtalo de nuevo.',
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentStep = _step.clamp(0, _lastStepIndex);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Image.asset('assets/logo_lua.png', width: 42, height: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bienvenida a Lúa', style: theme.textTheme.titleLarge),
                        Text(
                          'Paso ${currentStep + 1} de $_totalSteps · 100 % privado en tu celular',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            LinearProgressIndicator(value: (currentStep + 1) / _totalSteps),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildCurrentStep(theme, currentStep),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  if (currentStep > 0) ...[
                    Expanded(
                      child: LuaButton.secondary(
                        label: 'Atrás',
                        onPressed: _finishing
                            ? null
                            : () => setState(() => _step = currentStep - 1),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: LuaButton.primary(
                      label: currentStep < _lastStepIndex
                          ? 'Continuar'
                          : 'Empezar a usar Lúa',
                      loading: _finishing,
                      onPressed: _canProceed(currentStep) && !_finishing
                          ? () {
                              if (currentStep < _lastStepIndex) {
                                setState(() => _step = currentStep + 1);
                              } else {
                                _finishOnboarding();
                              }
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canProceed(int currentStep) {
    if (currentStep == 0) return _disclaimerAccepted;
    // Paso 1: Objetivo actual — embarazo exige FUM elegida explícitamente.
    if (currentStep == 1) {
      return _goalMode != UserGoalMode.embarazo || _pregnancyLmpConfirmed;
    }
    // Paso 2: Periodos anteriores — sin fecha ficticia: exige al menos una fecha
    // real o la omisión explícita (UI-015).
    if (currentStep == 2) {
      return _selectedPeriodStarts.isNotEmpty || _skippedPeriodDates;
    }
    return true;
  }

  Widget _buildCurrentStep(ThemeData theme, int currentStep) {
    final bright = theme.brightness;
    final critical = LuaTokens.semanticCriticalOf(bright);
    final warning = LuaTokens.semanticWarningOf(bright);

    switch (currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tu privacidad primero', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Todos tus registros se guardan cifrados dentro de este teléfono con AES-256. Sin anuncios, sin suscripciones y sin cuentas obligatorias.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            LuaTextField(
              controller: _nameCtrl,
              label: '¿Cómo te gustaría que te llame Lúa? (opcional)',
              hint: 'Ej. Sofi',
            ),
            const SizedBox(height: 20),
            Material(
              color: critical.background,
              shape: RoundedRectangleBorder(
                borderRadius: LuaRadius.alertCard,
                side: BorderSide(color: critical.border ?? critical.on),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Row(
                    children: [
                      Icon(Icons.health_and_safety_rounded, color: critical.on),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Aviso médico importante',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: critical.on,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Lúa es una herramienta personal de autoconocimiento, registro y orientación educativa. No constituye un método anticonceptivo certificado para prevenir embarazos ni sustituye diagnósticos o consultas ginecológicas presenciales.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: critical.on,
                    checkColor: critical.background,
                    value: _disclaimerAccepted,
                    onChanged: (v) =>
                        setState(() => _disclaimerAccepted = v ?? false),
                    title: Text(
                      'Entiendo que Lúa no es un método anticonceptivo ni diagnóstico médico.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                ),
              ),
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Cuál es tu objetivo actual?', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Elegirlo primero nos permite adaptar las siguientes preguntas a tu etapa. Puedes cambiarlo después desde tu Perfil.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            _goalTile(
              UserGoalMode.ciclo,
              'Llevar control de mi ciclo',
              'Predicciones adaptativas, ventana fértil y síntomas.',
            ),
            _goalTile(
              UserGoalMode.fertilidad,
              'Buscar un embarazo',
              'Enfoque en ventana fértil, flujo cervical y preparación preconcepcional.',
            ),
            _goalTile(
              UserGoalMode.hormonalConPausa,
              'Anticonceptivo hormonal con pausa',
              'Pastilla combinada, parche o anillo (oculta ovulación).',
            ),
            _goalTile(
              UserGoalMode.hormonalContinuo,
              'Hormonal continuo / inyectable',
              'Minipíldora (3 h / 12 h) o inyección mensual/trimestral.',
            ),
            _goalTile(
              UserGoalMode.hormonalLargaDuracion,
              'Implante subdérmico o DIU hormonal',
              'Seguimiento de manchados y fecha de renovación.',
            ),
            _goalTile(
              UserGoalMode.diuCobre,
              'DIU de cobre (no hormonal)',
              'Conserva tu ciclo y ovulación natural con protección heredada.',
            ),
            _goalTile(
              UserGoalMode.irregularSop,
              'Ciclos muy irregulares o SOP',
              'Oculta predicciones rígidas de calendario y prioriza bio-señales.',
            ),
            _goalTile(
              UserGoalMode.embarazo,
              'Seguir un embarazo en curso',
              'Acompañamiento semana a semana (1 a 40) y guía clínica.',
            ),
            _goalTile(
              UserGoalMode.posparto,
              'Posparto y lactancia',
              'Seguimiento de recuperación, loquios y retorno gradual del ciclo.',
            ),
            if (_goalMode == UserGoalMode.hormonalConPausa) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Día actual de tu paquete/blíster: Día $_packCurrentDay de 28',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _packCurrentDay <= 21
                            ? 'Toma activa (días 1 a 21)'
                            : 'Semana de pausa (días 22 a 28)',
                        style: theme.textTheme.bodySmall,
                      ),
                      Slider(
                        value: _packCurrentDay.toDouble(),
                        min: 1,
                        max: 28,
                        divisions: 27,
                        label: 'Día $_packCurrentDay',
                        onChanged: (v) => setState(() => _packCurrentDay = v.round()),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (_goalMode == UserGoalMode.hormonalContinuo) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: const ['minipildora', 'inyeccion_mensual', 'inyeccion_trimestral']
                        .contains(_contraceptiveMethod)
                    ? _contraceptiveMethod
                    : 'minipildora',
                decoration: const InputDecoration(labelText: 'Método específico'),
                items: const [
                  DropdownMenuItem(value: 'minipildora', child: Text('Minipíldora (progestina)')),
                  DropdownMenuItem(value: 'inyeccion_mensual', child: Text('Inyección mensual')),
                  DropdownMenuItem(
                    value: 'inyeccion_trimestral',
                    child: Text('Inyección trimestral'),
                  ),
                ],
                onChanged: (v) => setState(() => _contraceptiveMethod = v ?? 'minipildora'),
              ),
            ],
            if (_goalMode == UserGoalMode.hormonalLargaDuracion) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: const ['implante', 'diu_hormonal'].contains(_contraceptiveMethod)
                    ? _contraceptiveMethod
                    : 'implante',
                decoration: const InputDecoration(labelText: 'Dispositivo específico'),
                items: const [
                  DropdownMenuItem(value: 'implante', child: Text('Implante subdérmico')),
                  DropdownMenuItem(value: 'diu_hormonal', child: Text('DIU hormonal')),
                ],
                onChanged: (v) => setState(() => _contraceptiveMethod = v ?? 'implante'),
              ),
            ],
            if (_goalMode == UserGoalMode.embarazo) ...[
              const SizedBox(height: 12),
              Text(
                _pregnancyLmpConfirmed
                    ? 'Confirmaremos tu edad gestacional desde esta fecha.'
                    : 'Elige la fecha real de tu última regla para calcular tu edad '
                        'gestacional; no se guarda ninguna fecha estimada sin tu '
                        'confirmación.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              LuaButton.secondary(
                icon: Icons.event_rounded,
                expanded: true,
                label: _pregnancyLmpConfirmed
                    ? 'FUM confirmada: ${LocalDateUtil.formatShortEs(_pregnancyLmpIso)}'
                    : 'Elegir fecha de última regla (FUM)',
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().subtract(const Duration(days: 42)),
                    firstDate: DateTime.now().subtract(const Duration(days: 294)),
                    lastDate: DateTime.now(),
                    locale: const Locale('es'),
                  );
                  if (picked != null) {
                    setState(() {
                      _pregnancyLmpIso = LocalDateUtil.toIso(picked);
                      _pregnancyLmpConfirmed = true;
                    });
                  }
                },
              ),
            ],
            if (_goalMode == UserGoalMode.posparto) ...[
              const SizedBox(height: 12),
              Text(
                'Si deseas, indica la fecha de nacimiento de tu bebé para adaptar la guía de recuperación posparto (opcional).',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              LuaButton.secondary(
                icon: Icons.child_friendly_rounded,
                expanded: true,
                label: _postpartumDeliveryIso != null
                    ? 'Fecha de parto: ${LocalDateUtil.formatShortEs(_postpartumDeliveryIso!)}'
                    : 'Elegir fecha de parto (opcional)',
                onPressed: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: now.subtract(const Duration(days: 14)),
                    firstDate: now.subtract(const Duration(days: 365)),
                    lastDate: now,
                    locale: const Locale('es'),
                  );
                  if (picked != null) {
                    setState(() => _postpartumDeliveryIso = LocalDateUtil.toIso(picked));
                  }
                },
              ),
            ],
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tus últimos periodos', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Si vienes de Flo u otra app, agrega las fechas de inicio de tus últimos 3 a 6 periodos para arrancar con predicciones calibradas desde el primer día. Si no las recuerdas ahora, puedes continuar y agregarlas después desde la pantalla de Hoy.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 14),
            if (_selectedPeriodStarts.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final iso in _selectedPeriodStarts)
                    Chip(
                      label: Text(LocalDateUtil.formatShortEs(iso)),
                      onDeleted: () =>
                          setState(() => _selectedPeriodStarts.remove(iso)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            LuaButton.secondary(
              onPressed: _selectedPeriodStarts.length < 6 ? _pickPeriodDate : null,
              icon: Icons.add_circle_outline_rounded,
              expanded: true,
              label: 'Agregar fecha de periodo anterior',
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('No recuerdo mis fechas ahora mismo'),
              subtitle: const Text(
                'Podrás agregar tu último periodo desde la pantalla de Hoy en cualquier momento.',
              ),
              value: _skippedPeriodDates,
              onChanged: (v) => setState(() {
                _skippedPeriodDates = v;
                if (v) {
                  _selectedPeriodStarts.clear();
                }
              }),
            ),
            const SizedBox(height: 12),
            Text(
              'Duración aproximada de tu sangrado: $_periodDuration días',
              style: theme.textTheme.titleMedium,
            ),
            Slider(
              value: _periodDuration.toDouble(),
              min: 2,
              max: 10,
              divisions: 8,
              label: '$_periodDuration días',
              onChanged: (v) => setState(() => _periodDuration = v.round()),
            ),
            if (_hasPeriodOverlapWarning) ...[
              const SizedBox(height: 6),
              Text(
                'Nota: dos de las fechas agregadas están muy cerca; ajustaremos el fin automáticamente para evitar solapes.',
                style: theme.textTheme.bodyMedium?.copyWith(color: warning.on),
              ),
            ],
          ],
        );

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Duración habitual de tu ciclo', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Es el número de días desde el inicio de un periodo hasta el día antes del siguiente. Lúa irá ajustando este valor automáticamente con tus registros reales.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('No estoy segura (usar 28 días como punto de partida)'),
              value: _unsureCycleLength,
              onChanged: (v) => setState(() => _unsureCycleLength = v),
            ),
            if (!_unsureCycleLength) ...[
              const SizedBox(height: 10),
              Center(
                child: Text(
                  '$_cycleDuration días',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              Slider(
                value: _cycleDuration.toDouble(),
                min: 21,
                max: 42,
                divisions: 21,
                label: '$_cycleDuration días',
                onChanged: (v) => setState(() => _cycleDuration = v.round()),
              ),
            ],
          ],
        );
    }
  }

  Widget _goalTile(UserGoalMode mode, String title, String subtitle) {
    final selected = _goalMode == mode;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: selected ? theme.colorScheme.primaryContainer : null,
      child: RadioListTile<UserGoalMode>(
        value: mode,
        groupValue: _goalMode,
        onChanged: (v) {
          if (v != null) {
            setState(() {
              _goalMode = v;
              if (v == UserGoalMode.hormonalContinuo &&
                  !const ['minipildora', 'inyeccion_mensual', 'inyeccion_trimestral']
                      .contains(_contraceptiveMethod)) {
                _contraceptiveMethod = 'minipildora';
              } else if (v == UserGoalMode.hormonalConPausa) {
                _contraceptiveMethod = 'pastilla_combinada';
              } else if (v == UserGoalMode.hormonalLargaDuracion &&
                  !const ['implante', 'diu_hormonal'].contains(_contraceptiveMethod)) {
                _contraceptiveMethod = 'implante';
              }
            });
          }
        },
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: selected
                ? theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.85)
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
