class RoomSettlementRecord {
  const RoomSettlementRecord({
    required this.settlementId,
    required this.roomId,
    required this.fromMemberId,
    required this.toMemberId,
    required this.amount,
    required this.dateKey,
    this.note = '',
    this.createdAtMs = 0,
  });

  final String settlementId;
  final String roomId;
  final String fromMemberId;
  final String toMemberId;
  final double amount;
  final String dateKey;
  final String note;
  final int createdAtMs;

  Map<String, dynamic> toMap() => {
    'settlementId': settlementId,
    'roomId': roomId,
    'fromMemberId': fromMemberId,
    'toMemberId': toMemberId,
    'amount': amount,
    'dateKey': dateKey,
    'note': note,
    'createdAt': createdAtMs,
  };

  static RoomSettlementRecord fromMap(Map<String, dynamic> map) =>
      RoomSettlementRecord(
        settlementId: (map['settlementId'] as String?) ?? '',
        roomId: (map['roomId'] as String?) ?? '',
        fromMemberId: (map['fromMemberId'] as String?) ?? '',
        toMemberId: (map['toMemberId'] as String?) ?? '',
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        dateKey: (map['dateKey'] as String?) ?? '',
        note: (map['note'] as String?) ?? '',
        createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
      );
}
