import 'package:flutter/material.dart';

import '../../body_guide/knowledge_base_repository.dart';
import '../../cycle_engine/models/cycle_models.dart';
import '../../wellness/cramps_relief_screen.dart';

/// Carrusel horizontal de historias diarias ilustradas (*Stories*, v2.0)
/// que se ordenan automáticamente según la fase del ciclo y los síntomas recientes.
class DailyStoriesCarousel extends StatefulWidget {
  const DailyStoriesCarousel({
    super.key,
    required this.activeKind,
    required this.recentSymptomCodes,
    this.goalMode = UserGoalMode.ciclo,
  });

  final CycleDayKind activeKind;
  final Set<String> recentSymptomCodes;
  final UserGoalMode goalMode;

  @override
  State<DailyStoriesCarousel> createState() => _DailyStoriesCarouselState();
}

class _DailyStoriesCarouselState extends State<DailyStoriesCarousel> {
  List<DailyStoryItem> _stories = const [];

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  Future<void> _loadStories() async {
    try {
      final loaded = await KnowledgeBaseRepository.loadDailyStories();
      if (!mounted) return;
      setState(() => _stories = loaded);
    } catch (_) {
      // Fallo no crítico en carga de historias locales
    }
  }

  List<DailyStoryItem> _prioritized() {
    final isPregnant = widget.activeKind == CycleDayKind.pregnancy;
    final hideFertility = widget.goalMode.hidesFertilityAndOvulation;

    final filtered = _stories.where((item) {
      // Nunca mostrar historia de embarazo 1–40 fuera de gestación activa (ej. tras pérdida o posparto)
      if (item.triggerPhase == 'pregnancy' && !isPregnant) {
        return false;
      }
      // Ocultar historias de ovulación/flujo fértil en modos hormonales, SOP, embarazo o posparto
      if (hideFertility &&
          (item.triggerPhase == 'fertile' || item.triggerPhase == 'ovulation')) {
        return false;
      }
      return true;
    }).toList();

    final phaseKey = switch (widget.activeKind) {
      CycleDayKind.confirmedPeriod || CycleDayKind.estimatedPeriod => 'menstrual',
      CycleDayKind.fertileWindow => 'fertile',
      CycleDayKind.estimatedOvulation => 'ovulation',
      CycleDayKind.pregnancy => 'pregnancy',
      _ => 'luteal',
    };

    filtered.sort((a, b) {
      final aSym = a.triggerSymptom.isNotEmpty &&
              widget.recentSymptomCodes.contains(a.triggerSymptom)
          ? 2
          : 0;
      final bSym = b.triggerSymptom.isNotEmpty &&
              widget.recentSymptomCodes.contains(b.triggerSymptom)
          ? 2
          : 0;
      final aPhase = a.triggerPhase == phaseKey ? 1 : 0;
      final bPhase = b.triggerPhase == phaseKey ? 1 : 0;
      return (bSym + bPhase).compareTo(aSym + aPhase);
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final ordered = _prioritized();
    if (ordered.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    final labelLineHeight = MediaQuery.textScalerOf(context).scale(14) * 1.35;
    final carouselHeight = (62 + 8 + labelLineHeight + 6).clamp(98.0, 148.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Historias para ti hoy', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        SizedBox(
          height: carouselHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ordered.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, idx) {
              final item = ordered[idx];
              final ringColor = Color(
                int.parse(item.colorHex.replaceFirst('#', '0xFF')),
              );
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _openStoryViewer(context, item, ringColor),
                child: SizedBox(
                  width: 82,
                  child: Column(
                    children: [
                      Container(
                        width: 62,
                        height: 62,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: ringColor, width: 2.5),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ringColor.withValues(alpha: 0.16),
                          ),
                          child: Icon(Icons.auto_stories_rounded, color: ringColor),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.shortLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _openStoryViewer(BuildContext context, DailyStoryItem story, Color color) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _StoryViewerDialog(story: story, accentColor: color),
    );
  }
}

class _StoryViewerDialog extends StatefulWidget {
  const _StoryViewerDialog({required this.story, required this.accentColor});

  final DailyStoryItem story;
  final Color accentColor;

  @override
  State<_StoryViewerDialog> createState() => _StoryViewerDialogState();
}

class _StoryViewerDialogState extends State<_StoryViewerDialog> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final slide = widget.story.slides[_index];
    final theme = Theme.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  for (var i = 0; i < widget.story.slides.length; i++)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: i <= _index
                              ? widget.accentColor
                              : widget.accentColor.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(slide.title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              Text(slide.body, style: theme.textTheme.bodyLarge),
              // CTA contextual (UI-036): en el último slide de la historia de
              // cólicos se ofrece pasar directamente al modo alivio guiado.
              if (_index + 1 == widget.story.slides.length &&
                  widget.story.triggerSymptom == 'colicos') ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final navigator = Navigator.of(context);
                      navigator.pop();
                      navigator.push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CrampsReliefScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.self_improvement_rounded, size: 20),
                    label: const Text('Alivio guiado para cólicos'),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_index > 0)
                    TextButton(
                      onPressed: () => setState(() => _index--),
                      child: const Text('Anterior'),
                    ),
                  FilledButton(
                    onPressed: () {
                      if (_index + 1 < widget.story.slides.length) {
                        setState(() => _index++);
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    child: Text(
                      _index + 1 < widget.story.slides.length ? 'Siguiente' : 'Cerrar',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
