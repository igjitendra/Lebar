import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

class InstalledAppInfo {
  const InstalledAppInfo({
    required this.versionName,
    required this.versionCode,
    required this.packageName,
    required this.supportedAbis,
  });

  final String versionName;
  final int versionCode;
  final String packageName;
  final List<String> supportedAbis;
}

class ApkAssetInfo {
  const ApkAssetInfo({
    required this.name,
    required this.downloadUrl,
    required this.sizeBytes,
  });

  final String name;
  final String downloadUrl;
  final int sizeBytes;
}

class AppReleaseInfo {
  const AppReleaseInfo({
    required this.tagName,
    required this.versionName,
    required this.versionCode,
    required this.title,
    required this.releaseNotes,
    required this.htmlUrl,
    required this.asset,
  });

  final String tagName;
  final String versionName;
  final int versionCode;
  final String title;
  final String releaseNotes;
  final String htmlUrl;
  final ApkAssetInfo asset;
}

enum UpdateCheckStatus { available, upToDate, failed }

class UpdateCheckOutcome {
  const UpdateCheckOutcome({
    required this.status,
    required this.installed,
    this.release,
  });

  final UpdateCheckStatus status;
  final InstalledAppInfo installed;
  final AppReleaseInfo? release;
}

class AppUpdateService {
  static const _channel = MethodChannel('lebar_book/updater');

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

  static const String latestReleaseApi =
      'https://api.github.com/repos/igjitendra/Lebar/releases/latest';

  static bool _startupCheckedThisSession = false;

