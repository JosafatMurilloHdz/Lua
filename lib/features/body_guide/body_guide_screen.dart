import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_alert_card.dart';
import '../../core/ui/lua_button.dart';
import '../../core/ui/lua_card.dart';
import '../../core/ui/lua_empty_state.dart';
import '../../core/ui/lua_section_header.dart';
import '../../shared/widgets/incognito_text_field.dart';
import '../cycle_engine/models/cycle_models.dart';
import '../health_alerts/gynecological_pdf_service.dart';
import '../health_alerts/health_alerts_detector.dart';
import '../wellness/cramps_relief_screen.dart';
import '../wellness/share_mood_card_dialog.dart';
import 'fertility_nutrition_screen.dart';
import 'fluids_catalog_screen.dart';
import 'pregnancy_journey_screen.dart';

/// Pestaña Mi Cuerpo (PLAN.md §5.7): buscador de contenidos, resumen
/// colapsable de observaciones preventivas y accesos recomendados según el
/// modo de la usuaria. Nada de superficies claras hardcodeadas en modo oscuro.
class BodyGuideScreen extends ConsumerStatefulWidget {
  const BodyGuideScreen({super.key});

  @override
  ConsumerState<BodyGuideScreen> createState() => _BodyGuideScreenState();
}

class _BodyGuideScreenState extends ConsumerState<BodyGuideScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  /// `null` = aún sin interacción: se expande solo si hay alerta prioritaria.
  bool? _alertsExpandedByUser;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Normaliza para búsqueda sin acentos ni mayúsculas (mismo criterio que el
  /// buscador de síntomas del registro rápido).
  static String _normalize(String v) => v
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u')
      .replaceAll('ñ', 'n')
      .trim();

  static PhasePalette _lightPhaseFor(LuaVisualPhase phase) => switch (phase) {
        LuaVisualPhase.menstrual => LuaColors.menstrual,
        LuaVisualPhase.calmFollicular => LuaColors.calmFollicular,
        LuaVisualPhase.fertile => LuaColors.fertile,
        LuaVisualPhase.ovulation => LuaColors.ovulation,
        LuaVisualPhase.pregnancyPostpartum => LuaColors.pregnancyPostpartum,
      };

  static PhasePalette _phasePaletteOf(Brightness bright, LuaVisualPhase phase) =>
      bright == Brightness.dark
          ? LuaTokens.darkPhaseFor(phase)
          : _lightPhaseFor(phase);

  LuaAlertLevel _alertLevelOf(PreventiveAlertLevel level) => switch (level) {
        PreventiveAlertLevel.informative => LuaAlertLevel.informative,
        PreventiveAlertLevel.consultationSuggested =>
          LuaAlertLevel.consultationSuggested,
        PreventiveAlertLevel.priorityCare => LuaAlertLevel.priorityCare,
      };

  @override
  Widget build(BuildContext context) {
    final analysis = ref.watch(cycleAnalysisProvider);
    final periods = ref.watch(confirmedPeriodsProvider).valueOrNull ?? const [];
    final symptoms = ref.watch(symptomsProvider).valueOrNull ?? const [];
    final fluids = ref.watch(fluidsProvider).valueOrNull ?? const [];
    final goalMode =
        UserGoalMode.fromDb(ref.watch(userProfileProvider).valueOrNull?.modoObjetivo ?? 'ciclo');
    final theme = Theme.of(context);

    final alerts = HealthAlertsDetector().evaluate(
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
      symptoms: symptoms
          .map(
            (s) => SymptomFactInput(
              dateIso: s.fecha,
              code: s.codigoSintoma,
              category: s.categoria,
              intensity: s.intensidad1A10,
            ),
          )
          .toList(),
      fluids: fluids
          .map(
            (f) => FluidFactInput(
              dateIso: f.fecha,
              category: f.categoriaFluido,
              unusualOdor: f.olorInusual,
            ),
          )
          .toList(),
      todayIso: ref.watch(todayIsoProvider),
      goalMode: goalMode,
    );

    final query = _normalize(_searchQuery);
    final searching = query.isNotEmpty;

    // Guías clínicas (categorías para el buscador, UI-060).
    final guides = <_ContentEntry>[
      _ContentEntry(
        icon: Icons.child_friendly_rounded,
        phase: LuaVisualPhase.pregnancyPostpartum,
        title: 'Embarazo: antes, durante y después',
        subtitle:
            'Recorrido interactivo offline: fases del ciclo, semanas 1 a 40 con signos de alarma, posparto completo y salida respetuosa ante pérdida.',
        keywords: const [
          'embarazo', 'parto', 'posparto', 'trimestre', 'semanas', 'bebe',
          'perdida', 'gestacional', 'utero', 'alarma',
        ],
        recommendedFor: const {
          UserGoalMode.embarazo,
          UserGoalMode.posparto,
        },
        onTap: () => _push(const PregnancyJourneyScreen()),
      ),
      _ContentEntry(
        icon: Icons.spa_rounded,
        phase: LuaVisualPhase.fertile,
        title: 'Fertilidad y alimentación basada en evidencia',
        subtitle:
            'Ventana óptima de concepción, checklist preconcepcional interactivo y nutrición clínica práctica para cólicos y SPM.',
        keywords: const [
          'fertilidad', 'concepcion', 'ventana', 'alimentacion', 'nutricion',
          'checklist', 'preconcepcional', 'colicos', 'spm', 'ovulacion',
        ],
        recommendedFor: const {UserGoalMode.fertilidad},
        onTap: () => _push(const FertilityNutritionScreen()),
      ),
      _ContentEntry(
        icon: Icons.water_drop_rounded,
        phase: LuaVisualPhase.ovulation,
        title: 'Catálogo ilustrado de fluidos y sangrado',
        subtitle:
            '12 tipos visuales con textura, significado hormonal, señales de alerta y registro con confirmación.',
        keywords: const [
          'fluidos', 'sangrado', 'flujo', 'moco', 'cervical', 'manchado',
          'spotting', 'catalogo', 'secrecion',
        ],
        recommendedFor: const {
          UserGoalMode.hormonalConPausa,
          UserGoalMode.hormonalContinuo,
          UserGoalMode.hormonalLargaDuracion,
          UserGoalMode.diuCobre,
        },
        onTap: () => _push(const FluidsCatalogScreen()),
      ),
      _ContentEntry(
        icon: Icons.self_improvement_rounded,
        phase: LuaVisualPhase.menstrual,
        title: 'Modo de Alivio Rápido (Cólicos y SPM)',
        subtitle:
            'Respiración diafragmática guiada 4-7-8, 3 posturas ilustradas para relajar la pelvis y consejos de calor.',
        keywords: const [
          'alivio', 'colicos', 'spm', 'respiracion', '478', 'relajacion',
          'calor', 'posturas', 'dolor',
        ],
        recommendedFor: const {},
        onTap: () => _push(const CrampsReliefScreen()),
      ),
      _ContentEntry(
        icon: Icons.picture_as_pdf_rounded,
        phase: LuaVisualPhase.calmFollicular,
        title: 'Exportar Informe Ginecológico en PDF',
        subtitle:
            'Resumen clínico 100 % offline de tus últimos 6 o 12 meses con borrado automático de copia temporal.',
        keywords: const [
          'pdf', 'informe', 'ginecologico', 'exportar', 'consulta',
          'imprimir', 'clinico', 'resumen',
        ],
        recommendedFor: const {},
        onTap: () => _exportPdfDialog(context, ref, analysis),
      ),
    ];

    // Acción personal, secundaria y discreta (PLAN.md §5.7): nunca al mismo
    // nivel que una guía clínica.
    final personal = <_ContentEntry>[
      _ContentEntry(
        icon: Icons.favorite_outline_rounded,
        phase: LuaVisualPhase.fertile,
        title: 'Compartir mi estado de hoy (discreto)',
        subtitle:
            'Envía un mensaje breve y cálido a tu pareja sin crear cuentas ni servidores externos.',
        keywords: const ['compartir', 'estado', 'pareja', 'mensaje', 'discreto'],
        recommendedFor: const {},
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => const ShareMoodCardDialog(),
        ),
      ),
    ];

    bool matches(_ContentEntry e) {
      if (e.title.toLowerCase().contains(query) ||
          e.subtitle.toLowerCase().contains(query)) {
        return true;
      }
      return e.keywords.any((k) => k.contains(query));
    }

    // Contenido recomendado según el modo (PLAN.md §5.7): primero lo útil
    // para el momento actual de la usuaria, sin ocultar el resto.
    List<_ContentEntry> recommendedFirst(List<_ContentEntry> list) {
      final recommended =
          list.where((e) => e.recommendedFor.contains(goalMode)).toList();
      if (recommended.isEmpty) return list;
      final rest = list.where((e) => !e.recommendedFor.contains(goalMode)).toList();
      return [...recommended, ...rest];
    }

    final orderedGuides = recommendedFirst(guides);
    final matched = searching
        ? [...orderedGuides, ...personal].where(matches).toList()
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Cuerpo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          // Buscador de contenidos (UI-060): filtra guías y herramientas.
          IncognitoTextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Buscar guía, fluido, alivio, informe…',
              isDense: true,
            ),
          ),
          const SizedBox(height: LuaSpacing.md),

          if (searching) ...[
            if (matched!.isEmpty)
              // Estado `busquedaVacia` (PLAN.md §5.7).
              LuaEmptyState(
                icon: Icons.search_off_rounded,
                title: 'Sin resultados',
                description:
                    'Ninguna guía o herramienta coincide con “$_searchQuery”. Prueba con otra palabra.',
                expanded: false,
              )
            else ...[
              LuaSectionHeader(title: 'Resultados de la búsqueda'),
              const SizedBox(height: LuaSpacing.sm),
              for (final e in matched)
                _HubCard(
                  entry: e,
                  recommended: e.recommendedFor.contains(goalMode),
                ),
            ],
          ] else ...[
            _buildAlertsSection(theme, alerts),
            const SizedBox(height: LuaSpacing.lg),
            LuaSectionHeader(title: 'Guías de salud'),
            const SizedBox(height: LuaSpacing.sm),
            for (final e in orderedGuides)
              _HubCard(
                entry: e,
                recommended: e.recommendedFor.contains(goalMode),
              ),
            const SizedBox(height: LuaSpacing.lg),
            LuaSectionHeader(title: 'Para ti'),
            const SizedBox(height: LuaSpacing.sm),
            for (final e in personal) _HubCard(entry: e, recommended: false),
          ],
        ],
      ),
    );
  }

  void _push(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  /// Resumen colapsable de observaciones preventivas (UI-060): una línea por
  /// defecto, detalle a pedido. Una alerta prioritaria sí se expande sola.
  Widget _buildAlertsSection(ThemeData theme, List<PreventiveHealthAlert> alerts) {
    final hasPriority =
        alerts.any((a) => a.level == PreventiveAlertLevel.priorityCare);
    final expanded = _alertsExpandedByUser ?? hasPriority;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LuaSectionHeader(
          title: 'Tus observaciones preventivas',
          action: alerts.isNotEmpty && expanded
              ? LuaButton.text(
                  label: 'Ocultar',
                  onPressed: () =>
                      setState(() => _alertsExpandedByUser = false),
                )
              : null,
        ),
        const SizedBox(height: LuaSpacing.sm),
        if (alerts.isEmpty)
          // Estado `sinAlertas`: sin datos inventados y sin falsa seguridad.
          LuaAlertCard(
            level: LuaAlertLevel.informative,
            title: 'Sin observaciones preventivas por ahora',
            body:
                'Cuando registres periodos, síntomas o fluidos, aquí verás un resumen de patrones útiles para tu consulta. '
                '“Sin pendientes” no significa “día seguro”.',
          )
        else if (!expanded)
          LuaCard(
            onTap: () => setState(() => _alertsExpandedByUser = true),
            child: Row(
              children: [
                Icon(
                  Icons.health_and_safety_outlined,
                  size: 24,
                  color: theme.colorScheme.onSurface,
                ),
                const SizedBox(width: LuaSpacing.md),
                Expanded(
                  child: Text(
                    '${alerts.length} observacion${alerts.length == 1 ? '' : 'es'} '
                    'preventiva${alerts.length == 1 ? '' : 's'} de tu historial',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const Icon(Icons.expand_more_rounded),
              ],
            ),
          )
        else
          for (final a in alerts) ...[
            LuaAlertCard(
              level: _alertLevelOf(a.level),
              title: a.title,
              body: a.summary,
              actions: [
                LuaButton.text(
                  label: 'Ver preguntas para tu consulta',
                  icon: Icons.help_outline_rounded,
                  onPressed: () => _showQuestionsForDoctor(a),
                ),
              ],
            ),
            const SizedBox(height: LuaSpacing.md),
          ],
      ],
    );
  }

  Future<void> _showQuestionsForDoctor(PreventiveHealthAlert alert) async {
    final theme = Theme.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(alert.title),
        // Scrollable (UI-070): con texto grande del sistema no debe
        // desbordarse el diálogo.
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              Text(alert.summary, style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: LuaSpacing.lg),
              Text(
                'Preguntas útiles para tu consulta:',
                style: Theme.of(ctx)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: theme.colorScheme.primary),
              ),
              for (final q in alert.questionsForDoctor)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('• $q'),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdfDialog(
    BuildContext context,
    WidgetRef ref,
    CycleAnalysisSummary analysis,
  ) async {
    var months = 6;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Informe Ginecológico en PDF'),
          // Scrollable + progreso (UI-070): reflow con texto del sistema grande.
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'El PDF se genera 100 % sin conexión y sale sin cifrar para que puedas imprimirlo o mostrarlo en consulta. '
                  'Al cerrar la hoja de compartir, Lúa eliminará de inmediato la copia temporal de la caché.',
                ),
                const SizedBox(height: 12),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 6, label: Text('6 meses')),
                    ButtonSegment(value: 12, label: Text('12 meses')),
                  ],
                  selected: {months},
                  onSelectionChanged: (s) => setState(() => months = s.first),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Generar PDF'),
            ),
          ],
        ),
      ),
    );
    if (proceed != true || !context.mounted) return;

    // Progreso visible y no descartable mientras genera (UI-070): nunca una
    // pantalla congelada sin explicación.
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            content: Row(
              children: [
                const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
                const SizedBox(width: LuaSpacing.lg),
                Expanded(child: Text('Generando tu informe…')),
              ],
            ),
          ),
        ),
      ),
    );
    try {
      await GynecologicalPdfService(
        biometricLockService: ref.read(biometricLockServiceProvider),
      ).exportAndShareFromDatabase(
        db: ref.read(appDatabaseProvider),
        analysis: analysis,
        monthsRange: months,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo generar o compartir el informe PDF. Intenta de nuevo.'),
          ),
        );
      }
    } finally {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }
}

