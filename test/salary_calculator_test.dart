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
  });
}