  static Future<InstalledAppInfo> getInstalledAppInfo() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('getAppInfo');
      if (raw != null) {
        final abisRaw = raw['supportedAbis'];
        final abis = abisRaw is List
            ? abisRaw.map((e) => e.toString()).toList()
            : const <String>['arm64-v8a'];
        return InstalledAppInfo(
          versionName: (raw['versionName'] as String?) ?? '1.0.10',
          versionCode: (raw['versionCode'] as int?) ?? 4,
          packageName:
              (raw['packageName'] as String?) ?? 'com.procsctools.lebarbook',
          supportedAbis: abis,
        );
      }
    } on MissingPluginException {
      // Running in widget tests or non-Android host.
    } on PlatformException {
      // Ignore platform errors and return fallback below.
    }
    return const InstalledAppInfo(
      versionName: '1.0.10',
      versionCode: 4,
      packageName: 'com.procsctools.lebarbook',
      supportedAbis: <String>['arm64-v8a', 'armeabi-v7a'],
    );
  }

  static Future<bool> canRequestPackageInstalls() async {
    try {
      final res = await _channel.invokeMethod<bool>(
        'canRequestPackageInstalls',
      );
      return res ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> openInstallPermissionSettings() async {
    try {
      await _channel.invokeMethod<bool>('openInstallPermissionSettings');
    } on MissingPluginException {
      // Ignore in tests.
    } on PlatformException {
      // Ignore if OEM blocks settings intent.
    }
  }

  static Future<bool> installApk(String filePath) async {
    try {
      final res = await _channel.invokeMethod<bool>('installApk', {
        'path': filePath,
      });
      return res ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Parses tags like `v1.0.1+2`, `1.2.0`, `v2.0.0+15`.
  static ({String versionName, int versionCode})? parseVersionTag(String tag) {
    final cleaned = tag.trim().replaceFirst(RegExp(r'^[vV]'), '');
    if (cleaned.isEmpty) return null;

    final plusParts = cleaned.split('+');
    final semver = plusParts.first.trim();
    if (!RegExp(r'^\d+(?:\.\d+){0,2}$').hasMatch(semver)) {
      return null;
    }
    var buildCode = 0;
    if (plusParts.length > 1) {
      final parsed = int.tryParse(plusParts[1].trim());
      if (parsed != null && parsed > 0) buildCode = parsed;
    }
    return (versionName: semver, versionCode: buildCode);
  }

  /// Compares semantic versions first, then falls back to build number.
  static bool isRemoteNewer({
    required String localVersionName,
    required int localVersionCode,
    required String remoteVersionName,
    required int remoteVersionCode,
  }) {
    final localParts = _parseVersionSegments(localVersionName);
    final remoteParts = _parseVersionSegments(remoteVersionName);
    final len = localParts.length > remoteParts.length
        ? localParts.length
        : remoteParts.length;

    for (var i = 0; i < len; i++) {
      final l = i < localParts.length ? localParts[i] : 0;
      final r = i < remoteParts.length ? remoteParts[i] : 0;
      if (r > l) return true;
      if (r < l) return false;
    }

    if (remoteVersionCode > 0 && localVersionCode > 0) {
      return remoteVersionCode > localVersionCode;
    }
    return false;
  }

  static List<int> _parseVersionSegments(String version) {
    final core = version.split('+').first.trim();
    return core.split('.').map((s) => int.tryParse(s.trim()) ?? 0).toList();
  }

  /// Selects the best APK asset matching device `supportedAbis` priority.
  static ApkAssetInfo? pickBestApkAsset(
    List<dynamic> assets,
    List<String> supportedAbis,
  ) {
    final apks = <ApkAssetInfo>[];
    for (final item in assets) {
      if (item is! Map) continue;
      final name = (item['name'] as String?) ?? '';
      final url = (item['browser_download_url'] as String?) ?? '';
      final size = (item['size'] as num?)?.toInt() ?? 0;
      if (name.toLowerCase().endsWith('.apk') && url.isNotEmpty) {
        apks.add(ApkAssetInfo(name: name, downloadUrl: url, sizeBytes: size));
      }
    }
    if (apks.isEmpty) return null;

    for (final abi in supportedAbis) {
      final needle = abi.toLowerCase();
      for (final asset in apks) {
        if (asset.name.toLowerCase().contains(needle)) {
          return asset;
        }
      }
    }

    for (final asset in apks) {
      if (asset.name.toLowerCase().contains('universal')) {
        return asset;
      }
    }
    return apks.first;
  }

  static AppReleaseInfo? parseLatestReleaseJson(
    Map<String, dynamic> json,
    List<String> supportedAbis,
  ) {
    if (json['draft'] == true || json['prerelease'] == true) {
      return null;
    }
    final tag = (json['tag_name'] as String?) ?? '';
    final parsed = parseVersionTag(tag);
    if (parsed == null) return null;

    final assetsRaw = json['assets'];
    if (assetsRaw is! List) return null;
    final asset = pickBestApkAsset(assetsRaw, supportedAbis);
    if (asset == null) return null;

    return AppReleaseInfo(
      tagName: tag,
      versionName: parsed.versionName,
      versionCode: parsed.versionCode,
      title: ((json['name'] as String?) ?? tag).trim(),
      releaseNotes: ((json['body'] as String?) ?? '').trim(),
      htmlUrl: (json['html_url'] as String?) ?? '',
      asset: asset,
    );
  }

  static bool get _isWidgetTestBinding {
    return WidgetsBinding.instance.runtimeType.toString().contains(
      'TestWidgets',
    );
  }

  /// Checks GitHub Releases once per session unless `force` is true.
  /// Never throws when offline so normal site/factory usage stays fast.
  static Future<UpdateCheckOutcome> checkForUpdate({bool force = false}) async {
    final installed = await getInstalledAppInfo();
    if (_isWidgetTestBinding && !force) {
      return UpdateCheckOutcome(
        status: UpdateCheckStatus.upToDate,
        installed: installed,
      );
    }
    if (!force) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }
    if (!force && _startupCheckedThisSession) {
      return UpdateCheckOutcome(
        status: UpdateCheckStatus.upToDate,
        installed: installed,
      );
    }
    if (kIsWeb || !Platform.isAndroid) {
      return UpdateCheckOutcome(
        status: UpdateCheckStatus.upToDate,
        installed: installed,
      );
    }
    _startupCheckedThisSession = true;

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
    try {
      final request = await client
          .getUrl(Uri.parse(latestReleaseApi))
          .timeout(const Duration(seconds: 5));
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      request.headers.set(HttpHeaders.userAgentHeader, 'LebarBook-Android');

      final response = await request.close().timeout(
        const Duration(seconds: 6),
      );
      if (response.statusCode != 200) {
        return UpdateCheckOutcome(
          status: response.statusCode == 404
              ? UpdateCheckStatus.upToDate
              : UpdateCheckStatus.failed,
          installed: installed,
        );
      }

      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 6));
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        return UpdateCheckOutcome(
          status: UpdateCheckStatus.failed,
          installed: installed,
        );
      }

      final remote = parseLatestReleaseJson(decoded, installed.supportedAbis);
      if (remote == null) {
        return UpdateCheckOutcome(
          status: UpdateCheckStatus.upToDate,
          installed: installed,
        );
      }

      final newer = isRemoteNewer(
        localVersionName: installed.versionName,
        localVersionCode: installed.versionCode,
        remoteVersionName: remote.versionName,
        remoteVersionCode: remote.versionCode,
      );

      return UpdateCheckOutcome(
        status: newer
            ? UpdateCheckStatus.available
            : UpdateCheckStatus.upToDate,
        installed: installed,
        release: newer ? remote : null,
      );
    } catch (_) {
      return UpdateCheckOutcome(
        status: UpdateCheckStatus.failed,
        installed: installed,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Streams APK download into temporary cache and returns saved file path.
  static Future<String> downloadApk(
    AppReleaseInfo release, {
    required void Function(double progress, int receivedBytes, int totalBytes)
    onProgress,
  }) async {
    final tempRoot = await getTemporaryDirectory();
    final updatesDir = Directory('${tempRoot.path}/updates');
    if (!updatesDir.existsSync()) {
      updatesDir.createSync(recursive: true);
    }

    // Clear old downloaded APKs to keep storage lean.
    for (final existing in updatesDir.listSync()) {
      if (existing is File && existing.path.endsWith('.apk')) {
        try {
          existing.deleteSync();
        } catch (_) {}
      }
    }

    final file = File('${updatesDir.path}/${release.asset.name}');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);

    try {
      final request = await client
          .getUrl(Uri.parse(release.asset.downloadUrl))
          .timeout(const Duration(seconds: 15));
      request.headers.set(HttpHeaders.userAgentHeader, 'LebarBook-Android');

      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('HTTP ${response.statusCode}');
      }

      final totalBytes = response.contentLength > 0
          ? response.contentLength
          : release.asset.sizeBytes;
      var received = 0;

      final sink = file.openWrite();
      try {
        await for (final chunk in response.timeout(
          const Duration(seconds: 25),
        )) {
          sink.add(chunk);
          received += chunk.length;
          final progress = totalBytes > 0
              ? (received / totalBytes).clamp(0.0, 1.0)
              : -1.0;
          onProgress(progress, received, totalBytes);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      if (!file.existsSync() || file.lengthSync() < 100000) {
        throw const FileSystemException('Downloaded APK is incomplete');
      }

      return file.path;
    } catch (_) {
      if (file.existsSync()) {
        try {
          file.deleteSync();
        } catch (_) {}
      }
      rethrow;
    } finally {
      client.close(force: true);
    }
  }
}
