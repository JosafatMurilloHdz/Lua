import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/theme/lua_theme.dart';
import '../../core/theme/lua_tokens.dart';
import '../../core/ui/lua_confirm_dialog.dart';
import '../../core/ui/lua_error_state.dart';
import '../../core/ui/lua_loading_state.dart';
import '../../core/ui/lua_text_field.dart';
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
        // UI-067: terminar el seguimiento vive en un menú discreto pero
        // accesible, no compitiendo con el contenido educativo.
        actions: [
          if (activePregnancy != null && activePregnancy.etapa == 'gestacion')
            PopupMenuButton<String>(
              tooltip: 'Más opciones',
              itemBuilder: (ctx) => const [
                PopupMenuItem(
                  value: 'end',
                  child: Text('Terminar seguimiento de embarazo'),
                ),
              ],
              onSelected: (v) {
                if (v == 'end') {
                  _endPregnancyDiscreetDialog(context, activePregnancy);
                }
              },
            ),
        ],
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
          ? LuaErrorState(
              message: 'No se pudo cargar la guía educativa local.',
              onRetry: _loadOfflineData,
            )
          : _pregnancyData == null || _stagesData == null
              ? const LuaLoadingState(label: 'Cargando guía educativa…')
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

  /// Narración del diagrama por fase (UI-065).
  String _anatomyDescription(int stage) => switch (stage) {
        0 =>
          'El endometrio se desprende y comienza el sangrado menstrual; el folículo apenas se forma en el ovario.',
        1 =>
          'El folículo madura en el ovario y el endometrio se engrosa preparándose para un posible embarazo.',
        2 =>
          'El óvulo se libera del folículo hacia la trompa; es el momento de máxima fertilidad y el endometrio es más receptivo.',
        _ =>
          'El cuerpo lúteo produce progesterona y mantiene el endometrio vascularizado; sin embarazo, volverá a desprenderse.',
      };

  Widget _buildBeforeTab(ThemeData theme) {
    final stages = _stagesData!.beforePregnancy;
    final current = stages[_beforeStageIdx];
    final isDark = theme.brightness == Brightness.dark;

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
                  child: Semantics(
                    label:
                        'Diagrama del útero y el ovario en la fase ${current.title}. ${_anatomyDescription(_beforeStageIdx)}',
                    image: true,
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: _CycleAnatomyDiagramPainter(
                          stageIndex: _beforeStageIdx,
                          isDark: isDark,
                        ),
                      ),
                    ),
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
                  children: [
                    for (final label in const ['Menstrual', 'Folicular', 'Ovulación', 'Lútea'])
                      Expanded(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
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
    final bright = theme.brightness;
    final pregPal = LuaTokens.phaseOf(bright, LuaVisualPhase.pregnancyPostpartum);
    final critical = LuaTokens.semanticCriticalOf(bright);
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
            color: critical.background,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'Tu seguimiento marca semana $_currentGestationWeek (embarazo postérmino). '
                'La guía interactiva cubre hasta la semana 40; mantén control obstétrico cercano.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Card(
          color: pregPal.background,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Text(
                  trimesterLabel,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: pregPal.accessibleText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Semana ${weekEntry.week} de 40',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Chip(
                  avatar: const Icon(Icons.eco_rounded, size: 18),
                  label: Text('Tamaño aproximado: ${weekEntry.fruit} (${weekEntry.sizeCm})'),
                ),
                // Acceso directo por semana (UI-064): nunca depender solo
                // del slider de 40 posiciones.
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Semana anterior',
                      onPressed: _selectedWeek > 1
                          ? () => setState(() => _selectedWeek--)
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Slider(
                        value: _selectedWeek.toDouble(),
                        min: 1,
                        max: 40,
                        divisions: 39,
                        label: 'Semana $_selectedWeek',
                        onChanged: (v) =>
                            setState(() => _selectedWeek = v.round()),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Semana siguiente',
                      onPressed: _selectedWeek < 40
                          ? () => setState(() => _selectedWeek++)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _trimesterChip(1, '1.er trimestre (1–13)'),
                      const SizedBox(width: 8),
                      _trimesterChip(2, '2.º trimestre (14–27)'),
                      const SizedBox(width: 8),
                      _trimesterChip(3, '3.er trimestre (28–40)'),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: _goToWeekDialog,
                        icon: const Icon(Icons.pin_rounded, size: 18),
                        label: const Text('Ir a semana…'),
                      ),
                    ],
                  ),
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
          color: critical.background,
          shape: RoundedRectangleBorder(
            borderRadius: LuaRadius.card,
            side: BorderSide(color: critical.border ?? critical.on),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.emergency_rounded, color: critical.on),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Signos de alarma obstétrica (acudir a valoración inmediata)',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: critical.on,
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
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Trimestre de la semana (1: 1–13, 2: 14–27, 3: 28–40).
  int _trimesterOf(int week) => week <= 13 ? 1 : (week <= 27 ? 2 : 3);

  Widget _trimesterChip(int trimester, String label) {
    final selected = _trimesterOf(_selectedWeek) == trimester;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        // Acceso directo al inicio del trimestre (UI-064).
        setState(
          () => _selectedWeek = switch (trimester) {
            1 => 1,
            2 => 14,
            _ => 28,
          },
        );
      },
    );
  }

  /// Campo numérico de semana (UI-064): acceso directo con error inline.
  Future<void> _goToWeekDialog() async {
    final ctrl = TextEditingController(text: '$_selectedWeek');
    String? inlineError;
    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          scrollable: true,
          shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
          title: const Text('Ir a la semana'),
          content: LuaTextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            hint: 'Número de semana (1 a 40)',
            errorText: inlineError,
            onChanged: (_) {
              if (inlineError != null) setDialog(() => inlineError = null);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final n = int.tryParse(ctrl.text.trim());
                if (n == null || n < 1 || n > 40) {
                  setDialog(() => inlineError = 'Escribe un número del 1 al 40.');
                  return;
                }
                Navigator.pop(ctx, n);
              },
              child: const Text('Ir'),
            ),
          ],
        ),
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => ctrl.dispose());
    if (picked == null || !mounted) return;
    setState(() => _selectedWeek = picked);
  }

  Widget _buildPostpartumTab(ThemeData theme) {
    final bright = theme.brightness;
    final stages = _stagesData!;
    final critical = LuaTokens.semanticCriticalOf(bright);
    final ovulationPal = LuaTokens.phaseOf(bright, LuaVisualPhase.ovulation);
    final fertilePal = LuaTokens.phaseOf(bright, LuaVisualPhase.fertile);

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
                            border: Border.all(
                              color: LuaTokens.borderInteractiveOf(bright),
                            ),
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
                    color: critical.on,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _infoCard(
          theme,
          stages.hormonesTitle,
          stages.hormonesBody,
          highlightBg: ovulationPal.background,
        ),
        const SizedBox(height: 12),
        _infoCard(theme, stages.pelvicTitle, stages.pelvicBody),
        const SizedBox(height: 12),
        _infoCard(
          theme,
          stages.emotionalTitle,
          stages.emotionalBody,
          highlightBg: fertilePal.background,
        ),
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

  /// Salida discreta y respetuosa ante pérdida gestacional o paso a posparto
  /// (PLAN.md §5.10): acciones neutras y del mismo peso visual, confirmación
  /// explícita antes de archivar o pasar a posparto y navegación de apoyo.
  Future<void> _endPregnancyDiscreetDialog(
    BuildContext context,
    SeguimientoEmbarazoData active,
  ) async {
    // Paso 1: elección neutral. Ninguna opción destaca sobre la otra (UI-066).
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
        title: const Text('Terminar seguimiento de embarazo'),
        content: const Text(
          'Elige cómo actualizar Lúa. Cualquier opción detiene las tarjetas y avisos de embarazo; nada se borra de tu historial.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'postpartum'),
            child: const Text('Ya nació mi bebé'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'loss'),
            child: const Text('Ocurrió una pérdida'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;

    final db = ref.read(appDatabaseProvider);
    final profile = await db.ensureDefaultProfile();
    final todayIso = LocalDateUtil.todayIso();

    if (choice == 'loss') {
      if (!context.mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
          title: const Text('Archivar este episodio'),
          content: const Text(
            'Se archivará de forma privada en tu historial, tu modo volverá a tu ciclo '
            'y dejarán de aparecer el contenido semanal y los avisos de embarazo. '
            'Podrás retomar tu registro menstrual cuando lo decidas.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Archivar episodio'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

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
            scrollable: true,
            shape: RoundedRectangleBorder(borderRadius: LuaRadius.dialog),
            title: const Text('Estamos contigo'),
            content: const Text(
              'Hemos archivado este episodio en tu historial privado y desactivado todas las tarjetas y recordatorios de embarazo. '
              'Tómate el tiempo que necesites y recuerda acudir a tu control médico de seguimiento. '
              'Si necesitas apoyo emocional, tu equipo de salud puede orientarte; no tienes que atravesarlo sola.',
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
      if (mounted) _tabController.animateTo(0);
    } else if (choice == 'postpartum') {
      if (!context.mounted) return;
      final confirmed = await showLuaConfirmDialog(
        context: context,
        title: 'Cambiar a modo posparto',
        message:
            'Se cerrará el seguimiento semanal de embarazo con fecha de hoy y Lúa activará la guía de recuperación posparto.',
        confirmLabel: 'Confirmar posparto',
        icon: Icons.child_friendly_rounded,
      );
      if (!confirmed) return;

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
  _CycleAnatomyDiagramPainter({
    required this.stageIndex,
    required this.isDark,
  });

  final int stageIndex;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bright = isDark ? Brightness.dark : Brightness.light;
    final menstrual = LuaTokens.phaseOf(bright, LuaVisualPhase.menstrual);
    final calm = LuaTokens.phaseOf(bright, LuaVisualPhase.calmFollicular);
    final ovulation = LuaTokens.phaseOf(bright, LuaVisualPhase.ovulation);
    final fertile = LuaTokens.phaseOf(bright, LuaVisualPhase.fertile);
    final preg = LuaTokens.phaseOf(bright, LuaVisualPhase.pregnancyPostpartum);

    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(16),
    );
    canvas.drawRRect(
      bgRect,
      Paint()..color = isDark ? const Color(0xFF2E293B) : const Color(0xFFFFF5F3),
    );

    // Grosor endometrial progresivo según etapa
    final liningHeight = switch (stageIndex) {
      0 => 18.0, // Menstrual (desprendimiento)
      1 => 34.0, // Folicular (engrosamiento)
      2 => 44.0, // Ovulación (máxima receptividad)
      _ => 48.0, // Lútea (vascularizado por progesterona)
    };
    final liningPaint = Paint()
      ..color = stageIndex == 0
          ? menstrual.decorative
          : menstrual.decorative.withValues(alpha: 0.45);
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
      0 => menstrual.accessibleText,
      1 => calm.decorative,
      2 => ovulation.decorative,
      _ => preg.decorative,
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
        Paint()..color = fertile.decorative,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CycleAnatomyDiagramPainter oldDelegate) =>
      oldDelegate.stageIndex != stageIndex || oldDelegate.isDark != isDark;
}
