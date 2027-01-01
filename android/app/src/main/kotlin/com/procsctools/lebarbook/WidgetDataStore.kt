package com.procsctools.lebarbook

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import kotlin.math.abs
import kotlin.math.roundToLong

object WidgetDataStore {
    private const val PREFS_NAME = "lebar_widget_prefs"

    const val KEY_ATT_HINDI = "att_hindi"
    const val KEY_ATT_OWNER = "att_owner_name"
    const val KEY_ATT_MODE = "att_mode_label"
    const val KEY_ATT_MONTH_KEY = "att_month_key"
    const val KEY_ATT_MONTH_LABEL = "att_month_label"
    const val KEY_ATT_NET_PAYABLE = "att_net_payable"
    const val KEY_ATT_PRESENT_DAYS = "att_present_days"
    const val KEY_ATT_OT_HOURS = "att_ot_hours"
    const val KEY_ATT_ADVANCE = "att_advance"
    const val KEY_ATT_DAILY_EQUIV = "att_daily_equiv"
    const val KEY_ATT_OT_RATE = "att_ot_rate"
    const val KEY_ATT_WORKER_ID = "att_worker_id"
    const val KEY_ATT_TODAY_KEY = "att_today_date_key"
    const val KEY_ATT_TODAY_STATUS = "att_today_status"
    const val KEY_ATT_TODAY_OT = "att_today_ot"

    const val KEY_ROOM_HAS_DATA = "room_has_room"
    const val KEY_ROOM_NAME = "room_name"
    const val KEY_ROOM_MEMBERS = "room_members_count"
    const val KEY_ROOM_EXPENSES = "room_expense_count"
    const val KEY_ROOM_TOTAL = "room_total_spend"
    const val KEY_ROOM_PER_PERSON = "room_per_person"
    const val KEY_ROOM_SETTLEMENT = "room_top_settlement"

    const val KEY_PENDING_OPS = "pending_widget_ops"
    const val KEY_UI_LABELS = "ui_labels_json"
    const val KEY_CURRENCY_SYMBOL = "currency_symbol"
    const val KEY_CURRENCY_INDIAN = "currency_indian_grouping"

    /** Currency prefix used by [formatInr]; refreshed from prefs on every read. */
    @Volatile private var currencySymbol: String = "₹"
    @Volatile private var indianGrouping: Boolean = true

    private fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    private fun SharedPreferences.Editor.putDoubleCompat(key: String, value: Double) {
        putLong(key, value.toRawBits())
    }

    private fun SharedPreferences.getDoubleCompat(key: String, fallback: Double): Double {
        return if (contains(key)) {
            Double.fromBits(getLong(key, fallback.toRawBits()))
        } else {
            fallback
        }
    }

    fun isHindi(context: Context): Boolean = prefs(context).getBoolean(KEY_ATT_HINDI, true)

    /** Loads the currency settings sent by Flutter so [formatInr] matches the app. */
    fun loadCurrency(context: Context) {
        val p = prefs(context)
        currencySymbol = p.getString(KEY_CURRENCY_SYMBOL, "₹") ?: "₹"
        indianGrouping = p.getBoolean(KEY_CURRENCY_INDIAN, true)
    }

    /**
     * Returns the translated UI label sent by Flutter for [key], or [fallback]
     * (the built-in Hindi/English text) for older snapshots. `{0}`, `{1}`…
     * are replaced with [args].
     */
    fun label(context: Context, key: String, fallback: String, vararg args: Any): String {
        val raw = prefs(context).getString(KEY_UI_LABELS, null)
        var text = fallback
        if (!raw.isNullOrBlank()) {
            try {
                val json = JSONObject(raw)
                if (json.has(key)) text = json.getString(key)
            } catch (_: Exception) {
            }
        }
        args.forEachIndexed { i, a -> text = text.replace("{$i}", a.toString()) }
        return text
    }

