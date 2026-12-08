import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/database/app_database.dart';
import 'core/database/database_provider.dart';
import 'core/router/app_router.dart';
import 'core/router/quick_logger_request.dart';
import 'core/security/android_widget_service.dart';
import 'core/security/biometric_lock_service.dart';
import 'core/security/local_key_manager.dart';
import 'core/security/reminder_alarm_service.dart';
import 'core/security/screen_security_service.dart';
import 'core/theme/lua_theme.dart';
import 'core/theme/lua_tokens.dart';
import 'features/cloud_sync/google_drive_backup_service.dart';
import 'features/cycle_engine/models/cycle_models.dart';
import 'features/github_updater/github_updater_service.dart';
import 'features/health_alerts/gynecological_pdf_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _bootstrapAndRunApp();
}

Future<void> _bootstrapAndRunApp() async {
  final keyManager = LocalKeyManager();
  final biometricLock = BiometricLockService();

  // 1. Limpiar APKs residuales de OTA y PDFs temporales sin cifrar de sesiones previas
  final updater = GithubUpdaterService(biometricLockService: biometricLock);
  await updater.cleanupResidualApks();
  await GynecologicalPdfService.cleanupResidualPdfs();

  AppDatabase? openedDb;
  AppDatabase db;
  PerfilUsuariaData profile;
  var dbExistedBeforeOpen = false;
  try {
    dbExistedBeforeOpen = await AppDatabase.databaseFileExists();
    final dbKeyHex = await keyManager.getOrCreateDatabaseKeyHex(
      databaseFileExists: dbExistedBeforeOpen,
    );
    openedDb = await AppDatabase.openEncrypted(encryptionKeyHex: dbKeyHex);
    db = openedDb;
    profile = await db.reconcileOnboardingWithExistingData();
  } on SqlCipherUnavailableException catch (e) {
    await openedDb?.close();
    if (!dbExistedBeforeOpen) {
      await AppDatabase.deleteDatabaseFiles();
    }
    runApp(_FatalEncryptionErrorApp(message: e.message));
    return;
  } on DatabaseKeyMissingException catch (e) {
    await openedDb?.close();
    runApp(
      _DatabaseRecoveryApp(
        key: UniqueKey(),
        title: 'No se pudo acceder a tus datos',
        message: e.message,
        keyManager: keyManager,
        onResetConfirmed: _resetLocalDatabaseAndRestart,
      ),
    );
    return;
  } catch (e) {
    await openedDb?.close();
    if (!dbExistedBeforeOpen) {
      await AppDatabase.deleteDatabaseFiles();
    }
    final sanitizedDetail = '${e.runtimeType}: $e'
        .replaceAll(RegExp(r'[0-9a-fA-F]{32,}'), '[redacted]');
    final trimmedDetail = sanitizedDetail.length > 220
        ? '${sanitizedDetail.substring(0, 220)}…'
        : sanitizedDetail;
    runApp(
      _DatabaseRecoveryApp(
        key: UniqueKey(),
        title: dbExistedBeforeOpen
            ? 'No se pudieron abrir tus datos'
            : 'No se pudo preparar Lúa',
        message: dbExistedBeforeOpen
            ? 'Lúa no pudo abrir tus datos guardados en este teléfono. No se ha borrado nada. '
                'Puedes reintentar o, como último recurso, empezar de nuevo y restaurar tu respaldo.'
            : 'Ocurrió un error al preparar Lúa en este teléfono por primera vez. '
                'Puedes reintentar.',
        diagnosticDetail: trimmedDetail,
        keyManager: keyManager,
        onResetConfirmed: _resetLocalDatabaseAndRestart,
      ),
    );
    return;
  }

  // 2. Servicios auxiliares no fatales (nunca deben disparar la pantalla de reinicio de BD)
  try {
    await ScreenSecurityService.setFlagSecure(profile.pantallaSegura);
  } catch (_) {}
  try {
    await ReminderAlarmService(biometricLockService: biometricLock)
        .syncFromDatabase(db);
  } catch (_) {}
  try {
    final cloudState = await (db.select(db.estadoRespaldoNube)
          ..where((t) => t.proveedor.equals('google_drive'))
          ..limit(1))
        .getSingleOrNull();
    await GoogleDriveBackupService.registerBackgroundSchedule(
      wifiOnly: cloudState?.respaldoAutomaticoWifi ?? true,
    );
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
  late final ValueNotifier<bool> _onboardingCompleted;
  late final ProviderSubscription<AsyncValue<PerfilUsuariaData?>>
      _profileSubscription;
  late bool _locked;
  bool _privacyShield = false;
  bool _authenticating = false;
  bool _pendingLoggerUntilOnboarding = false;
  bool _pendingLoggerUntilUnlocked = false;
  bool _consumedInitialWidgetRequest = false;

  @override
  void initState() {
    super.initState();
    _locked = widget.initialBiometricLocked;
    _onboardingCompleted =
        ValueNotifier<bool>(widget.initialOnboardingCompleted);
    _router = buildLuaRouter(onboardingCompleted: _onboardingCompleted);
    WidgetsBinding.instance.addObserver(this);
    // El router reevalúa redirects cuando el perfil cambia en disco (p. ej. al
    // completar el onboarding en la misma sesión), en lugar de usar el valor
    // capturado una sola vez en el arranque.
    _profileSubscription = ref.listenManual<AsyncValue<PerfilUsuariaData?>>(
      userProfileProvider,
      (previous, next) {
        final completed = next.valueOrNull?.onboardingCompletado;
        if (completed != null && completed != _onboardingCompleted.value) {
          _onboardingCompleted.value = completed;
        }
        if (completed == true && _pendingLoggerUntilOnboarding) {
          _pendingLoggerUntilOnboarding = false;
          _openQuickLoggerFromDeepLink();
        }
      },
    );
    // Recibe solicitudes de apertura del registro enviadas por MainActivity
    // cuando la usuaria toca un widget con la app ya en primer plano.
    AndroidWidgetService.channel.setMethodCallHandler((call) async {
      if (call.method == 'openDailyLogger') _handleWidgetLoggerRequest();
      return null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _consumePendingWidgetLoggerRequest();
    });
    if (_locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _attemptUnlock());
    }
  }

  /// Lleva la navegación a "Hoy" y solicita abrir el registro rápido.
  /// Si la app está bloqueada biométricamente, difiere la apertura hasta
  /// completar el desbloqueo para nunca montar formularios bajo el candado.
  void _openQuickLoggerFromDeepLink() {
    if (!mounted) return;
    if (_locked) {
      _pendingLoggerUntilUnlocked = true;
      return;
    }
    _router.go('/hoy?openLogger=1');
    ref.read(quickLoggerRequestProvider.notifier).request();
  }

  void _handleWidgetLoggerRequest() {
    if (!mounted) return;
    if (_onboardingCompleted.value) {
      _openQuickLoggerFromDeepLink();
    } else {
      // Usuaria sin onboarding: se conserva la intención y el registro se
      // abre apenas termine el asistente inicial.
      _pendingLoggerUntilOnboarding = true;
    }
  }

  /// Pregunta a la capa nativa si el arranque vino de un toque de widget
  /// (arranque en frío) y, de ser así, abre el registro rápido.
  Future<void> _consumePendingWidgetLoggerRequest() async {
    if (_consumedInitialWidgetRequest || !mounted) return;
    _consumedInitialWidgetRequest = true;
    try {
      final pending = await AndroidWidgetService.channel
          .invokeMethod<bool>('consumePendingLoggerRequest');
      if (pending == true) _handleWidgetLoggerRequest();
    } on MissingPluginException {
      // Fuera de Android (pruebas): no hay deep link pendiente.
    } on PlatformException {
      // Canal no disponible: ignorar sin afectar el arranque.
    }
  }

  Future<void> _attemptUnlock() async {
    if (_authenticating) return;
    _authenticating = true;
    try {
      final lockSvc = ref.read(biometricLockServiceProvider);
      final supported = await lockSvc.isDeviceSupported();
      if (!supported) {
        // La usuaria desactivó huella/PIN en los ajustes de Android: desbloquear
        // y apagar el flag local para evitar un bloqueo permanente sin salida.
        final profile = ref.read(userProfileProvider).valueOrNull;
        if (profile != null) {
          final db = ref.read(appDatabaseProvider);
          await (db.update(db.perfilUsuaria)
                ..where((t) => t.id.equals(profile.id)))
              .write(const PerfilUsuariaCompanion(bloqueoBiometrico: Value(false)));
        }
        if (mounted) {
          setState(() {
            _locked = false;
            _privacyShield = false;
          });
          if (_pendingLoggerUntilUnlocked) {
            _pendingLoggerUntilUnlocked = false;
            _openQuickLoggerFromDeepLink();
          }
        }
        return;
      }
      final ok = await lockSvc.authenticate();
      if (mounted && ok) {
        setState(() {
          _locked = false;
          _privacyShield = false;
        });
        if (_pendingLoggerUntilUnlocked) {
          _pendingLoggerUntilUnlocked = false;
          _openQuickLoggerFromDeepLink();
        }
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
    AndroidWidgetService.channel.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    _profileSubscription.close();
    _onboardingCompleted.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final analysis = ref.watch(cycleAnalysisProvider);

    final activePhase = _mapPhase(analysis.todayStatus.kind);
    final themePreset = profile?.temaVisual ?? 'lua_clasico';
    // UI-080: "sistema" sigue el modo claro/oscuro del teléfono.
    final themeMode = switch (themePreset) {
      'modo_nocturno' => ThemeMode.dark,
      'sistema' => ThemeMode.system,
      _ => ThemeMode.light,
    };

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
      // Modo oscuro dinámico por fase (Fase 4: tokens oscuros aplicados).
      darkTheme: LuaTheme.buildDarkTheme(
        activePhasePalette: LuaTokens.darkPhaseFor(activePhase),
      ),
      themeMode: themeMode,
      routerConfig: _router,
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        final shieldActive = _locked || _privacyShield;
        // Mantener siempre la misma estructura de árbol (Stack) para preservar la
        // identidad del Navigator, diálogos y formularios al activar escudo/bloqueo.
        // PopScope y FocusScope impiden navegar con Atrás o teclado tras el candado.
        return PopScope(
          canPop: !shieldActive,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FocusScope(
                canRequestFocus: !shieldActive,
                child: ExcludeSemantics(
                  excluding: shieldActive,
                  child: AbsorbPointer(absorbing: shieldActive, child: content),
                ),
              ),
              if (_locked)
                Positioned.fill(
                  child: _BiometricLockOverlay(onUnlock: _attemptUnlock),
                )
              else if (_privacyShield)
                const Positioned.fill(
                  child: _PrivacyShieldOverlay(),
                ),
            ],
          ),
        );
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
    super.key,
    required this.title,
    required this.message,
    this.diagnosticDetail,
    required this.keyManager,
    required this.onResetConfirmed,
  });

  final String title;
  final String message;
  final String? diagnosticDetail;
  final LocalKeyManager keyManager;
  final Future<void> Function(LocalKeyManager keyManager) onResetConfirmed;

  @override
  State<_DatabaseRecoveryApp> createState() => _DatabaseRecoveryAppState();
}

