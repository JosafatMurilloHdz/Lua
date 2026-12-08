import 'dart:convert';

import 'package:flutter/services.dart';

import '../database/app_database.dart';
import 'biometric_lock_service.dart';

/// Sincroniza la tabla `recordatorios_programados` hacia el programador nativo de
/// Android (`AlarmManager` + `BootAndUpdateReceiver`) enviando únicamente horarios y
/// el texto discreto elegido por la usuaria.
class ReminderAlarmService {
  ReminderAlarmService({BiometricLockService? biometricLockService})
      : _biometricLockService = biometricLockService;

  static const MethodChannel _channel = MethodChannel('app.luaciclo.android/alarms');
  final BiometricLockService? _biometricLockService;

  Future<bool> requestNotificationPermission() async {
    _biometricLockService?.markInternalOsIntentInProgress();
    try {
      return await _channel.invokeMethod<bool>('requestNotificationPermission') ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return false;
    } finally {
      _biometricLockService?.finishInternalOsIntent();
    }
  }

  Future<bool> canScheduleExactAlarms() async {
    try {
      return await _channel.invokeMethod<bool>('canScheduleExactAlarms') ?? true;
    } on MissingPluginException {
      return true;
    }
  }

  Future<void> openExactAlarmSettings() async {
    _biometricLockService?.markFireAndForgetOsIntent();
    try {
      await _channel.invokeMethod<bool>('openExactAlarmSettings');
    } on MissingPluginException {
      // No-op en pruebas unitarias
    }
  }

  Future<void> syncFromDatabase(AppDatabase db) async {
    final rows = await db.select(db.recordatoriosProgramados).get();
    final payload = rows.map((r) {
      final parts = r.horaLocal.split(':');
      final hour = (parts.isNotEmpty ? int.tryParse(parts[0]) ?? 21 : 21).clamp(0, 23);
      final minute = (parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0).clamp(0, 59);
      return <String, dynamic>{
        'id': r.id,
        'title': 'Lúa',
        'body': r.textoDiscreto.trim().isEmpty
            ? 'Lúa: tienes una nota nueva'
            : r.textoDiscreto.trim(),
        'hour': hour,
        'minute': minute,
        'daysOfWeek': r.diasSemana,
        'active': r.activo,
      };
    }).toList();

    try {
      await _channel.invokeMethod<bool>(
        'syncAlarms',
        {'alarmsJson': jsonEncode(payload)},
      );
    } on MissingPluginException {
      // No-op fuera de Android
    } on PlatformException {
      // No bloquear la UI si el programador nativo falla
    }
  }
}
