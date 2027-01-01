package com.procsctools.lebarbook

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import android.widget.Toast

class LebarAttendanceWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateSingle(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val op = when (intent.action) {
            ACTION_WIDGET_MARK_P -> "mark_p"
            ACTION_WIDGET_MARK_HD -> "mark_hd"
            ACTION_WIDGET_ADD_OT -> "add_ot"
            else -> null
        } ?: return

        val res = WidgetDataStore.applyQuickTap(context, op)
        updateAll(context)

        val msg = when (op) {
            "mark_p" -> WidgetDataStore.label(context, "w_toast_p", if (res.hindi) "आज की हाजिरी P (हाजिर) दर्ज ✓" else "Today marked Present (P) ✓")
            "mark_hd" -> WidgetDataStore.label(context, "w_toast_hd", if (res.hindi) "आज की हाजिरी HD (आधा दिन) दर्ज ✓" else "Today marked Half Day (HD) ✓")
            else -> {
                val otStr = WidgetDataStore.formatCompactDecimal(res.otHours)
                WidgetDataStore.label(context, "w_toast_ot", if (res.hindi) "आज +1h OT जोड़ा गया (कुल {0}h) ✓" else "Added +1h OT today (Total {0}h) ✓", otStr)
            }
        }
        Toast.makeText(context, msg, Toast.LENGTH_SHORT).show()
    }

    companion object {
        const val ACTION_WIDGET_MARK_P = "com.procsctools.lebarbook.ACTION_WIDGET_MARK_P"
        const val ACTION_WIDGET_MARK_HD = "com.procsctools.lebarbook.ACTION_WIDGET_MARK_HD"
        const val ACTION_WIDGET_ADD_OT = "com.procsctools.lebarbook.ACTION_WIDGET_ADD_OT"

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, LebarAttendanceWidgetProvider::class.java),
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
            val snap = WidgetDataStore.readAttendance(context)
            val views = RemoteViews(context.packageName, R.layout.widget_attendance)

            views.setTextViewText(
                R.id.tv_att_app_title,
                WidgetDataStore.label(context, "w_app_title", if (snap.hindi) "लेबर बुक" else "Lebar Book"),
            )
            val subtitle = if (snap.modeLabel.isNotBlank()) {
                "${snap.ownerName} • ${snap.modeLabel} • ${snap.monthLabel}"
            } else {
                "${snap.ownerName} • ${snap.monthLabel}"
            }
            views.setTextViewText(R.id.tv_att_subtitle, subtitle)

            val (todayLabel, badgeBg, badgeColor) = when (snap.todayStatus) {
                "P" -> Triple(
                    if (snap.todayOtHours > 0) {
                        val ot = WidgetDataStore.formatCompactDecimal(snap.todayOtHours)
                        WidgetDataStore.label(context, "w_today_p_ot", if (snap.hindi) "आज: P +{0}h" else "Today: P +{0}h", ot)
                    } else {
                        WidgetDataStore.label(context, "w_today_p", if (snap.hindi) "आज: हाजिर (P)" else "Today: Present (P)")
                    },
                    R.drawable.widget_pill_primary,
                    0xFF4ADE80.toInt(),
                )
                "HD" -> Triple(
                    if (snap.todayOtHours > 0) {
                        val ot = WidgetDataStore.formatCompactDecimal(snap.todayOtHours)
                        WidgetDataStore.label(context, "w_today_hd_ot", if (snap.hindi) "आज: HD +{0}h" else "Today: HD +{0}h", ot)
                    } else {
                        WidgetDataStore.label(context, "w_today_hd", if (snap.hindi) "आज: आधा (HD)" else "Today: Half (HD)")
                    },
                    R.drawable.widget_pill_amber,
                    0xFFFBBF24.toInt(),
                )
                "PH" -> Triple(
                    WidgetDataStore.label(context, "w_today_ph", if (snap.hindi) "आज: पेड ऑफ" else "Today: Paid Off"),
                    R.drawable.widget_pill_cyan,
                    0xFF22D3EE.toInt(),
                )
                "A" -> Triple(
                    WidgetDataStore.label(context, "w_today_a", if (snap.hindi) "आज: छुट्टी (A)" else "Today: Absent (A)"),
                    R.drawable.widget_pill_red,
                    0xFFF87171.toInt(),
                )
                else -> Triple(
                    WidgetDataStore.label(context, "w_today_pending", if (snap.hindi) "आज: बाकी" else "Today: Pending"),
                    R.drawable.widget_pill_muted,
                    0xFFD1D5DB.toInt(),
                )
            }

            views.setTextViewText(R.id.tv_att_today_badge, todayLabel)
            views.setInt(R.id.tv_att_today_badge, "setBackgroundResource", badgeBg)
            views.setTextColor(R.id.tv_att_today_badge, badgeColor)

            views.setTextViewText(
                R.id.tv_att_net_pay,
                WidgetDataStore.formatInr(snap.netPayable),
            )
            val daysStr = WidgetDataStore.formatCompactDecimal(snap.presentDays)
            val otStr = WidgetDataStore.formatCompactDecimal(snap.otHours)
            val advStr = WidgetDataStore.formatInr(snap.advance)
            val statsText = WidgetDataStore.label(
                context,
                "w_stats",
                if (snap.hindi) "{0} दिन • {1}h OT\nएडवांस {2}" else "{0} Days • {1}h OT\nAdvance {2}",
                daysStr,
                otStr,
                advStr,
            )
            views.setTextViewText(R.id.tv_att_stats, statsText)

            views.setTextViewText(R.id.btn_quick_p, WidgetDataStore.label(context, "w_btn_p", if (snap.hindi) "P हाजिर" else "P Mark"))
            views.setTextViewText(R.id.btn_quick_hd, WidgetDataStore.label(context, "w_btn_hd", if (snap.hindi) "HD आधा" else "HD Half"))
            views.setTextViewText(R.id.btn_quick_ot, "+1h OT")
            views.setTextViewText(R.id.btn_quick_entry, WidgetDataStore.label(context, "w_btn_proof", if (snap.hindi) "+ प्रूफ" else "+ Proof"))

            val openHomeIntent = activityIntent(context, "open_home", 201)
            views.setOnClickPendingIntent(R.id.widget_att_header, openHomeIntent)
            views.setOnClickPendingIntent(R.id.widget_att_summary, openHomeIntent)

            views.setOnClickPendingIntent(
                R.id.btn_quick_p,
                actionBroadcastIntent(context, ACTION_WIDGET_MARK_P, 101),
            )
            views.setOnClickPendingIntent(
                R.id.btn_quick_hd,
                actionBroadcastIntent(context, ACTION_WIDGET_MARK_HD, 102),
            )
            views.setOnClickPendingIntent(
                R.id.btn_quick_ot,
                actionBroadcastIntent(context, ACTION_WIDGET_ADD_OT, 103),
            )
            views.setOnClickPendingIntent(
                R.id.btn_quick_entry,
                activityIntent(context, "mark_attendance", 202),
            )

            manager.updateAppWidget(appWidgetId, views)
        }

        private fun actionBroadcastIntent(
            context: Context,
            action: String,
            requestCode: Int,
        ): PendingIntent {
            val intent = Intent(context, LebarAttendanceWidgetProvider::class.java).apply {
                this.action = action
                setPackage(context.packageName)
            }
            return PendingIntent.getBroadcast(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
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
