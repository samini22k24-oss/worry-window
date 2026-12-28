package com.worrywindow.app.worry_window

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

class MainActivity : FlutterActivity() {
    companion object {
        const val CHANNEL = "com.worrywindow.app/notifications"
        const val CHANNEL_ID = "worrywindow_reminders"
        const val REQUEST_NOTIF_PERMISSION = 1001
        const val PREFS_NAME = "worrywindow_alarm_prefs"
    }

    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        createNotificationChannel(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestPermission" -> handleRequestPermission(result)
                    "scheduleReminders" -> {
                        val dailyEnabled = call.argument<Boolean>("dailyEnabled") ?: true
                        val dailyHour = call.argument<Int>("dailyHour") ?: 19
                        val dailyMinute = call.argument<Int>("dailyMinute") ?: 0
                        val motivationEnabled = call.argument<Boolean>("motivationEnabled") ?: true
                        val motivationHour = call.argument<Int>("motivationHour") ?: 9
                        val motivationMinute = call.argument<Int>("motivationMinute") ?: 30

                        saveSchedulePrefs(
                            this,
                            dailyEnabled,
                            dailyHour,
                            dailyMinute,
                            motivationEnabled,
                            motivationHour,
                            motivationMinute,
                        )
                        applySchedules(this)
                        result.success(true)
                    }
                    "cancelReminders" -> {
                        saveSchedulePrefs(this, false, 19, 0, false, 9, 30)
                        cancelAlarm(this, ReminderReceiver.ID_DAILY_WINDOW)
                        cancelAlarm(this, ReminderReceiver.ID_MOTIVATION)
                        result.success(true)
                    }
                    "showTestNotification" -> {
                        val title = call.argument<String>("title") ?: "WorryWindow"
                        val body = call.argument<String>("body")
                            ?: "Your worries can wait. Give them just 15 minutes today."
                        ReminderReceiver.postNotification(
                            this,
                            ReminderReceiver.ID_TEST,
                            title,
                            body,
                        )
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleRequestPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(true)
            return
        }
        val granted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.POST_NOTIFICATIONS,
        ) == PackageManager.PERMISSION_GRANTED
        if (granted) {
            result.success(true)
            return
        }
        pendingPermissionResult = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            REQUEST_NOTIF_PERMISSION,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_NOTIF_PERMISSION) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
        }
    }
}

fun createNotificationChannel(context: Context) {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        val channel = NotificationChannel(
            MainActivity.CHANNEL_ID,
            "WorryWindow Reminders",
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = "Gentle reminders for your daily 15-minute Worry Window."
        }
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.createNotificationChannel(channel)
    }
}

fun saveSchedulePrefs(
    context: Context,
    dailyEnabled: Boolean,
    dailyHour: Int,
    dailyMinute: Int,
    motivationEnabled: Boolean,
    motivationHour: Int,
    motivationMinute: Int,
) {
    val prefs = context.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
    prefs.edit()
        .putBoolean("dailyEnabled", dailyEnabled)
        .putInt("dailyHour", dailyHour)
        .putInt("dailyMinute", dailyMinute)
        .putBoolean("motivationEnabled", motivationEnabled)
        .putInt("motivationHour", motivationHour)
        .putInt("motivationMinute", motivationMinute)
        .apply()
}

fun applySchedules(context: Context) {
    createNotificationChannel(context)
    val prefs = context.getSharedPreferences(MainActivity.PREFS_NAME, Context.MODE_PRIVATE)
    val dailyEnabled = prefs.getBoolean("dailyEnabled", false)
    val motivationEnabled = prefs.getBoolean("motivationEnabled", false)

    if (dailyEnabled) {
        scheduleDailyAlarm(
            context,
            ReminderReceiver.ID_DAILY_WINDOW,
            prefs.getInt("dailyHour", 19),
            prefs.getInt("dailyMinute", 0),
            "Time for your Worry Window",
            "Your 15-minute Worry Window is ready. Review parked worries calmly and let the rest go.",
        )
    } else {
        cancelAlarm(context, ReminderReceiver.ID_DAILY_WINDOW)
    }

    if (motivationEnabled) {
        scheduleDailyAlarm(
            context,
            ReminderReceiver.ID_MOTIVATION,
            prefs.getInt("motivationHour", 9),
            prefs.getInt("motivationMinute", 30),
            "Your worries can wait",
            "Park anxious thoughts for your scheduled 15-minute window and enjoy a calmer day.",
        )
    } else {
        cancelAlarm(context, ReminderReceiver.ID_MOTIVATION)
    }
}

fun scheduleDailyAlarm(
    context: Context,
    id: Int,
    hour: Int,
    minute: Int,
    title: String,
    body: String,
) {
    val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    val intent = Intent(context, ReminderReceiver::class.java).apply {
        putExtra("id", id)
        putExtra("title", title)
        putExtra("body", body)
        putExtra("hour", hour)
        putExtra("minute", minute)
    }
    val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    val pendingIntent = PendingIntent.getBroadcast(context, id, intent, flags)

    val cal = Calendar.getInstance().apply {
        set(Calendar.HOUR_OF_DAY, hour)
        set(Calendar.MINUTE, minute)
        set(Calendar.SECOND, 0)
        set(Calendar.MILLISECOND, 0)
        if (timeInMillis <= System.currentTimeMillis()) {
            add(Calendar.DAY_OF_YEAR, 1)
        }
    }

    try {
        alarmManager.setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            cal.timeInMillis,
            pendingIntent,
        )
    } catch (_: SecurityException) {
        alarmManager.set(AlarmManager.RTC_WAKEUP, cal.timeInMillis, pendingIntent)
    }
}

fun cancelAlarm(context: Context, id: Int) {
    val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    val intent = Intent(context, ReminderReceiver::class.java)
    val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    val pendingIntent = PendingIntent.getBroadcast(context, id, intent, flags)
    alarmManager.cancel(pendingIntent)
}
