enum UdhaarType {
  given, // Maine diye (to get back)
  received; // Mujhe mile / maine liye

  static UdhaarType fromName(String? raw) =>
      raw == 'received' ? UdhaarType.received : UdhaarType.given;
}

class UdhaarEntry {
  const UdhaarEntry({
    required this.entryId,
    required this.personName,
    this.personPhone = '',
    required this.amount,
    required this.type,
    required this.dateKey,
    this.note = '',
    this.createdAtMs = 0,
  });

  final String entryId;
  final String personName;
  final String personPhone;
  final double amount;
  final UdhaarType type;
  final String dateKey;
  final String note;
  final int createdAtMs;

  UdhaarEntry copyWith({
    String? entryId,
    String? personName,
    String? personPhone,
    double? amount,
    UdhaarType? type,
    String? dateKey,
    String? note,
    int? createdAtMs,
  }) => UdhaarEntry(
    entryId: entryId ?? this.entryId,
    personName: personName ?? this.personName,
    personPhone: personPhone ?? this.personPhone,
    amount: amount ?? this.amount,
    type: type ?? this.type,
    dateKey: dateKey ?? this.dateKey,
    note: note ?? this.note,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );

  Map<String, dynamic> toMap() => {
    'entryId': entryId,
    'personName': personName,
    'personPhone': personPhone,
    'amount': amount,
    'type': type.name,
    'dateKey': dateKey,
    'note': note,
    'createdAt': createdAtMs,
  };

  static UdhaarEntry fromMap(Map<String, dynamic> map) => UdhaarEntry(
    entryId: (map['entryId'] as String?) ?? '',
    personName: (map['personName'] as String?) ?? '',
    personPhone: (map['personPhone'] as String?) ?? '',
    amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
    type: UdhaarType.fromName(map['type'] as String?),
    dateKey: (map['dateKey'] as String?) ?? '',
    note: (map['note'] as String?) ?? '',
    createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
  );
}
