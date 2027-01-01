import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';

enum QuickActionType {
  openHome('open_home'),
  markAttendance('mark_attendance'),
  addAdvance('add_advance'),
  addRoomExpense('add_room_expense'),
  openRoom('open_room'),
  addUdhaar('add_udhaar'),
  openChecklist('open_checklist'),
  openBudget('open_budget'),
  openTools('open_tools'),
  openReports('open_reports');

  const QuickActionType(this.id);

  final String id;

  static QuickActionType? fromId(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final val in values) {
      if (val.id == raw) return val;
    }
    return null;
  }
}

class QuickActionHub extends ChangeNotifier {
  QuickActionHub._();

  static final QuickActionHub instance = QuickActionHub._();

  QuickActionType? _pending;

  QuickActionType? get pending => _pending;

  void dispatch(QuickActionType action) {
    _pending = action;
    notifyListeners();
  }

  QuickActionType? consume() {
    final current = _pending;
    if (current == null) return null;
    _pending = null;
    return current;
  }

  @visibleForTesting
  void reset() {
    _pending = null;
  }
}

class WidgetBridgeService {
  const WidgetBridgeService._();

  static const _channel = MethodChannel('lebar_book/widgets');
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onQuickAction') {
        final action = QuickActionType.fromId(call.arguments as String?);
        if (action != null) {
          QuickActionHub.instance.dispatch(action);
        }
      }
      return null;
    });

    try {
      final initial = await _channel.invokeMethod<String>(
        'getInitialQuickAction',
      );
      final parsed = QuickActionType.fromId(initial);
      if (parsed != null) {
        QuickActionHub.instance.dispatch(parsed);
      }
    } on MissingPluginException {
      // Safe no-op in widget tests and unsupported hosts.
    } on PlatformException {
      // Ignore transient platform channel errors on startup.
    }
  }

  static Future<int> consumePendingOps({
    required AttendanceController attendance,
    required SettingsController settings,
  }) async {
    List<dynamic>? rawOps;
    try {
      rawOps = await _channel.invokeMethod<List<dynamic>>(
        'consumePendingWidgetOps',
      );
    } on MissingPluginException {
      return 0;
    } on PlatformException {
      return 0;
    }

    if (rawOps == null || rawOps.isEmpty) return 0;

    var applied = 0;
    for (final entry in rawOps) {
      if (entry is! Map) continue;
      final dateKey = (entry['dateKey'] ?? '').toString();
      final date = AppDateUtils.tryParseDayKey(dateKey);
      if (date == null) continue;
      final workerId = (entry['workerId'] ?? '').toString();
      final op = (entry['op'] ?? '').toString();
      final statusCode = (entry['status'] ?? 'P').toString();
      final rawOt = entry['otDelta'];
      final otDelta = rawOt is num
          ? rawOt.toDouble()
          : (double.tryParse('$rawOt') ?? 0.0);

      await attendance.applyWidgetOp(
        date: date,
        workerId: workerId,
        op: op,
        statusCode: statusCode,
        otDelta: otDelta,
        settings: settings,
      );
      applied++;
    }
    return applied;
  }

  static Future<void> syncSnapshot({
    required AttendanceController attendance,
    required RoomController room,
    required SettingsController settings,
  }) async {
    final now = DateTime.now();
    final today = AppDateUtils.dateOnly(now);
    final strings = settings.strings;
    final hindi = settings.isHindi;

    final summary = attendance.summarizeMonth(now.year, now.month, settings);
    final todayEntry = attendance.entryForDate(today);
    final rates = attendance.activeRates(settings);
    final activeWorker = attendance.activeWorker;
    final ownerName = activeWorker != null
        ? activeWorker.name
        : settings.userName;
    final modeLabel = rates.wageType == WageType.daily
        ? strings.dailyWageShort
        : strings.monthlySalaryShort;

    final activeRoom = room.activeRoom;
    var roomName = '';
    var roomMembers = 0;
    var roomExpenses = 0;
    var roomTotal = 0.0;
    var roomPerPerson = 0.0;
    var roomSettlement = '';

    if (activeRoom != null) {
      roomName = activeRoom.roomName;
      roomMembers = room.membersForRoom(activeRoom.roomId).length;
      roomExpenses = room.expensesForRoom(activeRoom.roomId).length;
      final roomSummary = room.summaryForRoom(activeRoom.roomId);
      roomTotal = roomSummary.totalSpend;
      roomPerPerson = roomSummary.perPersonAverage;
      if (roomSummary.transfers.isNotEmpty) {
        final top = roomSummary.transfers.first;
        roomSettlement =
            '${top.fromMember.name} ➔ ${top.toMember.name} ${AppFormatters.formatInr(top.amount)}';
      }
    }

    final payload = <String, dynamic>{
      'hindi': hindi,
      'ownerName': ownerName,
      'modeLabel': modeLabel,
      'monthKey': AppDateUtils.monthKey(now),
      'monthLabel':
          '${AppDateUtils.formatMonthShort(now.month, hindi: hindi)} ${now.year}',
      'netPayable': summary.netPayable,
      'presentDays': summary.equivalentDays,
      'otHours': summary.totalOtHours,
      'advance': summary.totalAdvance,
      'dailyEquiv': attendance.effectiveDailyRateForActive(
        now.year,
        now.month,
        settings,
      ),
      'otRate': attendance.effectiveOtRateForActive(
        now.year,
        now.month,
        settings,
      ),
      'activeWorkerId': attendance.activeWorkerId,
      'todayKey': AppDateUtils.dayKey(today),
      'todayStatus': todayEntry?.status.shortCode ?? '',
      'todayOtHours': todayEntry?.otHours ?? 0.0,
      'hasRoom': activeRoom != null,
      'roomName': roomName,
      'roomMembers': roomMembers,
      'roomExpenses': roomExpenses,
      'roomTotal': roomTotal,
      'roomPerPerson': roomPerPerson,
      'roomSettlement': roomSettlement,
      'labels': strings.widgetLabels,
      'currencySymbol': AppFormatters.currencySymbol,
      'currencyIndianGrouping': AppFormatters.currency.indianGrouping,
    };

    try {
      await _channel.invokeMethod<bool>('syncWidgetData', payload);
    } on MissingPluginException {
      // Ignored in tests or non-Android platforms.
    } on PlatformException {
      // Ignore transient platform errors.
    }
  }

  static Future<void> consumeAndSync({
    required AttendanceController attendance,
    required RoomController room,
    required SettingsController settings,
  }) async {
    await consumePendingOps(attendance: attendance, settings: settings);
    await syncSnapshot(attendance: attendance, room: room, settings: settings);
  }

  static Future<bool> canPinWidget() async {
    try {
      return (await _channel.invokeMethod<bool>('canPinWidget')) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<bool> requestPinWidget(String type) async {
    try {
      return (await _channel.invokeMethod<bool>('requestPinWidget', {
            'type': type,
          })) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
