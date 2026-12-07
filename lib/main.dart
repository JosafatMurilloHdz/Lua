import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/database/app_database.dart';
import 'core/database/database_provider.dart';
import 'core/router/app_router.dart';
import 'core/security/biometric_lock_service.dart';
import 'core/security/local_key_manager.dart';
import 'core/security/reminder_alarm_service.dart';
import 'core/security/screen_security_service.dart';
import 'core/theme/lua_theme.dart';
import 'features/cloud_sync/google_drive_backup_service.dart';
import 'features/cycle_engine/models/cycle_models.dart';
import 'features/github_updater/github_updater_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final keyManager = LocalKeyManager();
  final biometricLock = BiometricLockService();

  // 1. Limpiar APKs residuales de actualizaciones OTA previas
  final updater = GithubUpdaterService(biometricLockService: biometricLock);
  await updater.cleanupResidualApks();

  try {
    final dbKeyHex = await keyManager.getOrCreateDatabaseKeyHex();
    final db = await AppDatabase.openEncrypted(encryptionKeyHex: dbKeyHex);
    final profile = await db.ensureDefaultProfile();
    await ScreenSecurityService.setFlagSecure(profile.pantallaSegura);

    // 2. Re-sincronizar alarmas nativas y programar respaldo diario en segundo plano
    await ReminderAlarmService(biometricLockService: biometricLock)
        .syncFromDatabase(db);
    try {
      await GoogleDriveBackupService.registerBackgroundSchedule(wifiOnly: true);
    } catch (_) {
      // Ignorar si la plataforma de pruebas no soporta WorkManager
    }

    runApp(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          localKeyManagerProvider.overrideWithValue(keyManager),
          biometricLockServiceProvider.overrideWithValue(biometricLock),
        ],
        child: LuaApp(initialOnboardingCompleted: profile.onboardingCompletado),
      ),
    );
  } on SqlCipherUnavailableException catch (e) {
    runApp(_FatalEncryptionErrorApp(message: e.message));
  }
}

class LuaApp extends ConsumerStatefulWidget {
  const LuaApp({super.key, required this.initialOnboardingCompleted});

  final bool initialOnboardingCompleted;

  @override
  ConsumerState<LuaApp> createState() => _LuaAppState();
}

class _LuaAppState extends ConsumerState<LuaApp> with WidgetsBindingObserver {
  late final GoRouter _router;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _router = buildLuaRouter(
      onboardingCompleted: widget.initialOnboardingCompleted,
    );
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkInitialLock());
  }

  Future<void> _checkInitialLock() async {
    final profile = ref.read(userProfileProvider).valueOrNull;
    if (profile?.bloqueoBiometrico == true) {
      setState(() => _locked = true);
      await _attemptUnlock();
    }
  }

  Future<void> _attemptUnlock() async {
    final ok = await ref.read(biometricLockServiceProvider).authenticate();
    if (mounted && ok) {
      setState(() => _locked = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lockSvc = ref.read(biometricLockServiceProvider);
    final profile = ref.read(userProfileProvider).valueOrNull;
    if (state == AppLifecycleState.paused) {
      lockSvc.onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      final shouldLock = lockSvc.shouldLockOnResume(
        biometricEnabled: profile?.bloqueoBiometrico ?? false,
        gracePeriodSeconds: profile?.graciaBiometriaSegundos ?? 60,
      );
      if (shouldLock && mounted) {
        setState(() => _locked = true);
        _attemptUnlock();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final analysis = ref.watch(cycleAnalysisProvider);

    final activePhase = _mapPhase(analysis.todayStatus.kind);
    final themePreset = profile?.temaVisual ?? 'lua_clasico';
    final isDark = themePreset == 'modo_nocturno';

    return MaterialApp.router(
      title: 'Lúa',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('es', 'MX')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: LuaTheme.buildLightTheme(
        activePhase: activePhase,
        themePreset: themePreset,
      ),
      darkTheme: LuaTheme.buildDarkTheme(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
      builder: (context, child) {
        if (_locked) {
          return _BiometricLockOverlay(onUnlock: _attemptUnlock);
        }
        return child ?? const SizedBox.shrink();
      },
    );
  }

  LuaVisualPhase _mapPhase(CycleDayKind kind) {
    switch (kind) {
      case CycleDayKind.confirmedPeriod:
      case CycleDayKind.estimatedPeriod:
        return LuaVisualPhase.menstrual;
      case CycleDayKind.fertileWindow:
        return LuaVisualPhase.fertile;
      case CycleDayKind.estimatedOvulation:
        return LuaVisualPhase.ovulation;
      case CycleDayKind.pregnancy:
      case CycleDayKind.postpartum:
        return LuaVisualPhase.pregnancyPostpartum;
      default:
        return LuaVisualPhase.calmFollicular;
    }
  }
}

class _BiometricLockOverlay extends StatelessWidget {
  const _BiometricLockOverlay({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/logo_lua.png', width: 88, height: 88),
              const SizedBox(height: 18),
              Text('Lúa está protegida', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Confirma tu identidad para acceder a tus registros privados.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onUnlock,
                icon: const Icon(Icons.fingerprint_rounded),
                label: const Text('Desbloquear'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FatalEncryptionErrorApp extends StatelessWidget {
  const _FatalEncryptionErrorApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 56, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Error crítico de cifrado local',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
