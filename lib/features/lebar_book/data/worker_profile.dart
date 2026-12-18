import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';

class WorkerProfile {
  const WorkerProfile({
    required this.workerId,
    required this.name,
    this.role = '',
    this.phone = '',
    this.wageType = WageType.daily,
    this.baseRate = 600,
    this.otRatePerHour = 100,
    this.monthlyBasis = MonthlyBasis.fixed26,
    this.otRateMode = OtRateMode.fixedHourly,
    this.shiftHours = 8.0,
    this.sundayPaidOff = false,
    this.createdAtMs = 0,
  });

  final String workerId;
  final String name;
  final String role;
  final String phone;
  final WageType wageType;
  final double baseRate;
  final double otRatePerHour;
  final MonthlyBasis monthlyBasis;
  final OtRateMode otRateMode;
  final double shiftHours;
  final bool sundayPaidOff;
  final int createdAtMs;

  WorkerProfile copyWith({
    String? workerId,
    String? name,
    String? role,
    String? phone,
    WageType? wageType,
    double? baseRate,
    double? otRatePerHour,
    MonthlyBasis? monthlyBasis,
    OtRateMode? otRateMode,
    double? shiftHours,
    bool? sundayPaidOff,
    int? createdAtMs,
  }) => WorkerProfile(
    workerId: workerId ?? this.workerId,
    name: name ?? this.name,
    role: role ?? this.role,
    phone: phone ?? this.phone,
    wageType: wageType ?? this.wageType,
    baseRate: baseRate ?? this.baseRate,
    otRatePerHour: otRatePerHour ?? this.otRatePerHour,
    monthlyBasis: monthlyBasis ?? this.monthlyBasis,
    otRateMode: otRateMode ?? this.otRateMode,
    shiftHours: shiftHours ?? this.shiftHours,
    sundayPaidOff: sundayPaidOff ?? this.sundayPaidOff,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );

  Map<String, dynamic> toMap() => {
    'workerId': workerId,
    'name': name,
    'role': role,
    'phone': phone,
    'wageType': wageType.name,
    'baseRate': baseRate,
    'otRatePerHour': otRatePerHour,
    'monthlyBasis': monthlyBasis.name,
    'otRateMode': otRateMode.name,
    'shiftHours': shiftHours,
    'sundayPaidOff': sundayPaidOff,
    'createdAtMs': createdAtMs,
  };

  static WorkerProfile fromMap(Map<String, dynamic> map) => WorkerProfile(
    workerId: (map['workerId'] as String?) ?? '',
    name: (map['name'] as String?) ?? '',
    role: (map['role'] as String?) ?? '',
    phone: (map['phone'] as String?) ?? '',
    wageType: WageType.fromName(map['wageType'] as String?),
    baseRate: (map['baseRate'] as num?)?.toDouble() ?? 600.0,
    otRatePerHour: (map['otRatePerHour'] as num?)?.toDouble() ?? 100.0,
    monthlyBasis: MonthlyBasis.fromName(map['monthlyBasis'] as String?),
    otRateMode: OtRateMode.fromName(map['otRateMode'] as String?),
    shiftHours: (map['shiftHours'] as num?)?.toDouble() ?? 8.0,
    sundayPaidOff: map['sundayPaidOff'] == true,
    createdAtMs: (map['createdAtMs'] as num?)?.toInt() ?? 0,
  );
}
