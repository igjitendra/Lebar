import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/app/lebar_app.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/pages/reports_settings_page.dart';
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

  testWidgets('4-step onboarding flows into 3-tab HomeShell cleanly', (
    tester,
  ) async {
    // Compact 360dp phone size catches tight horizontal overflows reliably.
    tester.view.physicalSize = const Size(900, 1950);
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

    // Onboarding Screen 1: Welcome & Promises
    expect(find.text('लेबर बुक'), findsOneWidget);
    expect(find.text('100% फ्री, कोई सब्सक्रिप्शन नहीं'), findsOneWidget);

    await tester.tap(find.text('आगे बढ़ें'));
    await tester.pumpAndSettle();

    // Onboarding Screen 2: Attendance & Photo Proof Preview
    expect(find.text('हाजिरी, OT और पक्का फोटो प्रूफ'), findsOneWidget);

    await tester.tap(find.text('आगे बढ़ें'));
    await tester.pumpAndSettle();

    // Onboarding Screen 3: Room Split Preview
    expect(find.text('रूम का राशन और किराया, बराबर हिसाब'), findsOneWidget);

    await tester.tap(find.text('आगे बढ़ें'));
    await tester.pumpAndSettle();

    // Onboarding Screen 4: Salary Setup + Live Example
    expect(find.text('अपनी दिहाड़ी या सैलरी सेट करें'), findsOneWidget);
    expect(find.textContaining('₹16,600'), findsOneWidget);

    await tester.tap(find.text('लेबर बुक शुरू करें'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pumpAndSettle();

    // HomeShell shows all 3 tabs.
    expect(find.text('लेबर बुक'), findsWidgets);
    expect(find.text('रूम बुक'), findsOneWidget);
    expect(find.text('रिपोर्ट'), findsOneWidget);

    // Quick-mark today Present + +2h OT on Home Page -> ₹600 + ₹200 = ₹800.
    await tester.tap(find.text('हाजिर'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pumpAndSettle();
    expect(find.text('+2h OT'), findsOneWidget);

    await tester.tap(find.text('+2h OT'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('₹800'), findsWidgets);

    // Switch to Room Book tab.
    await tester.tap(find.text('रूम बुक'));
    await tester.pumpAndSettle();
    expect(find.text('अपना पहला रूम बुक बनाएँ'), findsOneWidget);
    expect(find.text('1. रूम और रूममेट्स जोड़ें'), findsOneWidget);

    // Switch to Reports tab.
    await tester.tap(find.text('रिपोर्ट'));
    await tester.pumpAndSettle();
    expect(find.text('रिपोर्ट और सेटिंग्स'), findsOneWidget);

    final footerFinder = find.text(
      'Lebar Book v1.0 • 100% ऑफ़लाइन और विज्ञापन-मुक्त',
    );
    await tester.scrollUntilVisible(
      footerFinder,
      250,
      scrollable: find.descendant(
        of: find.byType(ReportsSettingsPage),
        matching: find.byType(Scrollable),
      ),
    );
    expect(footerFinder, findsOneWidget);
  });
}
