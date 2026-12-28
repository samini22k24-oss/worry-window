package com.worrywindow.app.worry_window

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

class ReminderReceiver : BroadcastReceiver() {
    companion object {
        const val ID_DAILY_WINDOW = 2001
        const val ID_MOTIVATION = 2002
        const val ID_TEST = 2003

        fun postNotification(context: Context, id: Int, title: String, body: String) {
            createNotificationChannel(context)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                val granted = ContextCompat.checkSelfPermission(
                    context,
                    Manifest.permission.POST_NOTIFICATIONS,
                ) == PackageManager.PERMISSION_GRANTED
                if (!granted) return
            }

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                id,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

            val notification = NotificationCompat.Builder(context, MainActivity.CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setPriority(NotificationCompat.PRIORITY_DEFAULT)
                .setAutoCancel(true)
                .setContentIntent(pendingIntent)
                .build()

            NotificationManagerCompat.from(context).notify(id, notification)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("id", ID_DAILY_WINDOW)
        val title = intent.getStringExtra("title") ?: "WorryWindow"
        val body = intent.getStringExtra("body")
            ?: "Don't worry all day. Give your worries just 15 minutes."
        val hour = intent.getIntExtra("hour", 19)
        val minute = intent.getIntExtra("minute", 0)

        postNotification(context, id, title, body)
        if (id == ID_DAILY_WINDOW || id == ID_MOTIVATION) {
            scheduleDailyAlarm(context, id, hour, minute, title, body)
        }
    }
}
