import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/app/lebar_app.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/i18n/app_languages.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/i18n/translations/translations.dart';
import 'package:lebar_book/core/utils/app_currency.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/state/checklist_controller.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';
import 'package:lebar_book/services/app_share_service.dart';
import 'package:lebar_book/services/widget_bridge_service.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    AppFormatters.currency = AppCurrencies.inr;
    AppDateUtils.lang = 'hi';
  });

  group('AppStrings.t', () {
    test('hi and en return the given texts', () {
      expect(const AppStrings(lang: 'hi').netPayable, 'बकाया सैलरी');
      expect(const AppStrings(lang: 'en').netPayable, 'Net Payable');
    });

    test('every non-hi/en language has a full translation table', () {
      final enKeys = AppTranslations.tables['bn']!.keys.toSet();
      for (final lang in AppLanguages.all) {
        if (lang.code == 'hi' || lang.code == 'en') continue;
        final table = AppTranslations.tables[lang.code];
        expect(table, isNotNull, reason: 'missing table for ${lang.code}');
        expect(
          table!.keys.toSet(),
          enKeys,
          reason: '${lang.code} keys differ from bn',
        );
      }
    });

    test('translated text differs from English and fills placeholders', () {
      for (final code in ['bn', 'ne', 'ur', 'ar', 'ml', 'ta']) {
        final s = AppStrings(lang: code);
        expect(s.netPayable, isNot('Net Payable'), reason: code);
        final sentence = s.owesSentence('Ali', 'Ravi', '₹50');
        expect(sentence, contains('Ali'), reason: code);
        expect(sentence, contains('Ravi'), reason: code);
        expect(sentence, isNot(contains('{')), reason: code);
      }
    });

    test('widget labels keep native placeholders in every language', () {
      for (final code in ['hi', 'en', 'bn', 'ne', 'ur', 'ar', 'ml', 'ta']) {
        final labels = AppStrings(lang: code).widgetLabels;
        expect(labels['w_stats'], allOf(contains('{0}'), contains('{1}'), contains('{2}')), reason: code);
        expect(labels['w_toast_ot'], contains('{0}'), reason: code);
        expect(labels.length, 31, reason: code);
      }
      expect(const AppStrings(lang: 'ar').widgetLabels['w_room_add'], isNot('+ Add Expense'));
    });

    test('share texts follow AppStrings.current', () {
      AppStrings.setCurrentLanguage('ur');
      addTearDown(() => AppStrings.setCurrentLanguage('hi'));
      final footer = AppShareService.textShareFooter(hindi: false);
      expect(footer, isNot(contains('Made with')));
      expect(footer, contains(AppStrings.playStoreUrl));
      final invite = AppShareService.buildInviteMessage(
        audience: ShareAudience.roommate,
        hindi: false,
      );
      expect(invite, contains('Lebar Book'));
      expect(invite, isNot(contains('Split room ration')));
    });

    test('unknown code falls back to Hindi', () {
      expect(AppLanguages.normalize('xx'), 'hi');
      expect(AppLanguages.normalize('bn-BD'), 'bn');
      expect(AppStrings.fromCode('ur_PK').lang, 'ur');
    });
  });

  group('Currency', () {
    test('INR keeps Indian grouping', () {
      AppFormatters.currency = AppCurrencies.inr;
      expect(AppFormatters.formatInr(1234567), '₹12,34,567');
      expect(AppFormatters.formatAsciiInr(1500), 'Rs. 1,500');
    });

    test('AED uses western grouping and code prefix', () {
      AppFormatters.currency = AppCurrencies.byCode('AED');
      expect(AppFormatters.formatInr(1234567), 'AED 1,234,567');
      expect(AppFormatters.formatInr(-50, showPlus: true), '-AED 50');
      expect(AppFormatters.currencyPrefix, 'AED ');
      expect(AppFormatters.formatAsciiInr(1500), 'AED 1,500');
    });

    test('₹ in UI text follows the active currency', () {
      AppFormatters.currency = AppCurrencies.byCode('SAR');
      expect(AppFormatters.localizeCurrency('Monthly Salary (₹)'), 'Monthly Salary (SAR)');
      expect(AppFormatters.localizeCurrency('+₹100'), '+SAR 100');
      expect(AppFormatters.localizeCurrency('₹ Est.'), 'SAR Est.');
      expect(const AppStrings(lang: 'en').monthlyRateLabel, 'Monthly Salary (SAR)');

      AppFormatters.currency = AppCurrencies.byCode('BDT');
      expect(AppFormatters.localizeCurrency('+₹100'), '+৳100');
      expect(AppFormatters.formatInr(150000), '৳1,50,000');
    });

    test('unknown currency code falls back to INR', () {
      expect(AppCurrencies.byCode('zzz').code, 'INR');
    });
  });

  test('month names follow the app language', () {
    AppDateUtils.lang = 'en';
    expect(AppDateUtils.formatMonthYear(2026, 1), 'January 2026');
    AppDateUtils.lang = 'bn';
    final bn = AppDateUtils.formatMonthYear(2026, 1);
    expect(bn, isNot(contains('January')));
    expect(bn, endsWith('2026'));
    expect(AppDateUtils.weekdayLabels(hindi: false).length, 7);
  });

  group('App renders in every new language', () {
    late Directory testDir;

    setUp(() async {
      QuickActionHub.instance.reset();
      testDir = await Directory.systemTemp.createTemp('lebar_i18n_test');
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

    for (final code in ['bn', 'ne', 'ur', 'ar', 'ml', 'ta']) {
      testWidgets('home + tabs in $code (360dp, AED)', (tester) async {
        tester.view.physicalSize = const Size(900, 1950);
        tester.view.devicePixelRatio = 2.5;
        addTearDown(tester.view.reset);

        late SettingsController settings;
        late AttendanceController attendance;
        await tester.runAsync(() async {
          settings = SettingsController();
          await settings.completeOnboarding(
            languageCode: code,
            userName: 'Ali',
            wageType: WageType.monthly,
            baseRate: 1800,
            otRatePerHour: 10,
          );
          await settings.setCurrency('AED');
          attendance = AttendanceController();
          final now = DateTime.now();
          await attendance.saveEntry(
            date: DateTime(now.year, now.month, 1),
            status: AttendanceStatus.present,
            otHours: 2,
            advanceAmount: 50,
            note: '',
            photoPaths: const [],
            settings: settings,
          );
        });

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<SettingsController>.value(value: settings),
              ChangeNotifierProvider<AttendanceController>.value(
                value: attendance,
              ),
              ChangeNotifierProvider<RoomController>(
                create: (_) => RoomController(),
              ),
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

        final s = settings.strings;
        expect(find.text(s.tabLebarBook), findsWidgets);
        final dir = tester.widget<Directionality>(
          find.byType(Directionality).last,
        );
        expect(
          dir.textDirection,
          AppLanguages.byCode(code).rtl ? TextDirection.rtl : TextDirection.ltr,
        );

        for (final tab in [s.tabRoomBook, s.tabTools, s.tabReports]) {
          await tester.tap(find.text(tab).last);
          await tester.pump(const Duration(milliseconds: 800));
        }
        expect(tester.takeException(), isNull);
      });
    }
  });
}
