enum AttendanceStatus {
  present('P'),
  halfDay('HD'),
  absent('A');

  const AttendanceStatus(this.shortCode);

  final String shortCode;

  double get dayWeight => switch (this) {
    AttendanceStatus.present => 1.0,
    AttendanceStatus.halfDay => 0.5,
    AttendanceStatus.absent => 0.0,
  };

  static AttendanceStatus fromName(String? raw) => switch (raw) {
    'present' || 'P' => AttendanceStatus.present,
    'halfDay' || 'HD' => AttendanceStatus.halfDay,
    'absent' || 'A' => AttendanceStatus.absent,
    _ => AttendanceStatus.present,
  };
}

enum WageType {
  daily,
  monthly;

  static WageType fromName(String? raw) =>
      raw == 'monthly' ? WageType.monthly : WageType.daily;
}

enum MonthlyBasis {
  calendarDays,
  fixed26,
  fixed30;

  static MonthlyBasis fromName(String? raw) => switch (raw) {
    'fixed26' => MonthlyBasis.fixed26,
    'fixed30' => MonthlyBasis.fixed30,
    _ => MonthlyBasis.calendarDays,
  };
}

class AttendanceEntry {
  const AttendanceEntry({
    required this.dateKey,
    required this.status,
    this.otHours = 0,
    this.advanceAmount = 0,
    this.note = '',
    this.photoPaths = const [],
    this.dailyRateSnapshot = 0,
    this.otRateSnapshot = 0,
    this.wageTypeSnapshot = WageType.daily,
    this.updatedAtMs = 0,
  });

  final String dateKey;
  final AttendanceStatus status;
  final double otHours;
  final double advanceAmount;
  final String note;
  final List<String> photoPaths;
  final double dailyRateSnapshot;
  final double otRateSnapshot;
  final WageType wageTypeSnapshot;
  final int updatedAtMs;

  bool get hasProofOrExtra =>
      otHours > 0 ||
      advanceAmount > 0 ||
      photoPaths.isNotEmpty ||
      note.trim().isNotEmpty;

  AttendanceEntry copyWith({
    String? dateKey,
    AttendanceStatus? status,
    double? otHours,
    double? advanceAmount,
    String? note,
    List<String>? photoPaths,
    double? dailyRateSnapshot,
    double? otRateSnapshot,
    WageType? wageTypeSnapshot,
    int? updatedAtMs,
  }) => AttendanceEntry(
    dateKey: dateKey ?? this.dateKey,
    status: status ?? this.status,
    otHours: otHours ?? this.otHours,
    advanceAmount: advanceAmount ?? this.advanceAmount,
    note: note ?? this.note,
    photoPaths: photoPaths ?? this.photoPaths,
    dailyRateSnapshot: dailyRateSnapshot ?? this.dailyRateSnapshot,
    otRateSnapshot: otRateSnapshot ?? this.otRateSnapshot,
    wageTypeSnapshot: wageTypeSnapshot ?? this.wageTypeSnapshot,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );

  Map<String, dynamic> toMap() => {
    'dateKey': dateKey,
    'status': status.name,
    'otHours': otHours,
    'advanceAmount': advanceAmount,
    'note': note,
    'photoPaths': List<String>.from(photoPaths),
    'dailyRateSnapshot': dailyRateSnapshot,
    'otRateSnapshot': otRateSnapshot,
    'wageTypeSnapshot': wageTypeSnapshot.name,
    'updatedAt': updatedAtMs,
  };

  static AttendanceEntry fromMap(Map<String, dynamic> map) => AttendanceEntry(
    dateKey: (map['dateKey'] as String?) ?? '',
    status: AttendanceStatus.fromName(map['status'] as String?),
    otHours: (map['otHours'] as num?)?.toDouble() ?? 0.0,
    advanceAmount: (map['advanceAmount'] as num?)?.toDouble() ?? 0.0,
    note: (map['note'] as String?) ?? '',
    photoPaths:
        (map['photoPaths'] as List?)
            ?.map((e) => e.toString())
            .where((e) => e.isNotEmpty)
            .toList() ??
        const [],
    dailyRateSnapshot: (map['dailyRateSnapshot'] as num?)?.toDouble() ?? 0.0,
    otRateSnapshot: (map['otRateSnapshot'] as num?)?.toDouble() ?? 0.0,
    wageTypeSnapshot: WageType.fromName(map['wageTypeSnapshot'] as String?),
    updatedAtMs: (map['updatedAt'] as num?)?.toInt() ?? 0,
  );
}
