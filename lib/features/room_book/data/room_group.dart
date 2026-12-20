class RoomGroup {
  const RoomGroup({
    required this.roomId,
    required this.roomName,
    required this.roomCode,
    required this.createdAtMs,
    this.isArchived = false,
    this.archivedAtMs = 0,
    this.cycleLabel = '',
    this.deletedExpenseIds = const [],
    this.deletedSettlementIds = const [],
    this.deletedMemberIds = const [],
  });

  final String roomId;
  final String roomName;
  final String roomCode;
  final int createdAtMs;
  final bool isArchived;
  final int archivedAtMs;
  final String cycleLabel;
  final List<String> deletedExpenseIds;
  final List<String> deletedSettlementIds;
  final List<String> deletedMemberIds;

  RoomGroup copyWith({
    String? roomId,
    String? roomName,
    String? roomCode,
    int? createdAtMs,
    bool? isArchived,
    int? archivedAtMs,
    String? cycleLabel,
    List<String>? deletedExpenseIds,
    List<String>? deletedSettlementIds,
    List<String>? deletedMemberIds,
  }) => RoomGroup(
    roomId: roomId ?? this.roomId,
    roomName: roomName ?? this.roomName,
    roomCode: roomCode ?? this.roomCode,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    isArchived: isArchived ?? this.isArchived,
    archivedAtMs: archivedAtMs ?? this.archivedAtMs,
    cycleLabel: cycleLabel ?? this.cycleLabel,
    deletedExpenseIds: deletedExpenseIds ?? this.deletedExpenseIds,
    deletedSettlementIds: deletedSettlementIds ?? this.deletedSettlementIds,
    deletedMemberIds: deletedMemberIds ?? this.deletedMemberIds,
  );

  Map<String, dynamic> toMap() => {
    'roomId': roomId,
    'roomName': roomName,
    'roomCode': roomCode,
    'createdAt': createdAtMs,
    'isArchived': isArchived,
    'archivedAt': archivedAtMs,
    'cycleLabel': cycleLabel,
    'deletedExpenseIds': List<String>.from(deletedExpenseIds),
    'deletedSettlementIds': List<String>.from(deletedSettlementIds),
    'deletedMemberIds': List<String>.from(deletedMemberIds),
  };

  static RoomGroup fromMap(Map<String, dynamic> map) => RoomGroup(
    roomId: (map['roomId'] as String?) ?? '',
    roomName: (map['roomName'] as String?) ?? '',
    roomCode: (map['roomCode'] as String?) ?? '',
    createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
    isArchived: (map['isArchived'] as bool?) ?? false,
    archivedAtMs: (map['archivedAt'] as num?)?.toInt() ?? 0,
    cycleLabel: (map['cycleLabel'] as String?) ?? '',
    deletedExpenseIds:
        (map['deletedExpenseIds'] as List?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const [],
    deletedSettlementIds:
        (map['deletedSettlementIds'] as List?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const [],
    deletedMemberIds:
        (map['deletedMemberIds'] as List?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const [],
  );
}
