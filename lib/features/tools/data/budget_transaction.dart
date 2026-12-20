enum BudgetTxType {
  expense,
  income;

  static BudgetTxType fromName(String? raw) =>
      raw == 'income' ? BudgetTxType.income : BudgetTxType.expense;
}

enum BudgetCategory {
  foodRation,
  rentRoom,
  transport,
  billsRecharge,
  health,
  familyHome,
  shopping,
  savings,
  salary,
  extraIncome,
  other;

  static BudgetCategory fromName(String? raw) {
    for (final val in values) {
      if (val.name == raw) return val;
    }
    return BudgetCategory.other;
  }

  static List<BudgetCategory> forType(BudgetTxType type) =>
      type == BudgetTxType.income
      ? const [
          BudgetCategory.salary,
          BudgetCategory.extraIncome,
          BudgetCategory.familyHome,
          BudgetCategory.other,
        ]
      : const [
          BudgetCategory.foodRation,
          BudgetCategory.rentRoom,
          BudgetCategory.transport,
          BudgetCategory.billsRecharge,
          BudgetCategory.health,
          BudgetCategory.familyHome,
          BudgetCategory.shopping,
          BudgetCategory.savings,
          BudgetCategory.other,
        ];
}

class BudgetTransaction {
  const BudgetTransaction({
    required this.txId,
    required this.type,
    required this.category,
    required this.title,
    required this.amount,
    required this.dateKey,
    this.note = '',
    this.createdAtMs = 0,
  });

  final String txId;
  final BudgetTxType type;
  final BudgetCategory category;
  final String title;
  final double amount;
  final String dateKey;
  final String note;
  final int createdAtMs;

  String get monthKey => dateKey.length >= 7 ? dateKey.substring(0, 7) : '';

  BudgetTransaction copyWith({
    String? txId,
    BudgetTxType? type,
    BudgetCategory? category,
    String? title,
    double? amount,
    String? dateKey,
    String? note,
    int? createdAtMs,
  }) => BudgetTransaction(
    txId: txId ?? this.txId,
    type: type ?? this.type,
    category: category ?? this.category,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    dateKey: dateKey ?? this.dateKey,
    note: note ?? this.note,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );

  Map<String, dynamic> toMap() => {
    'txId': txId,
    'type': type.name,
    'category': category.name,
    'title': title,
    'amount': amount,
    'dateKey': dateKey,
    'note': note,
    'createdAt': createdAtMs,
  };

  static BudgetTransaction fromMap(Map<String, dynamic> map) =>
      BudgetTransaction(
        txId: (map['txId'] as String?) ?? '',
        type: BudgetTxType.fromName(map['type'] as String?),
        category: BudgetCategory.fromName(map['category'] as String?),
        title: (map['title'] as String?) ?? '',
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        dateKey: (map['dateKey'] as String?) ?? '',
        note: (map['note'] as String?) ?? '',
        createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
      );
}
