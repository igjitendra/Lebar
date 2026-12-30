import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/core/calc/salary_ledger.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/lebar_book/data/salary_payment.dart';

SalaryPayment _pay(String month, double amount, {String day = '05'}) =>
    SalaryPayment(
      paymentId: 'p_${month}_$amount',
      monthKey: month,
      dateKey: '$month-$day',
      amount: amount,
    );

void main() {
  // Simple fake: every month earns 10,000 net.
  double flat(int y, int m) => 10000;

  group('SalaryLedger', () {
    test('no payments → no carry-forward, closing = month net', () {
      final l = SalaryLedger.forMonth(
        year: 2026,
        month: 12,
        payments: const [],
        netPayableForMonth: flat,
      );
      expect(l.openingBalance, 0);
      expect(l.monthNetPayable, 10000);
      expect(l.monthPaid, 0);
      expect(l.closingBalance, 10000);
      expect(l.isSettled, isFalse);
    });

    test('carry-forward starts from first payment month only', () {
      final l = SalaryLedger.forMonth(
        year: 2026,
        month: 12,
        payments: [_pay('2026-10', 8000), _pay('2026-11', 9000)],
        netPayableForMonth: flat,
      );
      // Oct pending 2000 + Nov pending 1000; months before Oct ignored.
      expect(l.openingBalance, 3000);
      expect(l.totalDue, 13000);
      expect(l.closingBalance, 13000);
    });

    test(
      'payments in target month reduce closing & are listed newest first',
      () {
        final l = SalaryLedger.forMonth(
          year: 2026,
          month: 11,
          payments: [
            _pay('2026-11', 4000, day: '10'),
            _pay('2026-11', 6000, day: '20'),
          ],
          netPayableForMonth: flat,
        );
        expect(l.monthPaid, 10000);
        expect(l.closingBalance, 0);
        expect(l.isSettled, isTrue);
        expect(l.payments.first.dateKey, '2026-11-20');
      },
    );

    test('overpayment carries forward as negative balance', () {
      final l = SalaryLedger.forMonth(
        year: 2026,
        month: 12,
        payments: [_pay('2026-11', 12000)],
        netPayableForMonth: flat,
      );
      expect(l.openingBalance, -2000);
      expect(l.closingBalance, 8000);
    });

    test('payments for later months do not affect an earlier month', () {
      final l = SalaryLedger.forMonth(
        year: 2026,
        month: 9,
        payments: [_pay('2026-11', 5000)],
        netPayableForMonth: flat,
      );
      expect(l.openingBalance, 0);
      expect(l.monthPaid, 0);
    });
  });

  test('SalaryPayment map round-trip & legacy monthKey fallback', () {
    const p = SalaryPayment(
      paymentId: 'pay_1',
      workerId: 'w_1',
      monthKey: '2026-03',
      dateKey: '2026-04-05',
      amount: 15500.5,
      note: 'UPI',
      createdAtMs: 42,
    );
    final back = SalaryPayment.fromMap(p.toMap());
    expect(back.paymentId, 'pay_1');
    expect(back.workerId, 'w_1');
    expect(back.monthKey, '2026-03');
    expect(back.dateKey, '2026-04-05');
    expect(back.amount, 15500.5);
    expect(back.note, 'UPI');
    expect(back.createdAtMs, 42);

    final legacy = SalaryPayment.fromMap({
      'paymentId': 'x',
      'dateKey': '2026-05-02',
      'amount': 100,
    });
    expect(legacy.monthKey, '2026-05');
  });

  test('salary payments survive backup export & restore', () async {
    final dir = await Directory.systemTemp.createTemp('lebar_ledger_test');
    await LocalStore.init(testDir: dir.path);
    await LocalStore.writeSalaryPayment(_pay('2026-11', 7000));

    final payload = LocalStore.exportBackupPayload();
    expect((payload['salaryPayments'] as List).length, 1);

    await LocalStore.removeSalaryPayment('p_2026-11_7000.0');
    expect(LocalStore.readSalaryPayments(), isEmpty);

    await LocalStore.restoreBackupPayload(Map<String, dynamic>.from(payload));
    final restored = LocalStore.readSalaryPayments();
    expect(restored.length, 1);
    expect(restored.single.amount, 7000);
  });
}
