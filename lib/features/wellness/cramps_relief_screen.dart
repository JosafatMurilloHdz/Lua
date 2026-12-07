import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/lua_theme.dart';

/// Modo de Alivio Rápido para Cólicos y SPM (PLAN_MAESTRO_LUA.md §5):
/// - Guía animada de respiración diafragmática 4-7-8
/// - Tres posturas ilustradas de estiramiento pélvico suave
/// - Consejos prácticos de calor local
class CrampsReliefScreen extends StatefulWidget {
  const CrampsReliefScreen({super.key});

  @override
  State<CrampsReliefScreen> createState() => _CrampsReliefScreenState();
}

class _CrampsReliefScreenState extends State<CrampsReliefScreen> {
  bool _running = false;
  int _phaseIndex = 0; // 0 = Inhala 4s, 1 = Sostén 7s, 2 = Exhala 8s
  int _secondsLeft = 4;
  Timer? _timer;

  static const _phases = <(String label, int duration, double scale, Color color)>[
    ('Inhala suave por la nariz', 4, 1.0, Color(0xFF2EC4B6)),
    ('Sostén con calma', 7, 1.0, Color(0xFF845EC2)),
    ('Exhala lento por la boca', 8, 0.58, Color(0xFFFF6B81)),
  ];

  void _toggleBreathing() {
    if (_running) {
      _timer?.cancel();
      setState(() {
        _running = false;
        _phaseIndex = 0;
        _secondsLeft = _phases[0].$2;
      });
      return;
    }

    setState(() {
      _running = true;
      _phaseIndex = 0;
      _secondsLeft = _phases[0].$2;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
        } else {
          _phaseIndex = (_phaseIndex + 1) % _phases.length;
          _secondsLeft = _phases[_phaseIndex].$2;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phase = _phases[_phaseIndex];

    return Scaffold(
      appBar: AppBar(title: const Text('Alivio Rápido · Cólicos y SPM')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Respiración diafragmática 4-7-8',
                      style: theme.textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    'Ayuda a relajar la pared abdominal y reducir la tensión pélvica en pocos minutos.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 170,
                    child: Center(
                      child: AnimatedContainer(
                        duration: Duration(seconds: _running ? 1 : 0),
                        curve: Curves.easeInOut,
                        width: _running ? 156 * phase.$3 : 116,
                        height: _running ? 156 * phase.$3 : 116,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: phase.$4.withValues(alpha: 0.22),
                          border: Border.all(color: phase.$4, width: 3),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _running ? '$_secondsLeft s' : '4-7-8',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _running ? phase.$1 : 'Toca iniciar cuando estés cómoda',
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _toggleBreathing,
                    icon: Icon(_running ? Icons.stop_rounded : Icons.play_arrow_rounded),
                    label: Text(_running ? 'Detener guía' : 'Iniciar respiración 4-7-8'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Tres posturas suaves para relajar la pelvis',
              style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          _postureCard(
            theme,
            title: '1. Postura del Niño (Balasana)',
            duration: '1 a 2 minutos',
            description:
                'Arrodíllate separando ligeramente las rodillas, lleva el pecho hacia el suelo y apoya la frente sobre un cojín. Descarga la zona lumbar y suaviza las contracciones uterinas.',
            svg: _postureChildSvg,
          ),
          _postureCard(
            theme,
            title: '2. Rodillas al pecho (Apanasana)',
            duration: '60 segundos con balanceo suave',
            description:
                'Recostada boca arriba, abraza tus rodillas suavemente hacia el abdomen y balancea la espalda baja de lado a lado mientras exhalas despacio.',
            svg: _postureKneesSvg,
          ),
          _postureCard(
            theme,
            title: '3. Mariposa reclinada (Supta Baddha Konasana)',
            duration: '2 minutos',
            description:
                'Boca arriba, une las plantas de los pies y deja caer las rodillas hacia los lados apoyadas en almohadas. Abre la pelvis sin esfuerzo y mejora el flujo sanguíneo local.',
            svg: _postureButterflySvg,
          ),
          const SizedBox(height: 12),
          Card(
            color: LuaColors.calmFollicular.background,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.local_fire_department_rounded,
                      color: LuaColors.calmFollicular.accessibleText),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Calor local constante',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: LuaColors.calmFollicular.accessibleText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Aplicar una bolsa térmica tibia (38–40 °C, siempre cubierta con tela) sobre el vientre bajo durante 15 a 20 minutos relaja el músculo uterino y ayuda a disminuir los cólicos.',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: LuaColors.inkPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _postureCard(
    ThemeData theme, {
    required String title,
    required String duration,
    required String description,
    required String svg,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.string(svg, width: 64, height: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(duration,
                      style: theme.textTheme.labelSmall
                          ?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(height: 4),
                  Text(description, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const String _postureChildSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <rect width="64" height="64" rx="16" fill="#FFF2F4"/>
  <line x1="8" y1="50" x2="56" y2="50" stroke="#FFD5CE" stroke-width="3" stroke-linecap="round"/>
  <circle cx="46" cy="43" r="5" fill="#FF6B81"/>
  <path d="M16 46 Q24 30 40 39" stroke="#B82035" stroke-width="5" stroke-linecap="round" fill="none"/>
  <path d="M40 46 L52 46" stroke="#FF9E7D" stroke-width="3.5" stroke-linecap="round"/>
</svg>
''';

const String _postureKneesSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <rect width="64" height="64" rx="16" fill="#EFFBF9"/>
  <line x1="8" y1="50" x2="56" y2="50" stroke="#B8EDE6" stroke-width="3" stroke-linecap="round"/>
  <circle cx="17" cy="43" r="5" fill="#2EC4B6"/>
  <path d="M22 45 L42 45" stroke="#0D6E6B" stroke-width="5" stroke-linecap="round"/>
  <path d="M40 44 Q42 26 30 30 Q26 34 32 42" stroke="#0D6E6B" stroke-width="4" stroke-linecap="round" fill="none"/>
</svg>
''';

const String _postureButterflySvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <rect width="64" height="64" rx="16" fill="#F5F0FF"/>
  <circle cx="32" cy="16" r="5.5" fill="#845EC2"/>
  <line x1="32" y1="22" x2="32" y2="38" stroke="#532E9E" stroke-width="4.5" stroke-linecap="round"/>
  <path d="M32 37 Q18 40 24 52 L32 50" stroke="#845EC2" stroke-width="3.8" stroke-linecap="round" fill="none"/>
  <path d="M32 37 Q46 40 40 52 L32 50" stroke="#845EC2" stroke-width="3.8" stroke-linecap="round" fill="none"/>
</svg>
''';
