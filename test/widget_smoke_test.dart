import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/app/lebar_app.dart';
import 'package:lebar_book/app/theme/app_theme.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/widgets/qr_code_box.dart';
import 'package:lebar_book/core/widgets/review_prompt_dialog.dart';
import 'package:lebar_book/core/widgets/update_dialog.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/pages/lebar_book_page.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/lebar_book/widgets/day_entry_sheet.dart';
import 'package:lebar_book/features/reports_settings/pages/reports_settings_page.dart';
import 'package:lebar_book/features/reports_settings/pages/settings_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/pages/room_book_page.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/widgets/add_expense_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/room_qr_sync_sheet.dart';
import 'package:lebar_book/features/tools/pages/tools_page.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/state/checklist_controller.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';
import 'package:lebar_book/features/tools/widgets/add_budget_tx_sheet.dart';
import 'package:lebar_book/features/tools/widgets/add_udhaar_sheet.dart';
import 'package:lebar_book/features/tools/widgets/checklist_share_card.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:lebar_book/services/widget_bridge_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDir;

  setUp(() async {
    QuickActionHub.instance.reset();
    testDir = await Directory.systemTemp.createTemp('lebar_book_test');
    await LocalStore.init(testDir: testDir.path);
  });

  tearDown(() async {
    QuickActionHub.instance.reset();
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

  testWidgets('4-step onboarding flows into upgraded 3 tabs, Room Pro & SettingsPage', (
    tester,
  ) async {
    // Compact 360dp phone size catches tight horizontal overflows reliably.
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
      final today = DateTime.now();
      final startDay = today.day >= 4 ? 1 : 10;
      final d1 = DateTime(today.year, today.month, startDay);
      final d2 = DateTime(today.year, today.month, startDay + 1);
      await attendance.saveEntry(
        date: d1,
        status: AttendanceStatus.present,
        otHours: 1,
        advanceAmount: 0,
        note: '',
        photoPaths: const [],
        settings: settings,
      );
      await attendance.saveEntry(
        date: d2,
        status: AttendanceStatus.paidHoliday,
        otHours: 0,
        advanceAmount: 0,
        note: '',
        photoPaths: const [],
        settings: settings,
      );
      rooms = RoomController();
      final room = await rooms.createRoom(
        roomName: 'Noida Room 62',
        initialMembers: const [
          (name: 'Rahul', phone: ''),
          (name: 'Amit', phone: ''),
        ],
      );
      final memberIds = rooms.membersForRoom(room.roomId);
      await rooms.saveExpense(
        roomId: room.roomId,
        date: DateTime(2026, 12, 10),
        itemName: 'Atta Dal',
        category: ExpenseCategory.ration,
        amount: 1000,
        paidById: memberIds.first.memberId,
        splitMemberIds: memberIds.map((m) => m.memberId).toList(),
      );
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsController>.value(value: settings),
          ChangeNotifierProvider<AttendanceController>.value(value: attendance),
          ChangeNotifierProvider<RoomController>.value(value: rooms),
          ChangeNotifierProvider<ChecklistController>.value(value: checklist),
          ChangeNotifierProvider<UdhaarController>.value(value: udhaar),
          ChangeNotifierProvider<BudgetController>.value(value: budget),
        ],
        child: const LebarApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Onboarding Screen 1 -> 4
    expect(find.text('लेबर बुक'), findsOneWidget);
    expect(find.text('100% फ्री, कोई सब्सक्रिप्शन नहीं'), findsOneWidget);

    await tester.tap(find.text('आगे बढ़ें'));
    await tester.pumpAndSettle();
    expect(find.text('हाजिरी, OT और पक्का फोटो प्रूफ'), findsOneWidget);

    await tester.tap(find.text('आगे बढ़ें'));
    await tester.pumpAndSettle();
    expect(find.text('रूम का राशन और किराया, बराबर हिसाब'), findsOneWidget);

    await tester.tap(find.text('आगे बढ़ें'));
    await tester.pumpAndSettle();
    expect(find.text('अपनी दिहाड़ी या सैलरी सेट करें'), findsOneWidget);
    expect(find.textContaining('₹16,600'), findsOneWidget);

    await tester.tap(find.text('लेबर बुक शुरू करें'));
    await tester.runAsync(() async {
      for (var i = 0; i < 40 && !settings.onboardingDone; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    // HomeShell shows all 4 tabs + Paid Off.
    expect(find.text('लेबर बुक'), findsWidgets);
    expect(find.text('रूम बुक'), findsOneWidget);
    expect(find.text('टूल्स'), findsOneWidget);
    expect(find.text('रिपोर्ट'), findsOneWidget);
    expect(find.text('पेड ऑफ'), findsOneWidget);

    // Quick-mark today Present + +2h OT on Home Page -> total increases by ₹600 + ₹200.
    await tester.tap(find.text('हाजिर'));
    await tester.runAsync(() async {
      final today = DateTime.now();
      for (var i = 0; i < 40 && attendance.entryForDate(today) == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('+2h OT'), findsOneWidget);

    await tester.tap(find.text('+2h OT'));
    await tester.runAsync(() async {
      final today = DateTime.now();
      for (
        var i = 0;
        i < 40 && (attendance.entryForDate(today)?.otHours ?? 0) < 2;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.textContaining('₹2,'), findsWidgets);

    // Scroll down to reveal Streak Calendar footer & open Bulk Mark Sheet.
    final homeScrollable = find.descendant(
      of: find.byType(LebarBookPage),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.scrollUntilVisible(
      find.text('एक साथ'),
      220,
      scrollable: homeScrollable,
    );
    await tester.ensureVisible(find.text('एक साथ'));
    await tester.pumpAndSettle();
    await tester.drag(homeScrollable, const Offset(0, -140));
    await tester.pumpAndSettle();
    expect(find.text('एक साथ'), findsOneWidget);
    await tester.tap(find.text('एक साथ'));
    await tester.pumpAndSettle();
    expect(find.text('1 से आज तक'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();

    // Switch to Room Book tab & verify Hero breakdown + category filter.
    await tester.tap(find.text('रूम बुक'));
    await tester.pumpAndSettle();
    expect(find.text('Noida Room 62'), findsOneWidget);
    expect(find.text('राशन ₹1,000 (100%)'), findsOneWidget);

    // Open Room QR Share & Live Sync sheet cleanly on 360dp screen.
    await tester.tap(find.byIcon(LucideIcons.qrCode));
    await tester.pumpAndSettle();
    expect(find.byType(RoomQrSyncSheet), findsOneWidget);
    expect(find.byType(QrCodeBox), findsOneWidget);
    Navigator.of(tester.element(find.byType(RoomQrSyncSheet))).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Atta Dal'),
      220,
      scrollable: find.descendant(
        of: find.byType(RoomBookPage),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      ),
    );
    expect(find.text('Atta Dal'), findsOneWidget);
    expect(find.text('राशन (1)'), findsOneWidget);

    // Switch to Tools tab: verify Udhaar, Checklist Share Card & Budget Planner on 360dp screen.
    await tester.tap(find.text('टूल्स'));
    await tester.pumpAndSettle();
    expect(find.text('टूल्स व बजट'), findsOneWidget);
    expect(find.text('उधार'), findsOneWidget);
    expect(find.text('चेकलिस्ट'), findsOneWidget);
    expect(find.text('बजट'), findsOneWidget);

    await tester.tap(find.text('+ उधार दिया'));
    await tester.pumpAndSettle();
    expect(find.byType(AddUdhaarSheet), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'व्यक्ति / लेबर का नाम'),
      'Ramesh',
    );
    await tester.enterText(find.widgetWithText(TextField, 'रकम (₹)'), '500');
    await tester.tap(find.widgetWithText(FilledButton, 'सेव करें'));
    await tester.runAsync(() async {
      for (var i = 0; i < 40 && udhaar.allEntries.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('Ramesh'), findsOneWidget);
    expect(find.text('₹500'), findsWidgets);
    // Let the floating entry-saved toast dismiss naturally before interacting lower down.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('चेकलिस्ट'));
    await tester.pumpAndSettle();
    expect(find.text('खरीददारी चेकलिस्ट'), findsOneWidget);
    await tester.tap(find.text('आटा').first);
    await tester.runAsync(() async {
      for (var i = 0; i < 40 && checklist.items.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('0/1 खरीदा'), findsOneWidget);

    await tester.drag(
      find.descendant(
        of: find.byType(ToolsPage),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      ),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('आटा').last);
    await tester.runAsync(() async {
      for (var i = 0; i < 40 && checklist.doneCount == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('1/1 खरीदा'), findsOneWidget);
    expect(find.text('रूम खर्चा में जोड़ें'), findsOneWidget);

    // Open Checklist Share Card dialog & verify Visual Card + Text + Copy actions.
    await tester.scrollUntilVisible(
      find.text('शेयर करें'),
      -200,
      scrollable: find.descendant(
        of: find.byType(ToolsPage),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      ),
    );
    await tester.tap(find.text('शेयर करें'));
    await tester.pumpAndSettle();
    expect(find.byType(ChecklistShareCardDialog), findsOneWidget);
    expect(find.text('पर्ची कार्ड'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();

    // Switch to Budget Planner tab & record a manual expense cleanly.
    await tester.scrollUntilVisible(
      find.text('बजट'),
      -200,
      scrollable: find.descendant(
        of: find.byType(ToolsPage),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      ),
    );
    await tester.tap(find.text('बजट'));
    await tester.pumpAndSettle();
    expect(find.text('+ खर्च'), findsOneWidget);
    await tester.tap(find.text('+ खर्च'));
    await tester.pumpAndSettle();
    expect(find.byType(AddBudgetTxSheet), findsOneWidget);
    await tester.tap(find.text('+₹200'));
    await tester.pumpAndSettle();
    final budgetSaveBtn = find.widgetWithText(FilledButton, 'सेव करें');
    await tester.ensureVisible(budgetSaveBtn);
    await tester.pumpAndSettle();
    await tester.tap(budgetSaveBtn);
    await tester.runAsync(() async {
      for (var i = 0; i < 40 && budget.allTransactions.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('खर्च ब्रेकडाउन'), findsOneWidget);

    // Switch to Reports tab (Streak Analytics) & switch period to 1Y.
    await tester.tap(find.text('रिपोर्ट'));
    await tester.pumpAndSettle();
    expect(find.text('हाजिरी दर'), findsOneWidget);
    expect(find.text('हाजिरी हीटमैप'), findsOneWidget);

    await tester.tap(find.text('1 साल'));
    await tester.pumpAndSettle();
    expect(find.text('कमाई बनाम खर्च'), findsOneWidget);

    // Open Settings via top SettingsIconButton and verify footer & no overflow.
    await tester.tap(
      find.descendant(
        of: find.byType(ReportsSettingsPage),
        matching: find.byType(SettingsIconButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('शाम हाजिरी रिमाइंडर'), findsOneWidget);

    final widgetsFinder = find.text('हाजिरी व सैलरी विजेट जोड़ें');
    await tester.scrollUntilVisible(
      widgetsFinder,
      250,
      scrollable: find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      ),
    );
    expect(widgetsFinder, findsOneWidget);

    final checkUpdatesFinder = find.text('नया अपडेट जांचें');
    await tester.scrollUntilVisible(
      checkUpdatesFinder,
      250,
      scrollable: find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      ),
    );
    expect(checkUpdatesFinder, findsOneWidget);

    final shareAppFinder = find.text('मित्रों को ऐप शेयर करें');
    await tester.scrollUntilVisible(
      shareAppFinder,
      250,
      scrollable: find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      ),
    );
    expect(shareAppFinder, findsOneWidget);

    final rateAppFinder = find.text('Play Store पर रेटिंग दें');
    await tester.scrollUntilVisible(
      rateAppFinder,
      250,
      scrollable: find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      ),
    );
    expect(rateAppFinder, findsOneWidget);

    final footerFinder = find.text(
      'Lebar Book v1.0.21 • 100% ऑफ़लाइन व सुरक्षित',
    );
    await tester.scrollUntilVisible(
      footerFinder,
      250,
      scrollable: find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      ),
    );
    expect(footerFinder, findsOneWidget);
    expect(find.text('contact@procsctools.in'), findsOneWidget);
    expect(find.text('प्राइवेसी पॉलिसी'), findsOneWidget);
    expect(find.text('नियम और शर्तें'), findsOneWidget);

    // Return to Reports & scroll to Month Breakdown section.
    await tester.tap(find.byIcon(LucideIcons.arrowLeft));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('महीने का पूरा लेखा'),
      220,
      scrollable: find.descendant(
        of: find.byType(ReportsSettingsPage),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      ),
    );
    expect(find.text('महीने का पूरा लेखा'), findsOneWidget);

    // Verify QuickActionHub dispatches shortcut actions cleanly into tabs/sheets.
    QuickActionHub.instance.dispatch(QuickActionType.addRoomExpense);
    await tester.pumpAndSettle();
    expect(find.byType(AddExpenseSheet), findsOneWidget);
    expect(find.text('किसने पैसे दिए'), findsOneWidget);
    Navigator.of(tester.element(find.byType(AddExpenseSheet))).pop();
    await tester.pumpAndSettle();

    QuickActionHub.instance.dispatch(QuickActionType.markAttendance);
    await tester.pumpAndSettle();
    expect(find.byType(DayEntrySheet), findsOneWidget);
    expect(find.text('हाजिरी स्टेटस'), findsOneWidget);
    Navigator.of(tester.element(find.byType(DayEntrySheet))).pop();
    await tester.pumpAndSettle();

    QuickActionHub.instance.dispatch(QuickActionType.addAdvance);
    await tester.pumpAndSettle();
    expect(find.byType(DayEntrySheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(DayEntrySheet))).pop();
    await tester.pumpAndSettle();

    QuickActionHub.instance.dispatch(QuickActionType.addUdhaar);
    await tester.pumpAndSettle();
    expect(find.byType(AddUdhaarSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(AddUdhaarSheet))).pop();
    await tester.pumpAndSettle();

    QuickActionHub.instance.dispatch(QuickActionType.openChecklist);
    await tester.pumpAndSettle();
    expect(find.text('खरीददारी चेकलिस्ट'), findsOneWidget);

    // Verify widget background tap queue op updates exact date in AttendanceController.
    final targetDate = DateTime.now();
    final prevOt = attendance.entryForDate(targetDate)?.otHours ?? 0.0;
    await tester.runAsync(() async {
      await attendance.applyWidgetOp(
        date: targetDate,
        workerId: '',
        op: 'add_ot',
        statusCode: 'P',
        otDelta: 1.0,
        settings: settings,
      );
    });
    await tester.pumpAndSettle();
    final savedToday = attendance.entryForDate(targetDate);
    expect(savedToday, isNotNull);
    expect(savedToday!.status, AttendanceStatus.present);
    expect(savedToday.otHours, prevOt + 1.0);

    // Verify mandatory Play UpdateDialog renders cleanly on 360dp compact screen.
    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>.value(
        value: settings,
        child: const MaterialApp(
          home: Scaffold(
            body: UpdateDialog(
              installed: InstalledAppInfo(
                versionName: '1.0.15',
                versionCode: 5,
                packageName: 'com.procsctools.lebarbook',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('नया अपडेट ज़रूरी है!'), findsOneWidget);
    expect(find.text('अभी अपडेट करें'), findsOneWidget);
    expect(find.text('Play Store खोलें'), findsOneWidget);
    final updateBtn = find.ancestor(
      of: find.text('अभी अपडेट करें'),
      matching: find.byType(FilledButton),
    );
    final playBtn = find.ancestor(
      of: find.text('Play Store खोलें'),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.getSize(updateBtn).height, lessThanOrEqualTo(50.0));
    expect(tester.getSize(playBtn).height, lessThanOrEqualTo(50.0));

    // Verify Flexible downloaded-ready UpdateDialog renders Restart & Install CTA cleanly.
    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>.value(
        value: settings,
        child: const MaterialApp(
          home: Scaffold(
            body: UpdateDialog(
              downloadedReady: true,
              installed: InstalledAppInfo(
                versionName: '1.0.19',
                versionCode: 9,
                packageName: 'com.procsctools.lebarbook',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('अपडेट इंस्टॉल करने को तैयार!'), findsOneWidget);
    expect(find.text('रीस्टार्ट व इंस्टॉल करें'), findsOneWidget);

    // Verify Settings manual update status sheet & neutral ReviewPromptDialog.
    await tester.pumpWidget(
      ChangeNotifierProvider<SettingsController>.value(
        value: settings,
        child: MaterialApp(
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Column(
                children: [
                  ElevatedButton(
                    onPressed: () => UpdateDialog.showStatusSheet(
                      ctx,
                      installed: const InstalledAppInfo(
                        versionName: '1.0.19',
                        versionCode: 9,
                        packageName: 'com.procsctools.lebarbook',
                      ),
                      outcome: PlayUpdateResult.notOwned,
                      onRetry: () async => PlayUpdateResult.notOwned,
                    ),
                    child: const Text('StatusSheet'),
                  ),
                  ElevatedButton(
                    onPressed: () => ReviewPromptDialog.show(ctx),
                    child: const Text('ReviewDialog'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('StatusSheet'));
    await tester.pumpAndSettle();
    expect(find.textContaining('डायरेक्ट APK इंस्टॉल'), findsOneWidget);
    await tester.tap(find.text('रद्द करें'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ReviewDialog'));
    await tester.pumpAndSettle();
    expect(find.text('लेबर बुक कैसा लग रहा है?'), findsOneWidget);
    expect(find.text('सुझाव भेजें'), findsOneWidget);
    await tester.tap(find.text('बाद में'));
    await tester.pumpAndSettle();

    // Verify edge-to-edge SystemUiOverlayStyle avoids deprecated Android 15 color setters.
    final lightBars = AppTheme.systemBars(Brightness.light);
    final darkBars = AppTheme.systemBars(Brightness.dark);
    expect(lightBars.statusBarColor, isNull);
    expect(lightBars.systemNavigationBarColor, isNull);
    expect(lightBars.systemNavigationBarDividerColor, isNull);
    expect(lightBars.statusBarIconBrightness, Brightness.dark);
    expect(darkBars.statusBarIconBrightness, Brightness.light);
  });
}
