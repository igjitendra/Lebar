package com.procsctools.lebarbook

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews

class RoomSummaryWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateSingle(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, RoomSummaryWidgetProvider::class.java),
            )
            if (ids.isEmpty()) return
            for (id in ids) {
                updateSingle(context, manager, id)
            }
        }

        private fun updateSingle(
            context: Context,
            manager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val snap = WidgetDataStore.readRoom(context)
            val views = RemoteViews(context.packageName, R.layout.widget_room)

            val title = if (snap.hasRoom && snap.roomName.isNotBlank()) {
                snap.roomName
            } else {
                if (snap.hindi) "रूम बुक" else "Room Book"
            }
            views.setTextViewText(R.id.tv_room_title, title)

            val membersText = if (snap.hasRoom) {
                if (snap.hindi) {
                    "${snap.membersCount} सदस्य • ${snap.expenseCount} एंट्री"
                } else {
                    "${snap.membersCount} members • ${snap.expenseCount} items"
                }
            } else {
                if (snap.hindi) "नया रूम शुरू करें" else "Create a room group"
            }
            views.setTextViewText(R.id.tv_room_members, membersText)

            val perPersonText = if (snap.hindi) {
                "${WidgetDataStore.formatInr(snap.perPerson)} / जन"
            } else {
                "${WidgetDataStore.formatInr(snap.perPerson)} / head"
            }
            views.setTextViewText(R.id.tv_room_avg, perPersonText)
            views.setTextViewText(R.id.tv_room_total, WidgetDataStore.formatInr(snap.totalSpend))

            val settlementText = if (!snap.hasRoom) {
                if (snap.hindi) "राशन, किराया व बिल बांटें" else "Split ration, rent & bills"
            } else if (snap.topSettlement.isNotBlank()) {
                snap.topSettlement
            } else {
                if (snap.hindi) "सब हिसाब बराबर है ✓" else "All settled up ✓"
            }
            views.setTextViewText(R.id.tv_room_settlement, settlementText)

            views.setTextViewText(
                R.id.btn_room_add,
                if (snap.hindi) "+ खर्चा जोड़ें" else "+ Add Expense",
            )
            views.setTextViewText(
                R.id.btn_room_open,
                if (snap.hindi) "हिसाब देखें" else "Open Room",
            )

            val openRoomIntent = activityIntent(context, "open_room", 301)
            val addExpenseIntent = activityIntent(context, "add_room_expense", 302)
            views.setOnClickPendingIntent(R.id.widget_room_header, openRoomIntent)
            views.setOnClickPendingIntent(R.id.widget_room_body, openRoomIntent)
            views.setOnClickPendingIntent(R.id.btn_room_open, openRoomIntent)
            views.setOnClickPendingIntent(R.id.btn_room_add, addExpenseIntent)

            manager.updateAppWidget(appWidgetId, views)
        }

        private fun activityIntent(
            context: Context,
            quickAction: String,
            requestCode: Int,
        ): PendingIntent {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse("lebarbook://quick/$quickAction"), context, MainActivity::class.java).apply {
                putExtra(ShortcutHelper.EXTRA_QUICK_ACTION, quickAction)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }
}
