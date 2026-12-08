package app.luaciclo.android

import android.Manifest
import android.app.Activity
import android.app.AlarmManager
import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PersistableBundle
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val SECURITY_CHANNEL = "app.luaciclo.android/security"
        private const val SAF_CHANNEL = "app.luaciclo.android/saf"
        private const val OTA_CHANNEL = "app.luaciclo.android/ota"
        private const val ALARMS_CHANNEL = "app.luaciclo.android/alarms"
        private const val WIDGET_CHANNEL = "app.luaciclo.android/widget"

        private const val REQ_EXPORT_SAF = 4101
        private const val REQ_IMPORT_SAF = 4102
        private const val REQ_POST_NOTIF = 4103
    }

    private var pendingSafResult: MethodChannel.Result? = null
    private var pendingSafExportBytes: ByteArray? = null
    private var pendingNotifPermResult: MethodChannel.Result? = null
    private var widgetChannel: MethodChannel? = null
    private var dartWidgetChannelReady = false
    private var pendingWidgetLoggerRequest = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // FLAG_SECURE activado por defecto (protección contra capturas y recientes)
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
        // Arranque en frío desde un toque de widget: el intent lua://daily-logger
        // se guarda como solicitud pendiente que Dart consume al inicializarse,
        // garantizando la apertura del registro aunque el deep link automático
        // no llegue al enrutador.
        if (isDailyLoggerIntent(intent)) {
            pendingWidgetLoggerRequest = true
        }
    }

    /// Deep link de los widgets de pantalla de inicio (lua://daily-logger).
    private fun isDailyLoggerIntent(intent: Intent?): Boolean {
        if (intent == null || intent.action != Intent.ACTION_VIEW) return false
        val data = intent.data ?: return false
        if (data.scheme != "lua") return false
        return data.host == "daily-logger" ||
            data.path == "/daily-logger" ||
            data.path == "/open/daily-logger"
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        // Arranque en caliente desde un toque de widget (launchMode=singleTop):
        // reenvía la solicitud a Dart para abrir el registro sin duplicar pantallas.
        if (isDailyLoggerIntent(intent)) {
            if (dartWidgetChannelReady) {
                widgetChannel?.invokeMethod("openDailyLogger", null)
            } else {
                pendingWidgetLoggerRequest = true
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURITY_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setFlagSecure" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: true
                        runOnUiThread {
                            if (enabled) {
                                window.setFlags(
                                    WindowManager.LayoutParams.FLAG_SECURE,
                                    WindowManager.LayoutParams.FLAG_SECURE
                                )
                            } else {
                                window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            }
                            result.success(enabled)
                        }
                    }
                    "copySensitiveText" -> {
                        val text = call.argument<String>("text") ?: ""
                        val label = call.argument<String>("label") ?: "Lúa"
                        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                        val clip = ClipData.newPlainText(label, text)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            clip.description.extras = PersistableBundle().apply {
                                putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
                            }
                        }
                        clipboard.setPrimaryClip(clip)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SAF_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "exportBackup" -> {
                        val suggestedName = call.argument<String>("fileName") ?: "respaldo_lua.luabackup"
                        val bytes = call.argument<ByteArray>("bytes")
                        if (bytes == null) {
                            result.error("INVALID_ARGS", "Faltan los bytes del respaldo.", null)
                            return@setMethodCallHandler
                        }
                        if (pendingSafResult != null) {
                            result.error("BUSY", "Ya hay un selector SAF abierto.", null)
                            return@setMethodCallHandler
                        }
                        pendingSafResult = result
                        pendingSafExportBytes = bytes
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "application/octet-stream"
                            putExtra(Intent.EXTRA_TITLE, suggestedName)
                        }
                        try {
                            startActivityForResult(intent, REQ_EXPORT_SAF)
                        } catch (e: Exception) {
                            pendingSafResult = null
                            pendingSafExportBytes = null
                            result.error("SAF_UNAVAILABLE", e.message, null)
                        }
                    }
                    "importBackup" -> {
                        if (pendingSafResult != null) {
                            result.error("BUSY", "Ya hay un selector SAF abierto.", null)
                            return@setMethodCallHandler
                        }
                        pendingSafResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "*/*"
                        }
                        try {
                            startActivityForResult(intent, REQ_IMPORT_SAF)
                        } catch (e: Exception) {
                            pendingSafResult = null
                            result.error("SAF_UNAVAILABLE", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, OTA_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canRequestPackageInstalls" -> {
                        val canInstall = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            packageManager.canRequestPackageInstalls()
                        } else {
                            true
                        }
                        result.success(canInstall)
                    }
                    "openUnknownSourcesSettings" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                val intent = Intent(
                                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    Uri.parse("package:$packageName")
                                ).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(intent)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SETTINGS_UNAVAILABLE", e.message, null)
                        }
                    }
                    "installApk" -> {
                        val apkPath = call.argument<String>("apkPath")
                        if (apkPath.isNullOrBlank()) {
                            result.error("INVALID_PATH", "Ruta de APK inválida.", null)
                            return@setMethodCallHandler
                        }
                        val file = File(apkPath)
                        if (!file.exists()) {
                            result.error("NOT_FOUND", "No se encontró el archivo APK descargado.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val contentUri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                file
                            )
                            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(contentUri, "application/vnd.android.package-archive")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            startActivity(installIntent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("INSTALL_ERROR", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALARMS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "syncAlarms" -> {
                        val json = call.argument<String>("alarmsJson") ?: "[]"
                        LuaAlarmScheduler.syncAndRescheduleAll(applicationContext, json)
                        result.success(true)
                    }
                    "canScheduleExactAlarms" -> {
                        val alarmMgr = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        val canExact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            alarmMgr.canScheduleExactAlarms()
                        } else {
                            true
                        }
                        result.success(canExact)
                    }
                    "openExactAlarmSettings" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                                val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                                    data = Uri.parse("package:$packageName")
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(intent)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SETTINGS_UNAVAILABLE", e.message, null)
                        }
                    }
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            val granted = ContextCompat.checkSelfPermission(
                                this,
                                Manifest.permission.POST_NOTIFICATIONS
                            ) == PackageManager.PERMISSION_GRANTED
                            if (granted) {
                                result.success(true)
                            } else if (pendingNotifPermResult != null) {
                                result.success(false)
                            } else {
                                pendingNotifPermResult = result
                                ActivityCompat.requestPermissions(
                                    this,
                                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                    REQ_POST_NOTIF
                                )
                            }
                        } else {
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        val widgetCh = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            WIDGET_CHANNEL
        )
        widgetChannel = widgetCh
        widgetCh.setMethodCallHandler { call, result ->
            when (call.method) {
                "updateWidget" -> {
                    val headline = call.argument<String>("headline") ?: "Lúa"
                    val subtext = call.argument<String>("subtext") ?: "Toca para registrar hoy"
                    LuaWidgetStore.saveAndRefresh(applicationContext, headline, subtext)
                    result.success(true)
                }
                "consumePendingLoggerRequest" -> {
                    // Dart confirma que su receptor de deep links está listo:
                    // marca el canal como vivo y entrega la solicitud pendiente
                    // del arranque en frío (toque de widget), si la hay.
                    dartWidgetChannelReady = true
                    val pending = pendingWidgetLoggerRequest
                    pendingWidgetLoggerRequest = false
                    result.success(pending)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_POST_NOTIF) {
            val callback = pendingNotifPermResult
            pendingNotifPermResult = null
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            callback?.success(granted)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_EXPORT_SAF) {
            val callback = pendingSafResult
            val bytes = pendingSafExportBytes
            pendingSafResult = null
            pendingSafExportBytes = null
            if (resultCode == Activity.RESULT_OK && data?.data != null && bytes != null) {
                val uri = data.data!!
                Thread {
                    try {
                        val stream = contentResolver.openOutputStream(uri, "wt")
                        if (stream == null) {
                            runOnUiThread {
                                callback?.error("WRITE_FAILED", "No se pudo abrir el destino para escritura.", null)
                            }
                            return@Thread
                        }
                        stream.use { out ->
                            out.write(bytes)
                            out.flush()
                        }
                        runOnUiThread { callback?.success(uri.toString()) }
                    } catch (e: Exception) {
                        runOnUiThread { callback?.error("WRITE_FAILED", e.message, null) }
                    }
                }.start()
            } else {
                callback?.success(null)
            }
        } else if (requestCode == REQ_IMPORT_SAF) {
            val callback = pendingSafResult
            pendingSafResult = null
            if (resultCode == Activity.RESULT_OK && data?.data != null) {
                val uri = data.data!!
                Thread {
                    try {
                        val maxBytes = 15 * 1024 * 1024 // Límite seguro 15 MB para respaldos .luabackup
                        val stream = contentResolver.openInputStream(uri)
                        if (stream == null) {
                            runOnUiThread {
                                callback?.error("READ_FAILED", "No se pudo abrir el archivo seleccionado.", null)
                            }
                            return@Thread
                        }
                        val out = java.io.ByteArrayOutputStream()
                        val buffer = ByteArray(16 * 1024)
                        var total = 0
                        stream.use { input ->
                            while (true) {
                                val read = input.read(buffer)
                                if (read <= 0) break
                                total += read
                                if (total > maxBytes) {
                                    runOnUiThread {
                                        callback?.error(
                                            "FILE_TOO_LARGE",
                                            "El archivo excede el tamaño máximo permitido para un respaldo de Lúa.",
                                            null
                                        )
                                    }
                                    return@Thread
                                }
                                out.write(buffer, 0, read)
                            }
                        }
                        val resultBytes = out.toByteArray()
                        runOnUiThread { callback?.success(resultBytes) }
                    } catch (e: Exception) {
                        runOnUiThread { callback?.error("READ_FAILED", e.message, null) }
                    }
                }.start()
            } else {
                callback?.success(null)
            }
        }
    }
}