    fun saveFromFlutter(context: Context, data: Map<*, *>) {
        val p = prefs(context)
        val editor = p.edit()
        val hindi = (data["hindi"] as? Boolean) ?: true
        editor.putBoolean(KEY_ATT_HINDI, hindi)

        editor.putString(KEY_ATT_OWNER, (data["ownerName"] as? String) ?: "")
        editor.putString(KEY_ATT_MODE, (data["modeLabel"] as? String) ?: "")
        editor.putString(KEY_ATT_MONTH_KEY, (data["monthKey"] as? String) ?: currentMonthKey())
        editor.putString(KEY_ATT_MONTH_LABEL, (data["monthLabel"] as? String) ?: defaultMonthLabel(hindi))
        editor.putDoubleCompat(KEY_ATT_NET_PAYABLE, toDouble(data["netPayable"], 0.0))
        editor.putDoubleCompat(KEY_ATT_PRESENT_DAYS, toDouble(data["presentDays"], 0.0))
        editor.putDoubleCompat(KEY_ATT_OT_HOURS, toDouble(data["otHours"], 0.0))
        editor.putDoubleCompat(KEY_ATT_ADVANCE, toDouble(data["advance"], 0.0))
        editor.putDoubleCompat(KEY_ATT_DAILY_EQUIV, toDouble(data["dailyEquiv"], 600.0))
        editor.putDoubleCompat(KEY_ATT_OT_RATE, toDouble(data["otRate"], 100.0))
        editor.putString(KEY_ATT_WORKER_ID, (data["activeWorkerId"] as? String) ?: "")
        editor.putString(KEY_ATT_TODAY_KEY, (data["todayKey"] as? String) ?: todayDateKey())
        editor.putString(KEY_ATT_TODAY_STATUS, (data["todayStatus"] as? String) ?: "")
        editor.putDoubleCompat(KEY_ATT_TODAY_OT, toDouble(data["todayOtHours"], 0.0))

        editor.putBoolean(KEY_ROOM_HAS_DATA, (data["hasRoom"] as? Boolean) ?: false)
        editor.putString(KEY_ROOM_NAME, (data["roomName"] as? String) ?: "")
        editor.putInt(KEY_ROOM_MEMBERS, toInt(data["roomMembers"], 0))
        editor.putInt(KEY_ROOM_EXPENSES, toInt(data["roomExpenses"], 0))
        editor.putDoubleCompat(KEY_ROOM_TOTAL, toDouble(data["roomTotal"], 0.0))
        editor.putDoubleCompat(KEY_ROOM_PER_PERSON, toDouble(data["roomPerPerson"], 0.0))
        editor.putString(KEY_ROOM_SETTLEMENT, (data["roomSettlement"] as? String) ?: "")

        (data["labels"] as? Map<*, *>)?.let { labels ->
            val json = JSONObject()
            for ((k, v) in labels) {
                if (k is String && v is String) json.put(k, v)
            }
            editor.putString(KEY_UI_LABELS, json.toString())
        }
        (data["currencySymbol"] as? String)?.let { editor.putString(KEY_CURRENCY_SYMBOL, it) }
        (data["currencyIndianGrouping"] as? Boolean)?.let { editor.putBoolean(KEY_CURRENCY_INDIAN, it) }

        editor.apply()
    }

    data class QuickTapResult(
        val status: String,
        val otHours: Double,
        val hindi: Boolean,
    )

