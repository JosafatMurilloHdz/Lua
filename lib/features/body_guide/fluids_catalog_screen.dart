import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_alert_card.dart';
import '../../core/ui/lua_button.dart';
import '../../core/ui/lua_card.dart';
import '../cycle_engine/models/cycle_models.dart';
import 'fluids_catalog_data.dart';

/// Catálogo de fluidos y sangrado (PLAN.md §5.8): filtros, tarjetas compactas
/// con detalle separado del registro (UI-061), confirmación de reemplazo con
/// fecha elegible y deshacer (UI-062) y acción médica inmediata para las
/// alertas (UI-063). Un periodo nunca se inicia por accidente.
class FluidsCatalogScreen extends ConsumerStatefulWidget {
  const FluidsCatalogScreen({super.key});

  @override
  ConsumerState<FluidsCatalogScreen> createState() =>
      _FluidsCatalogScreenState();
}

class _FluidsCatalogScreenState extends ConsumerState<FluidsCatalogScreen> {
  String _filter = 'todos';

  bool _isSpottingItem(FluidCatalogItem item) =>
      item.id == 'rosado_spotting' || item.id == 'marron_oxidado';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final todayIso = ref.watch(todayIsoProvider);
    final fluids = ref.watch(fluidsProvider).valueOrNull ?? const [];
    final logs = ref.watch(dailyLogsProvider).valueOrNull ?? const [];
    final filtered = kFluidsCatalog.where((item) {
      if (_filter == 'fertil') {
        return item.severity == FluidAlertSeverity.fertilePeak;
      }
      if (_filter == 'sangrado') return item.isBleeding;
      if (_filter == 'alerta') {
        return item.severity == FluidAlertSeverity.medicalAlert ||
            item.severity == FluidAlertSeverity.priorityAlert;
      }
      return true;
    }).toList();

    // Registro actual del día (PLAN.md §5.8): nunca se registran dos cosas
    // sin saberlo.
    FluidosRegistrado? todayFluidRow;
    for (final f in fluids) {
      if (f.fecha == todayIso) {
        todayFluidRow = f;
        break;
      }
    }
    RegistrosDiario? todayBleedingRow;
    for (final l in logs) {
      if (l.fecha == todayIso) {
        todayBleedingRow = l;
        break;
      }
    }
    final hasBleedingToday = todayBleedingRow != null &&
        (todayBleedingRow.intensidadSangrado > 0 || todayBleedingRow.esSpotting);

