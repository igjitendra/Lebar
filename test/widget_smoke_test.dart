import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/app/lebar_app.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDir;

  setUp(() async {
    testDir = await Directory.systemTemp.createTemp('lebar_book_test');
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

  testWidgets('Onboarding leads to 3-tab HomeShell', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    late SettingsController settings;
    await tester.runAsync(() async {
      settings = SettingsController();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsController>.value(value: settings),
          ChangeNotifierProvider(create: (_) => AttendanceController()),
          ChangeNotifierProvider(create: (_) => RoomController()),
        ],
        child: const LebarApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Onboarding screen is shown initially in Hindi.
    expect(find.text('लेबर बुक में आपका स्वागत है'), findsOneWidget);

    await tester.ensureVisible(find.text('ऐप शुरू करें'));
    await tester.tap(find.text('ऐप शुरू करें'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pumpAndSettle();

    // HomeShell shows all 3 tabs.
    expect(find.text('लेबर बुक'), findsWidgets);
    expect(find.text('रूम बुक'), findsOneWidget);
    expect(find.text('रिपोर्ट'), findsOneWidget);

    // Switch to Room Book tab.
    await tester.tap(find.text('रूम बुक'));
    await tester.pumpAndSettle();
    expect(find.text('अपना पहला रूम बुक बनाएँ'), findsOneWidget);

    // Switch to Reports tab.
    await tester.tap(find.text('रिपोर्ट'));
    await tester.pumpAndSettle();
    expect(find.text('रिपोर्ट और सेटिंग्स'), findsOneWidget);
  });
}
