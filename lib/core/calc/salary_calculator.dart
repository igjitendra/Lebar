import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';

class MonthlySalarySummary {
  const MonthlySalarySummary({
    required this.year,
    required this.month,
    required this.presentDays,
    required this.halfDays,
    required this.absentDays,
    required this.totalOtHours,
    required this.basePay,
    required this.otPay,
    required this.totalAdvance,
    required this.proofPhotoCount,
  });

  final int year;
  final int month;
  final int presentDays;
  final int halfDays;
  final int absentDays;
  final double totalOtHours;
  final double basePay;
  final double otPay;
  final double totalAdvance;
  final int proofPhotoCount;

  int get markedDaysCount => presentDays + halfDays + absentDays;

  double get equivalentDays => presentDays + (halfDays * 0.5);

  double get grossEarnings => basePay + otPay;

  double get netPayable => grossEarnings - totalAdvance;
}

class MonthlyChartPoint {
  const MonthlyChartPoint({
    required this.year,
    required this.month,
    required this.grossEarnings,
    required this.advanceAmount,
    required this.roomExpense,
  });

  final int year;
  final int month;
  final double grossEarnings;
  final double advanceAmount;
  final double roomExpense;
}

class SalaryCalculator {
  const SalaryCalculator._();

  static int divisorForMonth({
    required MonthlyBasis basis,
    required int year,
    required int month,
  }) => switch (basis) {
    MonthlyBasis.calendarDays => AppDateUtils.daysInMonth(year, month),
    MonthlyBasis.fixed26 => 26,
    MonthlyBasis.fixed30 => 30,
  };

  static double effectiveDailyRate({
    required WageType wageType,
    required double baseRate,
    required MonthlyBasis monthlyBasis,
    required int year,
    required int month,
  }) {
    if (baseRate <= 0) return 0;
    if (wageType == WageType.daily) return baseRate;
    final divisor = divisorForMonth(
      basis: monthlyBasis,
      year: year,
      month: month,
    );
    return divisor > 0 ? baseRate / divisor : 0;
  }

  static MonthlySalarySummary summarizeMonth({
    required int year,
    required int month,
    required Iterable<AttendanceEntry> entries,
    required WageType fallbackWageType,
    required double fallbackBaseRate,
    required double fallbackOtRate,
    required MonthlyBasis monthlyBasis,
  }) {
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-';
    final fallbackDaily = effectiveDailyRate(
      wageType: fallbackWageType,
      baseRate: fallbackBaseRate,
      monthlyBasis: monthlyBasis,
      year: year,
      month: month,
    );

    var presentDays = 0;
    var halfDays = 0;
    var absentDays = 0;
    var totalOtHours = 0.0;
    var basePay = 0.0;
    var otPay = 0.0;
    var totalAdvance = 0.0;
    var proofPhotoCount = 0;

    for (final entry in entries) {
      if (!entry.dateKey.startsWith(prefix)) continue;

      switch (entry.status) {
        case AttendanceStatus.present:
          presentDays++;
        case AttendanceStatus.halfDay:
          halfDays++;
        case AttendanceStatus.absent:
          absentDays++;
      }

      final dayRate = entry.dailyRateSnapshot > 0
          ? entry.dailyRateSnapshot
          : fallbackDaily;
      final otRate = entry.otRateSnapshot > 0
          ? entry.otRateSnapshot
          : fallbackOtRate;

      basePay += entry.status.dayWeight * dayRate;
      totalOtHours += entry.otHours;
      otPay += entry.otHours * otRate;
      totalAdvance += entry.advanceAmount;
      proofPhotoCount += entry.photoPaths.length;
    }

    return MonthlySalarySummary(
      year: year,
      month: month,
      presentDays: presentDays,
      halfDays: halfDays,
      absentDays: absentDays,
      totalOtHours: totalOtHours,
      basePay: basePay,
      otPay: otPay,
      totalAdvance: totalAdvance,
      proofPhotoCount: proofPhotoCount,
    );
  }

  static List<MonthlyChartPoint> sixMonthTrend({
    required DateTime anchorMonth,
    required Iterable<AttendanceEntry> entries,
    required Iterable<RoomExpense> expenses,
    required WageType fallbackWageType,
    required double fallbackBaseRate,
    required double fallbackOtRate,
    required MonthlyBasis monthlyBasis,
  }) {
    final allEntries = entries.toList();
    final allExpenses = expenses.toList();
    final points = <MonthlyChartPoint>[];

    for (var offset = 5; offset >= 0; offset--) {
      final target = DateTime(anchorMonth.year, anchorMonth.month - offset, 1);
      final salary = summarizeMonth(
        year: target.year,
        month: target.month,
        entries: allEntries,
        fallbackWageType: fallbackWageType,
        fallbackBaseRate: fallbackBaseRate,
        fallbackOtRate: fallbackOtRate,
        monthlyBasis: monthlyBasis,
      );
      final prefix =
          '${target.year.toString().padLeft(4, '0')}-${target.month.toString().padLeft(2, '0')}-';
      var roomTotal = 0.0;
      for (final expense in allExpenses) {
        if (expense.dateKey.startsWith(prefix)) {
          roomTotal += expense.amount;
        }
      }
      points.add(
        MonthlyChartPoint(
          year: target.year,
          month: target.month,
          grossEarnings: salary.grossEarnings,
          advanceAmount: salary.totalAdvance,
          roomExpense: roomTotal,
        ),
      );
    }

    return points;
  }
}
