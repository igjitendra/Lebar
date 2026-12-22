import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/services/app_update_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('lebar_book/updater');

  setUp(() {
    AppUpdateService.resetForTest();
    AppUpdateService.registerCallbacks();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  tearDown(() {
    AppUpdateService.registerCallbacks();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('AppUpdateService (Play In-App Updates)', () {
    test('parsePlayUpdateResult maps all native Play states cleanly', () {
      expect(
        AppUpdateService.parsePlayUpdateResult('upToDate'),
        PlayUpdateResult.upToDate,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('updated'),
        PlayUpdateResult.updated,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('cancelled'),
        PlayUpdateResult.cancelled,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('failed'),
        PlayUpdateResult.failed,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('inProgress'),
        PlayUpdateResult.inProgress,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('downloadedReady'),
        PlayUpdateResult.downloadedReady,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('storeUpdateAvailable'),
        PlayUpdateResult.storeUpdateAvailable,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('notOwned'),
        PlayUpdateResult.notOwned,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('playStoreMissing'),
        PlayUpdateResult.playStoreMissing,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('deferred'),
        PlayUpdateResult.deferred,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult('unknown'),
        PlayUpdateResult.unavailable,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult(null),
        PlayUpdateResult.unavailable,
      );
    });

    test('requiresMandatoryBarrier covers cancelled, failed & storeUpdateAvailable', () {
      expect(
        AppUpdateService.requiresMandatoryBarrier(PlayUpdateResult.cancelled),
        isTrue,
      );
      expect(
        AppUpdateService.requiresMandatoryBarrier(PlayUpdateResult.failed),
        isTrue,
      );
      expect(
        AppUpdateService.requiresMandatoryBarrier(
          PlayUpdateResult.storeUpdateAvailable,
        ),
        isTrue,
      );
      expect(
        AppUpdateService.requiresMandatoryBarrier(PlayUpdateResult.notOwned),
        isFalse,
      );
      expect(
        AppUpdateService.requiresMandatoryBarrier(PlayUpdateResult.upToDate),
        isFalse,
      );
    });

    test(
      'getInstalledAppInfo returns fallback gracefully without platform',
      () async {
        final info = await AppUpdateService.getInstalledAppInfo();
        expect(info.packageName, 'com.procsctools.lebarbook');
        expect(info.versionName, isNotEmpty);
        expect(info.versionCode, greaterThan(0));
        expect(info.isPlayStoreInstall, isFalse);
      },
    );

    test(
      'checkAndStartImmediateUpdate stays quiet in widget test mode unless forced',
      () async {
        final res = await AppUpdateService.checkAndStartImmediateUpdate();
        expect(res, PlayUpdateResult.upToDate);
      },
    );

    test(
      'resume re-check skips repeat upToDate check for 30m unless forced',
      () async {
        var nativeCalls = 0;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              if (call.method == 'checkAndStartPlayUpdate') {
                nativeCalls += 1;
                return 'upToDate';
              }
              return null;
            });

        final t0 = DateTime(2026, 12, 22, 12, 0);
        final first = await AppUpdateService.checkAndStartImmediateUpdate(
          force: true,
          initialDelay: Duration.zero,
          now: t0,
        );
        expect(first, PlayUpdateResult.upToDate);
        expect(nativeCalls, 1);

        expect(
          AppUpdateService.shouldSkipAutoCheck(
            now: t0.add(const Duration(minutes: 10)),
          ),
          isTrue,
        );
        expect(
          AppUpdateService.shouldSkipAutoCheck(
            now: t0.add(const Duration(minutes: 31)),
          ),
          isFalse,
        );
      },
    );

    test(
      'native callbacks invoke onMandatoryBlocked and onFlexibleDownloaded cleanly',
      () async {
        var blockedCount = 0;
        var downloadedCount = 0;
        AppUpdateService.registerCallbacks(
          onMandatoryBlocked: () => blockedCount += 1,
          onFlexibleDownloaded: () => downloadedCount += 1,
        );

        const codec = StandardMethodCodec();
        await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .handlePlatformMessage(
              channel.name,
              codec.encodeMethodCall(
                const MethodCall('onImmediateUpdateBlocked'),
              ),
              (_) {},
            );
        await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .handlePlatformMessage(
              channel.name,
              codec.encodeMethodCall(
                const MethodCall('onFlexibleUpdateDownloaded'),
              ),
              (_) {},
            );

        expect(blockedCount, 1);
        expect(downloadedCount, 1);
      },
    );

    test(
      'openPlayStore, completeFlexibleUpdate & openExternalUrl return false when unhandled',
      () async {
        expect(await AppUpdateService.openPlayStore(), isFalse);
        expect(await AppUpdateService.completeFlexibleUpdate(), isFalse);
        expect(
          await AppUpdateService.openExternalUrl(
            'https://lebarbook.procsctools.in/support.html',
          ),
          isFalse,
        );
      },
    );
  });
}
