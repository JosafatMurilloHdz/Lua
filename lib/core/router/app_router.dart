import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui/lua_component_catalog.dart';
import '../../features/body_guide/body_guide_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/daily_logger/daily_logger_sheet.dart';
import '../../features/home_wheel/home_wheel_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/profile_screen.dart';

/// Enrutador principal de Lúa, reactivo al estado de onboarding.
///
/// `onboardingCompleted` se recibe como [ValueListenable] (no como un bool
/// fijo) para que el redirect consulte el estado vigente en cada evaluación y
/// GoRouter reevalúe los redirects cuando el perfil cambia en disco. Antes el
/// valor se capturaba una sola vez al construir el router y los deep links de
/// los widgets reenviaban a una usuaria con registros de vuelta al onboarding.
GoRouter buildLuaRouter({required ValueListenable<bool> onboardingCompleted}) {
  String defaultRoute() => onboardingCompleted.value ? '/hoy' : '/onboarding';
  return GoRouter(
    initialLocation: defaultRoute(),
    refreshListenable: onboardingCompleted,
    redirect: (context, state) {
      final completed = onboardingCompleted.value;
      final uri = state.uri;
      final isWidgetLogger = uri.host == 'daily-logger' ||
          uri.path == '/daily-logger' ||
          uri.path == '/open/daily-logger';
      if (isWidgetLogger) {
        // Conserva la intención del widget aunque falte el onboarding:
        // '/onboarding?openLogger=1' abre el registro al terminar el asistente.
        return completed ? '/hoy?openLogger=1' : '/onboarding?openLogger=1';
      }
      if (uri.path == '/' || uri.path.isEmpty) {
        return defaultRoute();
      }
      return null;
    },
    errorBuilder: (context, state) => onboardingCompleted.value
        ? const HomeWheelScreen()
        : const OnboardingScreen(),
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingScreen(
          finishOpensLogger: state.uri.queryParameters['openLogger'] == '1',
        ),
      ),
      // Catálogo de componentes (PLAN.md Fase 0): revisión visual en claro y
      // oscuro de la biblioteca compartida. Fuera de la navegación inferior.
      // Solo en debug (deuda de revisión): es una herramienta interna y no debe
      // existir en builds de producción.
      if (kDebugMode)
        GoRoute(
          path: '/catalogo',
          builder: (context, state) => const LuaComponentCatalogScreen(),
        ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _LuaMainNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/hoy',
                builder: (context, state) => HomeWheelScreen(
                  openLoggerOnStart:
                      state.uri.queryParameters['openLogger'] == '1',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendario',
                builder: (context, state) => const CalendarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mi-cuerpo',
                builder: (context, state) => const BodyGuideScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/perfil',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Barra inferior fija de 4 pestañas (Hoy, Calendario, Mi Cuerpo, Perfil)
/// con botón central elevado (+) de acción rápida para abrir el registro diario.
class _LuaMainNavigationShell extends StatelessWidget {
  const _LuaMainNavigationShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _openQuickLogger(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DailyLoggerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final idx = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Registro rápido de hoy',
        shape: const CircleBorder(),
        elevation: 4,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        onPressed: () => _openQuickLogger(context),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        height: 68,
        child: Row(
          children: [
            Expanded(
              child: _NavTabItem(
                icon: Icons.nightlight_round_outlined,
                selectedIcon: Icons.nightlight_round,
                label: 'Hoy',
                selected: idx == 0,
                onTap: () => navigationShell.goBranch(0),
              ),
            ),
            Expanded(
              child: _NavTabItem(
                icon: Icons.calendar_month_outlined,
                selectedIcon: Icons.calendar_month_rounded,
                label: 'Calendario',
                selected: idx == 1,
                onTap: () => navigationShell.goBranch(1),
              ),
            ),
            const SizedBox(width: 48), // Espacio para el botón elevado (+)
            Expanded(
              child: _NavTabItem(
                icon: Icons.favorite_outline_rounded,
                selectedIcon: Icons.favorite_rounded,
                label: 'Mi Cuerpo',
                selected: idx == 2,
                onTap: () => navigationShell.goBranch(2),
              ),
            ),
            Expanded(
              child: _NavTabItem(
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: 'Perfil',
                selected: idx == 3,
                onTap: () => navigationShell.goBranch(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? selectedIcon : icon, color: color, size: 23),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