class _DatabaseRecoveryAppState extends State<_DatabaseRecoveryApp> {
  bool _busy = false;

  Future<void> _retryOpen() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _bootstrapAndRunApp();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmAndReset(BuildContext context) async {
    if (_busy) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Empezar de nuevo en este teléfono?'),
        content: const Text(
          'Se borrarán los datos de Lúa que hay ahora en este teléfono (ya no se pueden abrir) '
          'y se creará un espacio nuevo para que restaures tu respaldo o empieces desde cero.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, empezar de nuevo'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.onResetConfirmed(widget.keyManager);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (ctx) => Scaffold(
          body: Center(
            child: SingleChildScrollView(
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
                  if (widget.diagnosticDetail != null &&
                      widget.diagnosticDetail!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ExpansionTile(
                      title: const Text('Detalle para soporte'),
                      tilePadding: EdgeInsets.zero,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: SelectableText(
                            widget.diagnosticDetail!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 11, color: Colors.black54),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (_busy)
                    const CircularProgressIndicator()
                  else ...[
                    FilledButton.icon(
                      onPressed: _retryOpen,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reintentar abrir'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _confirmAndReset(ctx),
                      icon: const Icon(Icons.restore_rounded),
                      label: const Text('Empezar de nuevo y restaurar respaldo'),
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
                  'No se pudo abrir Lúa de forma segura',
                  textAlign: TextAlign.center,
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
