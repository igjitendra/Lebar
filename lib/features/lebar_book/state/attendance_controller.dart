import 'package:flutter/foundation.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/calc/salary_ledger.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/data/salary_payment.dart';
import 'package:lebar_book/features/lebar_book/data/worker_profile.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:uuid/uuid.dart';

typedef ResolvedRates = ({
  WageType wageType,
  double baseRate,
  double otRatePerHour,
  MonthlyBasis monthlyBasis,
  OtRateMode otRateMode,
  double shiftHours,
  bool sundayPaidOff,
});

class AttendanceController extends ChangeNotifier {
  AttendanceController() {
    load();
  }

  static const _uuid = Uuid();

  Map<String, AttendanceEntry> _entries = {};
  List<SalaryPayment> _payments = [];
  List<WorkerProfile> _workers = [];
  String _activeWorkerId = ''; // '' = Self
  DateTime _selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  DateTime get selectedMonth => _selectedMonth;
  List<WorkerProfile> get workers => List.unmodifiable(_workers);
  String get activeWorkerId => _activeWorkerId;
  bool get isSelfLedger => _activeWorkerId.isEmpty;

  WorkerProfile? get activeWorker {
    if (_activeWorkerId.isEmpty) return null;
    for (final w in _workers) {
      if (w.workerId == _activeWorkerId) return w;
    }
    return null;
  }

  List<AttendanceEntry> get allEntries => entriesForLedger(_activeWorkerId);

  /// Total saved records across all ledgers (used for backup reminders).
  int get totalRecordCount => _entries.length + _payments.length;

  static String _storageKey(String workerId, String dateKey) =>
      workerId.isEmpty ? dateKey : '$workerId::$dateKey';

  static String _workerIdFromStorageKey(String storageKey) {
    final sep = storageKey.indexOf('::');
    return sep < 0 ? '' : storageKey.substring(0, sep);
  }

  List<AttendanceEntry> entriesForLedger(String workerId) => [
    for (final e in _entries.entries)
      if (_workerIdFromStorageKey(e.key) == workerId) e.value,
  ];

  void load() {
    _entries = LocalStore.readAttendance();
    _workers = LocalStore.readWorkers();
    _payments = LocalStore.readSalaryPayments();
    _activeWorkerId = LocalStore.setting('activeWorkerId', '');
    if (activeWorker == null) _activeWorkerId = '';
    notifyListeners();
  }

  Future<void> selectWorker(String workerId) async {
    if (_activeWorkerId == workerId) return;
    _activeWorkerId = workerId;
    await LocalStore.writeSetting('activeWorkerId', workerId);
    notifyListeners();
  }

  ResolvedRates _ratesFor(String workerId, SettingsController settings) {
    if (workerId.isNotEmpty) {
      for (final w in _workers) {
        if (w.workerId == workerId) {
          return (
            wageType: w.wageType,
            baseRate: w.baseRate,
            otRatePerHour: w.otRatePerHour,
            monthlyBasis: w.monthlyBasis,
            otRateMode: w.otRateMode,
            shiftHours: w.shiftHours,
            sundayPaidOff: w.sundayPaidOff,
          );
        }
      }
    }
    return (
      wageType: settings.wageType,
      baseRate: settings.baseRate,
      otRatePerHour: settings.otRatePerHour,
      monthlyBasis: settings.monthlyBasis,
      otRateMode: settings.otRateMode,
      shiftHours: settings.shiftHours,
      sundayPaidOff: settings.sundayPaidOff,
    );
  }

  double effectiveDailyRateForActive(
    int year,
    int month,
    SettingsController settings,
  ) {
    final r = _ratesFor(_activeWorkerId, settings);
    return SalaryCalculator.effectiveDailyRate(
      wageType: r.wageType,
      baseRate: r.baseRate,
      monthlyBasis: r.monthlyBasis,
      year: year,
      month: month,
    );
  }

