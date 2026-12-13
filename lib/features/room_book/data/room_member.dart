class RoomMember {
  const RoomMember({
    required this.memberId,
    required this.roomId,
    required this.name,
    this.phone = '',
    this.isActive = true,
  });

  final String memberId;
  final String roomId;
  final String name;
  final String phone;
  final bool isActive;

  RoomMember copyWith({
    String? memberId,
    String? roomId,
    String? name,
    String? phone,
    bool? isActive,
  }) => RoomMember(
    memberId: memberId ?? this.memberId,
    roomId: roomId ?? this.roomId,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    isActive: isActive ?? this.isActive,
  );

  Map<String, dynamic> toMap() => {
    'memberId': memberId,
    'roomId': roomId,
    'name': name,
    'phone': phone,
    'isActive': isActive,
  };

  static RoomMember fromMap(Map<String, dynamic> map) => RoomMember(
    memberId: (map['memberId'] as String?) ?? '',
    roomId: (map['roomId'] as String?) ?? '',
    name: (map['name'] as String?) ?? '',
    phone: (map['phone'] as String?) ?? '',
    isActive: (map['isActive'] as bool?) ?? true,
  );
}
