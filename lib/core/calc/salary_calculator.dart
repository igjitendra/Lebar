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
    this.autoPaidSundays = 0,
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
  final int autoPaidSundays;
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

class AttendanceInsights {
  const AttendanceInsights({
    required this.currentStreak,
    required this.bestStreak,
    required this.totalMarkedDays,
    required this.workedEquivalentDays,
    required this.consistencyPercent,
    required this.totalOtHoursAllTime,
  });

  final int currentStreak;
  final int bestStreak;
  final int totalMarkedDays;
  final double workedEquivalentDays;
  final double consistencyPercent;
  final double totalOtHoursAllTime;
}

class MonthlyChartPoint {
  const MonthlyChartPoint({
    required this.year,
    required this.month,
    required this.grossEarnings,
    required this.advanceAmount,
    required this.roomExpense,
    this.basePay = 0,
    this.otPay = 0,
    this.otHours = 0,
    this.equivalentDays = 0,
  });

  final int year;
  final int month;
  final double grossEarnings;
  final double advanceAmount;
  final double roomExpense;
  final double basePay;
  final double otPay;
  final double otHours;
  final double equivalentDays;

  double get netSaved => ((grossEarnings - roomExpense) * 100).round() / 100.0;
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

  static Set<String> autoPaidSundayKeys({
    required int year,
    required int month,
    required Iterable<AttendanceEntry> entries,
    required bool sundayPaidOff,
    DateTime? asOfDate,
  }) {
    if (!sundayPaidOff) return const <String>{};
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-';
    final markedKeys = <String>{};
    var latestMarkedDay = 0;

    for (final e in entries) {
      if (!e.dateKey.startsWith(prefix)) continue;
      markedKeys.add(e.dateKey);
      final dt = AppDateUtils.tryParseDayKey(e.dateKey);
      if (dt != null && dt.day > latestMarkedDay) {
        latestMarkedDay = dt.day;
      }
    }
    if (markedKeys.isEmpty) return const <String>{};

    final totalDays = AppDateUtils.daysInMonth(year, month);
    final now = AppDateUtils.dateOnly(asOfDate ?? DateTime.now());
    final int cutoffDay;
    if (year < now.year || (year == now.year && month < now.month)) {
      cutoffDay = totalDays;
    } else if (year == now.year && month == now.month) {
      cutoffDay = latestMarkedDay > now.day ? latestMarkedDay : now.day;
    } else {
      cutoffDay = latestMarkedDay;
    }

    final result = <String>{};
    for (var day = 1; day <= cutoffDay && day <= totalDays; day++) {
      final dt = DateTime(year, month, day);
      if (dt.weekday == DateTime.sunday) {
        final key = AppDateUtils.dayKey(dt);
        if (!markedKeys.contains(key)) {
          result.add(key);
        }
      }
    }
    return result;
  }

  static List<AttendanceEntry> effectiveMonthEntries({
    required int year,
    required int month,
    required Iterable<AttendanceEntry> entries,
    required WageType fallbackWageType,
    required double fallbackBaseRate,
    required double fallbackOtRate,
    required MonthlyBasis monthlyBasis,
    OtRateMode otRateMode = OtRateMode.fixedHourly,
    double shiftHours = 8.0,
    bool sundayPaidOff = false,
    DateTime? asOfDate,
    String autoSundayNote = 'Paid Sunday Off',
  }) {
    final prefix =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-';
    final result = <AttendanceEntry>[
      for (final e in entries)
        if (e.dateKey.startsWith(prefix)) e,
    ];
    final autoSundays = autoPaidSundayKeys(
      year: year,
      month: month,
      entries: result,
      sundayPaidOff: sundayPaidOff,
      asOfDate: asOfDate,
    );
    if (autoSundays.isNotEmpty) {
      final daily = effectiveDailyRate(
        wageType: fallbackWageType,
        baseRate: fallbackBaseRate,
        monthlyBasis: monthlyBasis,
        year: year,
        month: month,
      );
      final ot = effectiveOtRate(
        wageType: fallbackWageType,
        baseRate: fallbackBaseRate,
        monthlyBasis: monthlyBasis,
        otRateMode: otRateMode,
        customOtRate: fallbackOtRate,
        shiftHours: shiftHours,
        year: year,
        month: month,
      );
      for (final key in autoSundays) {
        result.add(
          AttendanceEntry(
            dateKey: key,
            status: AttendanceStatus.paidHoliday,
            note: autoSundayNote,
            dailyRateSnapshot: daily,
            otRateSnapshot: ot,
            wageTypeSnapshot: fallbackWageType,
          ),
        );
      }
    }
    result.sort((a, b) => b.dateKey.compareTo(a.dateKey));
    return result;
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
    bool sundayPaidOff = false,
    DateTime? asOfDate,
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

    final autoSundays = autoPaidSundayKeys(
      year: year,
      month: month,
      entries: entries,
      sundayPaidOff: sundayPaidOff,
      asOfDate: asOfDate,
    );
    final autoPaidSundays = autoSundays.length;
    paidHolidays += autoPaidSundays;
    rawBasePay += autoPaidSundays * fallbackDaily;

    final basePay = (rawBasePay * 100).round() / 100.0;
    final otPay = (rawOtPay * 100).round() / 100.0;
    final totalAdvance = (rawAdvance * 100).round() / 100.0;

    return MonthlySalarySummary(
      year: year,
      month: month,
      presentDays: presentDays,
      paidHolidays: paidHolidays,
      autoPaidSundays: autoPaidSundays,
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
    bool sundayPaidOff = false,
    DateTime? asOfDate,
  }) => trendForMonths(
    monthCount: 6,
    anchorMonth: anchorMonth,
    entries: entries,
    expenses: expenses,
    fallbackWageType: fallbackWageType,
    fallbackBaseRate: fallbackBaseRate,
    fallbackOtRate: fallbackOtRate,
    monthlyBasis: monthlyBasis,
    otRateMode: otRateMode,
    shiftHours: shiftHours,
    sundayPaidOff: sundayPaidOff,
    asOfDate: asOfDate,
  );