  double effectiveOtRateForActive(
    int year,
    int month,
    SettingsController settings,
  ) {
    final r = _ratesFor(_activeWorkerId, settings);
    return SalaryCalculator.effectiveOtRate(
      wageType: r.wageType,
      baseRate: r.baseRate,
      monthlyBasis: r.monthlyBasis,
      otRateMode: r.otRateMode,
      customOtRate: r.otRatePerHour,
      shiftHours: r.shiftHours,
      year: year,
      month: month,
    );
  }

  ResolvedRates activeRates(SettingsController settings) =>
      _ratesFor(_activeWorkerId, settings);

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

  AttendanceEntry? entryForDate(DateTime date, {String? workerId}) {
    final wId = workerId ?? _activeWorkerId;
    return _entries[_storageKey(wId, AppDateUtils.dayKey(date))];
  }

  List<AttendanceEntry> entriesForMonth(
    int year,
    int month, {
    String? workerId,
  }) {
    final wId = workerId ?? _activeWorkerId;
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-';
    final list =
        entriesForLedger(
            wId,
          ).where((e) => e.dateKey.startsWith(prefix)).toList()
          ..sort((a, b) => b.dateKey.compareTo(a.dateKey));
    return list;
  }

  Set<String> autoPaidSundayKeysForMonth(
    int year,
    int month,
    SettingsController settings, {
    String? workerId,
  }) {
    final wId = workerId ?? _activeWorkerId;
    final r = _ratesFor(wId, settings);
    return SalaryCalculator.autoPaidSundayKeys(
      year: year,
      month: month,
      entries: entriesForLedger(wId),
      sundayPaidOff: r.sundayPaidOff,
    );
  }

  List<AttendanceEntry> effectiveEntriesForMonth(
    int year,
    int month,
    SettingsController settings, {
    String? workerId,
    String autoSundayNote = 'Paid Sunday Off',
  }) {
    final wId = workerId ?? _activeWorkerId;
    final r = _ratesFor(wId, settings);
    return SalaryCalculator.effectiveMonthEntries(
      year: year,
      month: month,
      entries: entriesForLedger(wId),
      fallbackWageType: r.wageType,
      fallbackBaseRate: r.baseRate,
      fallbackOtRate: r.otRatePerHour,
      monthlyBasis: r.monthlyBasis,
      otRateMode: r.otRateMode,
      shiftHours: r.shiftHours,
      sundayPaidOff: r.sundayPaidOff,
      autoSundayNote: autoSundayNote,
    );
  }

  MonthlySalarySummary summarizeMonth(
    int year,
    int month,
    SettingsController settings, {
    String? workerId,
  }) {
    final wId = workerId ?? _activeWorkerId;
    final r = _ratesFor(wId, settings);
    return SalaryCalculator.summarizeMonth(
      year: year,
      month: month,
      entries: entriesForLedger(wId),
      fallbackWageType: r.wageType,
      fallbackBaseRate: r.baseRate,
      fallbackOtRate: r.otRatePerHour,
      monthlyBasis: r.monthlyBasis,
      otRateMode: r.otRateMode,
      shiftHours: r.shiftHours,
      sundayPaidOff: r.sundayPaidOff,
    );
  }

  DailyEarningsBreakdown breakdownForEntry(
    AttendanceEntry entry,
    SettingsController settings, {
    String? workerId,
  }) {
    final wId = workerId ?? _activeWorkerId;
    final r = _ratesFor(wId, settings);
    return SalaryCalculator.breakdownForEntry(
      entry: entry,
      fallbackWageType: r.wageType,
      fallbackBaseRate: r.baseRate,
      fallbackOtRate: r.otRatePerHour,
      monthlyBasis: r.monthlyBasis,
      otRateMode: r.otRateMode,
      shiftHours: r.shiftHours,
    );
  }

  double teamPayrollNetForMonth(
    int year,
    int month,
    SettingsController settings,
  ) {
    var total = 0.0;
    for (final w in _workers) {
      total += summarizeMonth(
        year,
        month,
        settings,
        workerId: w.workerId,
      ).netPayable;
    }
    return (total * 100).round() / 100.0;
  }

