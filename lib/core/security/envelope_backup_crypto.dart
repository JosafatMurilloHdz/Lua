import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

/// Parámetros de Argon2id calibrados para teléfonos Android de gama media (64 MiB, t=3, p=1).
class Argon2Params {
  const Argon2Params({
    this.memoryKiB = 65536, // 64 MiB
    this.iterations = 3,
    this.parallelism = 1,
    this.hashLength = 32,
  });

  /// Parámetros reducidos únicamente para pruebas unitarias rápidas.
  const Argon2Params.fastForTesting()
      : memoryKiB = 1024,
        iterations = 1,
        parallelism = 1,
        hashLength = 32;

  final int memoryKiB;
  final int iterations;
  final int parallelism;
  final int hashLength;

  Map<String, dynamic> toJson() => {
        'algorithm': 'argon2id',
        'memory_kib': memoryKiB,
        'iterations': iterations,
        'parallelism': parallelism,
        'hash_length': hashLength,
      };

  static const int minMemoryKiB = 1024; // 1 MiB mínimo (permite tests)
  static const int maxMemoryKiB = 262144; // 256 MiB máximo (previene OOM/DoS)
  static const int minIterations = 1;
  static const int maxIterations = 20;
  static const int minParallelism = 1;
  static const int maxParallelism = 8;

  factory Argon2Params.fromJson(Map<String, dynamic> json) {
    final alg = json['algorithm'];
    if (alg != null && alg != 'argon2id') {
      throw BackupDecryptionException('Algoritmo KDF no soportado: $alg');
    }
    final mem = json['memory_kib'];
    final iter = json['iterations'];
    final par = json['parallelism'];
    final hashLen = json['hash_length'] ?? 32;
    if (mem is! num || iter is! num || par is! num || hashLen is! num) {
      throw BackupDecryptionException('Parámetros KDF inválidos en el encabezado.');
    }
    final memoryKiB = mem.toInt();
    final iterations = iter.toInt();
    final parallelism = par.toInt();
    final hashLength = hashLen.toInt();
    if (memoryKiB < minMemoryKiB ||
        memoryKiB > maxMemoryKiB ||
        iterations < minIterations ||
        iterations > maxIterations ||
        parallelism < minParallelism ||
        parallelism > maxParallelism ||
        hashLength != 32) {
      throw BackupDecryptionException(
        'Parámetros Argon2id fuera de rango seguro (memoria=$memoryKiB KiB, iter=$iterations, p=$parallelism).',
      );
    }
    return Argon2Params(
      memoryKiB: memoryKiB,
      iterations: iterations,
      parallelism: parallelism,
      hashLength: hashLength,
    );
  }
}

/// Excepción lanzada cuando falla el descifrado, la contraseña o la integridad AAD.
class BackupDecryptionException implements Exception {
  BackupDecryptionException(
    this.message, {
    this.isWrongSecret = false,
    this.isVersionMismatch = false,
  });
  final String message;
  final bool isWrongSecret;
  final bool isVersionMismatch;

  @override
  String toString() => 'BackupDecryptionException: $message';
}

/// Resultado de descifrar un archivo `.luabackup`.
class DecryptedBackupResult {
  const DecryptedBackupResult({
    required this.payload,
    required this.dek,
    required this.formatVersion,
    required this.createdAtUtc,
  });

  final Map<String, dynamic> payload;
  final Uint8List dek;
  final int formatVersion;
  final String createdAtUtc;
}

/// Migrador versionado de respaldos JSON (`v1 -> current`).
class BackupMigrator {
  static const int currentFormatVersion = 1;

