package com.tlmobile.socun

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.ColorStateList
import android.graphics.Color
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.NumberFormat
import java.time.ZonedDateTime
import java.util.Locale
import org.json.JSONObject

class SoCunWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray,
        widgetData: SharedPreferences,
    ) {
        val now = ZonedDateTime.now()
        val date = now.toLocalDate().toString()
        val data = runCatching {
            JSONObject(widgetData.getString("spending", "{}") ?: "{}")
        }.getOrElse { JSONObject() }
        val total = data.optJSONObject("days")?.optLong(date) ?: 0L
        val monthTotal = data.optJSONObject("months")?.optLong(date.take(7)) ?: 0L
        val limit = data.optLong("daily", 200000)
        val monthLimit = data.optLong("monthly", 5000000)
        val reminderEnabled = data.optBoolean("reminderEnabled", true)
        val reminderHour = data.optInt("reminderHour", 19).coerceIn(0, 23)
        val reminderMinute = data.optInt("reminderMinute", 0).coerceIn(0, 59)
        val evening = now.toLocalDate().atTime(reminderHour, reminderMinute).atZone(now.zone)
        val urgent = total == 0L && reminderEnabled && !now.isBefore(evening)
        val ratio = if (limit > 0) total.toDouble() / limit else 0.0
        val number = NumberFormat.getIntegerInstance(Locale.forLanguageTag("vi-VN"))
        val zodiac = data.optString("zodiac", "dog")
        val monthlyExceeded = monthLimit > 0 && monthTotal > monthLimit
        val art = zodiacArt[zodiac]?.let { (calm, sick) ->
            if (total > 0 && monthlyExceeded) sick else calm
        } ?: when {
            total == 0L -> R.drawable.corgi_waiting
            monthlyExceeded -> R.drawable.corgi_sick_dirty
            ratio > 1 -> R.drawable.corgi_panic
            data.optString("lastOpened") != date -> R.drawable.corgi_happy
            else -> R.drawable.corgi_calm
        }
        val accent = data.optLong("accent", 0xff914c38).toInt()
        val surface = data.optLong("surface", 0xfffff8ef).toInt()
        val primaryInk = 0xff352921.toInt()
        val title = data.optString("title", context.getString(R.string.app_name))
        val message = when {
            urgent -> data.optString("urgent", context.getString(R.string.widget_urgent))
            total == 0L -> data.optString("empty", context.getString(R.string.widget_empty))
            limit == 0L ->
                "${number.format(total)} ₫ / ${data.optString("unlimited", context.getString(R.string.widget_unlimited))}"
            else -> "${number.format(total)} ₫ / ${number.format(limit)} ₫"
        }
        val click = HomeWidgetLaunchIntent.getActivity(
            context, MainActivity::class.java, Uri.parse("socun://expense/add"),
        )
        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.so_cun_widget)
            views.setInt(R.id.widget_background, "setColorFilter", surface)
            views.setInt(R.id.widget_add_background, "setColorFilter", accent)
            views.setImageViewResource(R.id.widget_mascot, art)
            views.setTextViewText(R.id.widget_title, title)
            views.setTextColor(R.id.widget_title, accent)
            views.setTextViewText(R.id.widget_message, message)
            views.setTextColor(R.id.widget_message, if (urgent) accent else primaryInk)
            views.setTextViewText(
                R.id.widget_add_label,
                if (total == 0L) data.optString("add", context.getString(R.string.widget_add)) else "+",
            )
            views.setContentDescription(
                R.id.widget_add,
                data.optString("addDescription", context.getString(R.string.widget_add_description)),
            )
            views.setViewVisibility(R.id.widget_progress, if (total > 0 && limit > 0) View.VISIBLE else View.GONE)
            views.setProgressBar(R.id.widget_progress, 100, (ratio * 100).coerceIn(0.0, 100.0).toInt(), false)
            if (android.os.Build.VERSION.SDK_INT >= 31) {
                val color = when {
                    ratio > 1 -> "#C53030"
                    ratio >= 0.8 -> "#D97706"
                    else -> null
                }
                views.setColorStateList(R.id.widget_progress, "setProgressTintList", ColorStateList.valueOf(color?.let(Color::parseColor) ?: accent))
            }
            views.setOnClickPendingIntent(R.id.widget_root, click)
            views.setOnClickPendingIntent(R.id.widget_add, click)
            manager.updateAppWidget(id, views)
        }
        if (ids.isNotEmpty()) scheduleRefresh(context, now, evening.takeIf { reminderEnabled })
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            refreshAction, Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED, Intent.ACTION_MY_PACKAGE_REPLACED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED -> {
                val manager = AppWidgetManager.getInstance(context)
                val ids = manager.getAppWidgetIds(ComponentName(context, javaClass))
                if (ids.isNotEmpty()) onUpdate(context, manager, ids, HomeWidgetPlugin.getData(context))
            }
        }
    }

    override fun onDisabled(context: Context) {
        context.getSystemService(AlarmManager::class.java).cancel(refreshIntent(context))
        super.onDisabled(context)
    }

    private fun scheduleRefresh(context: Context, now: ZonedDateTime, evening: ZonedDateTime?) {
        val next = if (evening != null && now.isBefore(evening)) {
            evening
        } else {
            now.toLocalDate().plusDays(1).atStartOfDay(now.zone)
        }
        val alarm = context.getSystemService(AlarmManager::class.java)
        val at = next.toInstant().toEpochMilli()
        val intent = refreshIntent(context)
        try {
            if (android.os.Build.VERSION.SDK_INT < 31 || alarm.canScheduleExactAlarms()) {
                alarm.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
            } else {
                alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
            }
        } catch (_: SecurityException) {
            alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
        }
    }

    private fun refreshIntent(context: Context): PendingIntent =
        PendingIntent.getBroadcast(context, 1,
            Intent(context, SoCunWidgetProvider::class.java).setAction(refreshAction),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

    companion object {
        private val zodiacArt = mapOf(
            "rat" to (R.drawable.zodiac_rat_calm to R.drawable.zodiac_rat),
            "ox" to (R.drawable.zodiac_ox_calm to R.drawable.zodiac_ox),
            "tiger" to (R.drawable.zodiac_tiger_calm to R.drawable.zodiac_tiger),
            "cat" to (R.drawable.zodiac_cat_calm to R.drawable.zodiac_cat),
            "dragon" to (R.drawable.zodiac_dragon_calm to R.drawable.zodiac_dragon),
            "snake" to (R.drawable.zodiac_snake_calm to R.drawable.zodiac_snake),
            "horse" to (R.drawable.zodiac_horse_calm to R.drawable.zodiac_horse),
            "goat" to (R.drawable.zodiac_goat_calm to R.drawable.zodiac_goat),
            "monkey" to (R.drawable.zodiac_monkey_calm to R.drawable.zodiac_monkey),
            "rooster" to (R.drawable.zodiac_rooster_calm to R.drawable.zodiac_rooster),
            "pig" to (R.drawable.zodiac_pig_calm to R.drawable.zodiac_pig),
        )
        private const val refreshAction = "com.tlmobile.socun.REFRESH_WIDGET"
    }
}
