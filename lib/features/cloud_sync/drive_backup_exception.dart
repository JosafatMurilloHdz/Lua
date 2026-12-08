import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

/// Fallo del respaldo en Google Drive con un mensaje claro y breve para la usuaria.
/// Cuando el problema no depende de ella (configuración de la app, servicio de Google),
/// el mensaje lo dice y añade un código corto de referencia.
class DriveBackupException implements Exception {
  const DriveBackupException(this.message);

  final String message;

  static const String _noConnection =
      'No hay conexión a internet. Revisa tu red e inténtalo de nuevo.';
  static const String _sessionExpired =
      'Tu sesión de Google caducó. Vuelve a vincular tu cuenta.';
  static const String _generic =
      'No se pudo completar la operación con Google Drive. Inténtalo de nuevo más tarde.';

  /// Traduce cualquier error del inicio de sesión de Google o de la API de Drive.
  factory DriveBackupException.from(Object error) {
    if (error is DriveBackupException) return error;
    if (error is PlatformException) return _fromSignIn(error);
    if (error is DioException) return _fromDio(error);
    if (error is SocketException) return const DriveBackupException(_noConnection);
    return const DriveBackupException(_generic);
  }

  static DriveBackupException _fromSignIn(PlatformException e) {
    final raw = '${e.code} ${e.message ?? ''} ${e.details ?? ''}'.toLowerCase();
    final status = int.tryParse(
      RegExp(r'apiexception:\s*(\d+)').firstMatch(raw)?.group(1) ?? '',
    );

    if (e.code == 'network_error' ||
        status == 7 ||
        status == 15 ||
        raw.contains('networkerror')) {
      return const DriveBackupException(_noConnection);
    }
    if (e.code == 'sign_in_required' || status == 4) {
      return const DriveBackupException(_sessionExpired);
    }
    if (status == 10 || raw.contains('developererror')) {
      return const DriveBackupException(
        'No se pudo vincular tu cuenta: Google no reconoce esta versión de Lúa. '
        'Es un problema de configuración de la app, no de tu cuenta (código 10).',
      );
    }
    if (status == 12500) {
      return const DriveBackupException(
        'Google no pudo completar el inicio de sesión con esta cuenta. '
        'Prueba con otra cuenta o inténtalo más tarde (código 12500).',
      );
    }
    if (status == 1 || status == 2 || status == 3 || status == 9) {
      return const DriveBackupException(
        'Tu teléfono necesita activar o actualizar los Servicios de Google Play '
        'para iniciar sesión.',
      );
    }
    final ref = status != null ? ' (código $status)' : '';
    return DriveBackupException(
      'No se pudo iniciar sesión con Google. Inténtalo de nuevo más tarde$ref.',
    );
  }

  static DriveBackupException _fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const DriveBackupException(
          'La conexión tardó demasiado. Inténtalo de nuevo con mejor señal.',
        );
      case DioExceptionType.connectionError:
        return const DriveBackupException(_noConnection);
      case DioExceptionType.badResponse:
        return _fromStatus(e.response?.statusCode, _driveErrorText(e.response?.data));
      case DioExceptionType.cancel:
        return const DriveBackupException('La operación se canceló.');
      default:
        if (e.error is SocketException) {
          return const DriveBackupException(_noConnection);
        }
        return const DriveBackupException(_generic);
    }
  }

  static DriveBackupException _fromStatus(int? status, String detail) {
    if (status == 401) return const DriveBackupException(_sessionExpired);
    if (status == 429 ||
        (status == 403 &&
            (detail.contains('ratelimit') || detail.contains('dailylimit')))) {
      return const DriveBackupException(
        'Google Drive recibió demasiadas solicitudes. Espera unos minutos e inténtalo de nuevo.',
      );
    }
    if (status == 403) {
      if (detail.contains('accessnotconfigured') ||
          detail.contains('has not been used') ||
          detail.contains('is disabled')) {
        return const DriveBackupException(
          'Google Drive no está habilitado para esta app. '
          'Es un problema de configuración, no de tu cuenta (código 403).',
        );
      }
      if (detail.contains('storagequotaexceeded')) {
        return const DriveBackupException(
          'Tu Google Drive no tiene espacio libre. Libera espacio e inténtalo de nuevo.',
        );
      }
      if (detail.contains('insufficient') || detail.contains('scope')) {
        return const DriveBackupException(
          'Lúa no tiene permiso para guardar en tu Drive. '
          'Desvincula tu cuenta y vuélvela a vincular aceptando el permiso.',
        );
      }
      return const DriveBackupException(
        'Google Drive rechazó la operación (código 403).',
      );
    }
    if (status != null && status >= 500) {
      return const DriveBackupException(
        'Google Drive no está disponible en este momento. Inténtalo más tarde.',
      );
    }
    final ref = status != null ? ' (código $status)' : '';
    return DriveBackupException('Google Drive respondió con un error inesperado$ref.');
  }

  /// Junta motivo, estado y mensaje del cuerpo de error de la API de Drive (en minúsculas).
  static String _driveErrorText(Object? data) {
    if (data is! Map) return '';
    final error = data['error'];
    if (error is! Map) return '';
    final errors = error['errors'];
    final reason = errors is List && errors.isNotEmpty && errors.first is Map
        ? (errors.first as Map)['reason']
        : null;
    return [reason, error['status'], error['message']]
        .whereType<String>()
        .join(' ')
        .toLowerCase();
  }

  @override
  String toString() => 'DriveBackupException: $message';
}
