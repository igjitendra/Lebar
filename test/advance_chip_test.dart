import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/app/lebar_app.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/state/checklist_controller.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';
import 'package:lebar_book/services/widget_bridge_service.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory testDir;

  setUp(() async {
    QuickActionHub.instance.reset();
    testDir = await Directory.systemTemp.createTemp('lebar_adv_test');
    await LocalStore.init(testDir: testDir.path);
  });

  tearDown(() async {
    QuickActionHub.instance.reset();
    await Hive.close().timeout(
      const Duration(seconds: 2),
      onTimeout: () => const <void>[],
    );
    try {
      if (testDir.existsSync()) testDir.deleteSync(recursive: true);
    } on FileSystemException {
      // ignore
    }
  });

  testWidgets('₹ Advance button shows before today is marked and opens the advance field', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1950);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    late SettingsController settings;
    late AttendanceController attendance;
    await tester.runAsync(() async {
      settings = SettingsController();
      await settings.completeOnboarding(
        languageCode: 'hi',
        userName: '',
        wageType: WageType.daily,
        baseRate: 700,
        otRatePerHour: 100,
      );
      attendance = AttendanceController();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsController>.value(value: settings),
          ChangeNotifierProvider<AttendanceController>.value(value: attendance),
          ChangeNotifierProvider<RoomController>(create: (_) => RoomController()),
          ChangeNotifierProvider<ChecklistController>(
            create: (_) => ChecklistController(),
          ),
          ChangeNotifierProvider<UdhaarController>(
            create: (_) => UdhaarController(),
          ),
          ChangeNotifierProvider<BudgetController>(
            create: (_) => BudgetController(),
          ),
        ],
        child: const LebarApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    // Nothing marked today: OT buttons hidden, advance button visible.
    expect(find.text('+1h OT'), findsNothing);
    expect(find.text('₹ खर्ची'), findsOneWidget);

    await tester.tap(find.text('₹ खर्ची'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('खर्ची / एडवांस (₹)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
