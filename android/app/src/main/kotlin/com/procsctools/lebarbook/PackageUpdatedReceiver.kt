package com.procsctools.lebarbook

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class PackageUpdatedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_MY_PACKAGE_REPLACED) return
        val hindi = WidgetDataStore.isHindi(context)
        ShortcutHelper.syncShortcuts(context, hindi)
        LebarAttendanceWidgetProvider.updateAll(context)
        RoomSummaryWidgetProvider.updateAll(context)
    }
}