  static List<MonthlyChartPoint> trendForMonths({
    required int monthCount,
    required DateTime anchorMonth,
    required Iterable<AttendanceEntry> entries,
    required Iterable<RoomExpense> expenses,
    required WageType fallbackWageType,
    required double fallbackBaseRate,
    required double fallbackOtRate,
    required MonthlyBasis monthlyBasis,
    OtRateMode otRateMode = OtRateMode.fixedHourly,
    double shiftHours = 8.0,
    bool sundayPaidOff = false,
    DateTime? asOfDate,
  }) {
    final safeCount = monthCount.clamp(1, 24);
    final allEntries = entries.toList();
    final allExpenses = expenses.toList();
    final points = <MonthlyChartPoint>[];

    for (var offset = safeCount - 1; offset >= 0; offset--) {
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
        sundayPaidOff: sundayPaidOff,
        asOfDate: asOfDate,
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
          roomExpense: (roomTotal * 100).round() / 100.0,
          basePay: salary.basePay,
          otPay: salary.otPay,
          otHours: salary.totalOtHours,
          equivalentDays: salary.equivalentDays,
        ),
      );
    }

    return points;
  }

  static AttendanceInsights computeInsights({
    required Iterable<AttendanceEntry> entries,
    DateTime? asOfDate,
  }) {
    final today = AppDateUtils.dateOnly(asOfDate ?? DateTime.now());
    final byKey = <String, AttendanceEntry>{};
    var workedEq = 0.0;
    var otHours = 0.0;

    for (final e in entries) {
      if (e.dateKey.isEmpty) continue;
      byKey[e.dateKey] = e;
      workedEq += e.status.dayWeight;
      otHours += e.otHours;
    }

    final totalMarked = byKey.length;
    final consistency = totalMarked > 0
        ? ((workedEq / totalMarked) * 100.0).clamp(0.0, 100.0)
        : 0.0;

    // Best streak across sorted entries (contiguous calendar days with weight > 0).
    var bestStreak = 0;
    var run = 0;
    DateTime? prevDate;
    final sortedKeys = byKey.keys.toList()..sort();

    for (final key in sortedKeys) {
      final entry = byKey[key]!;
      final dt = AppDateUtils.tryParseDayKey(key);
      if (dt == null) continue;
      final isWorkDay = entry.status != AttendanceStatus.absent;
      if (!isWorkDay) {
        run = 0;
        prevDate = dt;
        continue;
      }
      if (prevDate != null && dt.difference(prevDate).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > bestStreak) bestStreak = run;
      prevDate = dt;
    }

    // Current streak: start from today if marked, else yesterday if today isn't marked yet.
    var cursor = byKey.containsKey(AppDateUtils.dayKey(today))
        ? today
        : today.subtract(const Duration(days: 1));
    var currentStreak = 0;
    while (true) {
      final entry = byKey[AppDateUtils.dayKey(cursor)];
      if (entry == null || entry.status == AttendanceStatus.absent) break;
      currentStreak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return AttendanceInsights(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      totalMarkedDays: totalMarked,
      workedEquivalentDays: (workedEq * 10).round() / 10.0,
      consistencyPercent: consistency,
      totalOtHoursAllTime: (otHours * 100).round() / 100.0,
    );
  }
}
