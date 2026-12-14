import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/services/app_update_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
        AppUpdateService.parsePlayUpdateResult('unknown'),
        PlayUpdateResult.unavailable,
      );
      expect(
        AppUpdateService.parsePlayUpdateResult(null),
        PlayUpdateResult.unavailable,
      );
    });

    test(
      'getInstalledAppInfo returns fallback gracefully without platform',
      () async {
        final info = await AppUpdateService.getInstalledAppInfo();
        expect(info.packageName, 'com.procsctools.lebarbook');
        expect(info.versionName, isNotEmpty);
        expect(info.versionCode, greaterThan(0));
      },
    );

    test(
      'checkAndStartImmediateUpdate stays quiet in widget test mode',
      () async {
        final res = await AppUpdateService.checkAndStartImmediateUpdate();
        expect(res, PlayUpdateResult.upToDate);
      },
    );

    test(
      'openPlayStore and openExternalUrl return false when unhandled',
      () async {
        expect(await AppUpdateService.openPlayStore(), isFalse);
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