  Future<void> quickMarkToday(
    AttendanceStatus status,
    SettingsController settings, {
    String? workerId,
  }) async {
    final wId = workerId ?? _activeWorkerId;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final existing = entryForDate(today, workerId: wId);
    await saveEntry(
      date: today,
      status: status,
      otHours: status == AttendanceStatus.absent ? 0 : (existing?.otHours ?? 0),
      advanceAmount: existing?.advanceAmount ?? 0,
      note: existing?.note ?? '',
      photoPaths: existing?.photoPaths ?? const [],
      settings: settings,
      workerId: wId,
    );
  }

  Future<void> quickAddTodayOt(
    double deltaHours,
    SettingsController settings, {
    String? workerId,
  }) async {
    final wId = workerId ?? _activeWorkerId;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final existing = entryForDate(today, workerId: wId);
    final r = _ratesFor(wId, settings);
    final status =
        existing == null || existing.status == AttendanceStatus.absent
        ? (r.sundayPaidOff && today.weekday == DateTime.sunday
              ? AttendanceStatus.paidHoliday
              : AttendanceStatus.present)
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
      workerId: wId,
    );
  }

  Future<void> applyWidgetOp({
    required DateTime date,
    required String workerId,
    required String op,
    required String statusCode,
    double otDelta = 0,
    required SettingsController settings,
  }) async {
    final targetDate = AppDateUtils.dateOnly(date);
    final resolvedWorker = _workers.any((w) => w.workerId == workerId)
        ? workerId
        : '';
    final existing = entryForDate(targetDate, workerId: resolvedWorker);
    if (op == 'add_ot') {
      final status =
          existing == null || existing.status == AttendanceStatus.absent
          ? AttendanceStatus.present
          : existing.status;
      final nextOt = ((existing?.otHours ?? 0) + otDelta).clamp(0.0, 24.0);
      await saveEntry(
        date: targetDate,
        status: status,
        otHours: nextOt,
        advanceAmount: existing?.advanceAmount ?? 0,
        note: existing?.note ?? '',
        photoPaths: existing?.photoPaths ?? const [],
        settings: settings,
        workerId: resolvedWorker,
      );
      return;
    }

    final nextStatus = AttendanceStatus.fromName(statusCode);
    final nextOt = nextStatus == AttendanceStatus.absent
        ? 0.0
        : (existing?.otHours ?? 0);
    await saveEntry(
      date: targetDate,
      status: nextStatus,
      otHours: nextOt,
      advanceAmount: existing?.advanceAmount ?? 0,
      note: existing?.note ?? '',
      photoPaths: existing?.photoPaths ?? const [],
      settings: settings,
      workerId: resolvedWorker,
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
    String? workerId,
  }) async {
    final wId = workerId ?? _activeWorkerId;
    final dateKey = AppDateUtils.dayKey(date);
    final storageKey = _storageKey(wId, dateKey);
    final existing = _entries[storageKey];
    final r = _ratesFor(wId, settings);

    final dailySnapshot = customDailyRate != null
        ? (customDailyRate < 0 ? 0.0 : customDailyRate)
        : (existing != null && existing.dailyRateSnapshot > 0
              ? existing.dailyRateSnapshot
              : SalaryCalculator.effectiveDailyRate(
                  wageType: r.wageType,
                  baseRate: r.baseRate,
                  monthlyBasis: r.monthlyBasis,
                  year: date.year,
                  month: date.month,
                ));

    final otSnapshot = customOtRate != null
        ? (customOtRate < 0 ? 0.0 : customOtRate)
        : (existing != null && existing.otRateSnapshot > 0
              ? existing.otRateSnapshot
              : SalaryCalculator.effectiveOtRate(
                  wageType: r.wageType,
                  baseRate: r.baseRate,
                  monthlyBasis: r.monthlyBasis,
                  otRateMode: r.otRateMode,
                  customOtRate: r.otRatePerHour,
                  shiftHours: r.shiftHours,
                  year: date.year,
                  month: date.month,
                ));

    final wageSnapshot = existing != null
        ? existing.wageTypeSnapshot
        : r.wageType;

    final entry = AttendanceEntry(
      dateKey: dateKey,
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

    _entries[storageKey] = entry;
    notifyListeners();
    await LocalStore.writeAttendance(entry, storageKey: storageKey);
  }

  Future<int> bulkMarkDates({
    required Iterable<DateTime> dates,
    required AttendanceStatus status,
    double otHours = 0,
    bool onlyUnmarked = true,
    required SettingsController settings,
    String? workerId,
  }) async {
    final wId = workerId ?? _activeWorkerId;
    final r = _ratesFor(wId, settings);
    var savedCount = 0;

    for (final rawDate in dates) {
      final date = AppDateUtils.dateOnly(rawDate);
      final dateKey = AppDateUtils.dayKey(date);
      final storageKey = _storageKey(wId, dateKey);
      final existing = _entries[storageKey];
      if (onlyUnmarked && existing != null) continue;

      final dailySnap = SalaryCalculator.effectiveDailyRate(
        wageType: r.wageType,
        baseRate: r.baseRate,
        monthlyBasis: r.monthlyBasis,
        year: date.year,
        month: date.month,
      );
      final otSnap = SalaryCalculator.effectiveOtRate(
        wageType: r.wageType,
        baseRate: r.baseRate,
        monthlyBasis: r.monthlyBasis,
        otRateMode: r.otRateMode,
        customOtRate: r.otRatePerHour,
        shiftHours: r.shiftHours,
        year: date.year,
        month: date.month,
      );

      final cleanOt = status == AttendanceStatus.absent
          ? 0.0
          : (otHours < 0 ? 0.0 : otHours);

      final entry = AttendanceEntry(
        dateKey: dateKey,
        status: status,
        otHours: cleanOt,
        advanceAmount: existing?.advanceAmount ?? 0,
        note: existing?.note ?? '',
        photoPaths: existing?.photoPaths ?? const [],
        dailyRateSnapshot: dailySnap,
        otRateSnapshot: otSnap,
        wageTypeSnapshot: r.wageType,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );

      _entries[storageKey] = entry;
      await LocalStore.writeAttendance(entry, storageKey: storageKey);
      savedCount++;
    }

    if (savedCount > 0) notifyListeners();
    return savedCount;
  }

  Future<int> reapplyRatesForMonth(
    int year,
    int month,
    SettingsController settings, {
    String? workerId,
  }) async {
    final wId = workerId ?? _activeWorkerId;
    final r = _ratesFor(wId, settings);
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-';
    final newDaily = SalaryCalculator.effectiveDailyRate(
      wageType: r.wageType,
      baseRate: r.baseRate,
      monthlyBasis: r.monthlyBasis,
      year: year,
      month: month,
    );
    final newOt = SalaryCalculator.effectiveOtRate(
      wageType: r.wageType,
      baseRate: r.baseRate,
      monthlyBasis: r.monthlyBasis,
      otRateMode: r.otRateMode,
      customOtRate: r.otRatePerHour,
      shiftHours: r.shiftHours,
      year: year,
      month: month,
    );
    var updatedCount = 0;

    for (final storageKey in _entries.keys.toList()) {
      if (_workerIdFromStorageKey(storageKey) != wId) continue;
      final old = _entries[storageKey]!;
      if (!old.dateKey.startsWith(prefix)) continue;

      final updated = old.copyWith(
        dailyRateSnapshot: newDaily,
        otRateSnapshot: newOt,
        wageTypeSnapshot: r.wageType,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      _entries[storageKey] = updated;
      await LocalStore.writeAttendance(updated, storageKey: storageKey);
      updatedCount++;
    }

    if (updatedCount > 0) notifyListeners();
    return updatedCount;
  }

  Future<void> deleteEntry(DateTime date, {String? workerId}) async {
    final wId = workerId ?? _activeWorkerId;
    final storageKey = _storageKey(wId, AppDateUtils.dayKey(date));
    _entries.remove(storageKey);
    await LocalStore.removeAttendance(storageKey);
    notifyListeners();
  }

  // Salary Payments (पगार मिली / दी) & carry-forward balance
  List<SalaryPayment> paymentsForLedger(String workerId) => [
    for (final p in _payments)
      if (p.workerId == workerId) p,
  ];

  SalaryLedgerMonth ledgerForMonth(
    int year,
    int month,
    SettingsController settings, {
    String? workerId,
  }) {
    final wId = workerId ?? _activeWorkerId;
    return SalaryLedger.forMonth(
      year: year,
      month: month,
      payments: paymentsForLedger(wId),
      netPayableForMonth: (y, m) =>
          summarizeMonth(y, m, settings, workerId: wId).netPayable,
    );
  }

  Future<void> savePayment({
    String? existingId,
    required int year,
    required int month,
    required DateTime paidOn,
    required double amount,
    String note = '',
    String? workerId,
  }) async {
    final wId = workerId ?? _activeWorkerId;
    final idx = existingId == null
        ? -1
        : _payments.indexWhere((p) => p.paymentId == existingId);
    final payment = SalaryPayment(
      paymentId: idx >= 0 ? existingId! : 'pay_${_uuid.v4().substring(0, 12)}',
      workerId: idx >= 0 ? _payments[idx].workerId : wId,
      monthKey: SalaryLedger.monthKeyOf(year, month),
      dateKey: AppDateUtils.dayKey(paidOn),
      amount: amount < 0 ? 0 : (amount * 100).round() / 100.0,
      note: note.trim(),
      createdAtMs: idx >= 0
          ? _payments[idx].createdAtMs
          : DateTime.now().millisecondsSinceEpoch,
    );
    if (idx >= 0) {
      _payments[idx] = payment;
    } else {
      _payments.add(payment);
    }
    _payments.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });
    notifyListeners();
    await LocalStore.writeSalaryPayment(payment);
  }

  Future<void> deletePayment(String paymentId) async {
    _payments.removeWhere((p) => p.paymentId == paymentId);
    notifyListeners();
    await LocalStore.removeSalaryPayment(paymentId);
  }

  // Contractor Worker Management
  Future<WorkerProfile> addWorker({
    required String name,
    String role = '',
    String phone = '',
    WageType wageType = WageType.daily,
    double baseRate = 600,
    double otRatePerHour = 100,
    MonthlyBasis monthlyBasis = MonthlyBasis.fixed26,
    OtRateMode otRateMode = OtRateMode.fixedHourly,
    double shiftHours = 8.0,
    bool sundayPaidOff = false,
  }) async {
    final worker = WorkerProfile(
      workerId: 'w_${_uuid.v4().substring(0, 8)}',
      name: name.trim(),
      role: role.trim(),
      phone: phone.trim(),
      wageType: wageType,
      baseRate: baseRate < 0 ? 0 : baseRate,
      otRatePerHour: otRatePerHour < 0 ? 0 : otRatePerHour,
      monthlyBasis: monthlyBasis,
      otRateMode: otRateMode,
      shiftHours: shiftHours > 0 ? shiftHours : 8.0,
      sundayPaidOff: sundayPaidOff,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    _workers.add(worker);
    await LocalStore.writeWorker(worker);
    notifyListeners();
    return worker;
  }

  Future<void> updateWorker(WorkerProfile updated) async {
    final idx = _workers.indexWhere((w) => w.workerId == updated.workerId);
    if (idx < 0) return;
    _workers[idx] = updated;
    await LocalStore.writeWorker(updated);
    notifyListeners();
  }

  Future<void> deleteWorker(String workerId) async {
    _workers.removeWhere((w) => w.workerId == workerId);
    await LocalStore.removeWorker(workerId);

    for (final key in _entries.keys.toList()) {
      if (_workerIdFromStorageKey(key) == workerId) {
        _entries.remove(key);
        await LocalStore.removeAttendance(key);
      }
    }
    for (final p in _payments.where((p) => p.workerId == workerId).toList()) {
      _payments.remove(p);
      await LocalStore.removeSalaryPayment(p.paymentId);
    }
    if (_activeWorkerId == workerId) {
      _activeWorkerId = '';
      await LocalStore.writeSetting('activeWorkerId', '');
    }
    notifyListeners();
  }
}
