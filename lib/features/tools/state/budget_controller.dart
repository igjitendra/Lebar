import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/tools/data/budget_plan.dart';
import 'package:lebar_book/features/tools/data/budget_transaction.dart';
import 'package:lebar_book/services/app_share_service.dart';
import 'package:uuid/uuid.dart';

class BudgetCategoryBreakdown {
  const BudgetCategoryBreakdown({
    required this.category,
    required this.spent,
    required this.limit,
    required this.syncedPart,
  });

  final BudgetCategory category;
  final double spent;
  final double limit;
  final double syncedPart;

  double get usageRatio => limit > 0 ? (spent / limit) : 0.0;
  bool get isOverLimit => limit > 0 && spent > limit;
}

class MonthlyBudgetSnapshot {
  const MonthlyBudgetSnapshot({
    required this.year,
    required this.month,
    required this.monthKey,
    required this.config,
    required this.syncedWorkIncome,
    required this.manualIncome,
    required this.totalIncome,
    required this.syncedRoomShare,
    required this.manualExpense,
    required this.totalSpent,
    required this.effectiveLimit,
    required this.remainingBudget,
    required this.netBalance,
    required this.spentPercent,
    required this.dailySafeSpend,
    required this.remainingDays,
    required this.unpaidBillsTotal,
    required this.paidBillsCount,
    required this.totalBillsCount,
    required this.categoryBreakdowns,
    required this.monthTransactions,
    required this.dailySpendBars,
  });

  final int year;
  final int month;
  final String monthKey;
  final MonthlyBudgetConfig config;
  final double syncedWorkIncome;
  final double manualIncome;
  final double totalIncome;
  final double syncedRoomShare;
  final double manualExpense;
  final double totalSpent;
  final double effectiveLimit;
  final double remainingBudget;
  final double netBalance;
  final double spentPercent;
  final double dailySafeSpend;
  final int remainingDays;
  final double unpaidBillsTotal;
  final int paidBillsCount;
  final int totalBillsCount;
  final List<BudgetCategoryBreakdown> categoryBreakdowns;
  final List<BudgetTransaction> monthTransactions;
  final List<double> dailySpendBars;

  bool get isOverBudget => effectiveLimit > 0 && totalSpent > effectiveLimit;
  bool get isNearBudget =>
      effectiveLimit > 0 && !isOverBudget && spentPercent >= 75.0;
}

class BudgetCalculator {
  const BudgetCalculator._();

  static String formatMonthKey(int year, int month) =>
      '$year-${month.toString().padLeft(2, '0')}';

  static double _round2(double v) => (v * 100).round() / 100.0;

  static double computePersonalRoomShare({
    required String monthKey,
    required List<RoomExpense> roomExpenses,
    required List<RoomMember> roomMembers,
    required String selfMemberId,
    required String userName,
  }) {
    final prefix = '$monthKey-';
    final membersByRoom = <String, List<RoomMember>>{};
    for (final m in roomMembers) {
      membersByRoom.putIfAbsent(m.roomId, () => []).add(m);
    }

    final normalizedUser = userName.trim().toLowerCase();
    var total = 0.0;

    for (final expense in roomExpenses) {
      if (!expense.dateKey.startsWith(prefix)) continue;
      if (expense.amount <= 0) continue;

      final splitIds = expense.splitMemberIds;
      final splitCount = splitIds.isEmpty ? 1 : splitIds.length;

      String matchedId = '';
      if (selfMemberId.isNotEmpty) {
        final roomHasId = (membersByRoom[expense.roomId] ?? const []).any(
          (m) => m.memberId == selfMemberId,
        );
        if (roomHasId) matchedId = selfMemberId;
      }

      if (matchedId.isEmpty && normalizedUser.isNotEmpty) {
        for (final m in membersByRoom[expense.roomId] ?? const <RoomMember>[]) {
          if (m.name.trim().toLowerCase() == normalizedUser) {
            matchedId = m.memberId;
            break;
          }
        }
      }

      if (matchedId.isNotEmpty) {
        if (splitIds.contains(matchedId)) {
          total += expense.amount / splitCount;
        }
      } else {
        total += expense.amount / splitCount;
      }
    }

    return _round2(total);
  }

