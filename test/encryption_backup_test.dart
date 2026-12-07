import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/core/security/envelope_backup_crypto.dart';
import 'package:lua_ciclo/core/security/local_key_manager.dart';
import 'package:lua_ciclo/features/github_updater/github_updater_service.dart';

void main() {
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

  group('Actualizador OTA GitHub Releases — comparación de versiones', () {
    test('Detecta versiones nuevas por versionCode y semver', () {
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
    });
  });
}
