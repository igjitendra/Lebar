package com.procsctools.lebarbook

import android.Manifest
import android.app.Activity
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.speech.RecognizerIntent
import android.view.WindowManager
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.IntentSenderRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.pm.PackageInfoCompat
import com.google.android.play.core.appupdate.AppUpdateManager
import com.google.android.play.core.appupdate.AppUpdateManagerFactory
import com.google.android.play.core.appupdate.AppUpdateOptions
import com.google.android.play.core.install.InstallException
import com.google.android.play.core.install.InstallStateUpdatedListener
import com.google.android.play.core.install.model.AppUpdateType
import com.google.android.play.core.install.model.InstallErrorCode
import com.google.android.play.core.install.model.InstallStatus
import com.google.android.play.core.install.model.UpdateAvailability
import com.google.android.play.core.review.ReviewException
import com.google.android.play.core.review.ReviewManagerFactory
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

class MainActivity : FlutterFragmentActivity() {
    private val securityChannel = "lebar_book/security"
    private val reminderChannel = "lebar_book/reminder"
    private val updaterChannel = "lebar_book/updater"
    private val widgetsChannelName = "lebar_book/widgets"
    private val speechChannelName = "lebar_book/speech"
    private var pendingSpeechResult: MethodChannel.Result? = null

    // Uses the system speech screen (Google), so the app itself needs no
    // RECORD_AUDIO permission.
    private val speechLauncher =
        registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { activityResult ->
            val callback = pendingSpeechResult
            pendingSpeechResult = null
            val text = if (activityResult.resultCode == Activity.RESULT_OK) {
                activityResult.data
                    ?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)
                    ?.firstOrNull()
            } else {
                null
            }
            callback?.success(text)
        }
    private val reqPostNotif = 4082

    private var updaterChannelRef: MethodChannel? = null
    private var pendingUpdateResult: MethodChannel.Result? = null
    private var activeUpdateFlowType: Int = AppUpdateType.IMMEDIATE
    private var isActivityResumed: Boolean = false
    private var reviewFlowInFlight: Boolean = false
    private var reviewSawFocusLoss: Boolean = false

    private val appUpdateManager: AppUpdateManager by lazy {
        AppUpdateManagerFactory.create(applicationContext)
    }

    private val updateLauncher: ActivityResultLauncher<IntentSenderRequest> =
        registerForActivityResult(ActivityResultContracts.StartIntentSenderForResult()) { activityResult ->
            val callback = pendingUpdateResult
            pendingUpdateResult = null
            val wasImmediate = activeUpdateFlowType == AppUpdateType.IMMEDIATE
            when (activityResult.resultCode) {
                Activity.RESULT_OK -> {
                    callback?.success(if (wasImmediate) "updated" else "inProgress")
                }
                Activity.RESULT_CANCELED -> {
                    if (callback != null) {
                        callback.success(if (wasImmediate) "cancelled" else "upToDate")
                    } else if (wasImmediate) {
                        updaterChannelRef?.invokeMethod("onImmediateUpdateBlocked", null)
                    }
                }
                else -> {
                    if (callback != null) {
                        callback.success("failed")
                    } else if (wasImmediate) {
                        updaterChannelRef?.invokeMethod("onImmediateUpdateBlocked", null)
                    }
                }
            }
        }

    private val installStateListener = InstallStateUpdatedListener { state ->
        if (state.installStatus() == InstallStatus.DOWNLOADED) {
            updaterChannelRef?.invokeMethod("onFlexibleUpdateDownloaded", null)
        }
    }

    private var widgetsChannel: MethodChannel? = null
    private var pendingQuickAction: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }

    override fun onResume() {
        super.onResume()
        isActivityResumed = true
        appUpdateManager.appUpdateInfo.addOnSuccessListener { info ->
            if (info.installStatus() == InstallStatus.DOWNLOADED) {
                updaterChannelRef?.invokeMethod("onFlexibleUpdateDownloaded", null)
                return@addOnSuccessListener
            }
            if (info.updateAvailability() ==
                UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS
            ) {
                try {
                    activeUpdateFlowType = AppUpdateType.IMMEDIATE
                    appUpdateManager.startUpdateFlowForResult(
                        info,
                        updateLauncher,
                        AppUpdateOptions.newBuilder(AppUpdateType.IMMEDIATE)
                            .setAllowAssetPackDeletion(true)
                            .build(),
                    )
                } catch (_: Exception) {
                }
            }
        }.addOnFailureListener {
            // Ignore when offline or outside Play Store distribution.
        }
    }

    override fun onPause() {
        isActivityResumed = false
        if (reviewFlowInFlight) {
            reviewSawFocusLoss = true
        }
        super.onPause()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (!hasFocus && reviewFlowInFlight) {
            reviewSawFocusLoss = true
        }
    }

    override fun onDestroy() {
        try {
            appUpdateManager.unregisterListener(installStateListener)
        } catch (_: Exception) {
        }
        super.onDestroy()
    }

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

    private fun installingPackage(): String? {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                packageManager.getInstallSourceInfo(packageName).installingPackageName
            } else {
                @Suppress("DEPRECATION")
                packageManager.getInstallerPackageName(packageName)
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun isPlayStoreInstall(): Boolean = installingPackage() == "com.android.vending"

    private fun mapUpdateException(ex: Exception?): String {
        val code = (ex as? InstallException)?.errorCode
        return when (code) {
            InstallErrorCode.ERROR_APP_NOT_OWNED -> "notOwned"
            InstallErrorCode.ERROR_PLAY_STORE_NOT_FOUND -> "playStoreMissing"
            else -> if (!isPlayStoreInstall()) "notOwned" else "unavailable"
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        try {
            appUpdateManager.registerListener(installStateListener)
        } catch (_: Exception) {
        }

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

        val uChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, updaterChannel)
        updaterChannelRef = uChannel
        uChannel.setMethodCallHandler { call, result ->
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
                        val installer = installingPackage() ?: ""
                        result.success(
                            mapOf(
                                "versionName" to (pkgInfo.versionName ?: "1.0.23"),
                                "versionCode" to PackageInfoCompat.getLongVersionCode(pkgInfo).toInt(),
                                "packageName" to packageName,
                                "installerPackage" to installer,
                                "isPlayStoreInstall" to (installer == "com.android.vending"),
                                "supportedAbis" to Build.SUPPORTED_ABIS.toList(),
                            ),
                        )
                    } catch (e: Exception) {
                        result.error("APP_INFO_FAILED", e.message, null)
                    }
                }
                "checkAndStartPlayUpdate" -> {
                    if (pendingUpdateResult != null) {
                        result.success("inProgress")
                        return@setMethodCallHandler
                    }
                    if (!isActivityResumed || isFinishing || isDestroyed) {
                        result.success("deferred")
                        return@setMethodCallHandler
                    }
                    appUpdateManager.appUpdateInfo
                        .addOnSuccessListener { info ->
                            if (info.installStatus() == InstallStatus.DOWNLOADED) {
                                result.success("downloadedReady")
                                return@addOnSuccessListener
                            }
                            val availability = info.updateAvailability()
                            val immediateAllowed = info.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE)
                            val flexibleAllowed = info.isUpdateTypeAllowed(AppUpdateType.FLEXIBLE)

                            val targetType: Int? = when {
                                availability == UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS ->
                                    AppUpdateType.IMMEDIATE
                                availability == UpdateAvailability.UPDATE_AVAILABLE && immediateAllowed ->
                                    AppUpdateType.IMMEDIATE
                                availability == UpdateAvailability.UPDATE_AVAILABLE && flexibleAllowed ->
                                    AppUpdateType.FLEXIBLE
                                else -> null
                            }

                            if (targetType != null) {
                                if (!isActivityResumed || isFinishing || isDestroyed) {
                                    result.success("deferred")
                                    return@addOnSuccessListener
                                }
                                activeUpdateFlowType = targetType
                                pendingUpdateResult = result
                                try {
                                    val started = appUpdateManager.startUpdateFlowForResult(
                                        info,
                                        updateLauncher,
                                        AppUpdateOptions.newBuilder(targetType)
                                            .setAllowAssetPackDeletion(true)
                                            .build(),
                                    )
                                    if (!started) {
                                        pendingUpdateResult = null
                                        result.success(
                                            if (availability == UpdateAvailability.UPDATE_AVAILABLE) {
                                                "storeUpdateAvailable"
                                            } else {
                                                "failed"
                                            },
                                        )
                                    }
                                } catch (_: Exception) {
                                    pendingUpdateResult = null
                                    result.success(
                                        if (availability == UpdateAvailability.UPDATE_AVAILABLE) {
                                            "storeUpdateAvailable"
                                        } else {
                                            "failed"
                                        },
                                    )
                                }
                            } else if (availability == UpdateAvailability.UPDATE_AVAILABLE) {
                                result.success("storeUpdateAvailable")
                            } else if (availability == UpdateAvailability.UPDATE_NOT_AVAILABLE) {
                                result.success("upToDate")
                            } else {
                                result.success(if (isPlayStoreInstall()) "unavailable" else "notOwned")
                            }
                        }
                        .addOnFailureListener { ex ->
                            result.success(mapUpdateException(ex))
                        }
                }
                "completeFlexibleUpdate" -> {
                    try {
                        appUpdateManager.completeUpdate()
                            .addOnSuccessListener { result.success(true) }
                            .addOnFailureListener { result.success(false) }
                    } catch (_: Exception) {
                        result.success(false)
                    }
                }
                "requestInAppReview" -> {
                    if (!isActivityResumed || isFinishing || isDestroyed) {
                        result.success(
                            mapOf(
                                "status" to "deferred",
                                "elapsedMs" to 0L,
                                "isPlayInstall" to isPlayStoreInstall(),
                            ),
                        )
                        return@setMethodCallHandler
                    }
                    try {
                        val manager = ReviewManagerFactory.create(this@MainActivity)
                        manager.requestReviewFlow().addOnCompleteListener { request ->
                            if (!request.isSuccessful) {
                                val errCode = (request.exception as? ReviewException)?.errorCode
                                val status = if (errCode == -1) "playStoreMissing" else "unavailable"
                                result.success(
                                    mapOf(
                                        "status" to status,
                                        "elapsedMs" to 0L,
                                        "isPlayInstall" to isPlayStoreInstall(),
                                    ),
                                )
                                return@addOnCompleteListener
                            }
                            val reviewInfo = request.result
                            if (!isActivityResumed || isFinishing || isDestroyed) {
                                result.success(
                                    mapOf(
                                        "status" to "deferred",
                                        "elapsedMs" to 0L,
                                        "isPlayInstall" to isPlayStoreInstall(),
                                    ),
                                )
                                return@addOnCompleteListener
                            }
                            reviewFlowInFlight = true
                            reviewSawFocusLoss = false
                            val startMs = SystemClock.elapsedRealtime()
                            try {
                                manager.launchReviewFlow(this@MainActivity, reviewInfo)
                                    .addOnCompleteListener {
                                        val elapsedMs = SystemClock.elapsedRealtime() - startMs
                                        val wasShown = reviewSawFocusLoss || elapsedMs >= 650L
                                        reviewFlowInFlight = false
                                        reviewSawFocusLoss = false
                                        result.success(
                                            mapOf(
                                                "status" to if (wasShown) "shown" else "silent",
                                                "elapsedMs" to elapsedMs,
                                                "isPlayInstall" to isPlayStoreInstall(),
                                            ),
                                        )
                                    }
                            } catch (_: Exception) {
                                reviewFlowInFlight = false
                                reviewSawFocusLoss = false
                                result.success(
                                    mapOf(
                                        "status" to "unavailable",
                                        "elapsedMs" to 0L,
                                        "isPlayInstall" to isPlayStoreInstall(),
                                    ),
                                )
                            }
                        }
                    } catch (_: Exception) {
                        result.success(
                            mapOf(
                                "status" to "unavailable",
                                "elapsedMs" to 0L,
                                "isPlayInstall" to isPlayStoreInstall(),
                            ),
                        )
                    }
                }
                "openPlayStore" -> {
                    val marketUri = Uri.parse("market://details?id=$packageName")
                    val webUri = Uri.parse(
                        "https://play.google.com/store/apps/details?id=$packageName",
                    )
                    val intents = listOf(
                        Intent(Intent.ACTION_VIEW, marketUri).apply {
                            setPackage("com.android.vending")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        },
                        Intent(Intent.ACTION_VIEW, webUri).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        },
                        Intent(Intent.ACTION_VIEW, marketUri).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        },
                    )
                    var opened = false
                    for (candidate in intents) {
                        try {
                            startActivity(candidate)
                            opened = true
                            break
                        } catch (_: Exception) {
                        }
                    }
                    result.success(opened)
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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, speechChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "listen" -> {
                        if (pendingSpeechResult != null) {
                            result.success(null)
                            return@setMethodCallHandler
                        }
                        val locale = call.argument<String>("locale") ?: "hi-IN"
                        val prompt = call.argument<String>("prompt") ?: ""
                        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                            putExtra(
                                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM,
                            )
                            putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale)
                            putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, locale)
                            putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
                            if (prompt.isNotEmpty()) {
                                putExtra(RecognizerIntent.EXTRA_PROMPT, prompt)
                            }
                        }
                        try {
                            pendingSpeechResult = result
                            speechLauncher.launch(intent)
                        } catch (_: Exception) {
                            pendingSpeechResult = null
                            result.error("SPEECH_UNAVAILABLE", "No speech recognizer", null)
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
