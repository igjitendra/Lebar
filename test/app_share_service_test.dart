import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/widgets/qr_code_box.dart';
import 'package:lebar_book/core/widgets/share_app_sheet.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_share_service.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDir;

  setUp(() async {
    testDir = await Directory.systemTemp.createTemp('lebar_share_test');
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

  group('AppShareService & ShareAppSheet', () {
    test('buildInviteMessage embeds Play Store link for every audience in Hindi & EN', () {
      for (final audience in ShareAudience.values) {
        final hiMsg = AppShareService.buildInviteMessage(
          audience: audience,
          hindi: true,
        );
        final enMsg = AppShareService.buildInviteMessage(
          audience: audience,
          hindi: false,
        );
        expect(hiMsg, contains(AppStrings.playStoreUrl));
        expect(enMsg, contains(AppStrings.playStoreUrl));
        expect(hiMsg, contains('Lebar Book'));
        expect(enMsg, contains('Lebar Book'));
      }
    });

    test('textShareFooter preserves branding and includes Play Store link', () {
      final hiFooter = AppShareService.textShareFooter(hindi: true);
      final enFooter = AppShareService.textShareFooter(hindi: false);
      expect(hiFooter, contains('Lebar Book App'));
      expect(hiFooter, contains(AppStrings.playStoreUrl));
      expect(enFooter, contains('Made with Lebar Book App'));
      expect(enFooter, contains(AppStrings.playStoreUrl));
    });

    testWidgets('ShareAppSheet renders QR code and switches invite audiences cleanly', (
      tester,
    ) async {
      final settings = SettingsController()..load();

      await tester.pumpWidget(
        ChangeNotifierProvider<SettingsController>.value(
          value: settings,
          child: MaterialApp(
            home: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => ShareAppSheet.show(ctx),
                    child: const Text('OpenShare'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('OpenShare'));
      await tester.pumpAndSettle();

      expect(find.text('मित्रों को ऐप शेयर करें'), findsOneWidget);
      expect(find.byType(QrCodeBox), findsOneWidget);
      expect(find.textContaining('कंपनी सैलरी'), findsOneWidget);

      await tester.tap(find.text('रूममेट्स'));
      await tester.pumpAndSettle();
      expect(find.textContaining('QR स्कैन करके'), findsOneWidget);

      await tester.tap(find.text('ठेकेदार'));
      await tester.pumpAndSettle();
      expect(find.textContaining('मिस्त्री व मजदूरों'), findsOneWidget);
    });
  });
}
