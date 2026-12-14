package com.procsctools.lebarbook

import android.Manifest
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.WindowManager
import androidx.core.content.FileProvider
import androidx.core.content.pm.PackageInfoCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.Calendar

class MainActivity : FlutterFragmentActivity() {
    private val securityChannel = "lebar_book/security"
    private val reminderChannel = "lebar_book/reminder"
    private val updaterChannel = "lebar_book/updater"
    private val widgetsChannelName = "lebar_book/widgets"
    private val reqPostNotif = 4082
    private var widgetsChannel: MethodChannel? = null
    private var pendingQuickAction: String? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val action = extractQuickAction(intent) ?: return
        intent.removeExtra(ShortcutHelper.EXTRA_QUICK_ACTION)
        val channel = widgetsChannel
        if (channel != null) {
            channel.invokeMethod("onQuickAction", action)
        } else {
            pendingQuickAction = action
        }
    }

    private fun extractQuickAction(intent: Intent?): String? {
        if (intent == null) return null
        val fromExtra = intent.getStringExtra(ShortcutHelper.EXTRA_QUICK_ACTION)
        if (!fromExtra.isNullOrBlank()) return fromExtra
        val uri = intent.data
        if (uri != null && uri.scheme == "lebarbook" && uri.host == "quick") {
            val seg = uri.pathSegments.firstOrNull()
            if (!seg.isNullOrBlank()) return seg
        }
        return null
    }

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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, updaterChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAppInfo" -> {
                        try {
                            val pkgInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                packageManager.getPackageInfo(
                                    packageName,
                                    PackageManager.PackageInfoFlags.of(0),
                                )
                            } else {
                                @Suppress("DEPRECATION")
                                packageManager.getPackageInfo(packageName, 0)
                            }
                            result.success(
                                mapOf(
                                    "versionName" to (pkgInfo.versionName ?: "1.0.10"),
                                    "versionCode" to PackageInfoCompat.getLongVersionCode(pkgInfo).toInt(),
                                    "packageName" to packageName,
                                    "supportedAbis" to Build.SUPPORTED_ABIS.toList(),
                                ),
                            )
                        } catch (e: Exception) {
                            result.error("APP_INFO_FAILED", e.message, null)
                        }
                    }
                    "canRequestPackageInstalls" -> {
                        val allowed = try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                packageManager.canRequestPackageInstalls()
                            } else {
                                true
                            }
                        } catch (_: Exception) {
                            false
                        }
                        result.success(allowed)
                    }
                    "openInstallPermissionSettings" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                val intent = Intent(
                                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    Uri.parse("package:$packageName"),
                                ).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(intent)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SETTINGS_FAILED", e.message, null)
                        }
                    }
                    "installApk" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank()) {
                            result.error("INVALID_PATH", "APK path is missing", null)
                            return@setMethodCallHandler
                        }
                        val file = File(path)
                        if (!file.exists()) {
                            result.error("MISSING_FILE", "APK file not found", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val apkUri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                file,
                            )
                            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(apkUri, "application/vnd.android.package-archive")
                                addFlags(
                                    Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                        Intent.FLAG_ACTIVITY_NEW_TASK,
                                )
                            }
                            startActivity(installIntent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("INSTALL_FAILED", e.message, null)
                        }
                    }
                    "openUrl" -> {
                        val url = call.argument<String>("url")?.trim()
                        if (url.isNullOrEmpty()) {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        ShortcutHelper.syncShortcuts(this, WidgetDataStore.isHindi(this))
        if (pendingQuickAction == null) {
            pendingQuickAction = extractQuickAction(intent)
            if (pendingQuickAction != null) {
                intent?.removeExtra(ShortcutHelper.EXTRA_QUICK_ACTION)
            }
        }

        val wChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetsChannelName)
        widgetsChannel = wChannel
        wChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialQuickAction" -> {
                    val action = pendingQuickAction
                    pendingQuickAction = null
                    result.success(action)
                }
                "consumePendingWidgetOps" -> {
                    result.success(WidgetDataStore.consumePendingOps(this))
                }
                "syncWidgetData" -> {
                    val data = call.arguments as? Map<*, *>
                    if (data != null) {
                        WidgetDataStore.saveFromFlutter(this, data)
                        val hindi = (data["hindi"] as? Boolean) ?: true
                        ShortcutHelper.syncShortcuts(this, hindi)
                    }
                    LebarAttendanceWidgetProvider.updateAll(this)
                    RoomSummaryWidgetProvider.updateAll(this)
                    result.success(true)
                }
                "canPinWidget" -> {
                    result.success(ShortcutHelper.canPinWidget(this))
                }
                "requestPinWidget" -> {
                    val kind = call.argument<String>("type") ?: "attendance"
                    result.success(ShortcutHelper.requestPinWidget(this, kind))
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