  /// Aplica adaptadores secuenciales para garantizar que cualquier respaldo antiguo
  /// pueda restaurarse en versiones posteriores de Lúa.
  static Map<String, dynamic> migrateToCurrent(Map<String, dynamic> rawPayload) {
    final version = (rawPayload['backup_format_version'] as num?)?.toInt() ?? 0;
    if (version < 1) {
      throw BackupDecryptionException(
        'Versión de formato de respaldo inválida o ausente: $version',
      );
    }
    if (version > currentFormatVersion) {
      throw BackupDecryptionException(
        'Este respaldo fue creado con una versión más nueva de Lúa (v$version). Actualiza la app primero.',
        isVersionMismatch: true,
      );
    }

    var current = Map<String, dynamic>.from(rawPayload);
    // Cuando exista v2, aquí se aplicará: if (version == 1) { current = _migrateV1ToV2(current); }
    current['backup_format_version'] = currentFormatVersion;
    return current;
  }
}

/// Implementación en Dart puro del cifrado de sobre (*envelope encryption*) para `.luabackup`:
/// - Contenido lógico JSON comprimido con GZIP y cifrado con AES-256-GCM usando DEK aleatoria.
/// - Encabezado completo serializado canónicamente y autenticado como AAD en AES-256-GCM.
/// - Doble envoltura de la DEK: Bloque A (contraseña + Argon2id) y Bloque B (código de recuperación).
class EnvelopeBackupCrypto {
  static const String magicFormat = 'LUA_ENVELOPE_V1';
  static const String _recoveryAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  /// Genera un código de recuperación imprimible de alta entropía (24 caracteres = ~120 bits).
  /// Formato: `LUA-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX` (sin caracteres ambiguos 0/O/1/I/L).
  static String generateRecoveryCode() {
    final rng = Random.secure();
    final groups = List<String>.generate(6, (_) {
      final chars = List<String>.generate(
        4,
        (_) => _recoveryAlphabet[rng.nextInt(_recoveryAlphabet.length)],
      );
      return chars.join();
    });
    return 'LUA-${groups.join('-')}';
  }

  /// Normaliza un código de recuperación ingresado manualmente (ignora espacios y minúsculas).
  static String normalizeRecoveryCode(String input) {
    final cleaned = input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (cleaned.startsWith('LUA') && cleaned.length == 27) {
      final body = cleaned.substring(3);
      return 'LUA-${body.substring(0, 4)}-${body.substring(4, 8)}-'
          '${body.substring(8, 12)}-${body.substring(12, 16)}-'
          '${body.substring(16, 20)}-${body.substring(20, 24)}';
    }
    return input.trim().toUpperCase();
  }

  /// Calcula un hash SHA-256 determinístico del contenido lógico ordenado para evitar subidas duplicadas.
  static String computeDeterministicLogicalHash(Map<String, dynamic> logicalPayload) {
    final canonical = canonicalJsonEncode(logicalPayload);
    return crypto.sha256.convert(utf8.encode(canonical)).toString();
  }

  /// Serializa un objeto JSON con llaves ordenadas alfabéticamente de forma recursiva.
  static String canonicalJsonEncode(Object? value) {
    return jsonEncode(_sortRecursively(value));
  }

  static Object? _sortRecursively(Object? value) {
    if (value is Map) {
      final sortedKeys = value.keys.map((k) => k.toString()).toList()..sort();
      return <String, Object?>{
        for (final k in sortedKeys) k: _sortRecursively(value[k]),
      };
    }
    if (value is List) {
      return value.map(_sortRecursively).toList();
    }
    return value;
  }

  /// Crea un archivo `.luabackup` cifrado con cifrado de sobre (ejecuta Argon2id en un Isolate).
  static Future<Uint8List> encryptEnvelope({
    required Map<String, dynamic> logicalPayload,
    required Uint8List dek,
    required String backupPassword,
    required String recoveryCode,
    Argon2Params argon2Params = const Argon2Params(),
    bool runInIsolate = true,
  }) async {
    if (dek.length != 32) {
      throw ArgumentError('La DEK debe medir exactamente 32 bytes (256 bits).');
    }
    if (backupPassword.length < 8 || backupPassword.trim().isEmpty) {
      throw ArgumentError('La contraseña de respaldo debe tener al menos 8 caracteres.');
    }
    final normalizedRecovery = normalizeRecoveryCode(recoveryCode);
    if (normalizedRecovery.isEmpty) {
      throw ArgumentError('El código de recuperación no puede estar vacío.');
    }
    final payloadCopy = Map<String, dynamic>.from(logicalPayload);
    payloadCopy['backup_format_version'] = BackupMigrator.currentFormatVersion;

    Future<Uint8List> work() => _encryptEnvelopeSyncEntry(
          logicalPayload: payloadCopy,
          dek: dek,
          backupPassword: backupPassword,
          normalizedRecoveryCode: normalizedRecovery,
          argon2Params: argon2Params,
        );

    return runInIsolate ? Isolate.run(work) : work();
  }

