import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';

class DailyEarningsBreakdown {
  const DailyEarningsBreakdown({
    required this.dailyRate,
    required this.otRate,
    required this.basePay,
    required this.otPay,
    required this.advanceAmount,
  });

  final double dailyRate;
  final double otRate;
  final double basePay;
  final double otPay;
  final double advanceAmount;

  double get grossEarnings => ((basePay + otPay) * 100).round() / 100.0;
  double get netEarnings =>
      ((basePay + otPay - advanceAmount) * 100).round() / 100.0;
}

class MonthlySalarySummary {
  const MonthlySalarySummary({
    required this.year,
    required this.month,
    required this.presentDays,
    this.paidHolidays = 0,
    required this.halfDays,
    required this.absentDays,
    required this.totalOtHours,
    required this.basePay,
    required this.otPay,
    required this.totalAdvance,
    required this.proofPhotoCount,
    this.effectiveDailyRate = 0,
    this.effectiveOtRate = 0,
    this.targetDays = 26,
    this.shiftHours = 8,
  });

  final int year;
  final int month;
  final int presentDays;
  final int paidHolidays;
  final int halfDays;
  final int absentDays;
  final double totalOtHours;
  final double basePay;
  final double otPay;
  final double totalAdvance;
  final int proofPhotoCount;
  final double effectiveDailyRate;
  final double effectiveOtRate;
  final int targetDays;
  final double shiftHours;

  int get markedDaysCount => presentDays + paidHolidays + halfDays + absentDays;

  double get equivalentDays => presentDays + paidHolidays + (halfDays * 0.5);

  double get grossEarnings => ((basePay + otPay) * 100).round() / 100.0;

  double get netPayable =>
      ((basePay + otPay - totalAdvance) * 100).round() / 100.0;

  double get avgPerWorkedDay => equivalentDays > 0
      ? ((grossEarnings / equivalentDays) * 100).round() / 100.0
      : 0.0;

  double get otSharePercent =>
      grossEarnings > 0 ? (otPay / grossEarnings) * 100.0 : 0.0;

  double get totalRegularHours => (presentDays + (halfDays * 0.5)) * shiftHours;

  double get totalWorkedHours => totalRegularHours + totalOtHours;

  double get effectiveHourlyEarning =>
      totalWorkedHours > 0 ? grossEarnings / totalWorkedHours : 0.0;

  double get attendanceProgress =>
      targetDays > 0 ? (equivalentDays / targetDays).clamp(0.0, 1.0) : 0.0;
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

  static int targetDaysForMonth({
    required WageType wageType,
    required MonthlyBasis basis,
    required int year,
    required int month,
  }) => wageType == WageType.daily
      ? AppDateUtils.daysInMonth(year, month)
      : divisorForMonth(basis: basis, year: year, month: month);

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

  static double effectiveHourlyWage({
    required WageType wageType,
    required double baseRate,
    required MonthlyBasis monthlyBasis,
    required int year,
    required int month,
    double shiftHours = 8.0,
  }) {
    final safeShift = shiftHours > 0 ? shiftHours : 8.0;
    final daily = effectiveDailyRate(
      wageType: wageType,
      baseRate: baseRate,
      monthlyBasis: monthlyBasis,
      year: year,
      month: month,
    );
    return daily / safeShift;
  }

  static double effectiveOtRate({
    required WageType wageType,
    required double baseRate,
    required MonthlyBasis monthlyBasis,
    required OtRateMode otRateMode,
    required double customOtRate,
    double shiftHours = 8.0,
    required int year,
    required int month,
  }) {
    if (otRateMode == OtRateMode.fixedHourly) {
      return customOtRate < 0 ? 0 : customOtRate;
    }
    final hourly = effectiveHourlyWage(
      wageType: wageType,
      baseRate: baseRate,
      monthlyBasis: monthlyBasis,
      year: year,
      month: month,
      shiftHours: shiftHours,
    );
    return ((hourly * otRateMode.multiplier) * 100).round() / 100.0;
  }

  static DailyEarningsBreakdown previewDayBreakdown({
    required AttendanceStatus status,
    required double otHours,
    required double advanceAmount,
    required double dailyRate,
    required double otRate,
  }) {
    final safeOtHrs = otHours < 0 ? 0.0 : otHours;
    final safeAdv = advanceAmount < 0 ? 0.0 : advanceAmount;
    final basePay = ((status.dayWeight * dailyRate) * 100).round() / 100.0;
    final otPay = ((safeOtHrs * otRate) * 100).round() / 100.0;
    final adv = (safeAdv * 100).round() / 100.0;
    return DailyEarningsBreakdown(
      dailyRate: dailyRate,
      otRate: otRate,
      basePay: basePay,
      otPay: otPay,
      advanceAmount: adv,
    );
  }