  static MonthlyBudgetSnapshot computeMonthlySnapshot({
    required int year,
    required int month,
    required MonthlyBudgetConfig config,
    required List<BudgetTransaction> allTransactions,
    required List<FixedBillItem> bills,
    double workEarningsGross = 0,
    List<RoomExpense> roomExpenses = const [],
    List<RoomMember> roomMembers = const [],
    String userName = '',
    DateTime? now,
  }) {
    final monthKey = formatMonthKey(year, month);
    final refNow = now ?? DateTime.now();

    final monthTx = <BudgetTransaction>[];
    var manualIncome = 0.0;
    var manualExpense = 0.0;
    final catSpent = <BudgetCategory, double>{};

    final daysInMonth = DateTime(year, month + 1, 0).day;
    final dailyBars = List<double>.filled(daysInMonth, 0.0);

    for (final tx in allTransactions) {
      if (tx.monthKey != monthKey) continue;
      monthTx.add(tx);
      if (tx.type == BudgetTxType.income) {
        manualIncome += tx.amount;
      } else {
        manualExpense += tx.amount;
        catSpent[tx.category] = (catSpent[tx.category] ?? 0) + tx.amount;
        final dt = AppDateUtils.tryParseDayKey(tx.dateKey);
        if (dt != null && dt.year == year && dt.month == month) {
          final idx = (dt.day - 1).clamp(0, daysInMonth - 1);
          dailyBars[idx] += tx.amount;
        }
      }
    }

    monthTx.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });

    final syncedIncome = config.syncSalaryIncome
        ? _round2(math.max(0.0, workEarningsGross))
        : 0.0;
    final syncedRoom = config.syncRoomExpense
        ? computePersonalRoomShare(
            monthKey: monthKey,
            roomExpenses: roomExpenses,
            roomMembers: roomMembers,
            selfMemberId: config.selfMemberId,
            userName: userName,
          )
        : 0.0;

    if (syncedRoom > 0) {
      catSpent[BudgetCategory.rentRoom] =
          (catSpent[BudgetCategory.rentRoom] ?? 0) + syncedRoom;
    }

    final totalIncome = _round2(syncedIncome + manualIncome);
    final totalSpent = _round2(syncedRoom + manualExpense);

    final effectiveLimit = config.monthlyLimit > 0
        ? _round2(config.monthlyLimit)
        : _round2(math.max(0.0, totalIncome - config.savingsTarget));

    final remainingBudget = _round2(effectiveLimit - totalSpent);
    final netBalance = _round2(totalIncome - totalSpent);
    final spentPercent = effectiveLimit > 0
        ? ((totalSpent / effectiveLimit) * 100.0)
        : (totalSpent > 0 ? 100.0 : 0.0);

    final int remainingDays;
    if (refNow.year == year && refNow.month == month) {
      remainingDays = math.max(1, daysInMonth - refNow.day + 1);
    } else if (DateTime(year, month).isAfter(DateTime(refNow.year, refNow.month))) {
      remainingDays = daysInMonth;
    } else {
      remainingDays = 1;
    }

    final dailySafeSpend = remainingBudget > 0
        ? _round2(remainingBudget / remainingDays)
        : 0.0;

    var unpaidBillsTotal = 0.0;
    var paidBillsCount = 0;
    for (final b in bills) {
      if (b.isPaidForMonth(monthKey)) {
        paidBillsCount++;
      } else {
        unpaidBillsTotal += b.amount;
      }
    }

    final allCats = <BudgetCategory>{
      ...catSpent.keys,
      for (final e in config.categoryLimits.entries)
        if (e.value > 0) BudgetCategory.fromName(e.key),
    };

    final breakdowns = [
      for (final cat in allCats)
        BudgetCategoryBreakdown(
          category: cat,
          spent: _round2(catSpent[cat] ?? 0.0),
          limit: _round2(config.categoryLimits[cat.name] ?? 0.0),
          syncedPart: cat == BudgetCategory.rentRoom ? syncedRoom : 0.0,
        ),
    ]..sort((a, b) => b.spent.compareTo(a.spent));

    return MonthlyBudgetSnapshot(
      year: year,
      month: month,
      monthKey: monthKey,
      config: config,
      syncedWorkIncome: syncedIncome,
      manualIncome: _round2(manualIncome),
      totalIncome: totalIncome,
      syncedRoomShare: syncedRoom,
      manualExpense: _round2(manualExpense),
      totalSpent: totalSpent,
      effectiveLimit: effectiveLimit,
      remainingBudget: remainingBudget,
      netBalance: netBalance,
      spentPercent: spentPercent,
      dailySafeSpend: dailySafeSpend,
      remainingDays: remainingDays,
      unpaidBillsTotal: _round2(unpaidBillsTotal),
      paidBillsCount: paidBillsCount,
      totalBillsCount: bills.length,
      categoryBreakdowns: breakdowns,
      monthTransactions: monthTx,
      dailySpendBars: dailyBars,
    );
  }
}

