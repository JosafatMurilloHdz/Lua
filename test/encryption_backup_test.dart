import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/core/security/biometric_lock_service.dart';
import 'package:lua_ciclo/core/security/envelope_backup_crypto.dart';
import 'package:lua_ciclo/core/security/local_key_manager.dart';
import 'package:lua_ciclo/features/github_updater/github_updater_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Cifrado de sobre (.luabackup) — Argon2id + AES-256-GCM + AAD', () {
    final samplePayload = <String, dynamic>{
      'backup_format_version': 1,
      'app_schema_version': 1,
      'tables': {
        'perfil_usuaria': [
          {'id': 1, 'nombreApodo': 'Sofía', 'modoObjetivo': 'ciclo'},
        ],
        'periodos_confirmados': [
          {
            'idPeriodo': 1,
            'fechaInicio': '2026-01-05',
            'fechaFin': '2026-01-09',
            'esCicloAtipico': false,
            'notasPeriodo': 'Regular',
            'actualizadoEn': '2026-01-09T12:00:00Z',
          },
        ],
      },
    };

    test('Cifra y descifra correctamente con contraseña (Bloque A) y código de recuperación (Bloque B)', () async {
      final dek = LocalKeyManager.generateRandomBytes(32);
      final recoveryCode = EnvelopeBackupCrypto.generateRecoveryCode();
      expect(recoveryCode, startsWith('LUA-'));
      expect(recoveryCode.split('-').length, 7);

      final encrypted = await EnvelopeBackupCrypto.encryptEnvelope(
        logicalPayload: samplePayload,
        dek: dek,
        backupPassword: 'MiClaveSegura2026!',
        recoveryCode: recoveryCode,
        argon2Params: const Argon2Params.fastForTesting(),
        runInIsolate: false,
      );

      final byPassword = await EnvelopeBackupCrypto.decryptWithPassword(
        encryptedBytes: encrypted,
        backupPassword: 'MiClaveSegura2026!',
        runInIsolate: false,
      );
      expect(byPassword.formatVersion, 1);
      expect(byPassword.dek, equals(dek));
      expect(
        (byPassword.payload['tables']['periodos_confirmados'] as List).first['fechaInicio'],
        '2026-01-05',
      );

      // Probar código de recuperación en minúsculas y con espacios (normalización)
      final messyCode = recoveryCode.toLowerCase().replaceAll('-', ' ');
      final byRecovery = await EnvelopeBackupCrypto.decryptWithRecoveryCode(
        encryptedBytes: encrypted,
        recoveryCode: messyCode,
        runInIsolate: false,
      );
      expect(byRecovery.dek, equals(dek));
      expect(byRecovery.payload['tables']['perfil_usuaria'][0]['nombreApodo'], 'Sofía');
    });

    test('Rechaza contraseña menor de 8 caracteres', () async {
      final dek = LocalKeyManager.generateRandomBytes(32);
      final recovery = EnvelopeBackupCrypto.generateRecoveryCode();
      expect(
        () => EnvelopeBackupCrypto.encryptEnvelope(
          logicalPayload: samplePayload,
          dek: dek,
          backupPassword: '1234567',
          recoveryCode: recovery,
          argon2Params: const Argon2Params.fastForTesting(),
          runInIsolate: false,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Rechaza contraseña incorrecta y código de recuperación incorrecto', () async {
      final dek = LocalKeyManager.generateRandomBytes(32);
      final recovery = EnvelopeBackupCrypto.generateRecoveryCode();
      final encrypted = await EnvelopeBackupCrypto.encryptEnvelope(
        logicalPayload: samplePayload,
        dek: dek,
        backupPassword: 'ClaveCorrecta99',
        recoveryCode: recovery,
        argon2Params: const Argon2Params.fastForTesting(),
        runInIsolate: false,
      );

      expect(
        () => EnvelopeBackupCrypto.decryptWithPassword(
          encryptedBytes: encrypted,
          backupPassword: 'ClaveEquivocada',
          runInIsolate: false,
        ),
        throwsA(isA<BackupDecryptionException>()),
      );

      expect(
        () => EnvelopeBackupCrypto.decryptWithRecoveryCode(
          encryptedBytes: encrypted,
          recoveryCode: 'LUA-AAAA-BBBB-CCCC-DDDD-EEEE-FFFF',
          runInIsolate: false,
        ),
        throwsA(isA<BackupDecryptionException>()),
      );
    });

    test('AAD detecta cualquier alteración en el encabezado del sobre', () async {
      final dek = LocalKeyManager.generateRandomBytes(32);
      final recovery = EnvelopeBackupCrypto.generateRecoveryCode();
      final encrypted = await EnvelopeBackupCrypto.encryptEnvelope(
        logicalPayload: samplePayload,
        dek: dek,
        backupPassword: 'ClaveAadTest!',
        recoveryCode: recovery,
        argon2Params: const Argon2Params.fastForTesting(),
        runInIsolate: false,
      );

      // Alterar el campo `created_at` del encabezado sin cambiar el ciphertext
      final json = jsonDecode(utf8.decode(encrypted)) as Map<String, dynamic>;
      (json['header'] as Map<String, dynamic>)['created_at'] = '2099-01-01T00:00:00Z';
      final tampered = Uint8List.fromList(utf8.encode(jsonEncode(json)));

      expect(
        () => EnvelopeBackupCrypto.decryptWithPassword(
          encryptedBytes: tampered,
          backupPassword: 'ClaveAadTest!',
          runInIsolate: false,
        ),
        throwsA(isA<BackupDecryptionException>()),
      );
    });

    test('Rechaza parámetros KDF hostiles (DoS) o tipos corruptos con BackupDecryptionException', () async {
      final hostileEnvelope = Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'header': {
              'magic': EnvelopeBackupCrypto.magicFormat,
              'kdf': {
                'algorithm': 'argon2id',
                'memory_kib': 999999999,
                'iterations': 500,
                'parallelism': 1,
                'hash_length': 32,
              },
              'wrapped_dek_password': {},
            },
          }),
        ),
      );
      expect(
        () => EnvelopeBackupCrypto.decryptWithPassword(
          encryptedBytes: hostileEnvelope,
          backupPassword: 'PasswordValida1!',
          runInIsolate: false,
        ),
        throwsA(isA<BackupDecryptionException>()),
      );

      final malformedTypes = Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'header': {
              'magic': EnvelopeBackupCrypto.magicFormat,
              'kdf': 'no_es_un_mapa',
            },
          }),
        ),
      );
      expect(
        () => EnvelopeBackupCrypto.decryptWithPassword(
          encryptedBytes: malformedTypes,
          backupPassword: 'PasswordValida1!',
          runInIsolate: false,
        ),
        throwsA(isA<BackupDecryptionException>()),
      );
    });

    test('Respaldo silencioso nocturno con DEK reutiliza bloques A y B sin pedir contraseña', () async {
      final dek = LocalKeyManager.generateRandomBytes(32);
      final recovery = EnvelopeBackupCrypto.generateRecoveryCode();
      final initial = await EnvelopeBackupCrypto.encryptEnvelope(
        logicalPayload: samplePayload,
        dek: dek,
        backupPassword: 'PasswordNocturna1',
        recoveryCode: recovery,
        argon2Params: const Argon2Params.fastForTesting(),
        runInIsolate: false,
      );

      final header = EnvelopeBackupCrypto.extractHeader(initial);
      final updatedPayload = Map<String, dynamic>.from(samplePayload);
      updatedPayload['tables'] = {
        ...Map<String, dynamic>.from(samplePayload['tables'] as Map),
        'nota_nueva': 'Agregada en segundo plano',
      };

      final silentBackup = await EnvelopeBackupCrypto.encryptSilentWithExistingWrappers(
        logicalPayload: updatedPayload,
        dek: dek,
        existingWrappedBlockA: Map<String, dynamic>.from(header['wrapped_dek_password'] as Map),
        existingWrappedBlockB: Map<String, dynamic>.from(header['wrapped_dek_recovery'] as Map),
        argon2Params: Argon2Params.fromJson(Map<String, dynamic>.from(header['kdf'] as Map)),
      );

      final restored = await EnvelopeBackupCrypto.decryptWithPassword(
        encryptedBytes: silentBackup,
        backupPassword: 'PasswordNocturna1',
        runInIsolate: false,
      );
      expect(restored.payload['tables']['nota_nueva'], 'Agregada en segundo plano');
    });

    test('Parámetros de producción Argon2id (64 MiB, t=3, p=1) funcionan correctamente', () async {
      final dek = LocalKeyManager.generateRandomBytes(32);
      final recovery = EnvelopeBackupCrypto.generateRecoveryCode();
      const prodParams = Argon2Params();
      expect(prodParams.memoryKiB, 65536);
      expect(prodParams.iterations, 3);
      expect(prodParams.parallelism, 1);

      final encrypted = await EnvelopeBackupCrypto.encryptEnvelope(
        logicalPayload: samplePayload,
        dek: dek,
        backupPassword: 'ProduccionArgon2id!',
        recoveryCode: recovery,
        argon2Params: prodParams,
        runInIsolate: true,
      );

      final decrypted = await EnvelopeBackupCrypto.decryptWithPassword(
        encryptedBytes: encrypted,
        backupPassword: 'ProduccionArgon2id!',
        runInIsolate: true,
      );
      expect(decrypted.dek, equals(dek));
    });

    test('Hash lógico determinístico es idéntico sin importar el orden de llaves JSON', () {
      final a = {
        'b': 2,
        'a': {'z': 9, 'x': 1},
      };
      final b = {
        'a': {'x': 1, 'z': 9},
        'b': 2,
      };
      expect(
        EnvelopeBackupCrypto.computeDeterministicLogicalHash(a),
        equals(EnvelopeBackupCrypto.computeDeterministicLogicalHash(b)),
      );
    });

    test('Migrador JSON rechaza versiones futuras o inválidas', () {
      expect(
        () => BackupMigrator.migrateToCurrent({'backup_format_version': 0}),
        throwsA(isA<BackupDecryptionException>()),
      );
      expect(
        () => BackupMigrator.migrateToCurrent({'backup_format_version': 99}),
        throwsA(isA<BackupDecryptionException>()),
      );
    });
  });

  group('LocalKeyManager y BiometricLockService — integridad y privacidad', () {
    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
    });

    test('No sobrescribe llave de BD si el archivo ya existe y falta llave en Keystore', () async {
      final km = LocalKeyManager();
      await expectLater(
        km.getOrCreateDatabaseKeyHex(databaseFileExists: true),
        throwsA(isA<DatabaseKeyMissingException>()),
      );
      // En instalación limpia sí crea llave válida de 64 caracteres hex
      final created = await km.getOrCreateDatabaseKeyHex(databaseFileExists: false);
      expect(created.length, 64);
    });

    test('Detecta desincronización entre DEK y encabezado A/B y limpia todo en wipe', () async {
      final km = LocalKeyManager();
      final dek1 = LocalKeyManager.generateRandomBytes(32);
      final header = {'magic': EnvelopeBackupCrypto.magicFormat};

      await km.saveBackupDekAndHeader(dek: dek1, header: header);
      final verified = await km.readVerifiedBackupMaterial();
      expect(verified, isNotNull);
      expect(verified!.dek, equals(dek1));

      // Si otra operación sobrescribe solo la DEK, la verificación debe rechazar el material
      final dek2 = LocalKeyManager.generateRandomBytes(32);
      await km.saveBackupDek(dek2);
      expect(await km.readVerifiedBackupMaterial(), isNull);

      // Tras wipe, todo el material de respaldo desaparece
      await km.saveBackupDekAndHeader(dek: dek1, header: header);
      await km.clearCloudAndBackupKeys();
      expect(await km.readBackupDek(), isNull);
      expect(await km.readVerifiedBackupMaterial(), isNull);
    });

    test('BiometricLockService limpia bandera de intent interno si nunca pausó la app', () {
      final lock = BiometricLockService();
      lock.markInternalOsIntentInProgress();
      // El intent se canceló sin pausar la Activity
      lock.finishInternalOsIntent();
      expect(lock.isInternalIntentInProgress, isFalse);

      // La siguiente salida real a background SÍ bloquea al volver (con gracia 0 s)
      lock.onAppPaused();
      expect(
        lock.shouldLockOnResume(biometricEnabled: true, gracePeriodSeconds: 0),
        isTrue,
      );

      // Si el intent SÍ pausó la Activity, suprime el bloqueo solo en ese regreso
      lock.markInternalOsIntentInProgress();
      lock.onAppPaused();
      lock.finishInternalOsIntent();
      expect(
        lock.shouldLockOnResume(biometricEnabled: true, gracePeriodSeconds: 0),
        isFalse,
      );
    });

    test('BiometricLockService markFireAndForgetOsIntent sobrevive hasta onAppPaused y bloquea tras regreso normal', () {
      final lock = BiometricLockService();
      lock.markFireAndForgetOsIntent();
      expect(lock.isInternalIntentInProgress, isTrue);

      // Llega onAppPaused tras startActivity no bloqueante
      lock.onAppPaused();
      // Al regresar de la pantalla de ajustes del sistema, NO debe bloquear
      expect(
        lock.shouldLockOnResume(biometricEnabled: true, gracePeriodSeconds: 0),
        isFalse,
      );

      // La siguiente salida real a background SÍ bloquea
      lock.onAppPaused();
      expect(
        lock.shouldLockOnResume(biometricEnabled: true, gracePeriodSeconds: 0),
        isTrue,
      );
    });

    test('LocalKeyManager rechaza llaves corruptas que no son hexadecimales válidas', () async {
      FlutterSecureStorage.setMockInitialValues({
        'lua_sqlcipher_key_v1': 'Z' * 64,
        'lua_backup_dek_v1': '!' * 64,
      });
      final km = LocalKeyManager();
      expect(await km.readDatabaseKeyHex(), isNull);
      expect(await km.readBackupDek(), isNull);
    });

    test('EnvelopeBackupCrypto lanza BackupDecryptionException ante nonce o MAC de longitud inválida', () async {
      final dek = LocalKeyManager.generateRandomBytes(32);
      final recovery = EnvelopeBackupCrypto.generateRecoveryCode();
      final encrypted = await EnvelopeBackupCrypto.encryptEnvelope(
        logicalPayload: const {
          'backup_format_version': 1,
          'app_schema_version': 1,
          'tables': <String, dynamic>{},
        },
        dek: dek,
        backupPassword: 'PasswordValida1!',
        recoveryCode: recovery,
        argon2Params: const Argon2Params.fastForTesting(),
        runInIsolate: false,
      );
      final map = jsonDecode(utf8.decode(encrypted)) as Map<String, dynamic>;
      final blockA = map['header']['wrapped_dek_password'] as Map<String, dynamic>;
      blockA['nonce'] = base64Encode([1, 2, 3]); // nonce inválido (< 12 bytes)
      final tampered = Uint8List.fromList(utf8.encode(jsonEncode(map)));

      await expectLater(
        EnvelopeBackupCrypto.decryptWithPassword(
          encryptedBytes: tampered,
          backupPassword: 'PasswordValida1!',
          runInIsolate: false,
        ),
        throwsA(isA<BackupDecryptionException>()),
      );
    });
  });

  group('Actualizador OTA GitHub Releases — comparación de versiones y SHA-256 obligatorio', () {
    test('Detecta versiones nuevas por versionCode y semver y rechaza downgrades de versionCode', () {
      expect(
        GithubUpdaterService.isNewerVersion(
          installedVersion: '0.1.0',
          installedBuild: 1,
          remoteVersion: '0.1.0',
          remoteBuild: 2,
        ),
        isTrue,
      );
      expect(
        GithubUpdaterService.isNewerVersion(
          installedVersion: '1.0.0',
          installedBuild: 2,
          remoteVersion: '1.1.0',
          remoteBuild: 3,
        ),
        isTrue,
      );
      expect(
        GithubUpdaterService.isNewerVersion(
          installedVersion: '1.2.0',
          installedBuild: 5,
          remoteVersion: '1.2.0',
          remoteBuild: 5,
        ),
        isFalse,
      );
      // Nunca ofrecer un release con versionCode menor o igual aunque semver sea mayor
      expect(
        GithubUpdaterService.isNewerVersion(
          installedVersion: '1.0.0',
          installedBuild: 5,
          remoteVersion: '2.0.0',
          remoteBuild: 4,
        ),
        isFalse,
      );
    });

    test('Solo permite descargas HTTPS desde dominios oficiales de GitHub', () {
      expect(
        GithubUpdaterService.isAllowedDownloadUrl(
          'https://github.com/JosafatMurilloHdz/Lua/releases/download/v1.1.0/app.apk',
        ),
        isTrue,
      );
      expect(
        GithubUpdaterService.isAllowedDownloadUrl(
          'https://objects.githubusercontent.com/github-production-release-asset/app.apk',
        ),
        isTrue,
      );
      expect(
        GithubUpdaterService.isAllowedDownloadUrl('http://github.com/app.apk'),
        isFalse,
      );
      expect(
        GithubUpdaterService.isAllowedDownloadUrl('https://evil.example.com/app.apk'),
        isFalse,
      );
    });

    test('Rechaza descarga OTA si falta SHA-256 o el origen no es GitHub con OtaSecurityException', () async {
      final updater = GithubUpdaterService();
      const missingHashRelease = ReleaseUpdateInfo(
        version: '1.1.0',
        versionCode: 6,
        apkUrl: 'https://github.com/JosafatMurilloHdz/Lua/releases/download/v1.1.0/app.apk',
        sizeMb: 20.0,
        sha256: '',
        changelog: 'Test',
        publishedAt: '2026-12-07T00:00:00Z',
      );
      await expectLater(
        updater.downloadAndVerifyApk(
          release: missingHashRelease,
          onProgress: (_) {},
        ),
        throwsA(isA<OtaSecurityException>()),
      );

      final untrustedHostRelease = ReleaseUpdateInfo(
        version: '1.1.0',
        versionCode: 6,
        apkUrl: 'https://example.com/app.apk',
        sizeMb: 20.0,
        sha256: 'a' * 64,
        changelog: 'Test',
        publishedAt: '2026-12-07T00:00:00Z',
      );
      await expectLater(
        updater.downloadAndVerifyApk(
          release: untrustedHostRelease,
          onProgress: (_) {},
        ),
        throwsA(isA<OtaSecurityException>()),
      );
    });
  });
}
