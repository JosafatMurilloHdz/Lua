import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../cycle_engine/models/cycle_models.dart';
import '../health_alerts/gynecological_pdf_service.dart';
import '../health_alerts/health_alerts_detector.dart';
import '../wellness/cramps_relief_screen.dart';
import '../wellness/share_mood_card_dialog.dart';
import 'fertility_nutrition_screen.dart';
import 'fluids_catalog_screen.dart';
import 'pregnancy_journey_screen.dart';

/// Pestaña Mi Cuerpo (v1.x): catálogo ilustrado de fluidos cervicales y sangrados,
/// detector local de patrones preventivos, exportador PDF offline, modo de alivio para
/// cólicos 4-7-8 y tarjeta discreta para compartir estado.
class BodyGuideScreen extends ConsumerWidget {
  const BodyGuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(cycleAnalysisProvider);
    final periods = ref.watch(confirmedPeriodsProvider).valueOrNull ?? const [];
    final symptoms = ref.watch(symptomsProvider).valueOrNull ?? const [];
    final fluids = ref.watch(fluidsProvider).valueOrNull ?? const [];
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
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Cuerpo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          if (alerts.isNotEmpty) ...[
            Text('Observaciones preventivas de tu historial',
                style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final a in alerts)
              Card(
                color: a.level == PreventiveAlertLevel.priorityCare
                    ? LuaColors.menstrual.background
                    : LuaColors.pregnancyPostpartum.background,
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            a.level == PreventiveAlertLevel.priorityCare
                                ? Icons.medical_services_rounded
                                : Icons.health_and_safety_outlined,
                            color: a.level == PreventiveAlertLevel.priorityCare
                                ? LuaColors.menstrual.accessibleText
                                : LuaColors.pregnancyPostpartum.accessibleText,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              a.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: a.level == PreventiveAlertLevel.priorityCare
                                    ? LuaColors.menstrual.accessibleText
                                    : LuaColors.pregnancyPostpartum.accessibleText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        a.summary,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: LuaColors.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Preguntas útiles para tu consulta:',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: LuaColors.inkPrimary,
                        ),
                      ),
                      for (final q in a.questionsForDoctor)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            '• $q',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: LuaColors.inkPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
          ],

          _HubCard(
            icon: Icons.child_friendly_rounded,
            color: LuaColors.pregnancyPostpartum.accessibleText,
            bgColor: LuaColors.pregnancyPostpartum.background,
            title: '¿Qué pasa antes, durante y después del embarazo?',
            subtitle:
                'Recorrido interactivo offline: fases del ciclo, semanas 1 a 40 con signos de alarma, posparto completo y salida respetuosa ante pérdida.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PregnancyJourneyScreen()),
            ),
          ),

          _HubCard(
            icon: Icons.spa_rounded,
            color: LuaColors.fertile.accessibleText,
            bgColor: LuaColors.fertile.background,
            title: 'Fertilidad y alimentación basada en evidencia',
            subtitle:
                'Ventana óptima de concepción, checklist preconcepcional interactivo y nutrición clínica práctica para cólicos y SPM.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const FertilityNutritionScreen()),
            ),
          ),

          _HubCard(
            icon: Icons.water_drop_rounded,
            color: LuaColors.fertile.accessibleText,
            bgColor: LuaColors.fertile.background,
            title: 'Catálogo ilustrado de fluidos y sangrado',
            subtitle:
                '12 tipos visuales con textura, significado hormonal, señales de alerta y registro en un toque.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const FluidsCatalogScreen()),
            ),
          ),

          _HubCard(
            icon: Icons.self_improvement_rounded,
            color: LuaColors.menstrual.accessibleText,
            bgColor: LuaColors.menstrual.background,
            title: 'Modo de Alivio Rápido (Cólicos y SPM)',
            subtitle:
                'Respiración diafragmática guiada 4-7-8, 3 posturas ilustradas para relajar la pelvis y consejos de calor.',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const CrampsReliefScreen()),
            ),
          ),

          _HubCard(
            icon: Icons.picture_as_pdf_rounded,
            color: LuaColors.ovulation.accessibleText,
            bgColor: LuaColors.ovulation.background,
            title: 'Exportar Informe Ginecológico en PDF',
            subtitle:
                'Resumen clínico 100 % offline de tus últimos 6 o 12 meses con borrado automático de copia temporal.',
            onTap: () => _exportPdfDialog(context, ref, analysis),
          ),

          _HubCard(
            icon: Icons.favorite_outline_rounded,
            color: LuaColors.calmFollicular.accessibleText,
            bgColor: LuaColors.calmFollicular.background,
            title: 'Compartir mi estado de hoy (discreto)',
            subtitle:
                'Envía un mensaje breve y cálido a tu pareja sin crear cuentas ni servidores externos.',
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => const ShareMoodCardDialog(),
            ),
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'El PDF se genera 100 % sin conexión y sale sin cifrar para que puedas imprimirlo o mostrarlo en consulta. Al cerrar la hoja de compartir, Lúa eliminará de inmediato la copia temporal de la caché.',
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
    if (proceed != true) return;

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
    }
  }
}

class _HubCard extends StatelessWidget {
  const _HubCard({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color bgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(subtitle, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