/// Entrada de contenido del hub con categorías para el buscador (UI-060).
class _ContentEntry {
  const _ContentEntry({
    required this.icon,
    required this.phase,
    required this.title,
    required this.subtitle,
    required this.keywords,
    required this.recommendedFor,
    required this.onTap,
  });

  final IconData icon;
  final LuaVisualPhase phase;
  final String title;
  final String subtitle;
  final List<String> keywords;
  final Set<UserGoalMode> recommendedFor;
  final VoidCallback onTap;
}

class _HubCard extends StatelessWidget {
  const _HubCard({required this.entry, required this.recommended});

  final _ContentEntry entry;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    // Fase clara en modo claro y nocturna en modo oscuro (PLAN.md §5.7):
    // sin superficies claras hardcodeadas en oscuro.
    final palette =
        _BodyGuideScreenState._phasePaletteOf(bright, entry.phase);

    return Padding(
      padding: const EdgeInsets.only(bottom: LuaSpacing.md),
      child: LuaCard(
        onTap: entry.onTap,
        backgroundColor: palette.background,
        borderColor: palette.surfaceTint,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: palette.surfaceTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(entry.icon, color: palette.accessibleText),
            ),
            const SizedBox(width: LuaSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (recommended) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surfaceTint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Recomendado para ti',
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: palette.accessibleText),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(entry.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(
                    entry.subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
