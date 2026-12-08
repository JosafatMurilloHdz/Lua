import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_alert_card.dart';
import '../../core/ui/lua_button.dart';
import '../../core/ui/lua_section_header.dart';
import '../cloud_sync/google_drive_backup_service.dart';
import '../cycle_engine/models/cycle_models.dart';
import '../daily_logger/daily_logger_sheet.dart';
import 'widgets/hormone_curves_chart.dart';

/// Detalle "Resumen del ciclo" (PLAN.md §5.1): la vista principal de Hoy se
/// mantiene ligera — estado, CTA, una alerta e historias — y todo el contenido
/// de referencia (curvas hormonales, números del ciclo, recordatorios y
/// alertas informativas) vive aquí, a un toque de distancia.
class CycleSummaryScreen extends ConsumerWidget {
  const CycleSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final todayIso = ref.watch(todayIsoProvider);
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final analysis = ref.watch(cycleAnalysisProvider);
    final today = analysis.todayStatus;
    final goalMode = UserGoalMode.fromDb(profile?.modoObjetivo ?? 'ciclo');
    final periods = ref.watch(confirmedPeriodsProvider).valueOrNull ?? const [];
    final hasOpenPeriod = periods.any((p) => p.fechaFin == null);
    final ovulationPal = LuaTokens.phaseOf(bright, LuaVisualPhase.ovulation);

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen del ciclo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        children: [
          const LuaSectionHeader(title: 'El día de hoy en detalle'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocalDateUtil.formatShortEs(today.dateIso),
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(today.primaryTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(today.subtitle, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 6),
                  Text(today.probabilityContext,
                      style: theme.textTheme.bodyMedium),
                  if (today.protectionNote != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.shield_outlined,
                            size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            today.protectionNote!,
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Gráfica ilustrativa de las 4 curvas hormonales (solo si aplica al modo).
          if (HormoneCurvesReferenceCard.shouldShowForMode(goalMode)) ...[
            HormoneCurvesReferenceCard(
              goalMode: goalMode,
              cycleDay: today.cycleDayNumber ?? 1,
              cycleLength: analysis.estimatedCycleLength,
            ),
            const SizedBox(height: 24),
          ],

          const LuaSectionHeader(title: 'Tus números'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ciclo estimado', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 4),
                        Text(
                          '${analysis.estimatedCycleLength} días',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          'Variación ±${analysis.standardDeviationDays.toStringAsFixed(1)} d',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Fase lútea', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 4),
                        Text(
                          '${analysis.effectiveLutealLength} días',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          analysis.lutealPersonalizedByBioSignals
                              ? 'Ajustada con LH/TB'
                              : 'Estándar clínico (14 d)',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Gestión de fechas de periodo: fuera de la vista principal.
          if (goalMode != UserGoalMode.embarazo &&
              goalMode != UserGoalMode.posparto) ...[
            const LuaSectionHeader(title: 'Tus periodos'),
            const SizedBox(height: 8),
            LuaButton.secondary(
              label: hasOpenPeriod
                  ? 'Editar fechas de periodo'
                  : 'Registrar periodo',
              icon: hasOpenPeriod
                  ? Icons.edit_calendar_rounded
                  : Icons.water_drop_rounded,
              expanded: true,
              onPressed: () => _handlePeriodAction(context, ref, todayIso),
            ),
            const SizedBox(height: 24),
          ],

          // Recordatorio de conocimiento de mamas (días 7 a 10 del ciclo).
          if (!goalMode.hidesFertilityAndOvulation &&
              today.cycleDayNumber != null &&
              today.cycleDayNumber! >= 7 &&
              today.cycleDayNumber! <= 10) ...[
            const LuaSectionHeader(title: 'Conocimiento de mamas'),
            const SizedBox(height: 8),
            Card(
              color: ovulationPal.background,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.favorite_rounded,
                        color: ovulationPal.accessibleText),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ventana cómoda de conocimiento de mamas (días 7–10)',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: ovulationPal.accessibleText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'En estos días suele bajar la sensibilidad hormonal. Familiarizarte con el aspecto y textura habituales de tu tejido mamario ayuda a notar cualquier cambio nuevo y comentarlo en consulta.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Alertas informativas que no ocupan la vista principal.
          if (analysis.suggestCloseOpenPeriod) ...[
            LuaAlertCard(
              level: LuaAlertLevel.informative,
              title: '¿Ya terminó tu periodo actual?',
              body:
                  'Superó tu duración habitual; puedes cerrarlo para mantener tus estadísticas precisas.',
              actions: [
                LuaButton.text(
                  label: 'Cerrar hoy',
                  onPressed: () => _handlePeriodAction(context, ref, todayIso),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (analysis.delayGuidanceMessage != null) ...[
            LuaAlertCard(
              level: LuaAlertLevel.informative,
              title: 'Orientación sobre tu retraso',
              body: analysis.delayGuidanceMessage!,
            ),
            const SizedBox(height: 12),
          ],
          if (analysis.showEmergencyContraceptionCard &&
              analysis.emergencyContraceptionReason != null) ...[
            LuaAlertCard(
              level: LuaAlertLevel.consultationSuggested,
              title: 'Anticoncepción de emergencia',
              body: analysis.emergencyContraceptionReason!,
            ),
          ],
        ],
      ),
    );
  }

  /// Gestión de periodo desde el resumen: si hay periodo abierto ofrece
  /// cerrarlo hoy, editar su fecha de inicio o registrar flujo; si no, inicia hoy.
  Future<void> _handlePeriodAction(
    BuildContext context,
    WidgetRef ref,
    String todayIso,
  ) async {
    final periods =
        ref.read(confirmedPeriodsProvider).valueOrNull ?? const [];
    final openPeriods = periods.where((p) => p.fechaFin == null).toList();
    final openPeriod = openPeriods.isNotEmpty ? openPeriods.last : null;

    if (openPeriod != null) {
      final choice = await showModalBottomSheet<String>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Periodo en curso',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Inició el ${LocalDateUtil.formatShortEs(openPeriod.fechaInicio)}.',
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                LuaButton.primary(
                  onPressed: () => Navigator.pop(ctx, 'close_today'),
                  icon: Icons.check_circle_outline_rounded,
                  expanded: true,
                  label: 'Mi periodo terminó hoy',
                ),
                const SizedBox(height: 8),
                LuaButton.secondary(
                  onPressed: () => Navigator.pop(ctx, 'edit_start'),
                  icon: Icons.edit_calendar_rounded,
                  expanded: true,
                  label: 'Cambiar fecha de inicio',
                ),
                const SizedBox(height: 8),
                LuaButton.tonal(
                  onPressed: () => Navigator.pop(ctx, 'log_flow'),
                  icon: Icons.water_drop_outlined,
                  expanded: true,
                  label: 'Registrar flujo o síntomas de hoy',
                ),
              ],
            ),
          ),
        ),
      );

      if (choice == 'close_today') {
        await ref.read(periodDomainServiceProvider).endPeriod(
              periodId: openPeriod.idPeriodo,
              endDateIso: todayIso,
            );
        _silentCriticalBackup(ref);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Periodo cerrado hoy.')),
          );
        }
      } else if (choice == 'edit_start' && context.mounted) {
        final now = DateTime.now();
        DateTime initial;
        try {
          initial = LocalDateUtil.parseUtc(openPeriod.fechaInicio);
        } catch (_) {
          initial = now;
        }
        if (initial.isAfter(now)) initial = now;
        final picked = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: now.subtract(const Duration(days: 365)),
          lastDate: now,
          locale: const Locale('es'),
          helpText: 'Fecha de inicio del periodo',
        );
        if (picked != null) {
          await ref.read(periodDomainServiceProvider).updatePeriodDates(
                periodId: openPeriod.idPeriodo,
                startDateIso: LocalDateUtil.toIso(picked),
                endDateIso: openPeriod.fechaFin,
              );
          _silentCriticalBackup(ref);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Fecha de inicio actualizada.')),
            );
          }
        }
      } else if (choice == 'log_flow' && context.mounted) {
        await showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => DailyLoggerSheet(initialDateIso: todayIso),
        );
      }
      return;
    }

    await ref
        .read(periodDomainServiceProvider)
        .startPeriod(startDateIso: todayIso);
    _silentCriticalBackup(ref);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Periodo confirmado para hoy. Proyecciones recalculadas.'),
        ),
      );
    }
  }

  void _silentCriticalBackup(WidgetRef ref) {
    final db = ref.read(appDatabaseProvider);
    final keyMgr = ref.read(localKeyManagerProvider);
    GoogleDriveBackupService(db: db, keyManager: keyMgr)
        .runSilentBackgroundBackup()
        .catchError((_) => false);
  }
}
