import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/data/worker_profile.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/data/room_settlement_record.dart';

void main() {
  test('Indian currency formatter groups thousands and lakhs properly', () {
    expect(AppFormatters.formatInr(125450), '\u20B91,25,450');
    expect(AppFormatters.formatInr(-450), '-\u20B9450');
    expect(AppFormatters.formatInr(500, showPlus: true), '+\u20B9500');
    expect(AppFormatters.formatAsciiInr(18000), 'Rs. 18,000');
  });

  test('Date utils parse and format day keys accurately', () {
    final dt = DateTime(2026, 12, 13, 8, 30);
    expect(AppDateUtils.dayKey(dt), '2026-12-13');
    expect(AppDateUtils.monthKey(dt), '2026-12');
    expect(AppDateUtils.parseDayKey('2026-12-13'), DateTime(2026, 12, 13));
    expect(AppDateUtils.formatTimestampBanner(dt), '13 Dec 2026 - 08:30 AM');
  });

  test('Hive map round-trip serialization preserves all model fields', () {
    const entry = AttendanceEntry(
      dateKey: '2026-12-13',
      status: AttendanceStatus.halfDay,
      otHours: 2.5,
      advanceAmount: 500,
      note: 'Site B shuttering',
      photoPaths: ['/data/proofs/2026-12/p1.jpg'],
      dailyRateSnapshot: 650,
      otRateSnapshot: 110,
      wageTypeSnapshot: WageType.daily,
      updatedAtMs: 1700000000000,
    );
    final entryDecoded = AttendanceEntry.fromMap(entry.toMap());
    expect(entryDecoded.dateKey, entry.dateKey);
    expect(entryDecoded.status, AttendanceStatus.halfDay);
    expect(entryDecoded.otHours, 2.5);
    expect(entryDecoded.advanceAmount, 500);
    expect(entryDecoded.photoPaths, ['/data/proofs/2026-12/p1.jpg']);
    expect(entryDecoded.dailyRateSnapshot, 650);

    const room = RoomGroup(
      roomId: 'r1',
      roomName: 'Noida Sec 62',
      roomCode: '482910',
      createdAtMs: 1700000000000,
      isArchived: true,
      archivedAtMs: 1700005000000,
      cycleLabel: 'December 2026',
    );
    final roomDecoded = RoomGroup.fromMap(room.toMap());
    expect(roomDecoded.roomCode, '482910');
    expect(roomDecoded.isArchived, true);
    expect(roomDecoded.cycleLabel, 'December 2026');

    const member = RoomMember(
      memberId: 'm1',
      roomId: 'r1',
      name: 'Rahul',
      phone: '9876543210',
    );
    expect(RoomMember.fromMap(member.toMap()).name, 'Rahul');

    const expense = RoomExpense(
      expenseId: 'e1',
      roomId: 'r1',
      dateKey: '2026-12-13',
      itemName: 'Atta',
      category: ExpenseCategory.ration,
      amount: 420,
      paidById: 'm1',
      splitMemberIds: ['m1', 'm2'],
    );
    expect(
      RoomExpense.fromMap(expense.toMap()).category,
      ExpenseCategory.ration,
    );

    const settlement = RoomSettlementRecord(
      settlementId: 's1',
      roomId: 'r1',
      fromMemberId: 'm2',
      toMemberId: 'm1',
      amount: 210,
      dateKey: '2026-12-14',
    );
    expect(RoomSettlementRecord.fromMap(settlement.toMap()).amount, 210);

    const worker = WorkerProfile(
      workerId: 'w1',
      name: 'Ramesh',
      role: 'Mason',
      wageType: WageType.daily,
      baseRate: 750,
      otRateMode: OtRateMode.double2x,
      shiftHours: 8,
    );
    final decodedWorker = WorkerProfile.fromMap(worker.toMap());
    expect(decodedWorker.name, 'Ramesh');
    expect(decodedWorker.baseRate, 750);
    expect(decodedWorker.otRateMode, OtRateMode.double2x);
    expect(AttendanceStatus.fromName('PH'), AttendanceStatus.paidHoliday);
  });
}
