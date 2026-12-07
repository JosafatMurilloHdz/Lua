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
  await _bootstrapAndRunApp();
}

Future<void> _bootstrapAndRunApp() async {
  final keyManager = LocalKeyManager();
  final biometricLock = BiometricLockService();

  // 1. Limpiar APKs residuales de actualizaciones OTA previas
  final updater = GithubUpdaterService(biometricLockService: biometricLock);
  await updater.cleanupResidualApks();

  try {
    final dbExists = await AppDatabase.databaseFileExists();
    final dbKeyHex = await keyManager.getOrCreateDatabaseKeyHex(
      databaseFileExists: dbExists,
    );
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
        child: LuaApp(
          initialOnboardingCompleted: profile.onboardingCompletado,
          initialBiometricLocked: profile.bloqueoBiometrico,
        ),
      ),
    );
  } on SqlCipherUnavailableException catch (e) {
    runApp(_FatalEncryptionErrorApp(message: e.message));
  } on DatabaseKeyMissingException catch (e) {
    runApp(
      _DatabaseRecoveryApp(
        title: 'Llave de cifrado no disponible',
        message: e.message,
        keyManager: keyManager,
        onResetConfirmed: _resetLocalDatabaseAndRestart,
      ),
    );
  } catch (_) {
    runApp(
      _DatabaseRecoveryApp(
        title: 'No se pudo abrir la base cifrada',
        message:
            'El almacén seguro de Android o el archivo local de la base de datos no respondió '
            'con la llave esperada. No se han borrado tus datos automáticamente. '
            'Puedes reintentar o reiniciar la base local para restaurar desde un respaldo .luabackup.',
        keyManager: keyManager,
        onResetConfirmed: _resetLocalDatabaseAndRestart,
      ),
    );
  }
}

Future<void> _resetLocalDatabaseAndRestart(LocalKeyManager keyManager) async {
  await AppDatabase.deleteDatabaseFiles();
  await keyManager.clearCloudAndBackupKeys();
  await keyManager.createAndSaveDatabaseKeyHex();
  await _bootstrapAndRunApp();
}

class LuaApp extends ConsumerStatefulWidget {
  const LuaApp({
    super.key,
    required this.initialOnboardingCompleted,
    this.initialBiometricLocked = false,
  });

  final bool initialOnboardingCompleted;
  final bool initialBiometricLocked;

  @override
  ConsumerState<LuaApp> createState() => _LuaAppState();
}

class _LuaAppState extends ConsumerState<LuaApp> with WidgetsBindingObserver {
  late final GoRouter _router;
  late bool _locked;
  bool _privacyShield = false;
  bool _authenticating = false;

  @override
  void initState() {
    super.initState();
    _locked = widget.initialBiometricLocked;
    _router = buildLuaRouter(
      onboardingCompleted: widget.initialOnboardingCompleted,
    );
    WidgetsBinding.instance.addObserver(this);
    if (_locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _attemptUnlock());
    }
  }

  Future<void> _attemptUnlock() async {
    if (_authenticating) return;
    _authenticating = true;
    try {
      final ok = await ref.read(biometricLockServiceProvider).authenticate();
      if (mounted && ok) {
        setState(() {
          _locked = false;
          _privacyShield = false;
        });
      }
    } finally {
      _authenticating = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lockSvc = ref.read(biometricLockServiceProvider);
    final profile = ref.read(userProfileProvider).valueOrNull;
    final biometricEnabled = profile?.bloqueoBiometrico ?? widget.initialBiometricLocked;
    final secureScreen = profile?.pantallaSegura ?? true;

    if (state == AppLifecycleState.inactive || state == AppLifecycleState.hidden) {
      if ((biometricEnabled || secureScreen) &&
          !_locked &&
          !_authenticating &&
          !lockSvc.isInternalIntentInProgress &&
          mounted) {
        setState(() => _privacyShield = true);
      }
    } else if (state == AppLifecycleState.paused) {
      lockSvc.onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      ref.read(todayIsoProvider.notifier).refreshNow();
      final shouldLock = lockSvc.shouldLockOnResume(
        biometricEnabled: biometricEnabled,
        gracePeriodSeconds: profile?.graciaBiometriaSegundos ?? 60,
      );
      if (mounted) {
        if (shouldLock) {
          setState(() {
            _locked = true;
            _privacyShield = false;
          });
          _attemptUnlock();
        } else if (_privacyShield) {
          setState(() => _privacyShield = false);
        }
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
        if (_privacyShield) {
          return const _PrivacyShieldOverlay();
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

class _PrivacyShieldOverlay extends StatelessWidget {
  const _PrivacyShieldOverlay();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset('assets/logo_lua.png', width: 80, height: 80),
      ),
    );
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

class _DatabaseRecoveryApp extends StatefulWidget {
  const _DatabaseRecoveryApp({
    required this.title,
    required this.message,
    required this.keyManager,
    required this.onResetConfirmed,
  });

  final String title;
  final String message;
  final LocalKeyManager keyManager;
  final Future<void> Function(LocalKeyManager keyManager) onResetConfirmed;

  @override
  State<_DatabaseRecoveryApp> createState() => _DatabaseRecoveryAppState();
}

class _DatabaseRecoveryAppState extends State<_DatabaseRecoveryApp> {
  bool _busy = false;

  Future<void> _confirmAndReset(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Reiniciar la base local?'),
        content: const Text(
          'Esta acción eliminará el archivo cifrado local inaccesible y creará una base nueva '
          'para que puedas importar tu respaldo .luabackup o iniciar desde cero.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reiniciar base local'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    setState(() => _busy = true);
    await widget.onResetConfirmed(widget.keyManager);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (ctx) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.key_off_rounded, size: 56, color: Colors.deepOrange),
                  const SizedBox(height: 16),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(widget.message, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  if (_busy)
                    const CircularProgressIndicator()
                  else ...[
                    FilledButton.icon(
                      onPressed: () => _bootstrapAndRunApp(),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reintentar abrir'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _confirmAndReset(ctx),
                      icon: const Icon(Icons.restore_rounded),
                      label: const Text('Reiniciar base para restaurar respaldo'),
                    ),
                  ],
                ],
              ),
            ),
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
