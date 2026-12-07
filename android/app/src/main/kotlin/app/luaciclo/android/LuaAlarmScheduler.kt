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
        val hour = obj.optInt("hour", 21)
        val minute = obj.optInt("minute", 0)
        val title = obj.optString("title", "Lúa")
        val body = obj.optString("body", "Lúa: tienes una nota nueva")
        val triggerAtMillis = computeNextTriggerMillis(hour, minute)

        val intent = Intent(context, LuaAlarmReceiver::class.java).apply {
            action = "app.luaciclo.android.ACTION_FIRE_REMINDER"
            putExtra("alarm_id", id)
            putExtra("alarm_title", title)
            putExtra("alarm_body", body)
            putExtra("alarm_hour", hour)
            putExtra("alarm_minute", minute)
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

    fun isAlarmActive(context: Context, id: Int): Boolean {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_ALARMS_JSON, "[]") ?: "[]"
        val arr = try {
            JSONArray(raw)
        } catch (_: Exception) {
            return false
        }
        for (i in 0 until arr.length()) {
            val obj = arr.optJSONObject(i) ?: continue
            if (obj.optInt("id", 0) == id) {
                return obj.optBoolean("active", false)
            }
        }
        return false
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

    private fun computeNextTriggerMillis(hour: Int, minute: Int): Long {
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
        return target.timeInMillis
    }
}
