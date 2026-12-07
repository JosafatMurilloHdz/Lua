package app.luaciclo.android

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Restaura inmediatamente todas las alarmas activas de Lúa cuando el celular se reinicia
 * (BOOT_COMPLETED) o cuando la app se actualiza encima de sí misma vía OTA (MY_PACKAGE_REPLACED).
 */
class BootAndUpdateReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            LuaAlarmScheduler.rescheduleStoredAlarms(context)
        }
    }
}
