package app.luaciclo.android

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews

object LuaWidgetStore {
    private const val PREFS = "lua_home_widget_prefs"
    private const val KEY_HEADLINE = "headline"
    private const val KEY_SUBTEXT = "subtext"

    fun saveAndRefresh(context: Context, headline: String, subtext: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_HEADLINE, headline)
            .putString(KEY_SUBTEXT, subtext)
            .apply()

        val manager = AppWidgetManager.getInstance(context)
        val smallIds = manager.getAppWidgetIds(
            ComponentName(context, LuaWidgetSmallProvider::class.java)
        )
        if (smallIds.isNotEmpty()) {
            LuaWidgetSmallProvider.updateAll(context, manager, smallIds)
        }
        val wideIds = manager.getAppWidgetIds(
            ComponentName(context, LuaWidgetWideProvider::class.java)
        )
        if (wideIds.isNotEmpty()) {
            LuaWidgetWideProvider.updateAll(context, manager, wideIds)
        }
    }

    fun getHeadline(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_HEADLINE, "Lúa · Bienestar diario") ?: "Lúa · Bienestar diario"

    fun getSubtext(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_SUBTEXT, "Toca para abrir registro rápido") ?: "Toca para abrir registro rápido"

    fun buildQuickLoggerIntent(context: Context): PendingIntent {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("lua://daily-logger")).apply {
            setClass(context, MainActivity::class.java)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            8801,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }
}

class LuaWidgetSmallProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        updateAll(context, appWidgetManager, appWidgetIds)
    }

    companion object {
        fun updateAll(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val headline = LuaWidgetStore.getHeadline(context)
            val subtext = LuaWidgetStore.getSubtext(context)
            val clickIntent = LuaWidgetStore.buildQuickLoggerIntent(context)
            for (id in ids) {
                val views = RemoteViews(context.packageName, R.layout.widget_lua_small)
                views.setTextViewText(R.id.widget_headline, headline)
                views.setTextViewText(R.id.widget_subtext, subtext)
                views.setOnClickPendingIntent(R.id.widget_root, clickIntent)
                manager.updateAppWidget(id, views)
            }
        }
    }
}

class LuaWidgetWideProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        updateAll(context, appWidgetManager, appWidgetIds)
    }

    companion object {
        fun updateAll(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val headline = LuaWidgetStore.getHeadline(context)
            val subtext = LuaWidgetStore.getSubtext(context)
            val clickIntent = LuaWidgetStore.buildQuickLoggerIntent(context)
            for (id in ids) {
                val views = RemoteViews(context.packageName, R.layout.widget_lua_wide)
                views.setTextViewText(R.id.widget_wide_headline, headline)
                views.setTextViewText(R.id.widget_wide_subtext, subtext)
                views.setOnClickPendingIntent(R.id.widget_root_wide, clickIntent)
                views.setOnClickPendingIntent(R.id.widget_wide_add_btn, clickIntent)
                manager.updateAppWidget(id, views)
            }
        }
    }
}
