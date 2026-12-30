import 'package:lebar_book/features/lebar_book/data/salary_payment.dart';

/// Month-wise "कितना मिला / कितना बाकी" statement for one ledger.
class SalaryLedgerMonth {
  const SalaryLedgerMonth({
    required this.year,
    required this.month,
    required this.openingBalance,
    required this.monthNetPayable,
    required this.monthPaid,
    required this.payments,
  });

  final int year;
  final int month;

  /// Unpaid amount carried forward from earlier months (negative = overpaid).
  final double openingBalance;

  /// Earnings of this month after subtracting kharchi / advance.
  final double monthNetPayable;

  /// Salary actually received for this month.
  final double monthPaid;

  /// Payments recorded against this month, newest first.
  final List<SalaryPayment> payments;

  double get totalDue => _r(openingBalance + monthNetPayable);

  /// Still pending after this month's payments (negative = paid extra).
  double get closingBalance => _r(openingBalance + monthNetPayable - monthPaid);

  bool get isSettled => closingBalance.abs() < 0.5;

  bool get hasActivity =>
      openingBalance.abs() >= 0.5 ||
      monthNetPayable.abs() >= 0.5 ||
      payments.isNotEmpty;

  static double _r(double v) => (v * 100).round() / 100.0;
}

class SalaryLedger {
  const SalaryLedger._();

  static const _maxMonthsBack = 120;

  static String monthKeyOf(int year, int month) =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

  /// Builds the statement for [year]/[month].
  ///
  /// Carry-forward starts from the earliest month that has a recorded payment.
  /// Months before that are treated as already settled, so existing users who
  /// never recorded salary do not suddenly see a huge, wrong "pending" amount.
  static SalaryLedgerMonth forMonth({
    required int year,
    required int month,
    required Iterable<SalaryPayment> payments,
    required double Function(int year, int month) netPayableForMonth,
  }) {
    final targetKey = monthKeyOf(year, month);
    final paidByMonth = <String, double>{};
    final targetPayments = <SalaryPayment>[];
    String? startKey;

    for (final p in payments) {
      if (p.monthKey.length != 7) continue;
      paidByMonth[p.monthKey] = (paidByMonth[p.monthKey] ?? 0) + p.amount;
      if (startKey == null || p.monthKey.compareTo(startKey) < 0) {
        startKey = p.monthKey;
      }
      if (p.monthKey == targetKey) targetPayments.add(p);
    }
    targetPayments.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });

    var opening = 0.0;
    if (startKey != null && startKey.compareTo(targetKey) < 0) {
      final startYear = int.tryParse(startKey.substring(0, 4)) ?? year;
      final startMonth = int.tryParse(startKey.substring(5, 7)) ?? month;
      var cursor = DateTime(startYear, startMonth, 1);
      final earliestAllowed = DateTime(year, month - _maxMonthsBack, 1);
      if (cursor.isBefore(earliestAllowed)) cursor = earliestAllowed;
      final target = DateTime(year, month, 1);
      while (cursor.isBefore(target)) {
        final key = monthKeyOf(cursor.year, cursor.month);
        opening +=
            netPayableForMonth(cursor.year, cursor.month) -
            (paidByMonth[key] ?? 0);
        cursor = DateTime(cursor.year, cursor.month + 1, 1);
      }
    }

    return SalaryLedgerMonth(
      year: year,
      month: month,
      openingBalance: (opening * 100).round() / 100.0,
      monthNetPayable: (netPayableForMonth(year, month) * 100).round() / 100.0,
      monthPaid: ((paidByMonth[targetKey] ?? 0) * 100).round() / 100.0,
      payments: targetPayments,
    );
  }
}
