class RoomGroup {
  const RoomGroup({
    required this.roomId,
    required this.roomName,
    required this.roomCode,
    required this.createdAtMs,
    this.isArchived = false,
    this.archivedAtMs = 0,
    this.cycleLabel = '',
  });

  final String roomId;
  final String roomName;
  final String roomCode;
  final int createdAtMs;
  final bool isArchived;
  final int archivedAtMs;
  final String cycleLabel;

  RoomGroup copyWith({
    String? roomId,
    String? roomName,
    String? roomCode,
    int? createdAtMs,
    bool? isArchived,
    int? archivedAtMs,
    String? cycleLabel,
  }) => RoomGroup(
    roomId: roomId ?? this.roomId,
    roomName: roomName ?? this.roomName,
    roomCode: roomCode ?? this.roomCode,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    isArchived: isArchived ?? this.isArchived,
    archivedAtMs: archivedAtMs ?? this.archivedAtMs,
    cycleLabel: cycleLabel ?? this.cycleLabel,
  );

  Map<String, dynamic> toMap() => {
    'roomId': roomId,
    'roomName': roomName,
    'roomCode': roomCode,
    'createdAt': createdAtMs,
    'isArchived': isArchived,
    'archivedAt': archivedAtMs,
    'cycleLabel': cycleLabel,
  };

  static RoomGroup fromMap(Map<String, dynamic> map) => RoomGroup(
    roomId: (map['roomId'] as String?) ?? '',
    roomName: (map['roomName'] as String?) ?? '',
    roomCode: (map['roomCode'] as String?) ?? '',
    createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
    isArchived: (map['isArchived'] as bool?) ?? false,
    archivedAtMs: (map['archivedAt'] as num?)?.toInt() ?? 0,
    cycleLabel: (map['cycleLabel'] as String?) ?? '',
  );
}
