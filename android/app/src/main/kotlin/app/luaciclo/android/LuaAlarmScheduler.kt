package app.luaciclo.android

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/**
 * Programador nativo de alarmas exactas (con degradación controlada si falta permiso exacto).
 * Persiste únicamente IDs, horarios y texto discreto (sin datos médicos sensibles) para poder
 * reprogramar las alarmas tras BOOT_COMPLETED y MY_PACKAGE_REPLACED.
 */
object LuaAlarmScheduler {
    const val PREFS_NAME = "lua_alarm_registry"
    const val KEY_ALARMS_JSON = "active_alarms_json"
    const val CHANNEL_ID = "lua_discreet_reminders"
    const val CHANNEL_NAME = "Recordatorios de Lúa"

    fun ensureNotificationChannel(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val channel = NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Recordatorios personales y discretos configurados en Lúa"
                lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            }
            manager.createNotificationChannel(channel)
        }
    }

    fun syncAndRescheduleAll(context: Context, alarmsJson: String) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val previousJson = prefs.getString(KEY_ALARMS_JSON, "[]") ?: "[]"
        cancelAllFromJson(context, previousJson)

        prefs.edit().putString(KEY_ALARMS_JSON, alarmsJson).apply()
        rescheduleStoredAlarms(context)
    }

    fun rescheduleStoredAlarms(context: Context) {
        ensureNotificationChannel(context)
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_ALARMS_JSON, "[]") ?: "[]"
        val arr = try {
            JSONArray(raw)
        } catch (_: Exception) {
            JSONArray()
        }

        for (i in 0 until arr.length()) {
            val obj = arr.optJSONObject(i) ?: continue
            if (!obj.optBoolean("active", true)) continue
            scheduleSingleAlarm(context, obj)
        }
    }

    fun scheduleSingleAlarm(context: Context, obj: JSONObject) {
        val id = obj.optInt("id", 0)
        if (id <= 0) return
        val hour = obj.optInt("hour", 21).coerceIn(0, 23)
        val minute = obj.optInt("minute", 0).coerceIn(0, 59)
        val title = obj.optString("title", "Lúa")
        val body = obj.optString("body", "Lúa: tienes una nota nueva")
        val daysOfWeek = obj.optString("daysOfWeek", "1,2,3,4,5,6,7")
        val triggerAtMillis = computeNextTriggerMillis(hour, minute, daysOfWeek)

        val intent = Intent(context, LuaAlarmReceiver::class.java).apply {
            action = "app.luaciclo.android.ACTION_FIRE_REMINDER"
            putExtra("alarm_id", id)
            putExtra("alarm_title", title)
            putExtra("alarm_body", body)
            putExtra("alarm_hour", hour)
            putExtra("alarm_minute", minute)
            putExtra("alarm_days", daysOfWeek)
        }

        val pendingIntent = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val canUseExact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }

        if (canUseExact) {
            try {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    triggerAtMillis,
                    pendingIntent
                )
            } catch (_: SecurityException) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    triggerAtMillis,
                    pendingIntent
                )
            }
        } else {
            // Degradación controlada si la usuaria no concedió permiso de alarmas exactas
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAtMillis,
                pendingIntent
            )
        }
    }

    fun getStoredActiveAlarm(context: Context, id: Int): JSONObject? {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_ALARMS_JSON, "[]") ?: "[]"
        val arr = try {
            JSONArray(raw)
        } catch (_: Exception) {
            return null
        }
        for (i in 0 until arr.length()) {
            val obj = arr.optJSONObject(i) ?: continue
            if (obj.optInt("id", 0) == id && obj.optBoolean("active", false)) {
                return obj
            }
        }
        return null
    }

    fun isAlarmActive(context: Context, id: Int): Boolean {
        return getStoredActiveAlarm(context, id) != null
    }

    fun cancelAllFromJson(context: Context, raw: String) {
        val arr = try {
            JSONArray(raw)
        } catch (_: Exception) {
            return
        }
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        for (i in 0 until arr.length()) {
            val obj = arr.optJSONObject(i) ?: continue
            val id = obj.optInt("id", 0)
            if (id <= 0) continue
            val intent = Intent(context, LuaAlarmReceiver::class.java).apply {
                action = "app.luaciclo.android.ACTION_FIRE_REMINDER"
            }
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                id,
                intent,
                PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
            )
            if (pendingIntent != null) {
                alarmManager.cancel(pendingIntent)
                pendingIntent.cancel()
            }
        }
    }

    private fun parseAllowedIsoDays(daysOfWeek: String): Set<Int> {
        val parsed = daysOfWeek
            .split(",")
            .mapNotNull { it.trim().toIntOrNull() }
            .filter { it in 1..7 }
            .toSet()
        return if (parsed.isEmpty()) setOf(1, 2, 3, 4, 5, 6, 7) else parsed
    }

    private fun calendarToIsoDayOfWeek(calendarDay: Int): Int = when (calendarDay) {
        Calendar.MONDAY -> 1
        Calendar.TUESDAY -> 2
        Calendar.WEDNESDAY -> 3
        Calendar.THURSDAY -> 4
        Calendar.FRIDAY -> 5
        Calendar.SATURDAY -> 6
        else -> 7
    }

    private fun computeNextTriggerMillis(hour: Int, minute: Int, daysOfWeek: String): Long {
        val allowedDays = parseAllowedIsoDays(daysOfWeek)
        val now = Calendar.getInstance()
        val target = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, minute)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        if (target.timeInMillis <= now.timeInMillis + 60_000L) {
            target.add(Calendar.DAY_OF_YEAR, 1)
        }
        var guard = 0
        while (!allowedDays.contains(calendarToIsoDayOfWeek(target.get(Calendar.DAY_OF_WEEK))) && guard < 8) {
            target.add(Calendar.DAY_OF_YEAR, 1)
            guard++
        }
        return target.timeInMillis
    }
}
