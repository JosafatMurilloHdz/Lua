import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import 'knowledge_base_repository.dart';

/// Apartado especial interactivo (100 % sin conexión):
/// “¿Qué pasa dentro de tu cuerpo antes, durante y después del embarazo?”
/// Incluye selector deslizable de las 40 semanas, guía posparto completa y
/// salida discreta y respetuosa ante pérdida gestacional.
class PregnancyJourneyScreen extends ConsumerStatefulWidget {
  const PregnancyJourneyScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<PregnancyJourneyScreen> createState() => _PregnancyJourneyScreenState();
}

class _PregnancyJourneyScreenState extends ConsumerState<PregnancyJourneyScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  PregnancyKnowledgeData? _pregnancyData;
  BodyStagesKnowledgeData? _stagesData;
  bool _loadError = false;
  int? _currentGestationWeek;

  int _beforeStageIdx = 0; // 0..3
  int _selectedWeek = 12; // 1..40

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 2),
    );
    _loadOfflineData();
  }

  Future<void> _loadOfflineData() async {
    if (mounted && _loadError) {
      setState(() => _loadError = false);
    }
    try {
      final preg = await KnowledgeBaseRepository.loadPregnancyWeeks();
      final stages = await KnowledgeBaseRepository.loadBodyStages();
      final analysis = ref.read(cycleAnalysisProvider);
      if (!mounted) return;
      setState(() {
        _pregnancyData = preg;
        _stagesData = stages;
        _currentGestationWeek = analysis.todayStatus.pregnancyWeek;
        if (_currentGestationWeek != null) {
          _selectedWeek = _currentGestationWeek!.clamp(1, 40);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadError = true);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activePregnancy = ref.watch(activePregnancyProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Antes, Durante y Después'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Antes'),
            Tab(text: 'Durante (1–40)'),
            Tab(text: 'Posparto'),
          ],
        ),
      ),
      body: _loadError
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'No se pudo cargar la guía educativa local.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _loadOfflineData,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            )
          : _pregnancyData == null || _stagesData == null
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBeforeTab(theme),
                    _buildDuringTab(theme, activePregnancy),
                    _buildPostpartumTab(theme),
                  ],
                ),
    );
  }

  Widget _buildBeforeTab(ThemeData theme) {
    final stages = _stagesData!.beforePregnancy;
    final current = stages[_beforeStageIdx];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        Text('El cuerpo a través del ciclo y la concepción',
            style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        // Diagrama anatómico/endometrial interactivo animado en CustomPainter
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  height: 128,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _CycleAnatomyDiagramPainter(stageIndex: _beforeStageIdx),
                  ),
                ),
                const SizedBox(height: 8),
                Slider(
                  value: _beforeStageIdx.toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 3,
                  label: current.title,
                  onChanged: (v) => setState(() => _beforeStageIdx = v.round()),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Menstrual', style: TextStyle(fontSize: 11)),
                    Text('Folicular', style: TextStyle(fontSize: 11)),
                    Text('Ovulación', style: TextStyle(fontSize: 11)),
                    Text('Lútea', style: TextStyle(fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(current.title, style: theme.textTheme.titleLarge),
                Text(
                  current.daysHint,
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 10),
                Text(current.summary, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 10),
                Text('Hormonas protagonistas', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(current.hormones, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 10),
                Text('Qué suele sentirse en el cuerpo', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(current.bodyFeel, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDuringTab(ThemeData theme, SeguimientoEmbarazoData? activePregnancy) {
    final weekEntry = _pregnancyData!.weeks[_selectedWeek - 1];
    final trimesterLabel = switch (weekEntry.trimester) {
      1 => 'Primer trimestre (semanas 1 a 13)',
      2 => 'Segundo trimestre (semanas 14 a 27)',
      _ => 'Tercer trimestre (semanas 28 a 40)',
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        if (_currentGestationWeek != null && _currentGestationWeek! > 40) ...[
          Card(
            color: LuaColors.menstrual.background,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'Tu seguimiento marca semana $_currentGestationWeek (embarazo postérmino). '
                'La guía interactiva cubre hasta la semana 40; mantén control obstétrico cercano.',
                style: theme.textTheme.bodyMedium?.copyWith(color: LuaColors.inkPrimary),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Card(
          color: LuaColors.pregnancyPostpartum.background,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Text(
                  trimesterLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: LuaColors.pregnancyPostpartum.accessibleText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Semana ${weekEntry.week} de 40',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: LuaColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Chip(
                  avatar: const Icon(Icons.eco_rounded, size: 18),
                  label: Text('Tamaño aproximado: ${weekEntry.fruit} (${weekEntry.sizeCm})'),
                ),
                Slider(
                  value: _selectedWeek.toDouble(),
                  min: 1,
                  max: 40,
                  divisions: 39,
                  label: 'Semana $_selectedWeek',
                  onChanged: (v) => setState(() => _selectedWeek = v.round()),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Qué está pasando en el bebé', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(weekEntry.fetal, style: theme.textTheme.bodyLarge),
                const Divider(height: 22),
                Text('Qué siente tu cuerpo esta semana', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(weekEntry.maternal, style: theme.textTheme.bodyLarge),
                const Divider(height: 22),
                Text('Consejo práctico', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(weekEntry.tip, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Recuadro permanente de signos de alarma obstétrica
        Card(
          color: LuaColors.menstrual.background,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.emergency_rounded,
                        color: LuaColors.menstrual.accessibleText),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Signos de alarma obstétrica (acudir a valoración inmediata)',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: LuaColors.menstrual.accessibleText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final sign in _pregnancyData!.obstetricAlarmSigns)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      '• $sign',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: LuaColors.inkPrimary),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (activePregnancy != null && activePregnancy.etapa == 'gestacion') ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => _endPregnancyDiscreetDialog(context, activePregnancy),
            child: const Text('Terminar seguimiento de embarazo'),
          ),
        ],
      ],
    );
  }

  Widget _buildPostpartumTab(ThemeData theme) {
    final stages = _stagesData!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        _infoCard(theme, stages.uterineTitle, stages.uterineBody),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Evolución normal de los loquios (sangrado posparto)',
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                for (final l in stages.lochiaStages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: Color(
                              int.parse(l.colorHex.replaceFirst('#', '0xFF')),
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black26),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.stage, style: theme.textTheme.labelLarge),
                              Text(l.description, style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(),
                Text(
                  stages.lochiaRedFlags,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: LuaColors.menstrual.accessibleText,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _infoCard(theme, stages.hormonesTitle, stages.hormonesBody,
            highlightBg: LuaColors.ovulation.background),
        const SizedBox(height: 12),
        _infoCard(theme, stages.pelvicTitle, stages.pelvicBody),
        const SizedBox(height: 12),
        _infoCard(theme, stages.emotionalTitle, stages.emotionalBody,
            highlightBg: LuaColors.fertile.background),
      ],
    );
  }

  Widget _infoCard(ThemeData theme, String title, String body, {Color? highlightBg}) {
    return Card(
      color: highlightBg,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(body, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  /// Salida discreta y respetuosa ante pérdida gestacional o paso a posparto (PLAN_MAESTRO_LUA.md §4).
  Future<void> _endPregnancyDiscreetDialog(
    BuildContext context,
    SeguimientoEmbarazoData active,
  ) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Terminar seguimiento de embarazo'),
        content: const Text(
          'Elige cómo deseas actualizar Lúa. Si ocurrió una pérdida gestacional, detendremos de inmediato cualquier tarjeta o aviso de embarazo sin mensajes festivos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'postpartum'),
            child: const Text('Ya nació mi bebé (Posparto)'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'loss'),
            child: const Text('Registrar pérdida gestacional'),
          ),
        ],
      ),
    );
    if (choice == null) return;

    final db = ref.read(appDatabaseProvider);
    final profile = await db.ensureDefaultProfile();
    final todayIso = LocalDateUtil.todayIso();

    if (choice == 'loss') {
      await (db.update(db.seguimientoEmbarazo)
            ..where((t) => t.idEmbarazo.equals(active.idEmbarazo)))
          .write(
        SeguimientoEmbarazoCompanion(
          etapa: const Value('perdida_archivada'),
          fechaFinEtapa: Value(todayIso),
        ),
      );
      await (db.update(db.perfilUsuaria)..where((t) => t.id.equals(profile.id))).write(
        const PerfilUsuariaCompanion(modoObjetivo: Value('ciclo')),
      );
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Estamos contigo'),
            content: const Text(
              'Hemos archivado este episodio en tu historial privado y desactivado todas las tarjetas y recordatorios de embarazo. Tómate el tiempo que necesites y recuerda acudir a tu control médico de seguimiento. Podrás retomar tu registro menstrual cuando te sientas preparada.',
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
    } else if (choice == 'postpartum') {
      await (db.update(db.seguimientoEmbarazo)
            ..where((t) => t.idEmbarazo.equals(active.idEmbarazo)))
          .write(
        SeguimientoEmbarazoCompanion(
          etapa: const Value('posparto'),
          fechaFinEtapa: Value(todayIso),
        ),
      );
      await (db.update(db.perfilUsuaria)..where((t) => t.id.equals(profile.id))).write(
        const PerfilUsuariaCompanion(modoObjetivo: Value('posparto')),
      );
      if (mounted) _tabController.animateTo(2);
    }
  }
}

/// Diagrama vectorial limpio que ilustra el grosor endometrial y el folículo según la fase.
class _CycleAnatomyDiagramPainter extends CustomPainter {
  _CycleAnatomyDiagramPainter({required this.stageIndex});
  final int stageIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(16),
    );
    canvas.drawRRect(bgRect, Paint()..color = const Color(0xFFFFF5F3));

    // Grosor endometrial progresivo según etapa
    final liningHeight = switch (stageIndex) {
      0 => 18.0, // Menstrual (desprendimiento)
      1 => 34.0, // Folicular (engrosamiento)
      2 => 44.0, // Ovulación (máxima receptividad)
      _ => 48.0, // Lútea (vascularizado por progesterona)
    };
    final liningPaint = Paint()
      ..color = stageIndex == 0
          ? LuaColors.menstrual.decorative
          : LuaColors.menstrual.decorative.withValues(alpha: 0.45);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(16, size.height - liningHeight - 10, size.width - 32, liningHeight),
        const Radius.circular(10),
      ),
      liningPaint,
    );

    // Folículo / Óvulo / Cuerpo lúteo
    final cx = size.width * (0.2 + stageIndex * 0.2);
    const cy = 44.0;
    final follicleColor = switch (stageIndex) {
      0 => LuaColors.menstrual.accessibleText,
      1 => LuaColors.calmFollicular.decorative,
      2 => LuaColors.ovulation.decorative,
      _ => LuaColors.pregnancyPostpartum.decorative,
    };
    final radius = switch (stageIndex) {
      0 => 12.0,
      1 => 18.0,
      2 => 22.0,
      _ => 20.0,
    };

    canvas.drawCircle(Offset(cx, cy), radius + 6, Paint()..color = follicleColor.withValues(alpha: 0.22));
    canvas.drawCircle(Offset(cx, cy), radius, Paint()..color = follicleColor);
    if (stageIndex == 2) {
      // Óvulo liberado en ovulación
      canvas.drawCircle(
        Offset(cx + 34, cy - 8),
        7,
        Paint()..color = LuaColors.fertile.decorative,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CycleAnatomyDiagramPainter oldDelegate) =>
      oldDelegate.stageIndex != stageIndex;
}
