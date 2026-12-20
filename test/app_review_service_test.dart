import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/services/app_review_service.dart';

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
    test('parsePlayReviewResult maps platform outcomes accurately', () {
      expect(
        AppReviewService.parsePlayReviewResult('completed'),
        PlayReviewResult.completed,
      );
      expect(
        AppReviewService.parsePlayReviewResult('unavailable'),
        PlayReviewResult.unavailable,
      );
      expect(
        AppReviewService.parsePlayReviewResult(null),
        PlayReviewResult.unavailable,
      );
    });

    test('eligibility respects activity threshold, install age, cooldown & cap', () {
      final now = DateTime(2026, 12, 20, 14, 0);
      final twoDaysAgoMs = now
          .subtract(const Duration(days: 2))
          .millisecondsSinceEpoch;
      final oneDayAgoMs = now
          .subtract(const Duration(days: 1))
          .millisecondsSinceEpoch;

      // New user with low activity: not eligible.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 2,
          positiveActions: 1,
          firstSeenMs: now.millisecondsSinceEpoch,
          lastPromptMs: 0,
          promptCount: 0,
          now: now,
        ),
        isFalse,
      );

      // Exported PDF/Card after >= 3 logged entries: eligible immediately.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 3,
          positiveActions: 1,
          firstSeenMs: now.millisecondsSinceEpoch,
          lastPromptMs: 0,
          promptCount: 0,
          now: now,
        ),
        isTrue,
      );

      // 5 entries on day 1 (< 2 days): waits until 2 days install age.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 5,
          positiveActions: 0,
          firstSeenMs: oneDayAgoMs,
          lastPromptMs: 0,
          promptCount: 0,
          now: now,
        ),
        isFalse,
      );

      // 5 entries after >= 2 days: eligible.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 5,
          positiveActions: 0,
          firstSeenMs: twoDaysAgoMs,
          lastPromptMs: 0,
          promptCount: 0,
          now: now,
        ),
        isTrue,
      );

      // Inside 45-day cooldown: blocked.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 20,
          positiveActions: 3,
          firstSeenMs: twoDaysAgoMs,
          lastPromptMs: now
              .subtract(const Duration(days: 44))
              .millisecondsSinceEpoch,
          promptCount: 1,
          now: now,
        ),
        isFalse,
      );

      // After 45 days cooldown & under max cap: eligible again.
      expect(
        AppReviewService.isEligibleForAutoPrompt(
          activityCount: 20,
          positiveActions: 3,
          firstSeenMs: twoDaysAgoMs,
          lastPromptMs: now
              .subtract(const Duration(days: 45))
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
          firstSeenMs: twoDaysAgoMs,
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
      'maybeTriggerAfterMilestone invokes native review once per session and persists count only when completed',
      () async {
        var nativeCalls = 0;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              if (call.method == 'requestInAppReview') {
                nativeCalls += 1;
                return 'completed';
              }
              return null;
            });

        final t0 = DateTime(2026, 12, 20, 12, 0);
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
      'unavailable response (offline/sideloaded) does not consume lifetime quota',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              if (call.method == 'requestInAppReview') {
                return 'unavailable';
              }
              return null;
            });

        final fired = await AppReviewService.maybeTriggerAfterMilestone(
          activityCount: 5,
          positiveExport: true,
          delay: Duration.zero,
          allowInTests: true,
          forcePlatformCall: true,
          now: DateTime(2026, 12, 20, 12, 0),
        );
        expect(fired, isFalse);
        expect(LocalStore.setting<int>('reviewPromptCount', 0), 0);
        expect(LocalStore.setting<int>('reviewLastPromptMs', 0), 0);
      },
    );
  });
}
