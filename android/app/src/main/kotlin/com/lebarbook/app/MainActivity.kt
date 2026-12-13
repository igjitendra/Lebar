package com.lebarbook.app

import android.Manifest
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

class MainActivity : FlutterFragmentActivity() {
    private val securityChannel = "lebar_book/security"
    private val reminderChannel = "lebar_book/reminder"
    private val reqPostNotif = 4082

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, securityChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecure" -> {
                        val secure = call.argument<Boolean>("secure") ?: false
                        runOnUiThread {
                            if (secure) {
                                window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            } else {
                                window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                            }
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, reminderChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scheduleDaily" -> {
                        requestNotificationPermissionIfNeeded()
                        val hour = call.argument<Int>("hour") ?: 20
                        val minute = call.argument<Int>("minute") ?: 0
                        val title = call.argument<String>("title") ?: "Lebar Book"
                        val body = call.argument<String>("body") ?: "Mark today's attendance"
                        scheduleDailyReminder(hour, minute, title, body)
                        result.success(true)
                    }
                    "cancelDaily" -> {
                        cancelDailyReminder()
                        result.success(true)
                    }
                    "showTest" -> {
                        requestNotificationPermissionIfNeeded()
                        val title = call.argument<String>("title") ?: "Lebar Book"
                        val body = call.argument<String>("body") ?: "Mark today's attendance"
                        DailyReminderReceiver.showNotification(this, title, body)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                PackageManager.PERMISSION_GRANTED
            if (!granted) {
                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), reqPostNotif)
            }
        }
    }

    private fun buildReminderPendingIntent(title: String, body: String): PendingIntent {
        val intent = Intent(this, DailyReminderReceiver::class.java).apply {
            putExtra(DailyReminderReceiver.EXTRA_TITLE, title)
            putExtra(DailyReminderReceiver.EXTRA_BODY, body)
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        return PendingIntent.getBroadcast(this, DailyReminderReceiver.NOTIF_ID, intent, flags)
    }

    private fun scheduleDailyReminder(hour: Int, minute: Int, title: String, body: String) {
        val alarm = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = buildReminderPendingIntent(title, body)
        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour.coerceIn(0, 23))
            set(Calendar.MINUTE, minute.coerceIn(0, 59))
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) {
                add(Calendar.DAY_OF_YEAR, 1)
            }
        }
        alarm.setInexactRepeating(
            AlarmManager.RTC_WAKEUP,
            cal.timeInMillis,
            AlarmManager.INTERVAL_DAY,
            pending,
        )
    }

    private fun cancelDailyReminder() {
        val alarm = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = buildReminderPendingIntent("", "")
        alarm.cancel(pending)
    }
}
