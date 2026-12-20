package com.example.ayre_scanner

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var learningChannel: MethodChannel? = null
    private var dailyConceptOpened = false
    private var reminderPermission: Pair<Pair<Int, Int>, MethodChannel.Result>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createPushChannel()
        handleDailyConceptIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleDailyConceptIntent(intent)
    }

    private fun handleDailyConceptIntent(intent: Intent) {
        if (intent.action != DailyLearningReminder.OPEN_ACTION) return
        intent.action = null
        dailyConceptOpened = true
        learningChannel?.invokeMethod("dailyConceptOpened", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_SETTINGS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openNotificationSettings" -> result.success(openNotificationSettings())
                    "arePushNotificationsEnabled" -> result.success(arePushNotificationsEnabled())
                    "clearDeliveredNotifications" -> {
                        getSystemService(NotificationManager::class.java).cancelAll()
                        result.success(null)
                    }
                    "getAppVersion" -> result.success(appVersion())
                    else -> result.notImplemented()
                }
            }
        learningChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "investee/daily_learning",
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "getReminderTime" -> {
                        val time = DailyLearningReminder.time(this)
                        result.success(time?.let { mapOf("hour" to it.first, "minute" to it.second) })
                    }
                    "setDailyTopics" -> {
                        val startDay = call.argument<Int>("startDay")
                        val titles = call.argument<List<String>>("titles")
                        if (startDay == null || titles.isNullOrEmpty()) {
                            result.success(false)
                        } else {
                            DailyLearningReminder.setTopics(this, startDay, titles)
                            result.success(true)
                        }
                    }
                    "setReminderTime" -> {
                        val hour = call.argument<Int>("hour")
                        val minute = call.argument<Int>("minute")
                        if (hour == null || minute == null || hour !in 0..23 || minute !in 0..59) {
                            result.success(false)
                        } else {
                            setReminder(hour, minute, result)
                        }
                    }
                    "cancelReminder" -> result.success(DailyLearningReminder.cancel(this))
                    "consumeOpen" -> {
                        result.success(dailyConceptOpened)
                        dailyConceptOpened = false
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun setReminder(hour: Int, minute: Int, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            if (reminderPermission != null) {
                result.success(false)
                return
            }
            reminderPermission = (hour to minute) to result
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REMINDER_PERMISSION)
        } else {
            result.success(DailyLearningReminder.setTime(this, hour, minute))
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REMINDER_PERMISSION) return
        val (time, result) = reminderPermission ?: return
        reminderPermission = null
        val allowed = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
        result.success(allowed && DailyLearningReminder.setTime(this, time.first, time.second))
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        learningChannel?.setMethodCallHandler(null)
        learningChannel = null
        reminderPermission?.second?.success(false)
        reminderPermission = null
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_SETTINGS_CHANNEL)
            .setMethodCallHandler(null)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    @Suppress("DEPRECATION")
    private fun appVersion(): String? {
        val info = try {
            packageManager.getPackageInfo(packageName, 0)
        } catch (_: PackageManager.NameNotFoundException) {
            return null
        }
        val name = info.versionName?.takeIf { it.isNotBlank() } ?: return null
        val code = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            info.versionCode.toLong()
        }
        return "$name+$code"
    }

    private fun arePushNotificationsEnabled(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) return false
        val manager = getSystemService(NotificationManager::class.java)
        if (!manager.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return true
        // Users may block signals independently of the daily learning channel.
        val channel = manager.getNotificationChannel(PUSH_CHANNEL_ID) ?: return false
        return channel.importance != NotificationManager.IMPORTANCE_NONE
    }

    private fun openNotificationSettings(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notifications = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            if (openSettings(notifications)) return true
        }
        return openSettings(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null)),
        )
    }

    private fun openSettings(intent: Intent): Boolean = try {
        startActivity(intent)
        true
    } catch (_: ActivityNotFoundException) {
        false
    } catch (_: SecurityException) {
        false
    }

    /**
     * Push notifications arrive on this channel (the backend names it in every
     * message, and the manifest makes it the FCM default). Created here, not
     * left to FCM, so it is high-importance: signal alerts should appear as a
     * heads-up notification rather than sit silently in the shade.
     * Creating an existing channel is a no-op, so this is safe on every launch.
     */
    private fun createPushChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            PUSH_CHANNEL_ID,
            "Recommendations and alerts",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "New recommendations and messages from Investee"
        }
        getSystemService(NotificationManager::class.java)
            .createNotificationChannel(channel)
    }

    private companion object {
        const val PUSH_CHANNEL_ID = "ayre_signals"
        const val DEVICE_SETTINGS_CHANNEL = "investee/device_settings"
        const val REMINDER_PERMISSION = 7214
    }
}
