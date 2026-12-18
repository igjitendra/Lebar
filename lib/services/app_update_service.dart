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
  });

  final String versionName;
  final int versionCode;
  final String packageName;
}

enum PlayUpdateResult {
  upToDate,
  updated,
  cancelled,
  failed,
  inProgress,
  unavailable,
}

class AppUpdateService {
  static const _channel = MethodChannel('lebar_book/updater');

  static bool _startupCheckedThisSession = false;
  static VoidCallback? _onImmediateUpdateBlocked;

  static void registerMandatoryBlockCallback(VoidCallback? callback) {
    _onImmediateUpdateBlocked = callback;
    if (callback == null) {
      _channel.setMethodCallHandler(null);
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onImmediateUpdateBlocked') {
        _onImmediateUpdateBlocked?.call();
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
      _ => PlayUpdateResult.unavailable,
    };
  }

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

  static Future<InstalledAppInfo> getInstalledAppInfo() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('getAppInfo');
      if (raw != null) {
        return InstalledAppInfo(
          versionName: (raw['versionName'] as String?) ?? '1.0.14',
          versionCode: (raw['versionCode'] as int?) ?? 4,
          packageName:
              (raw['packageName'] as String?) ?? 'com.procsctools.lebarbook',
        );
      }
    } on MissingPluginException {
      // Running in widget tests or non-Android host.
    } on PlatformException {
      // Ignore platform errors and return fallback below.
    }
    return const InstalledAppInfo(
      versionName: '1.0.14',
      versionCode: 4,
      packageName: 'com.procsctools.lebarbook',
    );
  }

  static bool get _isWidgetTestBinding {
    return WidgetsBinding.instance.runtimeType.toString().contains(
      'TestWidgets',
    );
  }

  /// Checks Google Play Store via Play In-App Updates API (`IMMEDIATE` flow).
  /// Stays quiet and fast offline or on non-Play installs.
  static Future<PlayUpdateResult> checkAndStartImmediateUpdate({
    bool force = false,
  }) async {
    if (_isWidgetTestBinding && !force) {
      return PlayUpdateResult.upToDate;
    }
    if (!force) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    }
    if (!force && _startupCheckedThisSession) {
      return PlayUpdateResult.upToDate;
    }
    if (kIsWeb || !Platform.isAndroid) {
      return PlayUpdateResult.upToDate;
    }
    _startupCheckedThisSession = true;

    try {
      final raw = await _channel.invokeMethod<String>(
        'checkAndStartPlayUpdate',
      );
      return parsePlayUpdateResult(raw);
    } on MissingPluginException {
      return PlayUpdateResult.unavailable;
    } on PlatformException {
      return PlayUpdateResult.unavailable;
    }
  }
}
