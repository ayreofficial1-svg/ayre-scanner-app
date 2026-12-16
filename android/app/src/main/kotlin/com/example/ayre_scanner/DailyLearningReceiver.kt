package com.example.ayre_scanner

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import java.util.Calendar
import java.util.concurrent.TimeUnit
import org.json.JSONArray
import org.json.JSONException

internal object DailyLearningReminder {
    const val OPEN_ACTION = "com.example.ayre_scanner.OPEN_DAILY_CONCEPT"
    private const val ALARM_ACTION = "com.example.ayre_scanner.DAILY_CONCEPT_ALARM"
    private const val CHANNEL = "ayre_daily_learning"
    private const val NOTIFICATION_ID = 7211
    private const val ALARM_ID = 7212
    private const val OPEN_ID = 7213

    private fun preferences(context: Context) =
        context.getSharedPreferences("daily_learning", Context.MODE_PRIVATE)

    fun setTopics(context: Context, startDay: Int, titles: List<String>) {
        preferences(context).edit()
            .putInt("startDay", startDay)
            .putString("topics", JSONArray(titles).toString())
            .apply()
    }

    private fun topicToday(context: Context): String? {
        val saved = preferences(context)
        val json = saved.getString("topics", null) ?: return null
        val topics = try {
            JSONArray(json)
        } catch (_: JSONException) {
            return null
        }
        val count = topics.length()
        if (count == 0) return null
        val now = Calendar.getInstance()
        val offset = now.timeZone.getOffset(now.timeInMillis)
        val localDay = TimeUnit.MILLISECONDS.toDays(now.timeInMillis + offset)
        val day = localDay - saved.getInt("startDay", 0)
        val index = ((day % count + count) % count).toInt()
        return topics.optString(index).takeIf { it.isNotBlank() }
    }

    fun time(context: Context): Pair<Int, Int>? {
        val saved = preferences(context)
        val hour = saved.getInt("hour", -1)
        val minute = saved.getInt("minute", -1)
        return if (hour in 0..23 && minute in 0..59) hour to minute else null
    }

    fun canNotify(context: Context): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) return false
        val manager = context.getSystemService(NotificationManager::class.java)
        if (!manager.areNotificationsEnabled()) return false
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            manager.getNotificationChannel(CHANNEL)?.importance != NotificationManager.IMPORTANCE_NONE
    }

    fun setTime(context: Context, hour: Int, minute: Int): Boolean {
        if (!canNotify(context)) return false
        val previous = time(context)
        return try {
            schedule(context, hour, minute)
            val saved = preferences(context)
            if (saved.edit().putInt("hour", hour).putInt("minute", minute).commit()) {
                true
            } else {
                if (previous == null) {
                    saved.edit().remove("hour").remove("minute").apply()
                    cancelAlarm(context)
                } else {
                    saved.edit().putInt("hour", previous.first).putInt("minute", previous.second).apply()
                    schedule(context, previous.first, previous.second)
                }
                false
            }
        } catch (_: SecurityException) {
            false
        }
    }

    fun cancel(context: Context): Boolean {
        val saved = preferences(context).edit().remove("hour").remove("minute").commit()
        cancelAlarm(context)
        context.getSystemService(NotificationManager::class.java).cancel(NOTIFICATION_ID)
        return saved
    }

    private fun alarmIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        ALARM_ID,
        Intent(context, DailyLearningReceiver::class.java).setAction(ALARM_ACTION),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun cancelAlarm(context: Context) {
        context.getSystemService(AlarmManager::class.java).cancel(alarmIntent(context))
    }

    private fun schedule(context: Context, hour: Int, minute: Int) {
        val next = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, minute)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) add(Calendar.DAY_OF_YEAR, 1)
        }
        // Inexact: no permission to schedule exact alarms is needed.
        context.getSystemService(AlarmManager::class.java)
            .setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.timeInMillis, alarmIntent(context))
    }

    fun handle(context: Context, action: String?) {
        val (hour, minute) = time(context) ?: return
        when (action) {
            ALARM_ACTION -> {
                schedule(context, hour, minute)
                if (canNotify(context)) showNotification(context)
            }
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_TIMEZONE_CHANGED, Intent.ACTION_TIME_CHANGED ->
                schedule(context, hour, minute)
        }
    }

    @Suppress("DEPRECATION")
    private fun showNotification(context: Context) {
        val manager = context.getSystemService(NotificationManager::class.java)
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, "Daily learning", NotificationManager.IMPORTANCE_DEFAULT),
            )
            Notification.Builder(context, CHANNEL)
        } else {
            Notification.Builder(context)
        }
        val open = PendingIntent.getActivity(
            context,
            OPEN_ID,
            Intent(context, MainActivity::class.java)
                .setAction(OPEN_ACTION)
                .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val topic = topicToday(context) ?: "Open Investee for today’s concept."
        manager.notify(
            NOTIFICATION_ID,
            builder
                .setSmallIcon(R.drawable.ic_stat_ayre)
                .setContentTitle("Your one-minute lesson")
                .setContentText(topic)
                .setStyle(Notification.BigTextStyle().bigText(topic))
                .setContentIntent(open)
                .setAutoCancel(true)
                .build(),
        )
    }
}

class DailyLearningReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        DailyLearningReminder.handle(context, intent.action)
    }
}