  static DailyEarningsBreakdown breakdownForEntry({
    required AttendanceEntry entry,
    required WageType fallbackWageType,
    required double fallbackBaseRate,
    required double fallbackOtRate,
    required MonthlyBasis monthlyBasis,
    OtRateMode otRateMode = OtRateMode.fixedHourly,
    double shiftHours = 8.0,
  }) {
    final dt = AppDateUtils.parseDayKey(entry.dateKey);
    final fallbackDaily = effectiveDailyRate(
      wageType: fallbackWageType,
      baseRate: fallbackBaseRate,
      monthlyBasis: monthlyBasis,
      year: dt.year,
      month: dt.month,
    );
    final fallbackOt = effectiveOtRate(
      wageType: fallbackWageType,
      baseRate: fallbackBaseRate,
      monthlyBasis: monthlyBasis,
      otRateMode: otRateMode,
      customOtRate: fallbackOtRate,
      shiftHours: shiftHours,
      year: dt.year,
      month: dt.month,
    );
    final dayRate = entry.dailyRateSnapshot > 0
        ? entry.dailyRateSnapshot
        : fallbackDaily;
    final otRate = entry.otRateSnapshot > 0 ? entry.otRateSnapshot : fallbackOt;
    return previewDayBreakdown(
      status: entry.status,
      otHours: entry.otHours,
      advanceAmount: entry.advanceAmount,
      dailyRate: dayRate,
      otRate: otRate,
    );
  }

  static MonthlySalarySummary summarizeMonth({
    required int year,
    required int month,
    required Iterable<AttendanceEntry> entries,
    required WageType fallbackWageType,
    required double fallbackBaseRate,
    required double fallbackOtRate,
    required MonthlyBasis monthlyBasis,
    OtRateMode otRateMode = OtRateMode.fixedHourly,
    double shiftHours = 8.0,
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
    final fallbackOt = effectiveOtRate(
      wageType: fallbackWageType,
      baseRate: fallbackBaseRate,
      monthlyBasis: monthlyBasis,
      otRateMode: otRateMode,
      customOtRate: fallbackOtRate,
      shiftHours: shiftHours,
      year: year,
      month: month,
    );

    var presentDays = 0;
    var paidHolidays = 0;
    var halfDays = 0;
    var absentDays = 0;
    var totalOtHours = 0.0;
    var rawBasePay = 0.0;
    var rawOtPay = 0.0;
    var rawAdvance = 0.0;
    var proofPhotoCount = 0;

    for (final entry in entries) {
      if (!entry.dateKey.startsWith(prefix)) continue;

      switch (entry.status) {
        case AttendanceStatus.present:
          presentDays++;
        case AttendanceStatus.paidHoliday:
          paidHolidays++;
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
          : fallbackOt;

      rawBasePay += entry.status.dayWeight * dayRate;
      totalOtHours += entry.otHours;
      rawOtPay += entry.otHours * otRate;
      rawAdvance += entry.advanceAmount;
      proofPhotoCount += entry.photoPaths.length;
    }

    final basePay = (rawBasePay * 100).round() / 100.0;
    final otPay = (rawOtPay * 100).round() / 100.0;
    final totalAdvance = (rawAdvance * 100).round() / 100.0;

    return MonthlySalarySummary(
      year: year,
      month: month,
      presentDays: presentDays,
      paidHolidays: paidHolidays,
      halfDays: halfDays,
      absentDays: absentDays,
      totalOtHours: (totalOtHours * 100).round() / 100.0,
      basePay: basePay,
      otPay: otPay,
      totalAdvance: totalAdvance,
      proofPhotoCount: proofPhotoCount,
      effectiveDailyRate: (fallbackDaily * 100).round() / 100.0,
      effectiveOtRate: fallbackOt,
      targetDays: targetDaysForMonth(
        wageType: fallbackWageType,
        basis: monthlyBasis,
        year: year,
        month: month,
      ),
      shiftHours: shiftHours > 0 ? shiftHours : 8.0,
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
    OtRateMode otRateMode = OtRateMode.fixedHourly,
    double shiftHours = 8.0,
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
        otRateMode: otRateMode,
        shiftHours: shiftHours,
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