    String? todayLabel;
    if (todayFluidRow != null) {
      final byColor = kFluidsCatalog
          .where((i) =>
              todayFluidRow!.colorObservado.isNotEmpty &&
              i.id == todayFluidRow.colorObservado)
          .toList();
      if (byColor.isNotEmpty) {
        todayLabel = byColor.first.title;
      } else {
        final byCategory = kFluidsCatalog
            .where((i) => !i.isBleeding && i.dbCategory == todayFluidRow!.categoriaFluido)
            .toList();
        todayLabel = byCategory.isNotEmpty
            ? byCategory.first.title
            : todayFluidRow.categoriaFluido.replaceAll('_', ' ');
      }
    }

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
          if (todayLabel != null || hasBleedingToday)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: LuaAlertCard(
                level: LuaAlertLevel.informative,
                title: todayLabel != null && hasBleedingToday
                    ? 'Hoy registraste: $todayLabel y sangrado'
                    : (todayLabel != null
                        ? 'Hoy registraste: $todayLabel'
                        : 'Hoy registraste sangrado'),
                body: todayLabel != null && hasBleedingToday
                    ? 'Puedes quitar solo el fluido o el sangrado si te equivocaste.'
                    : (todayLabel != null
                        ? 'Si registras otro fluido para hoy, te pediremos confirmación para reemplazarlo.'
                        : 'Si registras otro sangrado para hoy, te pediremos confirmación para reemplazarlo.'),
                actions: [
                  if (todayFluidRow != null)
                    LuaButton.text(
                      label: hasBleedingToday ? 'Quitar fluido' : 'Quitar registro de hoy',
                      icon: Icons.undo_rounded,
                      onPressed: () => _removeTodayRecord(
                        fluidRow: todayFluidRow,
                        bleedingRow: null,
                      ),
                    ),
                  if (hasBleedingToday)
                    LuaButton.text(
                      label: todayFluidRow != null ? 'Quitar sangrado' : 'Quitar registro de hoy',
                      icon: Icons.undo_rounded,
                      onPressed: () => _removeTodayRecord(
                        fluidRow: null,
                        bleedingRow: todayBleedingRow,
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final item = filtered[i];
                // Tarjeta compacta (UI-061): tocar la tarjeta abre el detalle,
                // nunca registra. El registro es un botón explícito.
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LuaCard(
                    onTap: () => _showDetail(item),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SvgPicture.string(
                              item.svgIcon,
                              width: 52,
                              height: 52,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  _severityBadge(bright, item.severity),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.appearanceTexture,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: LuaButton.tonal(
                            label: 'Registrar',
                            icon: Icons.add_task_rounded,
                            onPressed: () => _registerFlow(item),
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

  /// Color de severidad por brillo: las alertas usan colores semánticos,
  /// nunca de fase (PLAN.md §2.6).
  Color _severityColor(Brightness bright, FluidAlertSeverity s) => switch (s) {
        FluidAlertSeverity.normal => LuaTokens.inkTertiaryOf(bright),
        FluidAlertSeverity.fertilePeak => _phaseOf(bright).accessibleText,
        FluidAlertSeverity.watch => LuaTokens.semanticWarningOf(bright).on,
        FluidAlertSeverity.medicalAlert =>
          LuaTokens.semanticCriticalOf(bright).on,
        FluidAlertSeverity.priorityAlert =>
          LuaTokens.semanticCriticalOf(bright).on,
      };

  PhasePalette _phaseOf(Brightness bright) =>
      LuaTokens.phaseOf(bright, LuaVisualPhase.fertile);

  Widget _severityBadge(Brightness bright, FluidAlertSeverity s) {
    final (label, color) = switch (s) {
      FluidAlertSeverity.normal => ('Fisiológico normal', _severityColor(bright, s)),
      FluidAlertSeverity.fertilePeak => ('Señal fértil alta', _severityColor(bright, s)),
      FluidAlertSeverity.watch => ('Vigilancia suave', _severityColor(bright, s)),
      FluidAlertSeverity.medicalAlert => ('Alerta médica', _severityColor(bright, s)),
      FluidAlertSeverity.priorityAlert => ('Alerta prioritaria', _severityColor(bright, s)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }

  /// Detalle completo del fluido (UI-061): tocar la tarjeta nunca registra.
  Future<void> _showDetail(FluidCatalogItem item) async {
    final theme = Theme.of(context);
    final bright = theme.brightness;
    final isAlert = item.severity == FluidAlertSeverity.medicalAlert ||
        item.severity == FluidAlertSeverity.priorityAlert;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: LuaRadius.sheetTop),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.string(item.svgIcon, width: 64, height: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        _severityBadge(bright, item.severity),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Apariencia y textura',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Text(item.appearanceTexture, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              Text('Qué suele significar', style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(item.bodyMeaning, style: theme.textTheme.bodyLarge),
              // UI-063: la acción médica inmediata, visible en el detalle.
              if (isAlert) ...[
                const SizedBox(height: 16),
                LuaAlertCard(
                  level: item.severity == FluidAlertSeverity.priorityAlert
                      ? LuaAlertLevel.priorityCare
                      : LuaAlertLevel.consultationSuggested,
                  title: 'Atención médica recomendada',
                  body: item.suggestedAction,
                ),
              ],
              if (item.isBleeding && !_isSpottingItem(item)) ...[
                const SizedBox(height: 16),
                const LuaAlertCard(
                  level: LuaAlertLevel.informative,
                  title: 'Nunca se inicia un periodo por accidente',
                  body:
                      'Al registrar este sangrado te preguntaremos si quieres iniciar tu periodo. Sin tu confirmación, solo queda el registro del día.',
                ),
              ],
              const SizedBox(height: 20),
              LuaButton.primary(
                label: 'Registrar este fluido',
                icon: Icons.add_task_rounded,
                expanded: true,
                onPressed: () {
                  Navigator.pop(ctx);
                  _registerFlow(item);
                },
              ),
              const SizedBox(height: 8),
              LuaButton.text(
                label: 'Cerrar',
                expanded: true,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Registro con confirmación, fecha elegible y deshacer (UI-062). Un
  /// periodo solo se inicia con la casilla explícita (PLAN.md §5.8),
  /// desmarcada por defecto para evitar inicios accidentales.
  Future<void> _registerFlow(FluidCatalogItem item) async {
    final db = ref.read(appDatabaseProvider);
    final domain = ref.read(periodDomainServiceProvider);
    final goalMode = UserGoalMode.fromDb(
      ref.read(userProfileProvider).valueOrNull?.modoObjetivo ?? 'ciclo',
    );

    final isSpotting = _isSpottingItem(item);
    final isPregnancyLike = goalMode == UserGoalMode.embarazo ||
        goalMode == UserGoalMode.posparto;
    final mayStartPeriod = item.isBleeding && !isSpotting && !isPregnancyLike;
    var startPeriod = false;
    var dateIso = ref.read(todayIsoProvider);

    // ¿Ya existe un registro en la fecha? (confirmación de reemplazo)
    FluidosRegistrado? prevFluid;
    RegistrosDiario? prevLog;
    Future<void> loadExisting() async {
      if (item.isBleeding) {
        prevLog = await (db.select(db.registrosDiarios)
              ..where((t) => t.fecha.equals(dateIso))
              ..limit(1))
            .getSingleOrNull();
      } else {
        prevFluid = await (db.select(db.fluidosRegistrados)
              ..where((t) => t.fecha.equals(dateIso))
              ..limit(1))
            .getSingleOrNull();
      }
    }

    await loadExisting();

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
          title: Text('Registrar “${item.title}”'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!item.isBleeding &&
                    prevFluid != null) ...[
                  const Text(
                    'Ya tienes un fluido registrado en esta fecha; el nuevo registro lo reemplazará.',
                  ),
                  const SizedBox(height: 12),
                ],
                if (item.isBleeding &&
                    prevLog != null &&
                    (prevLog!.intensidadSangrado > 0 || prevLog!.esSpotting)) ...[
                  const Text(
                    'Ya tienes un sangrado registrado en esta fecha; el nuevo registro lo reemplazará.',
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Fecha: ${LocalDateUtil.formatDayMonthEs(dateIso)}',
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final now = DateTime.now();
                        DateTime initial;
                        try {
                          initial = LocalDateUtil.parseUtc(dateIso);
                        } catch (_) {
                          initial = now;
                        }
                        if (initial.isAfter(now)) initial = now;
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: initial,
                          firstDate: now.subtract(const Duration(days: 365)),
                          lastDate: now,
                          locale: const Locale('es'),
                          helpText: 'Fecha del registro',
                        );
                        if (picked == null) return;
                        dateIso = LocalDateUtil.toIso(picked);
                        await loadExisting();
                        setDialog(() {});
                      },
                      child: const Text('Cambiar'),
                    ),
                  ],
                ),
                if (mayStartPeriod)
                  CheckboxListTile(
                    value: startPeriod,
                    onChanged: (v) =>
                        setDialog(() => startPeriod = v ?? false),
                    title: const Text('Este sangrado inicia mi periodo'),
                    subtitle: const Text(
                      'Puedes dejarlo sin marcar para registrar solo el día.',
                    ),
                  ),
                if (item.isBleeding && isPregnancyLike)
                  const LuaAlertCard(
                    level: LuaAlertLevel.consultationSuggested,
                    title: 'Durante el embarazo o posparto',
                    body:
                        'El sangrado vaginal en esta etapa merece valoración médica pronta. Lúa guardará el registro sin alterar tu seguimiento gestacional.',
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
              child: const Text('Registrar'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    // Periodos que empiezan ese día antes de la escritura: permite detectar
    // el que esta acción cree y ofrecer deshacerlo de verdad.
    final periodsBefore = await (db.select(db.periodosConfirmados)
          ..where((t) => t.fechaInicio.equals(dateIso)))
        .get();
    final idsBefore = periodsBefore.map((p) => p.idPeriodo).toSet();

    try {
      if (item.isBleeding) {
        await domain.logDailyBleeding(
          dateIso: dateIso,
          intensity: isSpotting ? 1 : 2,
          isSpotting: isSpotting,
          bleedingType: item.dbCategory,
          startPeriodIfFlow: startPeriod,
        );
      } else {
        await db.transaction(() async {
          await (db.delete(db.fluidosRegistrados)
                ..where((t) => t.fecha.equals(dateIso)))
              .go();
          await db.into(db.fluidosRegistrados).insert(
                FluidosRegistradosCompanion.insert(
                  fecha: dateIso,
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
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo guardar el registro. Intenta de nuevo.'),
          ),
        );
      }
      return;
    }

    // Periodo creado por esta acción (si la casilla lo pidió).
    final periodsAfter = await (db.select(db.periodosConfirmados)
          ..where((t) => t.fechaInicio.equals(dateIso)))
        .get();
    final createdPeriodIds = periodsAfter
        .map((p) => p.idPeriodo)
        .where((id) => !idsBefore.contains(id))
        .toSet();

    if (!mounted) return;
    // UI-063: la acción médica inmediata aparece AL REGISTRAR, no solo en el
    // detalle.
    final isAlert = item.severity == FluidAlertSeverity.medicalAlert ||
        item.severity == FluidAlertSeverity.priorityAlert;
    if (isAlert) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: Icon(
            Icons.local_hospital_rounded,
            color: LuaTokens.semanticCriticalOf(
              Theme.of(ctx).brightness,
            ).on,
          ),
          title: Text('Sobre “${item.title}”'),
          content: Text(item.suggestedAction),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
    }
    if (isPregnancyLike && item.isBleeding) {
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Sangrado durante el embarazo o posparto'),
            content: const Text(
              'El sangrado vaginal en esta etapa es una señal que conviene comentar cuanto antes con tu médica u obstetra para descartar complicaciones. '
              'Lúa guardó la nota sin alterar tu seguimiento gestacional.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
      }
    }

    if (!mounted) return;
    final dateLabel = LocalDateUtil.formatDayMonthEs(dateIso);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('“${item.title}” guardado para el $dateLabel.'),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () => _undoRegister(
            item: item,
            dateIso: dateIso,
            prevFluid: prevFluid,
            prevLog: prevLog,
            createdPeriodIds: createdPeriodIds,
          ),
        ),
      ),
    );
  }

  /// Revierte el registro de fluido/sangrado y el periodo que haya creado
  /// (UI-062): deshacer de verdad, no solo el estado visual.
  Future<void> _undoRegister({
    required FluidCatalogItem item,
    required String dateIso,
    required FluidosRegistrado? prevFluid,
    required RegistrosDiario? prevLog,
    required Set<int> createdPeriodIds,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final domain = ref.read(periodDomainServiceProvider);
    try {
      for (final id in createdPeriodIds) {
        await domain.deletePeriod(id);
      }
      if (item.isBleeding) {
        if (prevLog == null) {
          await domain.logDailyBleeding(
            dateIso: dateIso,
            intensity: 0,
            isSpotting: false,
            bleedingType: 'ninguno',
          );
        } else {
          await domain.logDailyBleeding(
            dateIso: dateIso,
            intensity: prevLog.intensidadSangrado,
            isSpotting: prevLog.esSpotting,
            bleedingType: prevLog.tipoSangrado,
          );
        }
      } else {
        await db.transaction(() async {
          await (db.delete(db.fluidosRegistrados)
                ..where((t) => t.fecha.equals(dateIso)))
              .go();
          if (prevFluid != null) {
            await db.into(db.fluidosRegistrados).insert(prevFluid);
          }
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro revertido.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo revertir el registro.'),
          ),
        );
      }
    }
  }

  /// Quita el registro del día desde el banner superior, con deshacer.
  Future<void> _removeTodayRecord({
    required FluidosRegistrado? fluidRow,
    required RegistrosDiario? bleedingRow,
  }) async {
    if (fluidRow == null && bleedingRow == null) return;
    final db = ref.read(appDatabaseProvider);
    final domain = ref.read(periodDomainServiceProvider);
    final dateIso = ref.read(todayIsoProvider);
    try {
      if (fluidRow != null) {
        await (db.delete(db.fluidosRegistrados)
              ..where((t) => t.fecha.equals(dateIso)))
            .go();
      }
      if (bleedingRow != null) {
        await domain.logDailyBleeding(
          dateIso: dateIso,
          intensity: 0,
          isSpotting: false,
          bleedingType: 'ninguno',
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Registro de hoy eliminado.'),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () async {
              try {
                if (fluidRow != null) {
                  await db.into(db.fluidosRegistrados).insert(fluidRow);
                }
                if (bleedingRow != null) {
                  await domain.logDailyBleeding(
                    dateIso: dateIso,
                    intensity: bleedingRow.intensidadSangrado,
                    isSpotting: bleedingRow.esSpotting,
                    bleedingType: bleedingRow.tipoSangrado,
                  );
                }
              } catch (_) {}
            },
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo eliminar el registro de hoy.'),
          ),
        );
      }
    }
  }
}
