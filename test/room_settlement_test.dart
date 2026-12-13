import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/core/calc/room_settlement.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/data/room_settlement_record.dart';

void main() {
  const rahul = RoomMember(memberId: 'm1', roomId: 'r1', name: 'Rahul');
  const amit = RoomMember(memberId: 'm2', roomId: 'r1', name: 'Amit');
  const sonu = RoomMember(memberId: 'm3', roomId: 'r1', name: 'Sonu');

  group('RoomSettlementCalculator', () {
    test('splits evenly, respects excluded member, and settles greedily', () {
      final expenses = [
        const RoomExpense(
          expenseId: 'e1',
          roomId: 'r1',
          dateKey: '2026-12-01',
          itemName: 'Ration',
          category: ExpenseCategory.ration,
          amount: 900,
          paidById: 'm1',
          splitMemberIds: ['m1', 'm2', 'm3'], // 300 each
        ),
        const RoomExpense(
          expenseId: 'e2',
          roomId: 'r1',
          dateKey: '2026-12-02',
          itemName: 'Sabzi',
          category: ExpenseCategory.vegetables,
          amount: 200,
          paidById: 'm2',
          // Sonu went to village -> excluded from Sabzi
          splitMemberIds: ['m1', 'm2'], // 100 each
        ),
      ];

      // Rahul: paid 900, share 400 -> +500
      // Amit: paid 200, share 400 -> -200
      // Sonu: paid 0, share 300 -> -300
      final summary = RoomSettlementCalculator.calculate(
        members: const [rahul, amit, sonu],
        expenses: expenses,
      );

      expect(summary.totalSpend, 1100.0);
      expect(summary.transfers.length, 2);
      expect(summary.transfers[0].fromMember.memberId, 'm3');
      expect(summary.transfers[0].toMember.memberId, 'm1');
      expect(summary.transfers[0].amount, 300.0);
      expect(summary.transfers[1].fromMember.memberId, 'm2');
      expect(summary.transfers[1].toMember.memberId, 'm1');
      expect(summary.transfers[1].amount, 200.0);
    });

    test('recording settlement payment clears corresponding debt', () {
      final expenses = [
        const RoomExpense(
          expenseId: 'e1',
          roomId: 'r1',
          dateKey: '2026-12-01',
          itemName: 'Gas',
          category: ExpenseCategory.gas,
          amount: 900,
          paidById: 'm1',
          splitMemberIds: ['m1', 'm2', 'm3'],
        ),
      ];
      final settlements = [
        const RoomSettlementRecord(
          settlementId: 's1',
          roomId: 'r1',
          fromMemberId: 'm2',
          toMemberId: 'm1',
          amount: 300,
          dateKey: '2026-12-05',
        ),
      ];

      final summary = RoomSettlementCalculator.calculate(
        members: const [rahul, amit, sonu],
        expenses: expenses,
        settlements: settlements,
      );

      expect(summary.transfers.length, 1);
      expect(summary.transfers.first.fromMember.memberId, 'm3');
      expect(summary.transfers.first.toMember.memberId, 'm1');
      expect(summary.transfers.first.amount, 300.0);
    });

    test('handles indivisible paise splits without rounding drift', () {
      final expenses = [
        const RoomExpense(
          expenseId: 'e1',
          roomId: 'r1',
          dateKey: '2026-12-01',
          itemName: 'Milk',
          category: ExpenseCategory.milk,
          amount: 100,
          paidById: 'm1',
          splitMemberIds: ['m1', 'm2', 'm3'],
        ),
      ];

      final summary = RoomSettlementCalculator.calculate(
        members: const [rahul, amit, sonu],
        expenses: expenses,
      );

      final netSum = summary.memberBalances.fold<double>(
        0.0,
        (sum, b) => sum + b.netBalance,
      );
      expect(netSum, closeTo(0.0, 0.001));
    });
  });
}
