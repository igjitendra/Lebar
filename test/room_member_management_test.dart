import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/app/theme/app_theme.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/pages/room_book_page.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/sync/room_sync_codec.dart';
import 'package:lebar_book/features/room_book/widgets/manage_room_sheet.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/state/checklist_controller.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

Future<void> _pumpFrames(WidgetTester tester, {int count = 8}) async {
  await tester.pump();
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDir;

  setUp(() async {
    testDir = await Directory.systemTemp.createTemp('lebar_member_mgmt_test');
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

  test(
    'RoomController renames member, deletes linked member cleanly & syncs deletedMemberIds tombstones',
    () async {
      final ctrl = RoomController();
      final room = await ctrl.createRoom(
        roomName: 'Site B Room',
        initialMembers: const [
          (name: 'Rahul', phone: ''),
          (name: 'Amit', phone: ''),
          (name: 'Sonu', phone: ''),
        ],
      );
      final oldCode = room.roomCode;
      final newCode = await ctrl.regenerateRoomCode(room.roomId);
      expect(newCode, isNotNull);
      expect(newCode!.length, 6);
      expect(ctrl.activeRoom!.roomCode, newCode);
      if (oldCode != newCode) {
        expect(ctrl.activeRoom!.roomCode, isNot(oldCode));
      }

      final members = ctrl.membersForRoom(room.roomId);
      final rahul = members.firstWhere((m) => m.name == 'Rahul');
      final amit = members.firstWhere((m) => m.name == 'Amit');
      final sonu = members.firstWhere((m) => m.name == 'Sonu');

      // Rename member & update phone.
      final ok = await ctrl.updateMember(
        memberId: rahul.memberId,
        name: 'Rahul Kumar',
        phone: '9876543210',
      );
      expect(ok, isTrue);
      expect(
        ctrl
            .membersForRoom(room.roomId)
            .firstWhere((m) => m.memberId == rahul.memberId)
            .name,
        'Rahul Kumar',
      );

      // Add expense paid by Amit split among all 3 (₹900 -> ₹300 each)
      await ctrl.saveExpense(
        roomId: room.roomId,
        date: DateTime(2026, 12, 18),
        itemName: 'Ration',
        category: ExpenseCategory.ration,
        amount: 900,
        paidById: amit.memberId,
        splitMemberIds: [rahul.memberId, amit.memberId, sonu.memberId],
      );
      // Add expense paid by Sonu (₹300) + settlement from Sonu to Amit (₹100)
      await ctrl.saveExpense(
        roomId: room.roomId,
        date: DateTime(2026, 12, 19),
        itemName: 'Tea',
        category: ExpenseCategory.other,
        amount: 300,
        paidById: sonu.memberId,
        splitMemberIds: [rahul.memberId, amit.memberId],
      );
      await ctrl.recordSettlementPayment(
        roomId: room.roomId,
        fromMemberId: sonu.memberId,
        toMemberId: amit.memberId,
        amount: 100,
      );

      final statsBefore = ctrl.memberUsageStats(room.roomId, sonu.memberId);
      expect(statsBefore.expenseCount, 2);
      expect(statsBefore.settlementCount, 1);

      // Delete Sonu permanently -> splits recalculate cleanly on remaining 2 members!
      await ctrl.deleteMember(room.roomId, sonu.memberId);

      final remainingMembers = ctrl.membersForRoom(room.roomId);
      expect(remainingMembers.length, 2);
      expect(
        remainingMembers.any((m) => m.memberId == sonu.memberId),
        isFalse,
      );

      // Sonu's paid expense & settlement were cleaned; Amit's ₹900 ration split among 2 -> ₹450 each!
      final remainingExpenses = ctrl.expensesForRoom(room.roomId);
      expect(remainingExpenses.length, 1);
      expect(remainingExpenses.single.amount, 900);
      expect(remainingExpenses.single.splitMemberIds, [
        rahul.memberId,
        amit.memberId,
      ]);
      expect(ctrl.settlementsForRoom(room.roomId), isEmpty);

      final summary = ctrl.summaryForRoom(room.roomId);
      // No phantom 'Member' placeholder created!
      expect(summary.memberBalances.length, 2);
      expect(summary.transfers.single.fromMember.name, 'Rahul Kumar');
      expect(summary.transfers.single.toMember.name, 'Amit');
      expect(summary.transfers.single.amount, 450);

      // Tombstone preserves deletion across compact sync bundle round-trip!
      final bundle = ctrl.exportRoomBundle(room.roomId)!;
      final compact = bundle.toCompactMap();
      final decoded = RoomSyncBundle.fromCompactMap(compact)!;
      expect(decoded.room.deletedMemberIds, contains(sonu.memberId));

      // Stale remote bundle containing Sonu must NOT resurrect Sonu after merge!
      await ctrl.mergeRoomBundle(
        RoomSyncBundle(
          room: RoomGroup(
            roomId: room.roomId,
            roomName: 'Site B Room',
            roomCode: newCode,
            createdAtMs: room.createdAtMs,
          ),
          members: [
            RoomMember(
              memberId: sonu.memberId,
              roomId: room.roomId,
              name: 'Sonu',
            ),
          ],
          expenses: const [],
          settlements: const [],
        ),
      );
      expect(
        ctrl
            .membersForRoom(room.roomId)
            .any((m) => m.memberId == sonu.memberId),
        isFalse,
      );
    },
  );

  testWidgets(
    'ManageRoomSheet edits member name/phone & deletes unused member on 360dp screen',
    timeout: const Timeout(Duration(seconds: 30)),
    (tester) async {
      tester.view.physicalSize = const Size(900, 1950);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      late SettingsController settings;
      late AttendanceController attendance;
      late RoomController rooms;
      late ChecklistController checklist;
      late UdhaarController udhaar;
      late BudgetController budget;

      await tester.runAsync(() async {
        settings = SettingsController();
        attendance = AttendanceController();
        checklist = ChecklistController();
        udhaar = UdhaarController();
        budget = BudgetController();
        rooms = RoomController();

        await rooms.createRoom(
          roomName: 'Room 12',
          initialMembers: const [
            (name: 'Raju', phone: ''),
            (name: 'Sonu', phone: ''),
          ],
        );
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SettingsController>.value(value: settings),
            ChangeNotifierProvider<AttendanceController>.value(
              value: attendance,
            ),
            ChangeNotifierProvider<RoomController>.value(value: rooms),
            ChangeNotifierProvider<ChecklistController>.value(value: checklist),
            ChangeNotifierProvider<UdhaarController>.value(value: udhaar),
            ChangeNotifierProvider<BudgetController>.value(value: budget),
          ],
          child: MaterialApp(
            theme: AppTheme.light(const Color(0xFFD97706)),
            home: const Scaffold(body: SafeArea(child: RoomBookPage())),
          ),
        ),
      );
      await _pumpFrames(tester);

      // Open ManageRoomSheet from header
      await tester.tap(find.text('Room 12'));
      await _pumpFrames(tester);
      expect(find.byType(ManageRoomSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ManageRoomSheet),
          matching: find.text('Raju'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(ManageRoomSheet),
          matching: find.text('Sonu'),
        ),
        findsOneWidget,
      );

      // Edit first member (Raju -> Rajesh)
      final editButtons = find.descendant(
        of: find.byType(ManageRoomSheet),
        matching: find.byIcon(LucideIcons.pencil),
      );
      // index 0 is room header pencil; index 1 is Raju's pencil button
      await tester.ensureVisible(editButtons.at(1));
      await tester.tap(editButtons.at(1));
      await _pumpFrames(tester);
      expect(find.text('सदस्य का नाम / नंबर बदलें'), findsOneWidget);

      final dialogFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(dialogFields.at(0), 'Rajesh');
      await tester.enterText(dialogFields.at(1), '9876500000');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'सेव करें'),
        ),
      );
      await _pumpFrames(tester);
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 60));
      });
      await _pumpFrames(tester);
      expect(
        find.descendant(
          of: find.byType(ManageRoomSheet),
          matching: find.text('Rajesh'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(ManageRoomSheet),
          matching: find.text('9876500000'),
        ),
        findsOneWidget,
      );
      expect(find.text('Raju'), findsNothing);

      // Delete second unused member (Sonu)
      final deleteMemberIcons = find.descendant(
        of: find.byType(ManageRoomSheet),
        matching: find.byIcon(LucideIcons.trash2),
      );
      // index 0 is Rajesh's trash icon, index 1 is Sonu's trash icon
      await tester.ensureVisible(deleteMemberIcons.at(1));
      await tester.tap(deleteMemberIcons.at(1));
      await _pumpFrames(tester);
      expect(find.text('सदस्य हटाएँ?'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'हटाएँ'),
        ),
      );
      await _pumpFrames(tester);
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 60));
      });
      await _pumpFrames(tester);

      expect(find.text('Sonu'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ManageRoomSheet),
          matching: find.text('Rajesh'),
        ),
        findsOneWidget,
      );
    },
  );
}
