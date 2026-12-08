import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/lua_theme.dart';
import 'knowledge_base_repository.dart';

/// Guías 100 % offline de Fertilidad (con checklist preconcepcional interactivo)
/// y Alimentación basada en evidencia clínica (PLAN_MAESTRO_LUA.md §4).
class FertilityNutritionScreen extends StatefulWidget {
  const FertilityNutritionScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<FertilityNutritionScreen> createState() => _FertilityNutritionScreenState();
}

class _FertilityNutritionScreenState extends State<FertilityNutritionScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  Map<String, dynamic>? _data;
  bool _loadError = false;
  final Set<String> _checkedIds = {};

  static const _prefKey = 'lua_preconception_checklist_v1';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _load();
  }

  Future<void> _load() async {
    if (mounted && _loadError) setState(() => _loadError = false);
    try {
      final data = await KnowledgeBaseRepository.loadFertilityAndNutrition();
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_prefKey) ?? const [];
      if (!mounted) return;
      setState(() {
        _data = data;
        _checkedIds
          ..clear()
          ..addAll(saved);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadError = true);
    }
  }

  Future<void> _toggleCheck(String id) async {
    final wasChecked = _checkedIds.contains(id);
    // Actualización optimista: respuesta inmediata al toque...
    setState(() {
      if (wasChecked) {
        _checkedIds.remove(id);
      } else {
        _checkedIds.add(id);
      }
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefKey, _checkedIds.toList());
    } catch (_) {
      // ...pero si falla el guardado, se revierte (UI-072): el checklist
      // nunca queda desincronizado de lo realmente persistido.
      if (!mounted) return;
      setState(() {
        if (wasChecked) {
          _checkedIds.add(id);
        } else {
          _checkedIds.remove(id);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo guardar el checklist; se restauró tu selección.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fertilidad y Alimentación'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Fertilidad'),
            Tab(text: 'Alimentación'),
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
                      'No se pudo cargar la guía local de fertilidad y nutrición.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            )
          : _data == null
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _buildFertilityTab(theme),
                    _buildNutritionTab(theme),
                  ],
                ),
    );
  }

  Widget _buildFertilityTab(ThemeData theme) {
    final f = Map<String, dynamic>.from(_data!['fertility_guide'] as Map);
    final checklist = (f['preconception_checklist'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        Card(
          color: LuaColors.fertile.background,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  f['timing_title'] as String,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: LuaColors.fertile.accessibleText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  f['timing_body'] as String,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: LuaColors.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lubricantes y contexto estadístico',
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(f['lubricants_tip'] as String, style: theme.textTheme.bodyLarge),
                const Divider(height: 20),
                Text(f['wilcox_context'] as String, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Lista preconcepcional interactiva', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final item in checklist)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: CheckboxListTile(
              value: _checkedIds.contains(item['id'] as String),
              onChanged: (_) => _toggleCheck(item['id'] as String),
              title: Text(item['title'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(item['detail'] as String),
            ),
          ),
      ],
    );
  }

  Widget _buildNutritionTab(ThemeData theme) {
    final items = (_data!['nutrition_guide'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
      children: [
        Text(
          'Recomendaciones prácticas respaldadas por nutrición clínica para aliviar síntomas reales, sin dietas restrictivas ni promesas exageradas.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        for (final item in items)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(label: Text(item['phase'] as String)),
                  const SizedBox(height: 6),
                  Text(item['title'] as String, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(item['summary'] as String, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 8),
                  Text('Ejemplos cotidianos:', style: theme.textTheme.labelLarge),
                  for (final ex in (item['examples'] as List<dynamic>))
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text('• $ex', style: theme.textTheme.bodyMedium),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
