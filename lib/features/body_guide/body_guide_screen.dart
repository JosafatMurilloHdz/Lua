import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';

/// Pestaña Mi Cuerpo (base en v1.0; ampliada con catálogo ilustrado de fluidos y
/// alertas en v1.x, y módulo interactivo completo de embarazo/fertilidad/nutrición en v2.0).
class BodyGuideScreen extends ConsumerWidget {
  const BodyGuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysis = ref.watch(cycleAnalysisProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Cuerpo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estado fisiológico actual', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(analysis.todayStatus.primaryTitle,
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(analysis.todayStatus.probabilityContext,
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
