import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/tools/data/budget_plan.dart';
import 'package:lebar_book/features/tools/data/budget_transaction.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDir;

  setUp(() async {
    testDir = await Directory.systemTemp.createTemp('lebar_budget_test');
    await LocalStore.init(testDir: testDir.path);
  });

  tearDown(() async {
    await Hive.close().timeout(
      const Duration(seconds: 2),
      onTimeout: () => const <void>[],
    );
    try {
      if (testDir.existsSync()) {
        testDir.deleteSync(recursive: true);
      }
    } on FileSystemException {
      // Ignore locked temp files on teardown.
    }
  });

  group('BudgetCalculator & BudgetController', () {
    test(
      'computeMonthlySnapshot auto-syncs work income and personal room share accurately',
      () {
        const members = [
          RoomMember(memberId: 'm1', roomId: 'r1', name: 'Rahul'),
          RoomMember(memberId: 'm2', roomId: 'r1', name: 'Amit'),
          RoomMember(memberId: 'm3', roomId: 'r1', name: 'Sonu'),
        ];
        const roomExpenses = [
          RoomExpense(
            expenseId: 'e1',
            roomId: 'r1',
            dateKey: '2026-12-05',
            itemName: 'Ration',
            category: ExpenseCategory.ration,
            amount: 900,
            paidById: 'm2',
            splitMemberIds: ['m1', 'm2', 'm3'], // Rahul share = 300
          ),
          RoomExpense(
            expenseId: 'e2',
            roomId: 'r1',
            dateKey: '2026-12-10',
            itemName: 'Gas',
            category: ExpenseCategory.gas,
            amount: 800,
            paidById: 'm2',
            splitMemberIds: ['m2', 'm3'], // Rahul excluded = 0
          ),
        ];

        const cfg = MonthlyBudgetConfig(
          monthKey: '2026-12',
          monthlyLimit: 6000,
          savingsTarget: 5000,
          syncSalaryIncome: true,
          syncRoomExpense: true,
          selfMemberId: 'm1',
          categoryLimits: {'foodRation': 1500},
        );

        const txs = [
          BudgetTransaction(
            txId: 't1',
            type: BudgetTxType.expense,
            category: BudgetCategory.foodRation,
            title: 'Sabzi',
            amount: 1800, // exceeds 1500 cap
            dateKey: '2026-12-15',
          ),
          BudgetTransaction(
            txId: 't2',
            type: BudgetTxType.income,
            category: BudgetCategory.extraIncome,
            title: 'Bonus',
            amount: 1000,
            dateKey: '2026-12-16',
          ),
        ];

        final snap = BudgetCalculator.computeMonthlySnapshot(
          year: 2026,
          month: 12,
          config: cfg,
          allTransactions: txs,
          bills: const [
            FixedBillItem(billId: 'b1', title: 'Recharge', amount: 299),
          ],
          workEarningsGross: 12000,
          roomExpenses: roomExpenses,
          roomMembers: members,
          now: DateTime(2026, 12, 20), // 12 remaining days in Dec
        );

        expect(snap.syncedWorkIncome, 12000);
        expect(snap.manualIncome, 1000);
        expect(snap.totalIncome, 13000);
        expect(snap.syncedRoomShare, 300);
        expect(snap.manualExpense, 1800);
        expect(snap.totalSpent, 2100);
        expect(snap.effectiveLimit, 6000);
        expect(snap.remainingBudget, 3900);
        expect(snap.netBalance, 10900);
        expect(snap.remainingDays, 12);
        expect(snap.dailySafeSpend, 325.0);
        expect(snap.unpaidBillsTotal, 299);
        expect(snap.paidBillsCount, 0);

        final foodRow = snap.categoryBreakdowns.firstWhere(
          (b) => b.category == BudgetCategory.foodRation,
        );
        expect(foodRow.spent, 1800);
        expect(foodRow.isOverLimit, isTrue);

        final roomRow = snap.categoryBreakdowns.firstWhere(
          (b) => b.category == BudgetCategory.rentRoom,
        );
        expect(roomRow.spent, 300);
        expect(roomRow.syncedPart, 300);

        // Turning off sync toggles zeros out synced values cleanly.
        final manualOnly = BudgetCalculator.computeMonthlySnapshot(
          year: 2026,
          month: 12,
          config: cfg.copyWith(syncSalaryIncome: false, syncRoomExpense: false),
          allTransactions: txs,
          bills: const [],
          workEarningsGross: 12000,
          roomExpenses: roomExpenses,
          roomMembers: members,
        );
        expect(manualOnly.syncedWorkIncome, 0);
        expect(manualOnly.syncedRoomShare, 0);
        expect(manualOnly.totalIncome, 1000);
        expect(manualOnly.totalSpent, 1800);
      },
    );

    test(
      'BudgetController bills, savings goals, deposits & backup round-trip work without double counting',
      () async {
        final ctrl = BudgetController();
        ctrl.setSelectedMonth(2026, 12);

        await ctrl.saveConfig(
          const MonthlyBudgetConfig(
            monthKey: '2026-12',
            monthlyLimit: 10000,
            savingsTarget: 3000,
            categoryLimits: {'transport': 1200},
          ),
        );

        await ctrl.saveBill(
          title: 'Room Rent',
          amount: 2500,
          category: BudgetCategory.rentRoom,
          dueDay: 5,
        );
        expect(ctrl.bills.length, 1);

        // Marking bill paid links 1 expense tx; unmarking deletes that tx cleanly.
        await ctrl.toggleBillPaid(ctrl.bills.first, year: 2026, month: 12);
        expect(ctrl.bills.first.isPaidForMonth('2026-12'), isTrue);
        expect(ctrl.allTransactions.length, 1);
        expect(ctrl.allTransactions.first.amount, 2500);

        await ctrl.toggleBillPaid(ctrl.bills.first, year: 2026, month: 12);
        expect(ctrl.bills.first.isPaidForMonth('2026-12'), isFalse);
        expect(ctrl.allTransactions, isEmpty);

        // Mark paid again so backup preserves it.
        await ctrl.toggleBillPaid(ctrl.bills.first, year: 2026, month: 12);

        await ctrl.saveGoal(
          title: 'Bike Fund',
          targetAmount: 50000,
          initialSaved: 1000,
        );
        expect(ctrl.goals.length, 1);

        await ctrl.depositToGoal(
          ctrl.goals.first,
          500,
          recordAsExpense: true,
        );
        expect(ctrl.goals.first.savedAmount, 1500);
        expect(ctrl.allTransactions.length, 2);

        // Full LocalStore backup & restore round-trip.
        final payload = LocalStore.exportBackupPayload();
        expect(payload['version'], 4);
        await LocalStore.restoreBackupPayload(payload);

        final reloaded = BudgetController();
        expect(reloaded.allTransactions.length, 2);
        expect(reloaded.bills.length, 1);
        expect(reloaded.bills.first.isPaidForMonth('2026-12'), isTrue);
        expect(reloaded.goals.single.savedAmount, 1500);
        expect(reloaded.configForMonth('2026-12').monthlyLimit, 10000);
      },
    );
  });
}
