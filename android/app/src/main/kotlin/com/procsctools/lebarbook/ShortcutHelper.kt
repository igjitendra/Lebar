package com.procsctools.lebarbook

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build

object ShortcutHelper {
    const val EXTRA_QUICK_ACTION = "lebar_quick_action"

    fun syncShortcuts(context: Context, hindi: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N_MR1) return
        try {
            val manager = context.getSystemService(ShortcutManager::class.java) ?: return
            val items = listOf(
                buildShortcut(
                    context = context,
                    id = "mark_attendance",
                    shortLabel = WidgetDataStore.label(context, "sc_att_short", if (hindi) "+ आज की हाजिरी" else "+ Mark Today"),
                    longLabel = WidgetDataStore.label(context, "sc_att_long", if (hindi) "+ आज की हाजिरी / OT / प्रूफ" else "+ Today Attendance & OT"),
                    iconRes = R.drawable.ic_shortcut_attendance,
                    rank = 0,
                ),
                buildShortcut(
                    context = context,
                    id = "add_room_expense",
                    shortLabel = WidgetDataStore.label(context, "sc_room_short", if (hindi) "+ रूम खर्चा जोड़ें" else "+ Room Expense"),
                    longLabel = WidgetDataStore.label(context, "sc_room_long", if (hindi) "रूम राशन, किराया या बिल लिखें" else "Add room ration or bill"),
                    iconRes = R.drawable.ic_shortcut_expense,
                    rank = 1,
                ),
                buildShortcut(
                    context = context,
                    id = "add_udhaar",
                    shortLabel = WidgetDataStore.label(context, "sc_udhaar_short", if (hindi) "+ उधार / खाता" else "+ Udhaar Entry"),
                    longLabel = WidgetDataStore.label(context, "sc_udhaar_long", if (hindi) "लेबर या दोस्त का उधार लिखें" else "Record personal udhaar or advance notes"),
                    iconRes = R.drawable.ic_shortcut_advance,
                    rank = 2,
                ),
                buildShortcut(
                    context = context,
                    id = "open_checklist",
                    shortLabel = WidgetDataStore.label(context, "sc_check_short", if (hindi) "खरीददारी चेकलिस्ट" else "Shopping List"),
                    longLabel = WidgetDataStore.label(context, "sc_check_long", if (hindi) "राशन व साइट सामान की लिस्ट बनाएँ" else "Manage shopping & site checklist"),
                    iconRes = R.drawable.ic_shortcut_checklist,
                    rank = 3,
                ),
            )
            manager.dynamicShortcuts = items
        } catch (_: Exception) {
            // Do not crash launch if launcher restricts shortcut updates.
        }
    }

    private fun buildShortcut(
        context: Context,
        id: String,
        shortLabel: String,
        longLabel: String,
        iconRes: Int,
        rank: Int,
    ): ShortcutInfo {
        val intent = Intent(
            Intent.ACTION_VIEW,
            Uri.parse("lebarbook://quick/$id"),
            context,
            MainActivity::class.java,
        ).apply {
            putExtra(EXTRA_QUICK_ACTION, id)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        return ShortcutInfo.Builder(context, id)
            .setShortLabel(shortLabel)
            .setLongLabel(longLabel)
            .setIcon(Icon.createWithResource(context, iconRes))
            .setRank(rank)
            .setIntent(intent)
            .build()
    }

    fun canPinWidget(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return try {
            AppWidgetManager.getInstance(context).isRequestPinAppWidgetSupported
        } catch (_: Exception) {
            false
        }
    }

    fun requestPinWidget(context: Context, type: String): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return try {
            val manager = AppWidgetManager.getInstance(context)
            if (!manager.isRequestPinAppWidgetSupported) return false
            val provider = if (type == "room") {
                ComponentName(context, RoomSummaryWidgetProvider::class.java)
            } else {
                ComponentName(context, LebarAttendanceWidgetProvider::class.java)
            }
            manager.requestPinAppWidget(provider, null, null)
        } catch (_: Exception) {
            false
        }
    }
}
