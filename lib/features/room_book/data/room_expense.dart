enum ExpenseCategory {
  ration,
  vegetables,
  gas,
  electricity,
  rent,
  milk,
  water,
  other;

  static ExpenseCategory fromName(String? raw) => switch (raw) {
    'ration' => ExpenseCategory.ration,
    'vegetables' => ExpenseCategory.vegetables,
    'gas' => ExpenseCategory.gas,
    'electricity' => ExpenseCategory.electricity,
    'rent' => ExpenseCategory.rent,
    'milk' => ExpenseCategory.milk,
    'water' => ExpenseCategory.water,
    _ => ExpenseCategory.other,
  };
}

class RoomExpense {
  const RoomExpense({
    required this.expenseId,
    required this.roomId,
    required this.dateKey,
    required this.itemName,
    required this.category,
    required this.amount,
    required this.paidById,
    required this.splitMemberIds,
    this.billPhotoPath = '',
    this.isSettled = false,
    this.createdAtMs = 0,
  });

  final String expenseId;
  final String roomId;
  final String dateKey;
  final String itemName;
  final ExpenseCategory category;
  final double amount;
  final String paidById;
  final List<String> splitMemberIds;
  final String billPhotoPath;
  final bool isSettled;
  final int createdAtMs;

  RoomExpense copyWith({
    String? expenseId,
    String? roomId,
    String? dateKey,
    String? itemName,
    ExpenseCategory? category,
    double? amount,
    String? paidById,
    List<String>? splitMemberIds,
    String? billPhotoPath,
    bool? isSettled,
    int? createdAtMs,
  }) => RoomExpense(
    expenseId: expenseId ?? this.expenseId,
    roomId: roomId ?? this.roomId,
    dateKey: dateKey ?? this.dateKey,
    itemName: itemName ?? this.itemName,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    paidById: paidById ?? this.paidById,
    splitMemberIds: splitMemberIds ?? this.splitMemberIds,
    billPhotoPath: billPhotoPath ?? this.billPhotoPath,
    isSettled: isSettled ?? this.isSettled,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );

  Map<String, dynamic> toMap() => {
    'expenseId': expenseId,
    'roomId': roomId,
    'dateKey': dateKey,
    'itemName': itemName,
    'category': category.name,
    'amount': amount,
    'paidById': paidById,
    'splitMemberIds': List<String>.from(splitMemberIds),
    'billPhotoPath': billPhotoPath,
    'isSettled': isSettled,
    'createdAt': createdAtMs,
  };

  static RoomExpense fromMap(Map<String, dynamic> map) => RoomExpense(
    expenseId: (map['expenseId'] as String?) ?? '',
    roomId: (map['roomId'] as String?) ?? '',
    dateKey: (map['dateKey'] as String?) ?? '',
    itemName: (map['itemName'] as String?) ?? '',
    category: ExpenseCategory.fromName(map['category'] as String?),
    amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
    paidById: (map['paidById'] as String?) ?? '',
    splitMemberIds:
        (map['splitMemberIds'] as List?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const [],
    billPhotoPath: (map['billPhotoPath'] as String?) ?? '',
    isSettled: (map['isSettled'] as bool?) ?? false,
    createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
  );
}
