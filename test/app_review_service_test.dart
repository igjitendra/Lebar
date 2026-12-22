import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('lebar_book/updater');
  late Directory testDir;

  setUp(() async {
    AppReviewService.resetSessionForTest();
    testDir = await Directory.systemTemp.createTemp('lebar_review_test');
    await LocalStore.init(testDir: testDir.path);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    AppReviewService.resetSessionForTest();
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

  group('AppReviewService (Play In-App Review)', () {
    test('parsePlayReviewResult & parseNativeResponse map outcomes accurately', () {
      expect(
        AppReviewService.parsePlayReviewResult('shown'),
        PlayReviewResult.shown,
      );
      expect(
        AppReviewService.parsePlayReviewResult('completed'),
        PlayReviewResult.shown,
      );
      expect(
        AppReviewService.parsePlayReviewResult('silent'),
        PlayReviewResult.silent,
      );
      expect(
        AppReviewService.parsePlayReviewResult('deferred'),
        PlayReviewResult.deferred,
      );
      expect(
        AppReviewService.parsePlayReviewResult('unavailable'),
        PlayReviewResult.unavailable,
      );
      expect(
        AppReviewService.parsePlayReviewResult(null),
        PlayReviewResult.unavailable,
      );

      final parsedMap = AppReviewService.parseNativeResponse({
        'status': 'silent',
        'elapsedMs': 64,
        'isPlayInstall': true,
      });
      expect(parsedMap.result, PlayReviewResult.silent);
      expect(parsedMap.elapsedMs, 64);
      expect(parsedMap.isPlayInstall, isTrue);
    });

    test('eligibility respects immediate value milestones, 30d cooldown & cap', () {
      final now = DateTime(2026, 12, 22, 14, 0);

      // Low activity: not eligible.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 1,
          positiveActions: 1,
          firstSeenMs: now.millisecondsSinceEpoch,
          lastPromptMs: 0,
          promptCount: 0,
          now: now,
        ),
        isFalse,
      );

      // Exported PDF/Card after >= 2 logged entries: eligible immediately on Day 0.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 2,
          positiveActions: 1,
          firstSeenMs: now.millisecondsSinceEpoch,
          lastPromptMs: 0,
          promptCount: 0,
          now: now,
        ),
        isTrue,
      );

      // Sustained usage (>= 4 entries) even without export: eligible on Day 0.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 4,
          positiveActions: 0,
          firstSeenMs: now.millisecondsSinceEpoch,
          lastPromptMs: 0,
          promptCount: 0,
          now: now,
        ),
        isTrue,
      );

      // Inside 30-day cooldown: blocked.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 20,
          positiveActions: 3,
          firstSeenMs: now.millisecondsSinceEpoch,
          lastPromptMs: now
              .subtract(const Duration(days: 29))
              .millisecondsSinceEpoch,
          promptCount: 1,
          now: now,
        ),
        isFalse,
      );

      // After 30 days cooldown & under max cap: eligible again.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 20,
          positiveActions: 3,
          firstSeenMs: now.millisecondsSinceEpoch,
          lastPromptMs: now
              .subtract(const Duration(days: 30))
              .millisecondsSinceEpoch,
          promptCount: 2,
          now: now,
        ),
        isTrue,
      );

      // Max lifetime cap (3): never ask again.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 40,
          positiveActions: 5,
          firstSeenMs: now.millisecondsSinceEpoch,
          lastPromptMs: now
              .subtract(const Duration(days: 90))
              .millisecondsSinceEpoch,
          promptCount: 3,
          now: now,
        ),
        isFalse,
      );
    });

    test(
      'maybeTriggerAfterMilestone invokes native review once per session and persists count only when shown',
      () async {
        var nativeCalls = 0;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              if (call.method == 'requestInAppReview') {
                nativeCalls += 1;
                return {'status': 'shown', 'elapsedMs': 950, 'isPlayInstall': true};
              }
              return null;
            });

        final t0 = DateTime(2026, 12, 22, 12, 0);
        final first = await AppReviewService.maybeTriggerAfterMilestone(
          activityCount: 4,
          positiveExport: true,
          delay: Duration.zero,
          allowInTests: true,
          forcePlatformCall: true,
          now: t0,
        );
        expect(first, isTrue);
        expect(nativeCalls, 1);
        expect(LocalStore.setting<int>('reviewPromptCount', 0), 1);
        expect(
          LocalStore.setting<int>('reviewLastPromptMs', 0),
          t0.millisecondsSinceEpoch,
        );

        // Second trigger in same session stays quiet.
        final second = await AppReviewService.maybeTriggerAfterMilestone(
          activityCount: 8,
          positiveExport: true,
          delay: Duration.zero,
          allowInTests: true,
          forcePlatformCall: true,
          now: t0.add(const Duration(minutes: 5)),
        );
        expect(second, isFalse);
        expect(nativeCalls, 1);
      },
    );

    test(
      'silent or unavailable response without fallback dialog does not consume lifetime quota',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              if (call.method == 'requestInAppReview') {
                return {'status': 'silent', 'elapsedMs': 42, 'isPlayInstall': true};
              }
              return null;
            });

        final fired = await AppReviewService.maybeTriggerAfterMilestone(
          activityCount: 5,
          positiveExport: true,
          delay: Duration.zero,
          allowInTests: true,
          forcePlatformCall: true,
          allowFallbackDialog: false,
          now: DateTime(2026, 12, 22, 12, 0),
        );
        expect(fired, isFalse);
        expect(LocalStore.setting<int>('reviewPromptCount', 0), 0);
        expect(LocalStore.setting<int>('reviewLastPromptMs', 0), 0);
      },
    );

    testWidgets(
      'fallback ReviewPromptDialog appears via navigatorKey when native review returns silent',
      (tester) async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              if (call.method == 'requestInAppReview') {
                return {'status': 'silent', 'elapsedMs': 38, 'isPlayInstall': true};
              }
              return null;
            });

        final navKey = GlobalKey<NavigatorState>();
        AppReviewService.attachNavigatorKey(navKey);
        final settings = SettingsController()..load();

        await tester.pumpWidget(
          ChangeNotifierProvider<SettingsController>.value(
            value: settings,
            child: MaterialApp(
              navigatorKey: navKey,
              home: const Scaffold(body: SizedBox.shrink()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final triggerFuture = AppReviewService.maybeTriggerAfterMilestone(
          activityCount: 4,
          positiveExport: true,
          delay: Duration.zero,
          allowInTests: true,
          forcePlatformCall: true,
          now: DateTime(2026, 12, 22, 12, 0),
        );

        for (var i = 0; i < 15; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pump(const Duration(milliseconds: 16));
          if (find.text('लेबर बुक कैसा लग रहा है?').evaluate().isNotEmpty) {
            break;
          }
        }
        await tester.pumpAndSettle();
        expect(find.text('लेबर बुक कैसा लग रहा है?'), findsOneWidget);
        expect(LocalStore.setting<int>('reviewFallbackCount', 0), 1);

        await tester.tap(find.text('बाद में'));
        await tester.pumpAndSettle();
        expect(await triggerFuture, isTrue);
      },
    );
  });
}