    @Synchronized
    fun applyQuickTap(context: Context, op: String): QuickTapResult {
        val p = prefs(context)
        val hindi = p.getBoolean(KEY_ATT_HINDI, true)
        val today = todayDateKey()
        val curMonth = currentMonthKey()
        val workerId = p.getString(KEY_ATT_WORKER_ID, "") ?: ""

        val savedToday = p.getString(KEY_ATT_TODAY_KEY, "") ?: ""
        val prevStatus = if (savedToday == today) (p.getString(KEY_ATT_TODAY_STATUS, "") ?: "") else ""
        val prevOt = if (savedToday == today) p.getDoubleCompat(KEY_ATT_TODAY_OT, 0.0) else 0.0

        val dailyEquiv = p.getDoubleCompat(KEY_ATT_DAILY_EQUIV, 600.0)
        val otRate = p.getDoubleCompat(KEY_ATT_OT_RATE, 100.0)

        var nextStatus = prevStatus
        var nextOt = prevOt
        var otDelta = 0.0

        when (op) {
            "mark_p" -> {
                nextStatus = "P"
                if (prevStatus == "A" || prevStatus == "PH") nextOt = 0.0
            }
            "mark_hd" -> {
                nextStatus = "HD"
                if (prevStatus == "A" || prevStatus == "PH") nextOt = 0.0
            }
            "add_ot" -> {
                nextStatus = if (prevStatus.isEmpty() || prevStatus == "A") "P" else prevStatus
                val candidate = (prevOt + 1.0).coerceAtMost(24.0)
                otDelta = (candidate - prevOt).coerceAtLeast(0.0)
                nextOt = candidate
            }
        }

        val savedMonth = p.getString(KEY_ATT_MONTH_KEY, "") ?: ""
        var presentDays = p.getDoubleCompat(KEY_ATT_PRESENT_DAYS, 0.0)
        var otHours = p.getDoubleCompat(KEY_ATT_OT_HOURS, 0.0)
        var netPayable = p.getDoubleCompat(KEY_ATT_NET_PAYABLE, 0.0)
        var advance = p.getDoubleCompat(KEY_ATT_ADVANCE, 0.0)
        var monthLabel = p.getString(KEY_ATT_MONTH_LABEL, "") ?: ""

        if (savedMonth.isEmpty() || savedMonth == curMonth) {
            val weightDelta = statusWeight(nextStatus) - statusWeight(prevStatus)
            val actualOtDelta = nextOt - prevOt
            presentDays = (presentDays + weightDelta).coerceAtLeast(0.0)
            otHours = (otHours + actualOtDelta).coerceAtLeast(0.0)
            netPayable = netPayable + (weightDelta * dailyEquiv) + (actualOtDelta * otRate)
            if (monthLabel.isEmpty()) monthLabel = defaultMonthLabel(hindi)
        } else {
            presentDays = statusWeight(nextStatus)
            otHours = nextOt
            advance = 0.0
            netPayable = (presentDays * dailyEquiv) + (nextOt * otRate)
            monthLabel = defaultMonthLabel(hindi)
        }

        val queueRaw = p.getString(KEY_PENDING_OPS, "[]") ?: "[]"
        val arr = try {
            JSONArray(queueRaw)
        } catch (_: Exception) {
            JSONArray()
        }
        val item = JSONObject().apply {
            put("dateKey", today)
            put("workerId", workerId)
            put("op", op)
            put("status", nextStatus)
            put("otDelta", otDelta)
            put("ts", System.currentTimeMillis())
        }
        arr.put(item)

        p.edit().apply {
            putString(KEY_ATT_MONTH_KEY, curMonth)
            putString(KEY_ATT_MONTH_LABEL, monthLabel)
            putString(KEY_ATT_TODAY_KEY, today)
            putString(KEY_ATT_TODAY_STATUS, nextStatus)
            putDoubleCompat(KEY_ATT_TODAY_OT, nextOt)
            putDoubleCompat(KEY_ATT_PRESENT_DAYS, presentDays)
            putDoubleCompat(KEY_ATT_OT_HOURS, otHours)
            putDoubleCompat(KEY_ATT_ADVANCE, advance)
            putDoubleCompat(KEY_ATT_NET_PAYABLE, netPayable)
            putString(KEY_PENDING_OPS, arr.toString())
            apply()
        }

        return QuickTapResult(status = nextStatus, otHours = nextOt, hindi = hindi)
    }

