package app.luaciclo.android

import android.Manifest
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import org.json.JSONObject

/**
 * Recibe las alarmas programadas, muestra una notificación discreta en pantalla bloqueada
 * y reprograma automáticamente la ocurrencia del día siguiente.
 */
class LuaAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("alarm_id", 1001)
        val title = intent.getStringExtra("alarm_title") ?: "Lúa"
        val body = intent.getStringExtra("alarm_body") ?: "Lúa: tienes una nota nueva"
        val hour = intent.getIntExtra("alarm_hour", 21)
        val minute = intent.getIntExtra("alarm_minute", 0)

        LuaAlarmScheduler.ensureNotificationChannel(context)

        val openAppIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentIntent = PendingIntent.getActivity(
            context,
            id,
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val hasPostPermission = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true
        }

        if (hasPostPermission) {
            val notification = NotificationCompat.Builder(context, LuaAlarmScheduler.CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(body)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true)
                .setContentIntent(contentIntent)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .build()

            NotificationManagerCompat.from(context).notify(id, notification)
        }

        // Reprogramar para el siguiente día únicamente si el recordatorio sigue activo
        if (LuaAlarmScheduler.isAlarmActive(context, id)) {
            val nextObj = JSONObject().apply {
                put("id", id)
                put("title", title)
                put("body", body)
                put("hour", hour)
                put("minute", minute)
                put("active", true)
            }
            LuaAlarmScheduler.scheduleSingleAlarm(context, nextObj)
        }
    }
}
