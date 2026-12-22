import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lebar_book/app/app_lock_gate.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/widgets/review_prompt_dialog.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/state/checklist_controller.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:provider/provider.dart';

enum PlayReviewResult { shown, silent, deferred, unavailable }

class NativeReviewResponse {
  const NativeReviewResponse({
    required this.result,
    this.elapsedMs = 0,
    this.isPlayInstall = false,
  });

  final PlayReviewResult result;
  final int elapsedMs;
  final bool isPlayInstall;
}

/// Triggers Google Play In-App Review softly after genuine positive milestones
/// and provides a clean neutral fallback prompt when Play UI is suppressed.
class AppReviewService {
  const AppReviewService._();

  static const _channel = MethodChannel('lebar_book/updater');

  static const _kFirstSeenMs = 'reviewFirstSeenMs';
  static const _kLastPromptMs = 'reviewLastPromptMs';
  static const _kPromptCount = 'reviewPromptCount';
  static const _kPositiveActions = 'reviewPositiveActions';
  static const _kFallbackShownCount = 'reviewFallbackCount';

  static const int minEntriesAfterExport = 2;
  static const int minEntriesSustained = 4;
  static const Duration promptCooldown = Duration(days: 30);
  static const int maxLifetimePrompts = 3;
  static const int maxFallbackPrompts = 2;

  static bool _requestedThisSession = false;
  static GlobalKey<NavigatorState>? _navigatorKey;
  static ({int activityCount, bool positiveExport})? _deferredMilestone;

  static void attachNavigatorKey(GlobalKey<NavigatorState> key) {
    _navigatorKey = key;
  }

  @visibleForTesting
  static void resetSessionForTest() {
    _requestedThisSession = false;
    _deferredMilestone = null;
  }

  static PlayReviewResult parsePlayReviewResult(String? raw) {
    return switch (raw) {
      'shown' || 'completed' => PlayReviewResult.shown,
      'silent' => PlayReviewResult.silent,
      'deferred' => PlayReviewResult.deferred,
      _ => PlayReviewResult.unavailable,
    };
  }

