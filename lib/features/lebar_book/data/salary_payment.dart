/// A salary amount actually handed over by the employer (Self ledger) or by
/// the contractor to a worker (Contractor ledger).
///
/// [monthKey] (`yyyy-MM`) is the *work month* the money is settling, which can
/// differ from [dateKey] (the day the cash was received). e.g. March salary
/// paid on 5 April → monthKey `2026-03`, dateKey `2026-04-05`.
class SalaryPayment {
  const SalaryPayment({
    required this.paymentId,
    this.workerId = '',
    required this.monthKey,
    required this.dateKey,
    required this.amount,
    this.note = '',
    this.createdAtMs = 0,
  });

  final String paymentId;

  /// '' = Self ledger, otherwise the contractor worker's id.
  final String workerId;
  final String monthKey;
  final String dateKey;
  final double amount;
  final String note;
  final int createdAtMs;

  SalaryPayment copyWith({
    String? paymentId,
    String? workerId,
    String? monthKey,
    String? dateKey,
    double? amount,
    String? note,
    int? createdAtMs,
  }) => SalaryPayment(
    paymentId: paymentId ?? this.paymentId,
    workerId: workerId ?? this.workerId,
    monthKey: monthKey ?? this.monthKey,
    dateKey: dateKey ?? this.dateKey,
    amount: amount ?? this.amount,
    note: note ?? this.note,
    createdAtMs: createdAtMs ?? this.createdAtMs,
  );

  Map<String, dynamic> toMap() => {
    'paymentId': paymentId,
    'workerId': workerId,
    'monthKey': monthKey,
    'dateKey': dateKey,
    'amount': amount,
    'note': note,
    'createdAt': createdAtMs,
  };

  static SalaryPayment fromMap(Map<String, dynamic> map) {
    final dateKey = (map['dateKey'] as String?) ?? '';
    final rawMonth = (map['monthKey'] as String?) ?? '';
    return SalaryPayment(
      paymentId: (map['paymentId'] as String?) ?? '',
      workerId: (map['workerId'] as String?) ?? '',
      monthKey: rawMonth.isNotEmpty
          ? rawMonth
          : (dateKey.length >= 7 ? dateKey.substring(0, 7) : ''),
      dateKey: dateKey,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      note: (map['note'] as String?) ?? '',
      createdAtMs: (map['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}
