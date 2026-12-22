import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class InstalledAppInfo {
  const InstalledAppInfo({
    required this.versionName,
    required this.versionCode,
    required this.packageName,
    this.installerPackage = '',
    this.isPlayStoreInstall = false,
  });

  final String versionName;
  final int versionCode;
  final String packageName;
  final String installerPackage;
  final bool isPlayStoreInstall;
}

enum PlayUpdateResult {
  upToDate,
  updated,
  cancelled,
  failed,
  inProgress,
  downloadedReady,
  storeUpdateAvailable,
  notOwned,
  playStoreMissing,
  deferred,
  unavailable,
}

class AppUpdateService {
  static const _channel = MethodChannel('lebar_book/updater');
  static const Duration _resumeRecheckCooldown = Duration(minutes: 30);

  static DateTime? _lastSuccessfulCheckAt;
  static PlayUpdateResult? _lastOutcome;
  static bool _checkInFlight = false;
  static VoidCallback? _onImmediateUpdateBlocked;
  static VoidCallback? _onFlexibleUpdateDownloaded;

  @visibleForTesting
  static void resetForTest() {
    _lastSuccessfulCheckAt = null;
    _lastOutcome = null;
    _checkInFlight = false;
  }

  static void registerCallbacks({
    VoidCallback? onMandatoryBlocked,
    VoidCallback? onFlexibleDownloaded,
  }) {
    _onImmediateUpdateBlocked = onMandatoryBlocked;
    _onFlexibleUpdateDownloaded = onFlexibleDownloaded;
    if (onMandatoryBlocked == null && onFlexibleDownloaded == null) {
      _channel.setMethodCallHandler(null);
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onImmediateUpdateBlocked') {
        _onImmediateUpdateBlocked?.call();
      } else if (call.method == 'onFlexibleUpdateDownloaded') {
        _onFlexibleUpdateDownloaded?.call();
      }
      return null;
    });
  }

  static PlayUpdateResult parsePlayUpdateResult(String? raw) {
    return switch (raw) {
      'upToDate' => PlayUpdateResult.upToDate,
      'updated' => PlayUpdateResult.updated,
      'cancelled' => PlayUpdateResult.cancelled,
      'failed' => PlayUpdateResult.failed,
      'inProgress' => PlayUpdateResult.inProgress,
      'downloadedReady' => PlayUpdateResult.downloadedReady,
      'storeUpdateAvailable' => PlayUpdateResult.storeUpdateAvailable,
      'notOwned' => PlayUpdateResult.notOwned,
      'playStoreMissing' => PlayUpdateResult.playStoreMissing,
      'deferred' => PlayUpdateResult.deferred,
      _ => PlayUpdateResult.unavailable,
    };
  }

  static bool requiresMandatoryBarrier(PlayUpdateResult outcome) =>
      outcome == PlayUpdateResult.cancelled ||
      outcome == PlayUpdateResult.failed ||
      outcome == PlayUpdateResult.storeUpdateAvailable;

  static Future<bool> openExternalUrl(String url) async {
    try {
      final opened = await _channel.invokeMethod<bool>('openUrl', {'url': url});
      return opened == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<bool> openPlayStore() async {
    try {
      final opened = await _channel.invokeMethod<bool>('openPlayStore');
      return opened == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<bool> completeFlexibleUpdate() async {
    try {
      final ok = await _channel.invokeMethod<bool>('completeFlexibleUpdate');
      return ok == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<InstalledAppInfo> getInstalledAppInfo() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('getAppInfo');
      if (raw != null) {
        return InstalledAppInfo(
          versionName: (raw['versionName'] as String?) ?? '1.0.20',
          versionCode: (raw['versionCode'] as int?) ?? 10,
          packageName:
              (raw['packageName'] as String?) ?? 'com.procsctools.lebarbook',
          installerPackage: (raw['installerPackage'] as String?) ?? '',
          isPlayStoreInstall: (raw['isPlayStoreInstall'] as bool?) ?? false,
        );
      }
    } on MissingPluginException {
      // Running in widget tests or non-Android host.
    } on PlatformException {
      // Ignore platform errors and return fallback below.
    }
    return const InstalledAppInfo(
      versionName: '1.0.20',
      versionCode: 10,
      packageName: 'com.procsctools.lebarbook',
    );
  }

  static bool get _isWidgetTestBinding {
    return WidgetsBinding.instance.runtimeType.toString().contains(
      'TestWidgets',
    );
  }

  static bool shouldSkipAutoCheck({DateTime? now}) {
    if (_lastSuccessfulCheckAt == null) return false;
    final last = _lastOutcome;
    if (last == PlayUpdateResult.deferred ||
        last == PlayUpdateResult.inProgress ||
        last == PlayUpdateResult.downloadedReady ||
        last == PlayUpdateResult.cancelled ||
        last == PlayUpdateResult.failed ||
        last == PlayUpdateResult.storeUpdateAvailable) {
      return false;
    }
    final elapsed = (now ?? DateTime.now()).difference(_lastSuccessfulCheckAt!);
    return elapsed < _resumeRecheckCooldown;
  }

  /// Checks Google Play Store via Play In-App Updates API (`IMMEDIATE` first,
  /// `FLEXIBLE` or Store fallback if needed). Stays quiet offline or on APKs.
  static Future<PlayUpdateResult> checkAndStartImmediateUpdate({
    bool force = false,
    Duration initialDelay = const Duration(milliseconds: 450),
    DateTime? now,
  }) async {
    if (_isWidgetTestBinding && !force) {
      return PlayUpdateResult.upToDate;
    }
    if (!force && (_checkInFlight || shouldSkipAutoCheck(now: now))) {
      return _lastOutcome ?? PlayUpdateResult.upToDate;
    }
    if (!force && initialDelay > Duration.zero) {
      await Future<void>.delayed(initialDelay);
    }
    if (kIsWeb || (!force && !Platform.isAndroid)) {
      return PlayUpdateResult.upToDate;
    }
    if (!Platform.isAndroid && !force) {
      return PlayUpdateResult.upToDate;
    }

    _checkInFlight = true;
    try {
      final raw = await _channel.invokeMethod<String>(
        'checkAndStartPlayUpdate',
      );
      final parsed = parsePlayUpdateResult(raw);
      _lastOutcome = parsed;
      _lastSuccessfulCheckAt = now ?? DateTime.now();
      return parsed;
    } on MissingPluginException {
      _lastOutcome = PlayUpdateResult.unavailable;
      return PlayUpdateResult.unavailable;
    } on PlatformException {
      _lastOutcome = PlayUpdateResult.unavailable;
      return PlayUpdateResult.unavailable;
    } finally {
      _checkInFlight = false;
    }
  }
}