  /// Cifra un respaldo nocturno en segundo plano reutilizando los bloques envueltos existentes
  /// y la DEK almacenada en Android Keystore, sin pedir contraseña a la usuaria.
  static Future<Uint8List> encryptSilentWithExistingWrappers({
    required Map<String, dynamic> logicalPayload,
    required Uint8List dek,
    required Map<String, dynamic> existingWrappedBlockA,
    required Map<String, dynamic> existingWrappedBlockB,
    required Argon2Params argon2Params,
  }) async {
    final payloadCopy = Map<String, dynamic>.from(logicalPayload);
    payloadCopy['backup_format_version'] = BackupMigrator.currentFormatVersion;
    final gzipped = Uint8List.fromList(gzip.encode(utf8.encode(canonicalJsonEncode(payloadCopy))));

    final payloadNonce = _randomBytes(12);
    final header = <String, dynamic>{
      'magic': magicFormat,
      'backup_format_version': BackupMigrator.currentFormatVersion,
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'kdf': argon2Params.toJson(),
      'wrapped_dek_password': existingWrappedBlockA,
      'wrapped_dek_recovery': existingWrappedBlockB,
      'payload_nonce': base64Encode(payloadNonce),
    };

    final canonicalHeader = canonicalJsonEncode(header);
    final aad = utf8.encode(canonicalHeader);

    final aesGcm = AesGcm.with256bits();
    final secretBox = await aesGcm.encrypt(
      gzipped,
      secretKey: SecretKey(dek),
      nonce: payloadNonce,
      aad: aad,
    );

    final envelope = <String, dynamic>{
      'header': header,
      'ciphertext': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  /// Descifra un archivo `.luabackup` utilizando la contraseña de respaldo (Bloque A).
  static Future<DecryptedBackupResult> decryptWithPassword({
    required Uint8List encryptedBytes,
    required String backupPassword,
    bool runInIsolate = true,
  }) async {
    Future<DecryptedBackupResult> work() => _decryptEnvelopeInternal(
          encryptedBytes: encryptedBytes,
          secret: backupPassword,
          useRecoveryBlock: false,
        );
    return runInIsolate ? Isolate.run(work) : work();
  }

  /// Descifra un archivo `.luabackup` utilizando el código de recuperación imprimible (Bloque B).
  static Future<DecryptedBackupResult> decryptWithRecoveryCode({
    required Uint8List encryptedBytes,
    required String recoveryCode,
    bool runInIsolate = true,
  }) async {
    final normalized = normalizeRecoveryCode(recoveryCode);
    Future<DecryptedBackupResult> work() => _decryptEnvelopeInternal(
          encryptedBytes: encryptedBytes,
          secret: normalized,
          useRecoveryBlock: true,
        );
    return runInIsolate ? Isolate.run(work) : work();
  }

  /// Extrae el encabezado sin descifrar (útil para reutilizar bloques A y B en respaldos silenciosos).
  static Map<String, dynamic> extractHeader(Uint8List encryptedBytes) {
    try {
      final decoded = jsonDecode(utf8.decode(encryptedBytes)) as Map<String, dynamic>;
      return Map<String, dynamic>.from(decoded['header'] as Map<String, dynamic>);
    } catch (e) {
      throw BackupDecryptionException('Archivo .luabackup inválido o corrupto: $e');
    }
  }

  static Future<Uint8List> _encryptEnvelopeSyncEntry({
    required Map<String, dynamic> logicalPayload,
    required Uint8List dek,
    required String backupPassword,
    required String normalizedRecoveryCode,
    required Argon2Params argon2Params,
  }) async {
    final blockA = await _wrapDekWithSecret(
      dek: dek,
      secret: backupPassword,
      params: argon2Params,
    );
    final blockB = await _wrapDekWithSecret(
      dek: dek,
      secret: normalizedRecoveryCode,
      params: argon2Params,
    );

    final gzipped = Uint8List.fromList(
      gzip.encode(utf8.encode(canonicalJsonEncode(logicalPayload))),
    );
    final payloadNonce = _randomBytes(12);

    final header = <String, dynamic>{
      'magic': magicFormat,
      'backup_format_version': BackupMigrator.currentFormatVersion,
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'kdf': argon2Params.toJson(),
      'wrapped_dek_password': blockA,
      'wrapped_dek_recovery': blockB,
      'payload_nonce': base64Encode(payloadNonce),
    };

    final canonicalHeader = canonicalJsonEncode(header);
    final aad = utf8.encode(canonicalHeader);

    final aesGcm = AesGcm.with256bits();
    final secretBox = await aesGcm.encrypt(
      gzipped,
      secretKey: SecretKey(dek),
      nonce: payloadNonce,
      aad: aad,
    );

    final envelope = <String, dynamic>{
      'header': header,
      'ciphertext': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  static Future<DecryptedBackupResult> _decryptEnvelopeInternal({
    required Uint8List encryptedBytes,
    required String secret,
    required bool useRecoveryBlock,
  }) async {
    final Map<String, dynamic> envelope;
    try {
      envelope = jsonDecode(utf8.decode(encryptedBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw BackupDecryptionException('El archivo seleccionado no es un respaldo válido de Lúa.');
    }

    final headerRaw = envelope['header'];
    if (headerRaw is! Map<String, dynamic>) {
      throw BackupDecryptionException('Encabezado del respaldo ausente o dañado.');
    }
    if (headerRaw['magic'] != magicFormat) {
      throw BackupDecryptionException('Formato de sobre criptográfico no reconocido.');
    }

    final kdfRaw = headerRaw['kdf'];
    if (kdfRaw is! Map) {
      throw BackupDecryptionException('Parámetros KDF ausentes o dañados en el respaldo.');
    }
    final argon2Params = Argon2Params.fromJson(Map<String, dynamic>.from(kdfRaw));

    final blockKey = useRecoveryBlock ? 'wrapped_dek_recovery' : 'wrapped_dek_password';
    final wrappedBlockRaw = headerRaw[blockKey];
    if (wrappedBlockRaw is! Map) {
      throw BackupDecryptionException('Bloque criptográfico de llave ausente o dañado.');
    }
    final wrappedBlock = Map<String, dynamic>.from(wrappedBlockRaw);

    final dek = await _unwrapDekWithSecret(
      wrappedBlock: wrappedBlock,
      secret: secret,
      params: argon2Params,
    );

    final canonicalHeader = canonicalJsonEncode(headerRaw);
    final aad = utf8.encode(canonicalHeader);
    final Uint8List payloadNonce;
    final Uint8List ciphertext;
    final Uint8List macBytes;
    try {
      final nonceStr = headerRaw['payload_nonce'];
      final cipherStr = envelope['ciphertext'];
      final macStr = envelope['mac'];
      if (nonceStr is! String || cipherStr is! String || macStr is! String) {
        throw const FormatException('Campos binarios inválidos');
      }
      payloadNonce = base64Decode(nonceStr);
      ciphertext = base64Decode(cipherStr);
      macBytes = base64Decode(macStr);
      if (payloadNonce.length != 12 || macBytes.length != 16) {
        throw const FormatException('Longitudes de nonce o MAC inválidas');
      }
    } catch (_) {
      throw BackupDecryptionException('Estructura cifrada del respaldo incompleta o corrupta.');
    }

    final aesGcm = AesGcm.with256bits();
    final List<int> decryptedGzip;
    try {
      decryptedGzip = await aesGcm.decrypt(
        SecretBox(ciphertext, nonce: payloadNonce, mac: Mac(macBytes)),
        secretKey: SecretKey(dek),
        aad: aad,
      );
    } on SecretBoxAuthenticationError {
      throw BackupDecryptionException(
        'Fallo de verificación de integridad (AAD/GCM). El archivo fue alterado o está dañado.',
      );
    }

    final Map<String, dynamic> rawPayload;
    try {
      final jsonStr = utf8.decode(gzip.decode(decryptedGzip));
      rawPayload = jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      throw BackupDecryptionException('No se pudo descomprimir el contenido JSON del respaldo.');
    }

    final migrated = BackupMigrator.migrateToCurrent(rawPayload);
    return DecryptedBackupResult(
      payload: migrated,
      dek: dek,
      formatVersion: (migrated['backup_format_version'] as num).toInt(),
      createdAtUtc: headerRaw['created_at'] as String? ?? '',
    );
  }

  static Future<Map<String, dynamic>> _wrapDekWithSecret({
    required Uint8List dek,
    required String secret,
    required Argon2Params params,
  }) async {
    final salt = _randomBytes(16);
    final kek = await _deriveArgon2Key(secret: secret, salt: salt, params: params);
    final nonce = _randomBytes(12);
    final aesGcm = AesGcm.with256bits();
    final box = await aesGcm.encrypt(
      dek,
      secretKey: kek,
      nonce: nonce,
    );
    return <String, dynamic>{
      'salt': base64Encode(salt),
      'nonce': base64Encode(nonce),
      'ciphertext': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    };
  }

  static Future<Uint8List> _unwrapDekWithSecret({
    required Map<String, dynamic> wrappedBlock,
    required String secret,
    required Argon2Params params,
  }) async {
    final Uint8List salt;
    final Uint8List nonce;
    final Uint8List ciphertext;
    final Uint8List macBytes;
    try {
      final saltStr = wrappedBlock['salt'];
      final nonceStr = wrappedBlock['nonce'];
      final cipherStr = wrappedBlock['ciphertext'];
      final macStr = wrappedBlock['mac'];
      if (saltStr is! String ||
          nonceStr is! String ||
          cipherStr is! String ||
          macStr is! String) {
        throw const FormatException('Campos del bloque envuelto inválidos');
      }
      salt = base64Decode(saltStr);
      nonce = base64Decode(nonceStr);
      ciphertext = base64Decode(cipherStr);
      macBytes = base64Decode(macStr);
      if (salt.length < 8 || nonce.length != 12 || macBytes.length != 16) {
        throw const FormatException('Longitudes del bloque envuelto inválidas');
      }
    } catch (_) {
      throw BackupDecryptionException('El bloque de llave del respaldo está corrupto.');
    }

    final kek = await _deriveArgon2Key(secret: secret, salt: salt, params: params);
    final aesGcm = AesGcm.with256bits();
    try {
      final clear = await aesGcm.decrypt(
        SecretBox(ciphertext, nonce: nonce, mac: Mac(macBytes)),
        secretKey: kek,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw BackupDecryptionException(
        'Contraseña o código de recuperación incorrecto.',
        isWrongSecret: true,
      );
    }
  }

  static Future<SecretKey> _deriveArgon2Key({
    required String secret,
    required List<int> salt,
    required Argon2Params params,
  }) async {
    final kdf = Argon2id(
      memory: params.memoryKiB,
      parallelism: params.parallelism,
      iterations: params.iterations,
      hashLength: params.hashLength,
    );
    return kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(secret)),
      nonce: salt,
    );
  }

  static Uint8List _randomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(List<int>.generate(length, (_) => rng.nextInt(256)));
  }
}
