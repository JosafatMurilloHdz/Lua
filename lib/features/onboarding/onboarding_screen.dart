import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../../shared/widgets/incognito_text_field.dart';
import '../cycle_engine/models/cycle_models.dart';

/// Asistente inicial rápido (< 2 minutos) optimizado para usuarias que migran desde Flo.
/// Incluye el aviso médico explícito obligatorio y captura táctil de los últimos 3 a 6 periodos.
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

  /// Bloqueo de reentrada (UI-017): un doble toque no duplica periodos,
  /// embarazos ni configuraciones anticonceptivas.
  bool _finishing = false;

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

      // Guardado final transaccional (UI-016): perfil, periodos, método
      // anticonceptivo y embarazo se confirman juntos (drift anida la
      // transacción del servicio de periodos como savepoint) o no se confirma
      // nada, sin estados a medias si algo falla a mitad del asistente.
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

        if (_goalMode != UserGoalMode.embarazo &&
            _goalMode != UserGoalMode.posparto) {
          for (final startIso in _selectedPeriodStarts) {
            final endIso = LocalDateUtil.addDays(startIso, _periodDuration - 1);
            final isFutureEnd =
                LocalDateUtil.compare(endIso, LocalDateUtil.todayIso()) > 0;
            await domain.startPeriod(
              startDateIso: startIso,
              endDateIso: isFutureEnd ? null : endIso,
            );
          }
        }

        if (_goalMode.inheritsContraceptiveProtection) {
          final packStartIso =
              _goalMode == UserGoalMode.hormonalConPausa
                  ? LocalDateUtil.addDays(
                      LocalDateUtil.todayIso(), -(_packCurrentDay - 1))
                  : LocalDateUtil.todayIso();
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
                        Text('Paso ${_step + 1} de 4 · 100 % privado en tu celular',
                            style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            LinearProgressIndicator(value: (_step + 1) / 4),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildCurrentStep(theme),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        // Bloqueado mientras se guarda (UI-017).
                        onPressed: _finishing
                            ? null
                            : () => setState(() => _step--),
                        child: const Text('Atrás'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      // Doble toque no reenvía el guardado (UI-017).
                      onPressed: _canProceed() && !_finishing
                          ? () {
                              if (_step < 3) {
                                setState(() => _step++);
                              } else {
                                _finishOnboarding();
                              }
                            }
                          : null,
                      child: _finishing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_step < 3 ? 'Continuar' : 'Empezar a usar Lúa'),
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

  bool _canProceed() {
    if (_step == 0) return _disclaimerAccepted;
    // Paso de periodos: sin fecha ficticia — se requiere al menos una fecha
    // real o la omisión explícita (UI-015).
    if (_step == 1) {
      return _selectedPeriodStarts.isNotEmpty || _skippedPeriodDates;
    }
    // Paso de objetivo: el embarazo exige una FUM elegida explícitamente.
    if (_step == 3) {
      return _goalMode != UserGoalMode.embarazo || _pregnancyLmpConfirmed;
    }
    return true;
  }

  Widget _buildCurrentStep(ThemeData theme) {
    switch (_step) {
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
            IncognitoTextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: '¿Cómo te gustaría que te llame Lúa? (opcional)',
                hintText: 'Ej. Sofi',
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: LuaColors.menstrual.background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: LuaColors.menstrual.decorative),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.health_and_safety_rounded,
                          color: LuaColors.menstrual.accessibleText),
                      const SizedBox(width: 8),
                      Text(
                        'Aviso médico importante',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: LuaColors.menstrual.accessibleText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Lúa es una herramienta personal de autoconocimiento, registro y orientación educativa. No constituye un método anticonceptivo certificado para prevenir embarazos ni sustituye diagnósticos o consultas ginecológicas presenciales.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: LuaColors.inkPrimary),
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _disclaimerAccepted,
                    onChanged: (v) => setState(() => _disclaimerAccepted = v ?? false),
                    title: const Text(
                      'Entiendo que Lúa no es un método anticonceptivo ni diagnóstico médico.',
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

      case 1:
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
            OutlinedButton.icon(
              onPressed: _selectedPeriodStarts.length < 6 ? _pickPeriodDate : null,
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: const Text('Agregar fecha de periodo anterior'),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('No recuerdo mis fechas ahora mismo'),
              subtitle: const Text(
                'Podrás agregar tu último periodo desde la pantalla de Hoy en cualquier momento.',
              ),
              value: _skippedPeriodDates,
              onChanged: (v) => setState(() => _skippedPeriodDates = v),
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
          ],
        );

      case 2:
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

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Cuál es tu objetivo actual?', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Puedes cambiar este modo en cualquier momento desde tu Perfil.',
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
              'Acompañamiento semana a semana (1 a 40) y posparto.',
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
            if (_goalMode == UserGoalMode.embarazo) ...[
              const SizedBox(height: 12),
              Text(
                _pregnancyLmpConfirmed
                    ? 'Confirmaremos tu edad gestacional desde esta fecha.'
                    : 'Elige la fecha real de tu última regla para calcular tu edad '
                        'gestacional; no se guarda ninguna fecha estimada sin tu '
                        'confirmación.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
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
                icon: const Icon(Icons.event_rounded),
                label: Text(
                  _pregnancyLmpConfirmed
                      ? 'FUM confirmada: ${LocalDateUtil.formatShortEs(_pregnancyLmpIso)}'
                      : 'Elegir fecha de última regla (FUM)',
                ),
              ),
            ],
          ],
        );
    }
  }

  Widget _goalTile(UserGoalMode mode, String title, String subtitle) {
    final selected = _goalMode == mode;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: selected ? Theme.of(context).colorScheme.primaryContainer : null,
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
              } else if (v == UserGoalMode.hormonalLargaDuracion) {
                _contraceptiveMethod = 'implante';
              }
            });
          }
        },
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
      ),
    );
  }
}