class BudgetController extends ChangeNotifier {
  BudgetController() {
    load();
  }

  static const _uuid = Uuid();

  List<BudgetTransaction> _transactions = [];
  Map<String, MonthlyBudgetConfig> _configs = {};
  List<FixedBillItem> _bills = [];
  List<SavingsGoal> _goals = [];
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  DateTime get selectedMonth => _selectedMonth;
  String get selectedMonthKey =>
      BudgetCalculator.formatMonthKey(_selectedMonth.year, _selectedMonth.month);

  List<BudgetTransaction> get allTransactions =>
      List.unmodifiable(_transactions);
  List<FixedBillItem> get bills => List.unmodifiable(_bills);
  List<SavingsGoal> get goals => List.unmodifiable(_goals);

  void load() {
    if (!LocalStore.isSettingsReady) return;
    _transactions = LocalStore.readBudgetTransactions();
    _configs = LocalStore.readBudgetConfigs();
    _bills = LocalStore.readFixedBills();
    _goals = LocalStore.readSavingsGoals();
    notifyListeners();
  }

  void shiftMonth(int delta) {
    _selectedMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + delta,
    );
    notifyListeners();
  }

  void setSelectedMonth(int year, int month) {
    _selectedMonth = DateTime(year, month);
    notifyListeners();
  }

  MonthlyBudgetConfig configForMonth(String monthKey) {
    final exact = _configs[monthKey];
    if (exact != null) return exact;

    // Inherit latest saved preferences if no per-month override yet.
    if (_configs.isNotEmpty) {
      final sortedKeys = _configs.keys.toList()..sort();
      final template = _configs[sortedKeys.last]!;
      return template.copyWith(monthKey: monthKey);
    }
    return MonthlyBudgetConfig(monthKey: monthKey);
  }

  MonthlyBudgetSnapshot buildSnapshot({
    required AttendanceController attendance,
    required RoomController room,
    required SettingsController settings,
  }) {
    final year = _selectedMonth.year;
    final month = _selectedMonth.month;
    final key = selectedMonthKey;
    final cfg = configForMonth(key);

    final workGross = attendance
        .summarizeMonth(year, month, settings)
        .grossEarnings;

    final allRoomMembers = <RoomMember>[
      for (final g in room.activeRooms) ...room.membersForRoom(g.roomId),
    ];
    final activeExpenses = <RoomExpense>[
      for (final g in room.activeRooms) ...room.expensesForRoom(g.roomId),
    ];

    return BudgetCalculator.computeMonthlySnapshot(
      year: year,
      month: month,
      config: cfg,
      allTransactions: _transactions,
      bills: _bills,
      workEarningsGross: workGross,
      roomExpenses: activeExpenses,
      roomMembers: allRoomMembers,
      userName: settings.userName,
    );
  }

  Future<void> saveConfig(MonthlyBudgetConfig cfg) async {
    _configs[cfg.monthKey] = cfg;
    notifyListeners();
    await LocalStore.writeBudgetConfig(cfg);
  }

  Future<BudgetTransaction?> saveTransaction({
    String? txId,
    required BudgetTxType type,
    required BudgetCategory category,
    required String title,
    required double amount,
    required DateTime date,
    String note = '',
  }) async {
    if (amount <= 0) return null;
    final cleanTitle = title.trim();
    final dateKey = AppDateUtils.dayKey(date);
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final idx = txId == null
        ? -1
        : _transactions.indexWhere((e) => e.txId == txId);

    final item = BudgetTransaction(
      txId: idx >= 0 ? _transactions[idx].txId : _uuid.v4(),
      type: type,
      category: category,
      title: cleanTitle,
      amount: (amount * 100).round() / 100.0,
      dateKey: dateKey,
      note: note.trim(),
      createdAtMs: idx >= 0 ? _transactions[idx].createdAtMs : nowMs,
    );

    if (idx >= 0) {
      _transactions[idx] = item;
    } else {
      _transactions.insert(0, item);
    }
    _sortTransactions();
    notifyListeners();
    await LocalStore.writeBudgetTransaction(item);
    return item;
  }

  Future<void> deleteTransaction(String txId) async {
    _transactions.removeWhere((e) => e.txId == txId);
    // Clean any bill linkage pointing to deleted transaction.
    for (var i = 0; i < _bills.length; i++) {
      final b = _bills[i];
      if (b.paidTxByMonth.values.contains(txId)) {
        final nextMap = Map<String, String>.from(b.paidTxByMonth)
          ..removeWhere((_, v) => v == txId);
        final updated = b.copyWith(paidTxByMonth: nextMap);
        _bills[i] = updated;
        await LocalStore.writeFixedBill(updated);
      }
    }
    notifyListeners();
    await LocalStore.removeBudgetTransaction(txId);
  }

  Future<void> saveBill({
    String? billId,
    required String title,
    required double amount,
    required BudgetCategory category,
    required int dueDay,
  }) async {
    final clean = title.trim();
    if (clean.isEmpty || amount <= 0) return;
    final idx = billId == null
        ? -1
        : _bills.indexWhere((b) => b.billId == billId);
    final bill = FixedBillItem(
      billId: idx >= 0 ? _bills[idx].billId : _uuid.v4(),
      title: clean,
      amount: (amount * 100).round() / 100.0,
      category: category,
      dueDay: dueDay.clamp(1, 31),
      paidTxByMonth: idx >= 0 ? _bills[idx].paidTxByMonth : const {},
      createdAtMs: idx >= 0
          ? _bills[idx].createdAtMs
          : DateTime.now().millisecondsSinceEpoch,
    );
    if (idx >= 0) {
      _bills[idx] = bill;
    } else {
      _bills.add(bill);
    }
    _bills.sort((a, b) => a.dueDay.compareTo(b.dueDay));
    notifyListeners();
    await LocalStore.writeFixedBill(bill);
  }

  Future<void> deleteBill(String billId) async {
    _bills.removeWhere((b) => b.billId == billId);
    notifyListeners();
    await LocalStore.removeFixedBill(billId);
  }

  Future<void> toggleBillPaid(
    FixedBillItem bill, {
    required int year,
    required int month,
  }) async {
    final key = BudgetCalculator.formatMonthKey(year, month);
    final idx = _bills.indexWhere((b) => b.billId == bill.billId);
    if (idx < 0) return;

    final current = _bills[idx];
    final nextMap = Map<String, String>.from(current.paidTxByMonth);

    if (current.isPaidForMonth(key)) {
      final linkedTxId = nextMap.remove(key);
      final updatedBill = current.copyWith(paidTxByMonth: nextMap);
      _bills[idx] = updatedBill;
      if (linkedTxId != null && linkedTxId.isNotEmpty) {
        _transactions.removeWhere((t) => t.txId == linkedTxId);
        await LocalStore.removeBudgetTransaction(linkedTxId);
      }
      await LocalStore.writeFixedBill(updatedBill);
      notifyListeners();
      return;
    }

    final maxDay = DateTime(year, month + 1, 0).day;
    final txDate = DateTime(year, month, current.dueDay.clamp(1, maxDay));
    final tx = BudgetTransaction(
      txId: _uuid.v4(),
      type: BudgetTxType.expense,
      category: current.category,
      title: current.title,
      amount: current.amount,
      dateKey: AppDateUtils.dayKey(txDate),
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    nextMap[key] = tx.txId;
    final updatedBill = current.copyWith(paidTxByMonth: nextMap);
    _transactions.insert(0, tx);
    _sortTransactions();
    _bills[idx] = updatedBill;
    notifyListeners();
    await Future.wait([
      LocalStore.writeBudgetTransaction(tx),
      LocalStore.writeFixedBill(updatedBill),
    ]);
  }

  Future<void> saveGoal({
    String? goalId,
    required String title,
    required double targetAmount,
    double? initialSaved,
    int colorValue = 0xFF16A34A,
  }) async {
    final clean = title.trim();
    if (clean.isEmpty || targetAmount <= 0) return;
    final idx = goalId == null
        ? -1
        : _goals.indexWhere((g) => g.goalId == goalId);
    final goal = SavingsGoal(
      goalId: idx >= 0 ? _goals[idx].goalId : _uuid.v4(),
      title: clean,
      targetAmount: (targetAmount * 100).round() / 100.0,
      savedAmount: idx >= 0
          ? (initialSaved ?? _goals[idx].savedAmount)
          : (initialSaved ?? 0.0),
      colorValue: colorValue,
      createdAtMs: idx >= 0
          ? _goals[idx].createdAtMs
          : DateTime.now().millisecondsSinceEpoch,
    );
    if (idx >= 0) {
      _goals[idx] = goal;
    } else {
      _goals.add(goal);
    }
    notifyListeners();
    await LocalStore.writeSavingsGoal(goal);
  }

  Future<void> depositToGoal(
    SavingsGoal goal,
    double delta, {
    bool recordAsExpense = false,
  }) async {
    if (delta == 0) return;
    final idx = _goals.indexWhere((g) => g.goalId == goal.goalId);
    if (idx < 0) return;
    final nextSaved = math.max(0.0, _goals[idx].savedAmount + delta);
    final updated = _goals[idx].copyWith(
      savedAmount: (nextSaved * 100).round() / 100.0,
    );
    _goals[idx] = updated;
    notifyListeners();
    await LocalStore.writeSavingsGoal(updated);

    if (recordAsExpense && delta > 0) {
      final now = DateTime.now();
      final txDate =
          now.year == _selectedMonth.year && now.month == _selectedMonth.month
          ? now
          : DateTime(_selectedMonth.year, _selectedMonth.month, 1);
      await saveTransaction(
        type: BudgetTxType.expense,
        category: BudgetCategory.savings,
        title: updated.title,
        amount: delta,
        date: txDate,
      );
    }
  }

  Future<void> deleteGoal(String goalId) async {
    _goals.removeWhere((g) => g.goalId == goalId);
    notifyListeners();
    await LocalStore.removeSavingsGoal(goalId);
  }

  String formatWhatsAppSummary({
    required MonthlyBudgetSnapshot snap,
    required String monthLabel,
    required bool hindi,
    required String Function(BudgetCategory) catName,
  }) {
    final buf = StringBuffer();
    buf.writeln(
      AppStrings.current.t('💰 *पर्सनल बजट ($monthLabel)*', '💰 *Personal Budget ($monthLabel)*', '💰 *Personal Budget ({0})*', [monthLabel]),
    );
    buf.writeln('');
    buf.writeln(
      '${AppStrings.current.t('कुल कमाई', 'Income')}: ${AppFormatters.formatInr(snap.totalIncome)}',
    );
    buf.writeln(
      '${AppStrings.current.t('कुल खर्च', 'Spent')}: ${AppFormatters.formatInr(snap.totalSpent)}'
      '${snap.effectiveLimit > 0 ? ' / ${AppFormatters.formatInr(snap.effectiveLimit)}' : ''}',
    );
    buf.writeln(
      '${AppStrings.current.t('नेट बचत', 'Net Balance')}: ${AppFormatters.formatInr(snap.netBalance)}',
    );
    if (snap.categoryBreakdowns.isNotEmpty) {
      buf.writeln('');
      for (final b in snap.categoryBreakdowns.take(5)) {
        if (b.spent <= 0) continue;
        buf.writeln(
          '• ${catName(b.category)}: ${AppFormatters.formatInr(b.spent)}',
        );
      }
    }
    buf.writeln('');
    buf.write(AppShareService.textShareFooter(hindi: hindi));
    return buf.toString();
  }

  void _sortTransactions() {
    _transactions.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });
  }
}
