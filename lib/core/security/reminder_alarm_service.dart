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
    try {
      return await _channel.invokeMethod<bool>('requestNotificationPermission') ?? true;
    } on MissingPluginException {
      return true;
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
    _biometricLockService?.markInternalOsIntentInProgress();
    try {
      await _channel.invokeMethod<bool>('openExactAlarmSettings');
    } on MissingPluginException {
      // No-op en pruebas unitarias
    } finally {
      _biometricLockService?.finishInternalOsIntent();
    }
  }

  Future<void> syncFromDatabase(AppDatabase db) async {
    final rows = await db.select(db.recordatoriosProgramados).get();
    final payload = rows.map((r) {
      final parts = r.horaLocal.split(':');
      final hour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 21 : 21;
      final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
      return <String, dynamic>{
        'id': r.id,
        'title': 'Lúa',
        'body': r.textoDiscreto.trim().isEmpty
            ? 'Lúa: tienes una nota nueva'
            : r.textoDiscreto.trim(),
        'hour': hour,
        'minute': minute,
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
    }
  }
}
