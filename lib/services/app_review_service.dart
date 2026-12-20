import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:provider/provider.dart';

enum PlayReviewResult { completed, unavailable }

/// Triggers Google Play In-App Review softly after genuine positive milestones
/// while respecting Play Store quotas, cooldowns, and offline/test runs.
class AppReviewService {
  const AppReviewService._();

  static const _channel = MethodChannel('lebar_book/updater');

  static const _kFirstSeenMs = 'reviewFirstSeenMs';
  static const _kLastPromptMs = 'reviewLastPromptMs';
  static const _kPromptCount = 'reviewPromptCount';
  static const _kPositiveActions = 'reviewPositiveActions';

  static const int minEntriesAfterExport = 3;
  static const int minEntriesSustained = 5;
  static const Duration minInstallAge = Duration(days: 2);
  static const Duration promptCooldown = Duration(days: 45);
  static const int maxLifetimePrompts = 3;

  static bool _requestedThisSession = false;

  @visibleForTesting
  static void resetSessionForTest() {
    _requestedThisSession = false;
  }

  static PlayReviewResult parsePlayReviewResult(String? raw) {
    return raw == 'completed'
        ? PlayReviewResult.completed
        : PlayReviewResult.unavailable;
  }

  static bool get _isWidgetTestBinding {
    return WidgetsBinding.instance.runtimeType.toString().contains(
      'TestWidgets',
    );
  }

  /// Evaluates whether the user has experienced enough value and is outside
  /// cooldown / lifetime prompt limits.
  static bool isEligibleForAutoPrompt({
    required int activityCount,
    required int positiveActions,
    required int firstSeenMs,
    required int lastPromptMs,
    required int promptCount,
    DateTime? now,
  }) {
    if (promptCount >= maxLifetimePrompts) return false;
    final currentMs = (now ?? DateTime.now()).millisecondsSinceEpoch;

    if (lastPromptMs > 0 &&
        currentMs - lastPromptMs < promptCooldown.inMilliseconds) {
      return false;
    }

    if (positiveActions >= 1 && activityCount >= minEntriesAfterExport) {
      return true;
    }

    if (activityCount >= minEntriesSustained &&
        firstSeenMs > 0 &&
        currentMs - firstSeenMs >= minInstallAge.inMilliseconds) {
      return true;
    }

    return false;
  }

  static Future<void> markInstallSeenIfNeeded({DateTime? now}) async {
    if (!LocalStore.isSettingsReady) return;
    final existing = LocalStore.setting<int>(_kFirstSeenMs, 0);
    if (existing <= 0) {
      final ms = (now ?? DateTime.now()).millisecondsSinceEpoch;
      await LocalStore.writeSetting(_kFirstSeenMs, ms);
    }
  }

  /// Calls the native Play Core `ReviewManager` flow without throwing.
  static Future<PlayReviewResult> requestInAppReview({
    bool forcePlatformCall = false,
  }) async {
    if (!forcePlatformCall && _isWidgetTestBinding) {
      return PlayReviewResult.unavailable;
    }
    if (!forcePlatformCall && (kIsWeb || !Platform.isAndroid)) {
      return PlayReviewResult.unavailable;
    }

    try {
      final raw = await _channel.invokeMethod<String>('requestInAppReview');
      return parsePlayReviewResult(raw);
    } on MissingPluginException {
      return PlayReviewResult.unavailable;
    } on PlatformException {
      return PlayReviewResult.unavailable;
    }
  }

  /// Checks milestone eligibility after positive actions (e.g. sharing PDF or
  /// attendance/room cards, or viewing Reports with active usage) and triggers
  /// Play In-App Review at most once per session.
  static Future<bool> maybeTriggerAfterMilestone({
    required int activityCount,
    bool positiveExport = false,
    Duration delay = const Duration(milliseconds: 650),
    bool allowInTests = false,
    bool forcePlatformCall = false,
    DateTime? now,
  }) async {
    if (!allowInTests && _isWidgetTestBinding) {
      return false;
    }
    if (!LocalStore.isSettingsReady) {
      return false;
    }

    final current = now ?? DateTime.now();
    await markInstallSeenIfNeeded(now: current);

    var positiveActions = LocalStore.setting<int>(_kPositiveActions, 0);
    if (positiveExport) {
      positiveActions += 1;
      await LocalStore.writeSetting(_kPositiveActions, positiveActions);
    }

    if (_requestedThisSession) return false;

    final firstSeenMs = LocalStore.setting<int>(_kFirstSeenMs, 0);
    final lastPromptMs = LocalStore.setting<int>(_kLastPromptMs, 0);
    final promptCount = LocalStore.setting<int>(_kPromptCount, 0);

    if (!isEligibleForAutoPrompt(
      activityCount: activityCount,
      positiveActions: positiveActions,
      firstSeenMs: firstSeenMs,
      lastPromptMs: lastPromptMs,
      promptCount: promptCount,
      now: current,
    )) {
      return false;
    }

    _requestedThisSession = true;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final outcome = await requestInAppReview(
      forcePlatformCall: forcePlatformCall,
    );
    if (outcome == PlayReviewResult.completed && LocalStore.isSettingsReady) {
      await Future.wait([
        LocalStore.writeSetting(_kLastPromptMs, current.millisecondsSinceEpoch),
        LocalStore.writeSetting(_kPromptCount, promptCount + 1),
      ]);
      return true;
    }
    return false;
  }

  /// Resolves active ledger counts safely from [context] and fires the
  /// milestone check without duplicating provider lookups across sheets/pages.
  static void triggerFromContext(
    BuildContext context, {
    bool positiveExport = false,
    int fallbackActivityCount = 0,
  }) {
    var activityCount = fallbackActivityCount;
    try {
      activityCount =
          context.read<AttendanceController>().allEntries.length +
          context.read<RoomController>().allExpenses.length;
    } catch (_) {}
    unawaited(
      maybeTriggerAfterMilestone(
        activityCount: activityCount,
        positiveExport: positiveExport,
      ),
    );
  }

  /// Opens the app's Google Play Store listing directly when tapped in Settings.
  static Future<bool> openPlayStoreForRating() =>
      AppUpdateService.openPlayStore();
}
