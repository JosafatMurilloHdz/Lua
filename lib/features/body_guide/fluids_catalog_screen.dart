import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../cycle_engine/models/cycle_models.dart';
import 'fluids_catalog_data.dart';

/// Catálogo visual de los 12 fluidos cervicales y tipos de sangrado,
/// conectado directamente con el registro diario y el reajuste prudente de ventana fértil.
class FluidsCatalogScreen extends ConsumerStatefulWidget {
  const FluidsCatalogScreen({super.key});

  @override
  ConsumerState<FluidsCatalogScreen> createState() => _FluidsCatalogScreenState();
}

class _FluidsCatalogScreenState extends ConsumerState<FluidsCatalogScreen> {
  String _filter = 'todos';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = kFluidsCatalog.where((item) {
      if (_filter == 'fertil') return item.severity == FluidAlertSeverity.fertilePeak;
      if (_filter == 'sangrado') return item.isBleeding;
      if (_filter == 'alerta') {
        return item.severity == FluidAlertSeverity.medicalAlert ||
            item.severity == FluidAlertSeverity.priorityAlert;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo de Fluidos y Sangrado')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _filterChip('todos', 'Todos (12)'),
                const SizedBox(width: 8),
                _filterChip('fertil', 'Flujo fértil'),
                const SizedBox(width: 8),
                _filterChip('sangrado', 'Sangrados'),
                const SizedBox(width: 8),
                _filterChip('alerta', 'Señales de alerta'),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final item = filtered[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SvgPicture.string(item.svgIcon, width: 52, height: 52),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.title, style: theme.textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  _severityBadge(item.severity),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('Apariencia y textura: ${item.appearanceTexture}',
                            style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 6),
                        Text('Qué suele significar: ${item.bodyMeaning}',
                            style: theme.textTheme.bodyLarge),
                        const SizedBox(height: 6),
                        Text(
                          item.suggestedAction,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: _severityColor(item.severity),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.tonalIcon(
                            onPressed: () => _registerFluidToday(context, item),
                            icon: const Icon(Icons.add_task_rounded, size: 18),
                            label: const Text('Registrar hoy'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String key, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == key,
      onSelected: (_) => setState(() => _filter = key),
    );
  }

  Widget _severityBadge(FluidAlertSeverity s) {
    final (label, color) = switch (s) {
      FluidAlertSeverity.normal => ('Fisiológico normal', LuaColors.calmFollicular.accessibleText),
      FluidAlertSeverity.fertilePeak => ('Señal fértil alta', LuaColors.fertile.accessibleText),
      FluidAlertSeverity.watch => ('Vigilancia suave', LuaColors.pregnancyPostpartum.accessibleText),
      FluidAlertSeverity.medicalAlert => ('Alerta médica', LuaColors.menstrual.accessibleText),
      FluidAlertSeverity.priorityAlert => ('Alerta prioritaria', const Color(0xFF991B1B)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }

  Color _severityColor(FluidAlertSeverity s) {
    switch (s) {
      case FluidAlertSeverity.normal:
        return LuaColors.calmFollicular.accessibleText;
      case FluidAlertSeverity.fertilePeak:
        return LuaColors.fertile.accessibleText;
      case FluidAlertSeverity.watch:
        return LuaColors.pregnancyPostpartum.accessibleText;
      case FluidAlertSeverity.medicalAlert:
      case FluidAlertSeverity.priorityAlert:
        return LuaColors.menstrual.accessibleText;
    }
  }

  Future<void> _registerFluidToday(BuildContext context, FluidCatalogItem item) async {
    final today = ref.read(todayIsoProvider);
    final db = ref.read(appDatabaseProvider);
    final profile = ref.read(userProfileProvider).valueOrNull;
    final goalMode = UserGoalMode.fromDb(profile?.modoObjetivo ?? 'ciclo');

    if (item.isBleeding) {
      final isSpotting = item.id == 'rosado_spotting' || item.id == 'marron_oxidado';
      final isPregnant = goalMode == UserGoalMode.embarazo;
      await ref.read(periodDomainServiceProvider).logDailyBleeding(
            dateIso: today,
            intensity: isSpotting ? 1 : 2,
            isSpotting: isSpotting,
            bleedingType: item.dbCategory,
            startPeriodIfFlow: !isSpotting && !isPregnant,
          );
      if (isPregnant && context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Sangrado durante el embarazo'),
            content: const Text(
              'El sangrado vaginal durante el embarazo es una señal que conviene comentar cuanto antes con tu médica u obstetra para descartar complicaciones. Lúa guardó la nota sin alterar tu seguimiento gestacional.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
        return;
      }
    } else {
      await db.transaction(() async {
        await (db.delete(db.fluidosRegistrados)..where((t) => t.fecha.equals(today))).go();
        await db.into(db.fluidosRegistrados).insert(
              FluidosRegistradosCompanion.insert(
                fecha: today,
                categoriaFluido: item.dbCategory,
                colorObservado: Value(item.id),
                olorInusual: Value(
                  item.id != 'blanco_grumoso' &&
                      (item.severity == FluidAlertSeverity.medicalAlert ||
                          item.severity == FluidAlertSeverity.priorityAlert),
                ),
              ),
            );
      });
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            item.severity == FluidAlertSeverity.fertilePeak
                ? '"${item.title}" guardado. Ventana fértil actualizada si aplica.'
                : '"${item.title}" guardado para hoy.',
          ),
        ),
      );
    }
  }
}
