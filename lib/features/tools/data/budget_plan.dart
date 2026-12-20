import 'package:lebar_book/features/tools/data/budget_transaction.dart';

class MonthlyBudgetConfig {
  const MonthlyBudgetConfig({
    required this.monthKey,
    this.monthlyLimit = 0,
    this.savingsTarget = 0,
    this.syncSalaryIncome = true,
    this.syncRoomExpense = true,
    this.selfMemberId = '',
    this.categoryLimits = const {},
  });

  final String monthKey;
  final double monthlyLimit;
  final double savingsTarget;
  final bool syncSalaryIncome;
  final bool syncRoomExpense;
  final String selfMemberId;
  final Map<String, double> categoryLimits;

  MonthlyBudgetConfig copyWith({
    String? monthKey,
    double? monthlyLimit,
    double? savingsTarget,
    bool? syncSalaryIncome,
    bool? syncRoomExpense,
    String? selfMemberId,
    Map<String, double>? categoryLimits,
  }) => MonthlyBudgetConfig(
    monthKey: monthKey ?? this.monthKey,
    monthlyLimit: monthlyLimit ?? this.monthlyLimit,
    savingsTarget: savingsTarget ?? this.savingsTarget,
    syncSalaryIncome: syncSalaryIncome ?? this.syncSalaryIncome,
    syncRoomExpense: syncRoomExpense ?? this.syncRoomExpense,
    selfMemberId: selfMemberId ?? this.selfMemberId,
    categoryLimits: categoryLimits ?? this.categoryLimits,
  );

  Map<String, dynamic> toMap() => {
    'monthKey': monthKey,
    'monthlyLimit': monthlyLimit,
    'savingsTarget': savingsTarget,
    'syncSalaryIncome': syncSalaryIncome,
    'syncRoomExpense': syncRoomExpense,
    'selfMemberId': selfMemberId,
    'categoryLimits': Map<String, double>.from(categoryLimits),
  };

  static MonthlyBudgetConfig fromMap(Map<String, dynamic> map) {
    final rawCats = map['categoryLimits'];
    final parsedCats = <String, double>{};
    if (rawCats is Map) {
      for (final entry in rawCats.entries) {
        final v = (entry.value as num?)?.toDouble() ?? 0.0;
        if (entry.key is String && v > 0) {
          parsedCats[entry.key as String] = v;
        }
      }
    }
    return MonthlyBudgetConfig(
      monthKey: (map['monthKey'] as String?) ?? '',
      monthlyLimit: (map['monthlyLimit'] as num?)?.toDouble() ?? 0.0,
      savingsTarget: (map['savingsTarget'] as num?)?.toDouble() ?? 0.0,
      syncSalaryIncome: (map['syncSalaryIncome'] as bool?) ?? true,
      syncRoomExpense: (map['syncRoomExpense'] as bool?) ?? true,
      selfMemberId: (map['selfMemberId'] as String?) ?? '',
      categoryLimits: parsedCats,
    );
  }
}

class FixedBillItem {
  const FixedBillItem({
    required this.billId,
    required this.title,
    required this.amount,
    this.category = BudgetCategory.billsRecharge,
    this.dueDay = 5,
    this.paidTxByMonth = const {},
    this.createdAtMs = 0,
  });

  final String billId;
  final String title;
  final double amount;
  final BudgetCategory category;
  final int dueDay;
  final Map<String, String> paidTxByMonth;
  final int createdAtMs;

  bool isPaidForMonth(String monthKey) => paidTxByMonth.containsKey(monthKey);

  String? txIdForMonth(String monthKey) => paidTxByMonth[monthKey];

  FixedBillItem copyWith({
    String? billId,
    String? title,
    double? amount,
    BudgetCategory? category,
    int? dueDay,
    Map<String, String>? paidTxByMonth,
    int? createdAtMs,
  }) => FixedBillItem(
    billId: billId ?? this.billId,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    dueDay: dueDay ?? this.dueDay,
    paidTxByMonth: paidTxByMonth ?? this.paidTxByMonth,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );

  Map<String, dynamic> toMap() => {
    'billId': billId,
    'title': title,
    'amount': amount,
    'category': category.name,
    'dueDay': dueDay,
    'paidTxByMonth': Map<String, String>.from(paidTxByMonth),
    'createdAt': createdAtMs,
  };

  static FixedBillItem fromMap(Map<String, dynamic> map) {
    final rawPaid = map['paidTxByMonth'];
    final parsedPaid = <String, String>{};
    if (rawPaid is Map) {
      for (final entry in rawPaid.entries) {
        if (entry.key is String && entry.value is String) {
          parsedPaid[entry.key as String] = entry.value as String;
        }
      }
    }
    return FixedBillItem(
      billId: (map['billId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      category: BudgetCategory.fromName(map['category'] as String?),
      dueDay: ((map['dueDay'] as num?)?.toInt() ?? 5).clamp(1, 31),
      paidTxByMonth: parsedPaid,
      createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

class SavingsGoal {
  const SavingsGoal({
    required this.goalId,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0,
    this.colorValue = 0xFF16A34A,
    this.createdAtMs = 0,
  });

  final String goalId;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final int colorValue;
  final int createdAtMs;

  double get progress =>
      targetAmount <= 0 ? 0.0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  double get remaining =>
      ((targetAmount - savedAmount) * 100).round() / 100.0;

  SavingsGoal copyWith({
    String? goalId,
    String? title,
    double? targetAmount,
    double? savedAmount,
    int? colorValue,
    int? createdAtMs,
  }) => SavingsGoal(
    goalId: goalId ?? this.goalId,
    title: title ?? this.title,
    targetAmount: targetAmount ?? this.targetAmount,
    savedAmount: savedAmount ?? this.savedAmount,
    colorValue: colorValue ?? this.colorValue,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );

  Map<String, dynamic> toMap() => {
    'goalId': goalId,
    'title': title,
    'targetAmount': targetAmount,
    'savedAmount': savedAmount,
    'colorValue': colorValue,
    'createdAt': createdAtMs,
  };

  static SavingsGoal fromMap(Map<String, dynamic> map) => SavingsGoal(
    goalId: (map['goalId'] as String?) ?? '',
    title: (map['title'] as String?) ?? '',
    targetAmount: (map['targetAmount'] as num?)?.toDouble() ?? 0.0,
    savedAmount: (map['savedAmount'] as num?)?.toDouble() ?? 0.0,
    colorValue: (map['colorValue'] as num?)?.toInt() ?? 0xFF16A34A,
    createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
  );
}