    @Synchronized
    fun consumePendingOps(context: Context): List<Map<String, Any>> {
        val p = prefs(context)
        val raw = p.getString(KEY_PENDING_OPS, null) ?: return emptyList()
        p.edit().remove(KEY_PENDING_OPS).apply()
        return try {
            val arr = JSONArray(raw)
            buildList {
                for (i in 0 until arr.length()) {
                    val obj = arr.optJSONObject(i) ?: continue
                    add(
                        mapOf(
                            "dateKey" to obj.optString("dateKey", ""),
                            "workerId" to obj.optString("workerId", ""),
                            "op" to obj.optString("op", ""),
                            "status" to obj.optString("status", ""),
                            "otDelta" to obj.optDouble("otDelta", 0.0),
                        ),
                    )
                }
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    data class AttendanceSnapshot(
        val hindi: Boolean,
        val ownerName: String,
        val modeLabel: String,
        val monthLabel: String,
        val netPayable: Double,
        val presentDays: Double,
        val otHours: Double,
        val advance: Double,
        val todayStatus: String,
        val todayOtHours: Double,
    )

    fun readAttendance(context: Context): AttendanceSnapshot {
        loadCurrency(context)
        val p = prefs(context)
        val hindi = p.getBoolean(KEY_ATT_HINDI, true)
        val today = todayDateKey()
        val savedToday = p.getString(KEY_ATT_TODAY_KEY, "") ?: ""
        val todayStatus = if (savedToday == today) (p.getString(KEY_ATT_TODAY_STATUS, "") ?: "") else ""
        val todayOt = if (savedToday == today) p.getDoubleCompat(KEY_ATT_TODAY_OT, 0.0) else 0.0
        val defaultOwner = if (hindi) "मेरा खाता" else "My Ledger"
        val owner = (p.getString(KEY_ATT_OWNER, "") ?: "").ifBlank { defaultOwner }
        val mode = p.getString(KEY_ATT_MODE, "") ?: ""
        val monthLabel = (p.getString(KEY_ATT_MONTH_LABEL, "") ?: "").ifBlank { defaultMonthLabel(hindi) }
        return AttendanceSnapshot(
            hindi = hindi,
            ownerName = owner,
            modeLabel = mode,
            monthLabel = monthLabel,
            netPayable = p.getDoubleCompat(KEY_ATT_NET_PAYABLE, 0.0),
            presentDays = p.getDoubleCompat(KEY_ATT_PRESENT_DAYS, 0.0),
            otHours = p.getDoubleCompat(KEY_ATT_OT_HOURS, 0.0),
            advance = p.getDoubleCompat(KEY_ATT_ADVANCE, 0.0),
            todayStatus = todayStatus,
            todayOtHours = todayOt,
        )
    }

    data class RoomSnapshot(
        val hindi: Boolean,
        val hasRoom: Boolean,
        val roomName: String,
        val membersCount: Int,
        val expenseCount: Int,
        val totalSpend: Double,
        val perPerson: Double,
        val topSettlement: String,
    )

    fun readRoom(context: Context): RoomSnapshot {
        loadCurrency(context)
        val p = prefs(context)
        val hindi = p.getBoolean(KEY_ATT_HINDI, true)
        return RoomSnapshot(
            hindi = hindi,
            hasRoom = p.getBoolean(KEY_ROOM_HAS_DATA, false),
            roomName = p.getString(KEY_ROOM_NAME, "") ?: "",
            membersCount = p.getInt(KEY_ROOM_MEMBERS, 0),
            expenseCount = p.getInt(KEY_ROOM_EXPENSES, 0),
            totalSpend = p.getDoubleCompat(KEY_ROOM_TOTAL, 0.0),
            perPerson = p.getDoubleCompat(KEY_ROOM_PER_PERSON, 0.0),
            topSettlement = p.getString(KEY_ROOM_SETTLEMENT, "") ?: "",
        )
    }

    fun formatInr(amount: Double): String {
        val neg = amount < 0
        val absVal = abs(amount)
        val rounded = (absVal * 100.0).roundToLong() / 100.0
        val intPart = rounded.toLong()
        val frac = rounded - intPart
        val formattedInt = if (indianGrouping) formatIndianInt(intPart) else formatWesternInt(intPart)
        val suffix = if (frac > 0.005) {
            val dec = String.format(Locale.US, "%.2f", rounded)
            val dot = dec.indexOf('.')
            if (dot >= 0) dec.substring(dot) else ""
        } else {
            ""
        }
        return "${if (neg) "-" else ""}$currencySymbol$formattedInt$suffix"
    }

    private fun formatWesternInt(value: Long): String = String.format(Locale.US, "%,d", value)

    fun formatCompactDecimal(value: Double): String {
        val rounded = (value * 10.0).roundToLong() / 10.0
        return if (abs(rounded - rounded.toLong()) < 0.01) {
            rounded.toLong().toString()
        } else {
            String.format(Locale.US, "%.1f", rounded)
        }
    }

    private fun formatIndianInt(n: Long): String {
        val s = n.toString()
        if (s.length <= 3) return s
        val last3 = s.substring(s.length - 3)
        val rest = s.substring(0, s.length - 3)
        val sb = StringBuilder()
        var idx = rest.length
        while (idx > 0) {
            val start = (idx - 2).coerceAtLeast(0)
            if (sb.isNotEmpty()) sb.insert(0, ',')
            sb.insert(0, rest.substring(start, idx))
            idx = start
        }
        return "$sb,$last3"
    }

    private fun statusWeight(status: String): Double = when (status) {
        "P", "PH" -> 1.0
        "HD" -> 0.5
        else -> 0.0
    }

    private fun todayDateKey(): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

    private fun currentMonthKey(): String =
        SimpleDateFormat("yyyy-MM", Locale.US).format(Date())

    private fun defaultMonthLabel(hindi: Boolean): String {
        val cal = Calendar.getInstance()
        val year = cal.get(Calendar.YEAR)
        val m = cal.get(Calendar.MONTH)
        val hiMonths = arrayOf(
            "जन", "फ़र", "मार्च", "अप्रै", "मई", "जून",
            "जुल", "अग", "सित", "अक्तू", "नव", "दिस",
        )
        val enMonths = arrayOf(
            "Jan", "Feb", "Mar", "Apr", "May", "Jun",
            "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
        )
        return "${if (hindi) hiMonths[m] else enMonths[m]} $year"
    }

    private fun toDouble(v: Any?, fallback: Double): Double = when (v) {
        is Number -> v.toDouble()
        is String -> v.toDoubleOrNull() ?: fallback
        else -> fallback
    }

    private fun toInt(v: Any?, fallback: Int): Int = when (v) {
        is Number -> v.toInt()
        is String -> v.toIntOrNull() ?: fallback
        else -> fallback
    }
}
