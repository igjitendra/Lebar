enum ChecklistCategory {
  ration,
  vegetables,
  siteTools,
  other;

  static ChecklistCategory fromName(String? raw) => switch (raw) {
    'ration' => ChecklistCategory.ration,
    'vegetables' => ChecklistCategory.vegetables,
    'siteTools' => ChecklistCategory.siteTools,
    _ => ChecklistCategory.other,
  };
}

class ChecklistItem {
  const ChecklistItem({
    required this.itemId,
    required this.title,
    this.quantity = '',
    this.estimatedCost = 0,
    this.category = ChecklistCategory.ration,
    this.isDone = false,
    this.createdAtMs = 0,
  });

  final String itemId;
  final String title;
  final String quantity;
  final double estimatedCost;
  final ChecklistCategory category;
  final bool isDone;
  final int createdAtMs;

  ChecklistItem copyWith({
    String? itemId,
    String? title,
    String? quantity,
    double? estimatedCost,
    ChecklistCategory? category,
    bool? isDone,
    int? createdAtMs,
  }) => ChecklistItem(
    itemId: itemId ?? this.itemId,
    title: title ?? this.title,
    quantity: quantity ?? this.quantity,
    estimatedCost: estimatedCost ?? this.estimatedCost,
    category: category ?? this.category,
    isDone: isDone ?? this.isDone,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );

  Map<String, dynamic> toMap() => {
    'itemId': itemId,
    'title': title,
    'quantity': quantity,
    'estimatedCost': estimatedCost,
    'category': category.name,
    'isDone': isDone,
    'createdAt': createdAtMs,
  };

  static ChecklistItem fromMap(Map<String, dynamic> map) => ChecklistItem(
    itemId: (map['itemId'] as String?) ?? '',
    title: (map['title'] as String?) ?? '',
    quantity: (map['quantity'] as String?) ?? '',
    estimatedCost: (map['estimatedCost'] as num?)?.toDouble() ?? 0.0,
    category: ChecklistCategory.fromName(map['category'] as String?),
    isDone: (map['isDone'] as bool?) ?? false,
    createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
  );
}
