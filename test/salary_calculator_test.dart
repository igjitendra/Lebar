import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';

void main() {
  group('SalaryCalculator', () {
    test(
      'daily wage mode computes present, half day, absent, OT & advance',
      () {
        final entries = [
          const AttendanceEntry(
            dateKey: '2026-12-01',
            status: AttendanceStatus.present,
            otHours: 2,
            dailyRateSnapshot: 600,
            otRateSnapshot: 100,
            wageTypeSnapshot: WageType.daily,
          ),
          const AttendanceEntry(
            dateKey: '2026-12-02',
            status: AttendanceStatus.halfDay,
            otHours: 1.5,
            advanceAmount: 200,
            dailyRateSnapshot: 600,
            otRateSnapshot: 100,
            wageTypeSnapshot: WageType.daily,
          ),
          const AttendanceEntry(
            dateKey: '2026-12-03',
            status: AttendanceStatus.absent,
            advanceAmount: 300,
            dailyRateSnapshot: 600,
            otRateSnapshot: 100,
            wageTypeSnapshot: WageType.daily,
          ),
        ];

        final summary = SalaryCalculator.summarizeMonth(
          year: 2026,
          month: 12,
          entries: entries,
          fallbackWageType: WageType.daily,
          fallbackBaseRate: 700,
          fallbackOtRate: 120,
          monthlyBasis: MonthlyBasis.calendarDays,
        );

        expect(summary.presentDays, 1);
        expect(summary.halfDays, 1);
        expect(summary.absentDays, 1);
        expect(summary.equivalentDays, 1.5);
        expect(summary.totalOtHours, 3.5);
        // Snapshots (600 & 100) must take precedence over fallback (700 & 120).
        expect(summary.basePay, 900.0);
        expect(summary.otPay, 350.0);
        expect(summary.grossEarnings, 1250.0);
        expect(summary.totalAdvance, 500.0);
        expect(summary.netPayable, 750.0);
      },
    );

    test('monthly salary mode uses configured monthly divisor', () {
      final entries = [
        const AttendanceEntry(
          dateKey: '2026-02-01',
          status: AttendanceStatus.present,
        ),
        const AttendanceEntry(
          dateKey: '2026-02-02',
          status: AttendanceStatus.halfDay,
          otHours: 4,
        ),
      ];

      final summary = SalaryCalculator.summarizeMonth(
        year: 2026,
        month: 2,
        entries: entries,
        fallbackWageType: WageType.monthly,
        fallbackBaseRate: 14000, // Feb 2026 has 28 days -> 500/day
        fallbackOtRate: 75,
        monthlyBasis: MonthlyBasis.calendarDays,
      );

      expect(summary.basePay, closeTo(750.0, 0.01));
      expect(summary.otPay, closeTo(300.0, 0.01));
      expect(summary.netPayable, closeTo(1050.0, 0.01));

      final basis26 = SalaryCalculator.effectiveDailyRate(
        wageType: WageType.monthly,
        baseRate: 13000,
        monthlyBasis: MonthlyBasis.fixed26,
        year: 2026,
        month: 2,
      );
      expect(basis26, 500.0);
    });

    test('sixMonthTrend aggregates earnings and room expenses per month', () {
      final entries = [
        const AttendanceEntry(
          dateKey: '2026-12-05',
          status: AttendanceStatus.present,
          dailyRateSnapshot: 600,
          otRateSnapshot: 100,
        ),
      ];
      final expenses = [
        const RoomExpense(
          expenseId: 'e1',
          roomId: 'r1',
          dateKey: '2026-12-06',
          itemName: 'Ration',
          category: ExpenseCategory.ration,
          amount: 450,
          paidById: 'm1',
          splitMemberIds: ['m1', 'm2'],
        ),
      ];

      final points = SalaryCalculator.sixMonthTrend(
        anchorMonth: DateTime(2026, 12, 1),
        entries: entries,
        expenses: expenses,
        fallbackWageType: WageType.daily,
        fallbackBaseRate: 600,
        fallbackOtRate: 100,
        monthlyBasis: MonthlyBasis.calendarDays,
      );

      expect(points.length, 6);
      expect(points.last.year, 2026);
      expect(points.last.month, 12);
      expect(points.last.grossEarnings, 600);
      expect(points.last.roomExpense, 450);
    });

    test(
      'OT calculation modes (1x, 1.5x, 2x) and shift hours compute accurately',
      () {
        // Daily ₹800 on 8h shift -> ₹100/hr base
        expect(
          SalaryCalculator.effectiveOtRate(
            wageType: WageType.daily,
            baseRate: 800,
            monthlyBasis: MonthlyBasis.fixed26,
            otRateMode: OtRateMode.single1x,
            customOtRate: 50,
            shiftHours: 8,
            year: 2026,
            month: 12,
          ),
          100.0,
        );
        expect(
          SalaryCalculator.effectiveOtRate(
            wageType: WageType.daily,
            baseRate: 800,
            monthlyBasis: MonthlyBasis.fixed26,
            otRateMode: OtRateMode.oneAndHalf15x,
            customOtRate: 50,
            shiftHours: 8,
            year: 2026,
            month: 12,
          ),
          150.0,
        );
        expect(
          SalaryCalculator.effectiveOtRate(
            wageType: WageType.daily,
            baseRate: 800,
            monthlyBasis: MonthlyBasis.fixed26,
            otRateMode: OtRateMode.double2x,
            customOtRate: 50,
            shiftHours: 8,
            year: 2026,
            month: 12,
          ),
          200.0,
        );

        // Monthly ₹1400 / 26d = 53.84615/day, 3 days + 6h @ fixed ₹100/h
        final summary = SalaryCalculator.summarizeMonth(
          year: 2026,
          month: 12,
          entries: const [
            AttendanceEntry(
              dateKey: '2026-12-10',
              status: AttendanceStatus.present,
              otHours: 1,
            ),
            AttendanceEntry(
              dateKey: '2026-12-11',
              status: AttendanceStatus.present,
              otHours: 3,
            ),
            AttendanceEntry(
              dateKey: '2026-12-12',
              status: AttendanceStatus.present,
              otHours: 2,
            ),
          ],
          fallbackWageType: WageType.monthly,
          fallbackBaseRate: 1400,
          fallbackOtRate: 100,
          monthlyBasis: MonthlyBasis.fixed26,
        );
        expect(summary.basePay, 161.54);
        expect(summary.otPay, 600.0);
        expect(summary.grossEarnings, 761.54);
        expect(summary.netPayable, 761.54);
        expect(summary.grossEarnings, summary.basePay + summary.otPay);
      },
    );

    test(
      'paid holiday (PH) adds full base pay without regular shift hours',
      () {
        final summary = SalaryCalculator.summarizeMonth(
          year: 2026,
          month: 12,
          entries: const [
            AttendanceEntry(
              dateKey: '2026-12-01',
              status: AttendanceStatus.present,
            ),
            AttendanceEntry(
              dateKey: '2026-12-06',
              status: AttendanceStatus.paidHoliday,
            ),
          ],
          fallbackWageType: WageType.daily,
          fallbackBaseRate: 700,
          fallbackOtRate: 100,
          monthlyBasis: MonthlyBasis.fixed26,
          shiftHours: 8,
        );

        expect(summary.presentDays, 1);
        expect(summary.paidHolidays, 1);
        expect(summary.equivalentDays, 2.0);
        expect(summary.basePay, 1400.0);
        expect(summary.totalRegularHours, 8.0);
      },
    );

    test(
      'computeInsights calculates currentStreak, bestStreak and consistency',
      () {
        final insights = SalaryCalculator.computeInsights(
          asOfDate: DateTime(2026, 12, 13),
          entries: const [
            AttendanceEntry(
              dateKey: '2026-12-08',
              status: AttendanceStatus.present,
            ),
            AttendanceEntry(
              dateKey: '2026-12-09',
              status: AttendanceStatus.present,
            ),
            AttendanceEntry(
              dateKey: '2026-12-10',
              status: AttendanceStatus.absent,
            ),
            AttendanceEntry(
              dateKey: '2026-12-11',
              status: AttendanceStatus.present,
              otHours: 2,
            ),
            AttendanceEntry(
              dateKey: '2026-12-12',
              status: AttendanceStatus.paidHoliday,
            ),
            AttendanceEntry(
              dateKey: '2026-12-13',
              status: AttendanceStatus.present,
              otHours: 1.5,
            ),
          ],
        );

        expect(insights.currentStreak, 3);
        expect(insights.bestStreak, 3);
        expect(insights.totalMarkedDays, 6);
        expect(insights.workedEquivalentDays, 5.0);
        expect(insights.consistencyPercent, closeTo(83.33, 0.05));
        expect(insights.totalOtHoursAllTime, 3.5);
      },
    );

    test(
      'company monthly calendar-day divisor computes exact daily & 1x OT rates for 31d Jan and 28d Feb',
      () {
        final janDaily = SalaryCalculator.effectiveDailyRate(
          wageType: WageType.monthly,
          baseRate: 14000,
          monthlyBasis: MonthlyBasis.calendarDays,
          year: 2026,
          month: 1,
        );
        final janOt = SalaryCalculator.effectiveOtRate(
          wageType: WageType.monthly,
          baseRate: 14000,
          monthlyBasis: MonthlyBasis.calendarDays,
          otRateMode: OtRateMode.single1x,
          customOtRate: 0,
          shiftHours: 8,
          year: 2026,
          month: 1,
        );
        final febDaily = SalaryCalculator.effectiveDailyRate(
          wageType: WageType.monthly,
          baseRate: 14000,
          monthlyBasis: MonthlyBasis.calendarDays,
          year: 2026,
          month: 2,
        );
        final febOt = SalaryCalculator.effectiveOtRate(
          wageType: WageType.monthly,
          baseRate: 14000,
          monthlyBasis: MonthlyBasis.calendarDays,
          otRateMode: OtRateMode.single1x,
          customOtRate: 0,
          shiftHours: 8,
          year: 2026,
          month: 2,
        );

        expect(janDaily, closeTo(451.6129, 0.0005));
        expect(janOt, 56.45);
        expect(febDaily, 500.0);
        expect(febOt, 62.5);
      },
    );

    test(
      'sundayPaidOff credits unmarked Sundays up to cutoff and keeps Sunday duty hours as OT on top of PH pay',
      () {
        // Jan 2026: Sundays are 04, 11, 18, 25.
        final janEntries = const [
          AttendanceEntry(
            dateKey: '2026-01-03',
            status: AttendanceStatus.present,
          ),
          // Worked 8 hours overtime on Sunday 04 while on Paid Holiday:
          AttendanceEntry(
            dateKey: '2026-01-04',
            status: AttendanceStatus.paidHoliday,
            otHours: 8,
          ),
          // Explicitly marked Absent on Sunday 11 -> should not auto-credit:
          AttendanceEntry(
            dateKey: '2026-01-11',
            status: AttendanceStatus.absent,
          ),
          AttendanceEntry(
            dateKey: '2026-01-17',
            status: AttendanceStatus.present,
          ),
        ];

        final sundayDutyBreakdown = SalaryCalculator.breakdownForEntry(
          entry: janEntries[1],
          fallbackWageType: WageType.monthly,
          fallbackBaseRate: 14000,
          fallbackOtRate: 0,
          monthlyBasis: MonthlyBasis.calendarDays,
          otRateMode: OtRateMode.single1x,
          shiftHours: 8,
        );
        expect(sundayDutyBreakdown.basePay, closeTo(451.61, 0.01));
        expect(sundayDutyBreakdown.otPay, closeTo(451.60, 0.02));
        expect(sundayDutyBreakdown.grossEarnings, closeTo(903.21, 0.02));

        final summary = SalaryCalculator.summarizeMonth(
          year: 2026,
          month: 1,
          entries: janEntries,
          fallbackWageType: WageType.monthly,
          fallbackBaseRate: 14000,
          fallbackOtRate: 0,
          monthlyBasis: MonthlyBasis.calendarDays,
          otRateMode: OtRateMode.single1x,
          shiftHours: 8,
          sundayPaidOff: true,
          asOfDate: DateTime(2026, 1, 18),
        );

        // 04 (explicit PH + 8h OT), 11 (Absent), 18 (auto-paid Sunday); 25 is past cutoff.
        expect(summary.presentDays, 2);
        expect(summary.absentDays, 1);
        expect(summary.autoPaidSundays, 1);
        expect(summary.paidHolidays, 2);
        expect(summary.totalOtHours, 8.0);
        expect(summary.otPay, closeTo(451.60, 0.02));

        final effective = SalaryCalculator.effectiveMonthEntries(
          year: 2026,
          month: 1,
          entries: janEntries,
          fallbackWageType: WageType.monthly,
          fallbackBaseRate: 14000,
          fallbackOtRate: 0,
          monthlyBasis: MonthlyBasis.calendarDays,
          otRateMode: OtRateMode.single1x,
          shiftHours: 8,
          sundayPaidOff: true,
          asOfDate: DateTime(2026, 1, 18),
          autoSundayNote: 'Paid Sunday Off',
        );
        expect(effective.any((e) => e.dateKey == '2026-01-18'), isTrue);
        expect(effective.any((e) => e.dateKey == '2026-01-25'), isFalse);
      },
    );
  });
}