  static NativeReviewResponse parseNativeResponse(dynamic raw) {
    if (raw is Map) {
      final status = raw['status'] as String?;
      final elapsed = (raw['elapsedMs'] as num?)?.toInt() ?? 0;
      final isPlay = (raw['isPlayInstall'] as bool?) ?? false;
      return NativeReviewResponse(
        result: parsePlayReviewResult(status),
        elapsedMs: elapsed,
        isPlayInstall: isPlay,
      );
    }
    if (raw is String) {
      return NativeReviewResponse(result: parsePlayReviewResult(raw));
    }
    return const NativeReviewResponse(result: PlayReviewResult.unavailable);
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

    if (activityCount >= minEntriesSustained) {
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
  static Future<NativeReviewResponse> requestInAppReview({
    bool forcePlatformCall = false,
  }) async {
    if (!forcePlatformCall && _isWidgetTestBinding) {
      return const NativeReviewResponse(result: PlayReviewResult.unavailable);
    }
    if (!forcePlatformCall && (kIsWeb || !Platform.isAndroid)) {
      return const NativeReviewResponse(result: PlayReviewResult.unavailable);
    }

    try {
      final raw = await _channel.invokeMethod<dynamic>('requestInAppReview');
      return parseNativeResponse(raw);
    } on MissingPluginException {
      return const NativeReviewResponse(result: PlayReviewResult.unavailable);
    } on PlatformException {
      return const NativeReviewResponse(result: PlayReviewResult.unavailable);
    }
  }

  static Future<void> _recordPromptShown(DateTime current, {bool fallback = false}) async {
    if (!LocalStore.isSettingsReady) return;
    final promptCount = LocalStore.setting<int>(_kPromptCount, 0);
    final writes = <Future<void>>[
      LocalStore.writeSetting(_kLastPromptMs, current.millisecondsSinceEpoch),
      LocalStore.writeSetting(_kPromptCount, promptCount + 1),
    ];
    if (fallback) {
      final fbCount = LocalStore.setting<int>(_kFallbackShownCount, 0);
      writes.add(LocalStore.writeSetting(_kFallbackShownCount, fbCount + 1));
    }
    await Future.wait(writes);
  }

  static Future<bool> _showFallbackDialogIfPossible(DateTime current) async {
    final fbCount = LocalStore.setting<int>(_kFallbackShownCount, 0);
    if (fbCount >= maxFallbackPrompts) return false;
    final ctx = _navigatorKey?.currentContext;
    if (ctx == null || !ctx.mounted) return false;
    if (AppLockGate.isLockedNotifier.value) return false;

    await _recordPromptShown(current, fallback: true);
    if (!ctx.mounted) return false;
    await ReviewPromptDialog.show(ctx);
    return true;
  }

  /// Checks milestone eligibility after positive actions (e.g. sharing PDF or
  /// cards, or marking attendance/expenses) and triggers Play In-App Review,
  /// cleanly falling back if Play suppresses or doesn't own the build.
  static Future<bool> maybeTriggerAfterMilestone({
    required int activityCount,
    bool positiveExport = false,
    Duration delay = const Duration(milliseconds: 550),
    bool allowInTests = false,
    bool forcePlatformCall = false,
    bool allowFallbackDialog = true,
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
    if (AppLockGate.isLockedNotifier.value) {
      _deferredMilestone = (
        activityCount: activityCount,
        positiveExport: false,
      );
      return false;
    }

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

    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    // If Android share sheet or transition is still paused, wait cleanly until resumed.
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (!forcePlatformCall &&
        lifecycle != null &&
        lifecycle != AppLifecycleState.resumed) {
      _deferredMilestone = (
        activityCount: activityCount,
        positiveExport: false,
      );
      return false;
    }

    _requestedThisSession = true;
    final response = await requestInAppReview(
      forcePlatformCall: forcePlatformCall,
    );

    if (response.result == PlayReviewResult.deferred) {
      _requestedThisSession = false;
      _deferredMilestone = (
        activityCount: activityCount,
        positiveExport: false,
      );
      return false;
    }

    if (response.result == PlayReviewResult.shown) {
      await _recordPromptShown(current);
      return true;
    }

    // Native Play sheet did not render (`silent` or `unavailable`).
    // Do NOT waste native Play quota on silent drops; use neutral fallback card once.
    if (allowFallbackDialog) {
      return await _showFallbackDialogIfPossible(current);
    }
    return false;
  }

  /// Flushes any milestone that was deferred while sharing or locked.
  static Future<void> resumeDeferredIfAny() async {
    final pending = _deferredMilestone;
    if (pending == null) return;
    if (AppLockGate.isLockedNotifier.value) return;
    _deferredMilestone = null;
    await maybeTriggerAfterMilestone(
      activityCount: pending.activityCount,
      positiveExport: pending.positiveExport,
      delay: const Duration(milliseconds: 350),
    );
  }

  /// Resolves active ledger counts safely from [context] across all modules
  /// and fires the milestone check cleanly.
  static void triggerFromContext(
    BuildContext context, {
    bool positiveExport = false,
    int fallbackActivityCount = 0,
  }) {
    var activityCount = fallbackActivityCount;
    try {
      activityCount =
          context.read<AttendanceController>().allEntries.length +
          context.read<RoomController>().allExpenses.length +
          context.read<UdhaarController>().allEntries.length +
          context.read<ChecklistController>().totalCount +
          context.read<BudgetController>().allTransactions.length;
    } catch (_) {}
    unawaited(
      maybeTriggerAfterMilestone(
        activityCount: activityCount,
        positiveExport: positiveExport,
      ),
    );
  }

  /// Triggered when user taps "Rate on Play Store" inside Settings:
  /// tries Play In-App Review first, then opens neutral ReviewPromptDialog so
  /// user ALWAYS sees an interactive prompt even on quota/APK/internal testing.
  static Future<void> requestManualReview(BuildContext context) async {
    final response = await requestInAppReview();
    if (!context.mounted) return;
    if (response.result == PlayReviewResult.shown) {
      await _recordPromptShown(DateTime.now());
      return;
    }
    await ReviewPromptDialog.show(context);
  }

  /// Opens the app's Google Play Store listing directly when tapped in Settings.
  static Future<bool> openPlayStoreForRating() =>
      AppUpdateService.openPlayStore();
}
