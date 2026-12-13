import 'package:flutter/foundation.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';

class AttendanceController extends ChangeNotifier {
  AttendanceController() {
    load();
  }

  Map<String, AttendanceEntry> _entries = {};
  DateTime _selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  DateTime get selectedMonth => _selectedMonth;
  List<AttendanceEntry> get allEntries => _entries.values.toList();

  void load() {
    _entries = LocalStore.readAttendance();
    notifyListeners();
  }

  void shiftMonth(int delta) {
    _selectedMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + delta,
      1,
    );
    notifyListeners();
  }

  void jumpToTodayMonth() {
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
    notifyListeners();
  }

  AttendanceEntry? entryForDate(DateTime date) =>
      _entries[AppDateUtils.dayKey(date)];

  List<AttendanceEntry> entriesForMonth(int year, int month) {
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-';
    final list =
        _entries.values.where((e) => e.dateKey.startsWith(prefix)).toList()
          ..sort((a, b) => b.dateKey.compareTo(a.dateKey));
    return list;
  }

  MonthlySalarySummary summarizeMonth(
    int year,
    int month,
    SettingsController settings,
  ) => SalaryCalculator.summarizeMonth(
    year: year,
    month: month,
    entries: _entries.values,
    fallbackWageType: settings.wageType,
    fallbackBaseRate: settings.baseRate,
    fallbackOtRate: settings.otRatePerHour,
    monthlyBasis: settings.monthlyBasis,
    otRateMode: settings.otRateMode,
    shiftHours: settings.shiftHours,
  );

  DailyEarningsBreakdown breakdownForEntry(
    AttendanceEntry entry,
    SettingsController settings,
  ) => SalaryCalculator.breakdownForEntry(
    entry: entry,
    fallbackWageType: settings.wageType,
    fallbackBaseRate: settings.baseRate,
    fallbackOtRate: settings.otRatePerHour,
    monthlyBasis: settings.monthlyBasis,
    otRateMode: settings.otRateMode,
    shiftHours: settings.shiftHours,
  );

  Future<void> quickMarkToday(
    AttendanceStatus status,
    SettingsController settings,
  ) async {
    final today = AppDateUtils.dateOnly(DateTime.now());
    final existing = entryForDate(today);
    await saveEntry(
      date: today,
      status: status,
      otHours: status == AttendanceStatus.absent ? 0 : (existing?.otHours ?? 0),
      advanceAmount: existing?.advanceAmount ?? 0,
      note: existing?.note ?? '',
      photoPaths: existing?.photoPaths ?? const [],
      settings: settings,
    );
  }

  Future<void> quickAddTodayOt(
    double deltaHours,
    SettingsController settings,
  ) async {
    final today = AppDateUtils.dateOnly(DateTime.now());
    final existing = entryForDate(today);
    final status =
        existing == null || existing.status == AttendanceStatus.absent
        ? AttendanceStatus.present
        : existing.status;
    final nextOt = ((existing?.otHours ?? 0) + deltaHours).clamp(0.0, 24.0);
    await saveEntry(
      date: today,
      status: status,
      otHours: nextOt,
      advanceAmount: existing?.advanceAmount ?? 0,
      note: existing?.note ?? '',
      photoPaths: existing?.photoPaths ?? const [],
      settings: settings,
    );
  }

  Future<void> saveEntry({
    required DateTime date,
    required AttendanceStatus status,
    required double otHours,
    required double advanceAmount,
    required String note,
    required List<String> photoPaths,
    required SettingsController settings,
    double? customDailyRate,
    double? customOtRate,
  }) async {
    final key = AppDateUtils.dayKey(date);
    final existing = _entries[key];

    final dailySnapshot = customDailyRate != null
        ? (customDailyRate < 0 ? 0.0 : customDailyRate)
        : (existing != null && existing.dailyRateSnapshot > 0
              ? existing.dailyRateSnapshot
              : settings.effectiveDailyRateFor(date.year, date.month));

    final otSnapshot = customOtRate != null
        ? (customOtRate < 0 ? 0.0 : customOtRate)
        : (existing != null && existing.otRateSnapshot > 0
              ? existing.otRateSnapshot
              : settings.effectiveOtRateFor(date.year, date.month));

    final wageSnapshot = existing != null
        ? existing.wageTypeSnapshot
        : settings.wageType;

    final entry = AttendanceEntry(
      dateKey: key,
      status: status,
      otHours: otHours < 0 ? 0 : otHours,
      advanceAmount: advanceAmount < 0 ? 0 : advanceAmount,
      note: note.trim(),
      photoPaths: List<String>.from(photoPaths),
      dailyRateSnapshot: dailySnapshot,
      otRateSnapshot: otSnapshot,
      wageTypeSnapshot: wageSnapshot,
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
    );

    _entries[key] = entry;
    await LocalStore.writeAttendance(entry);
    notifyListeners();
  }

  Future<int> reapplyRatesForMonth(
    int year,
    int month,
    SettingsController settings,
  ) async {
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-';
    final newDaily = settings.effectiveDailyRateFor(year, month);
    final newOt = settings.effectiveOtRateFor(year, month);
    var updatedCount = 0;

    for (final key in _entries.keys.toList()) {
      if (!key.startsWith(prefix)) continue;
      final old = _entries[key]!;
      final updated = old.copyWith(
        dailyRateSnapshot: newDaily,
        otRateSnapshot: newOt,
        wageTypeSnapshot: settings.wageType,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      _entries[key] = updated;
      await LocalStore.writeAttendance(updated);
      updatedCount++;
    }

    if (updatedCount > 0) notifyListeners();
    return updatedCount;
  }

  Future<void> deleteEntry(DateTime date) async {
    final key = AppDateUtils.dayKey(date);
    _entries.remove(key);
    await LocalStore.removeAttendance(key);
    notifyListeners();
  }
}
