import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/app/theme/app_theme.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/pages/room_book_page.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/widgets/archived_rooms_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/manage_room_sheet.dart';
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

Widget _wrapRoomBook({
  required SettingsController settings,
  required AttendanceController attendance,
  required RoomController rooms,
  required ChecklistController checklist,
  required UdhaarController udhaar,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SettingsController>.value(value: settings),
      ChangeNotifierProvider<AttendanceController>.value(value: attendance),
      ChangeNotifierProvider<RoomController>.value(value: rooms),
      ChangeNotifierProvider<ChecklistController>.value(value: checklist),
      ChangeNotifierProvider<UdhaarController>.value(value: udhaar),
    ],
    child: MaterialApp(
      theme: AppTheme.light(const Color(0xFFD97706)),
      home: const Scaffold(body: SafeArea(child: RoomBookPage())),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDir;

  setUp(() async {
    testDir = await Directory.systemTemp.createTemp('lebar_room_ui_test');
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

  testWidgets(
    'ManageRoomSheet renames and deletes active room on 360dp screen',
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
      late String room2Id;

      await tester.runAsync(() async {
        settings = SettingsController();
        attendance = AttendanceController();
        checklist = ChecklistController();
        udhaar = UdhaarController();
        rooms = RoomController();

        await rooms.createRoom(
          roomName: 'Main Room',
          initialMembers: const [(name: 'Raju', phone: '')],
        );
        final r2 = await rooms.createRoom(
          roomName: 'Temp Room',
          initialMembers: const [(name: 'Sonu', phone: '')],
        );
        room2Id = r2.roomId;

        final members = rooms.membersForRoom(room2Id);
        await rooms.saveExpense(
          roomId: room2Id,
          date: DateTime(2026, 12, 18),
          itemName: 'Ration',
          category: ExpenseCategory.ration,
          amount: 500,
          paidById: members.first.memberId,
          splitMemberIds: [members.first.memberId],
        );
      });

      await tester.pumpWidget(
        _wrapRoomBook(
          settings: settings,
          attendance: attendance,
          rooms: rooms,
          checklist: checklist,
          udhaar: udhaar,
        ),
      );
      await _pumpFrames(tester);

      expect(find.text('Temp Room'), findsOneWidget);
      await tester.tap(find.text('Temp Room'));
      await _pumpFrames(tester);
      expect(find.byType(ManageRoomSheet), findsOneWidget);

      await tester.ensureVisible(find.text('नाम बदलें'));
      await tester.tap(find.text('नाम बदलें'));
      await _pumpFrames(tester);

      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Temp Renamed',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'सेव करें'),
        ),
      );
      await _pumpFrames(tester);
      await tester.runAsync(() async {
        for (
          var i = 0;
          i < 40 && rooms.activeRoom?.roomName != 'Temp Renamed';
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
        await Future<void>.delayed(const Duration(milliseconds: 80));
      });
      expect(rooms.activeRoom?.roomName, 'Temp Renamed');
      await _pumpFrames(tester, count: 25);
      expect(find.text('Temp Renamed'), findsWidgets);

      await tester.ensureVisible(find.text('रूम डिलीट करें'));
      await tester.tap(find.text('रूम डिलीट करें'));
      await _pumpFrames(tester);
      expect(find.text('रूम हमेशा के लिए डिलीट करें?'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'हटाएँ'),
        ),
      );
      await _pumpFrames(tester);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.runAsync(() async {
        for (
          var i = 0;
          i < 40 &&
              (rooms.activeRooms.any((r) => r.roomId == room2Id) ||
                  LocalStore.readRoomGroups().any((g) => g.roomId == room2Id));
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      expect(rooms.activeRooms.any((r) => r.roomId == room2Id), isFalse);
      expect(rooms.membersForRoom(room2Id), isEmpty);
      expect(rooms.expensesForRoom(room2Id), isEmpty);
      await _pumpFrames(tester, count: 28);

      expect(find.byType(ManageRoomSheet), findsNothing);
      expect(find.text('Main Room'), findsOneWidget);
    },
  );

  testWidgets(
    'ArchivedRoomsSheet deletes archived room cleanly on 360dp screen',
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

      await tester.runAsync(() async {
        settings = SettingsController();
        attendance = AttendanceController();
        checklist = ChecklistController();
        udhaar = UdhaarController();
        rooms = RoomController();

        final oldRoom = await rooms.createRoom(
          roomName: 'Old Site Room',
          initialMembers: const [(name: 'Raju', phone: '')],
        );
        await rooms.closeAndArchiveRoom(
          roomId: oldRoom.roomId,
          cycleLabel: 'Dec 2026',
          startFreshCycle: false,
        );
      });

      await tester.pumpWidget(
        _wrapRoomBook(
          settings: settings,
          attendance: attendance,
          rooms: rooms,
          checklist: checklist,
          udhaar: udhaar,
        ),
      );
      await _pumpFrames(tester);

      expect(rooms.activeRoom, isNull);
      expect(rooms.archivedRooms.length, 1);

      await tester.tap(find.byIcon(LucideIcons.history));
      await _pumpFrames(tester);
      expect(find.byType(ArchivedRoomsSheet), findsOneWidget);
      expect(find.text('Old Site Room'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(ArchivedRoomsSheet),
          matching: find.byIcon(LucideIcons.trash2),
        ),
      );
      await _pumpFrames(tester);
      expect(find.text('रूम हमेशा के लिए डिलीट करें?'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'हटाएँ'),
        ),
      );
      await _pumpFrames(tester);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.runAsync(() async {
        for (
          var i = 0;
          i < 40 &&
              (rooms.archivedRooms.isNotEmpty ||
                  LocalStore.readRoomGroups().isNotEmpty);
          i++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 25));
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      expect(rooms.archivedRooms, isEmpty);
      await _pumpFrames(tester, count: 28);
      expect(find.text('अभी कोई पुराना महीना आर्काइव नहीं है'), findsOneWidget);
    },
  );
}
