import 'package:flutter/material.dart';

import '../theme/lua_theme.dart';
import '../theme/lua_text_styles.dart';
import '../theme/lua_tokens.dart';
import 'lua_alert_card.dart';
import 'lua_button.dart';
import 'lua_card.dart';
import 'lua_chip.dart';
import 'lua_empty_state.dart';
import 'lua_error_state.dart';
import 'lua_loading_state.dart';
import 'lua_section_header.dart';
import 'lua_status_pill.dart';
import 'lua_text_field.dart';

/// Catálogo de componentes de Lúa (PLAN.md, Fase 0: página de revisión visual).
/// Ruta: `/catalogo`. Muestra cada componente compartido con sus variantes
/// para validar jerarquía, espaciado, contraste y estados en claro y oscuro.
class LuaComponentCatalogScreen extends StatelessWidget {
  const LuaComponentCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bright = Theme.of(context).brightness;
    final success = LuaTokens.semanticSuccessOf(bright);
    final neutral = LuaTokens.semanticNeutralOf(bright);

    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo de componentes')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          LuaSpacing.xl, LuaSpacing.sm, LuaSpacing.xl, LuaSpacing.xxmega,
        ),
        children: [
          const LuaSectionHeader(title: 'Botones'),
          const SizedBox(height: LuaSpacing.sm),
          Wrap(
            spacing: LuaSpacing.sm,
            runSpacing: LuaSpacing.sm,
            children: [
              LuaButton.primary(label: 'Primario', onPressed: () {}),
              LuaButton.secondary(label: 'Secundario', onPressed: () {}),
              LuaButton.tonal(label: 'Tonal', onPressed: () {}),
              LuaButton.text(label: 'Texto', onPressed: () {}),
              LuaButton.destructive(label: 'Destructivo', onPressed: () {}),
              const LuaButton.primary(label: 'Cargando', loading: true),
              LuaButton.primary(
                label: 'Con icono',
                icon: Icons.add_rounded,
                onPressed: () {},
              ),
              const LuaButton.primary(label: 'Deshabilitado'),
            ],
          ),
          const SizedBox(height: LuaSpacing.xxl),

          const LuaSectionHeader(title: 'Chips'),
          const SizedBox(height: LuaSpacing.sm),
          Wrap(
            spacing: LuaSpacing.sm,
            runSpacing: LuaSpacing.sm,
            children: [
              LuaChip(
                label: 'Menstrual',
                selected: true,
                onToggle: () {},
                icon: Icons.water_drop_rounded,
                selectedColor: LuaTokens.phaseOf(bright, LuaVisualPhase.menstrual).accessibleText,
              ),
              LuaChip(
                label: 'Fértil',
                selected: false,
                onToggle: () {},
                icon: Icons.auto_awesome_rounded,
                selectedColor: LuaTokens.phaseOf(bright, LuaVisualPhase.fertile).accessibleText,
              ),
              LuaChip(
                label: 'Deshabilitado',
                selected: false,
                onToggle: null,
              ),
            ],
          ),
          const SizedBox(height: LuaSpacing.xxl),

          const LuaSectionHeader(title: 'Tarjetas'),
          const SizedBox(height: LuaSpacing.sm),
          LuaCard(
            child: Text(
              'Tarjeta estática con padding de 16 px, radio 20 y borde sutil.',
              style: LuaTextStyles.bodyMedium,
            ),
          ),
          const SizedBox(height: LuaSpacing.sm),
          LuaCard(
            onTap: () {},
            child: Text(
              'Tarjeta interactiva: semántica de botón y área táctil completa.',
              style: LuaTextStyles.bodyMedium,
            ),
          ),
          const SizedBox(height: LuaSpacing.xxl),

          const LuaSectionHeader(title: 'Campos de texto'),
          const SizedBox(height: LuaSpacing.sm),
          const LuaTextField(
            label: 'Campo normal',
            hint: 'Escribe aquí…',
          ),
          const SizedBox(height: LuaSpacing.sm),
          const LuaTextField(
            label: 'Campo con error',
            errorText: 'Revisa este dato antes de continuar.',
          ),
          const SizedBox(height: LuaSpacing.xxl),

          const LuaSectionHeader(title: 'Tarjetas de alerta'),
          const SizedBox(height: LuaSpacing.sm),
          const LuaAlertCard(
            level: LuaAlertLevel.informative,
            title: 'Información',
            body: 'Contenido educativo neutral sin consecuencias clínicas.',
          ),
          const SizedBox(height: LuaSpacing.sm),
          const LuaAlertCard(
            level: LuaAlertLevel.consultationSuggested,
            title: 'Conviene comentarlo en consulta',
            body: 'Patrón registrado que amerita valoración ginecológica.',
          ),
          const SizedBox(height: LuaSpacing.sm),
          LuaAlertCard(
            level: LuaAlertLevel.priorityCare,
            title: 'Atención médica pronta',
            body: 'Señal registrada que amerita valoración sin demora.',
            actions: [
              LuaButton.tonal(label: 'Entendido', onPressed: () {}),
              LuaButton.text(label: 'Preparar informe', onPressed: () {}),
            ],
          ),
          const SizedBox(height: LuaSpacing.xxl),

          const LuaSectionHeader(title: 'Pills de estado'),
          const SizedBox(height: LuaSpacing.sm),
          Wrap(
            spacing: LuaSpacing.sm,
            runSpacing: LuaSpacing.sm,
            children: [
              LuaStatusPill(
                text: 'Guardado',
                icon: Icons.check_circle_outline_rounded,
                foreground: success.on,
                background: success.background,
                liveRegion: true,
              ),
              LuaStatusPill(
                text: 'Sin pendientes',
                foreground: neutral.on,
                background: neutral.background,
              ),
            ],
          ),
          const SizedBox(height: LuaSpacing.xxl),

          const LuaSectionHeader(title: 'Estados'),
          const SizedBox(height: LuaSpacing.sm),
          const LuaLoadingState(label: 'Cargando tu registro…', expanded: false),
          const SizedBox(height: LuaSpacing.sm),
          LuaErrorState(
            message:
                'No se pudo cargar tu historial desde la base local. Tus datos no se perdieron.',
            onRetry: () {},
          ),
          const SizedBox(height: LuaSpacing.sm),
          const LuaEmptyState(
            icon: Icons.spa_rounded,
            title: 'Aún no hay contenido',
            description:
                'Cuando registres tu primer dato, aquí verás tu historial resumido.',
            expanded: false,
          ),
          const SizedBox(height: LuaSpacing.xxl),

          const LuaSectionHeader(title: 'Tipografía'),
          const SizedBox(height: LuaSpacing.sm),
          Text('Display large 32/38 700', style: LuaTextStyles.displayLarge),
          Text('Headline large 24/30 700', style: LuaTextStyles.headlineLarge),
          Text('Headline medium 20/26 700', style: LuaTextStyles.headlineMedium),
          Text('Title large 18/24 600', style: LuaTextStyles.titleLarge),
          Text('Title medium 16/22 600', style: LuaTextStyles.titleMedium),
          Text('Body large 16/24 400', style: LuaTextStyles.bodyLarge),
          Text('Body medium 14/21 400', style: LuaTextStyles.bodyMedium),
          Text('Label large 14/20 600', style: LuaTextStyles.labelLarge),
          Text('Label medium 12/16 600', style: LuaTextStyles.labelMedium),
          Text('Caption 12/16 500', style: LuaTextStyles.caption),
        ],
      ),
    );
  }
}
