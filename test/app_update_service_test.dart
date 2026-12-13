import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/services/app_update_service.dart';

void main() {
  group('AppUpdateService', () {
    test('parseVersionTag handles semver with and without build code', () {
      expect(AppUpdateService.parseVersionTag('v1.0.1+8'), (
        versionName: '1.0.1',
        versionCode: 8,
      ));
      expect(AppUpdateService.parseVersionTag('1.2.0'), (
        versionName: '1.2.0',
        versionCode: 0,
      ));
      expect(AppUpdateService.parseVersionTag('V2.0+15'), (
        versionName: '2.0',
        versionCode: 15,
      ));
      expect(AppUpdateService.parseVersionTag('draft-note'), isNull);
    });

    test('isRemoteNewer compares semver first then build number', () {
      expect(
        AppUpdateService.isRemoteNewer(
          localVersionName: '1.0.0',
          localVersionCode: 10,
          remoteVersionName: '1.0.1',
          remoteVersionCode: 2,
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isRemoteNewer(
          localVersionName: '1.0.1',
          localVersionCode: 6,
          remoteVersionName: '1.0.1',
          remoteVersionCode: 7,
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isRemoteNewer(
          localVersionName: '1.0.1',
          localVersionCode: 7,
          remoteVersionName: '1.0.1',
          remoteVersionCode: 7,
        ),
        isFalse,
      );
      expect(
        AppUpdateService.isRemoteNewer(
          localVersionName: '1.2.0',
          localVersionCode: 5,
          remoteVersionName: '1.1.9',
          remoteVersionCode: 20,
        ),
        isFalse,
      );
    });

    test('pickBestApkAsset prioritizes supported device ABI over others', () {
      const assets = [
        {
          'name': 'checksums.txt',
          'browser_download_url': 'https://example.com/checksums.txt',
          'size': 200,
        },
        {
          'name': 'LebarBook-armeabi-v7a.apk',
          'browser_download_url': 'https://example.com/armeabi-v7a.apk',
          'size': 21000000,
        },
        {
          'name': 'LebarBook-arm64-v8a.apk',
          'browser_download_url': 'https://example.com/arm64-v8a.apk',
          'size': 23000000,
        },
      ];

      final arm64 = AppUpdateService.pickBestApkAsset(assets, [
        'arm64-v8a',
        'armeabi-v7a',
      ]);
      expect(arm64?.name, 'LebarBook-arm64-v8a.apk');

      final arm32 = AppUpdateService.pickBestApkAsset(assets, ['armeabi-v7a']);
      expect(arm32?.name, 'LebarBook-armeabi-v7a.apk');

      final fallback = AppUpdateService.pickBestApkAsset(assets, ['mips64']);
      expect(fallback?.name, 'LebarBook-armeabi-v7a.apk');

      final single = AppUpdateService.pickBestApkAsset(
        const [
          {
            'name': 'LebarBook.apk',
            'browser_download_url': 'https://example.com/LebarBook.apk',
            'size': 28000000,
          },
        ],
        const ['arm64-v8a'],
      );
      expect(single?.name, 'LebarBook.apk');
    });

    test('parseLatestReleaseJson parses release notes and ignores drafts', () {
      final draft = AppUpdateService.parseLatestReleaseJson(
        {
          'draft': true,
          'tag_name': 'v1.0.2+9',
          'assets': [
            {
              'name': 'LebarBook-arm64-v8a.apk',
              'browser_download_url': 'https://example.com/app.apk',
              'size': 23000000,
            },
          ],
        },
        const ['arm64-v8a'],
      );
      expect(draft, isNull);

      final valid = AppUpdateService.parseLatestReleaseJson(
        {
          'draft': false,
          'prerelease': false,
          'tag_name': 'v1.0.2+9',
          'name': 'Lebar Book v1.0.2+9',
          'body': '- Streak home calendar\n- In-app OTA updater',
          'html_url':
              'https://github.com/igjitendra/Lebar/releases/tag/v1.0.2+9',
          'assets': [
            {
              'name': 'LebarBook-arm64-v8a.apk',
              'browser_download_url': 'https://example.com/app.apk',
              'size': 23500000,
            },
          ],
        },
        const ['arm64-v8a'],
      );
      expect(valid, isNotNull);
      expect(valid!.versionName, '1.0.2');
      expect(valid.versionCode, 9);
      expect(valid.asset.name, 'LebarBook-arm64-v8a.apk');
      expect(valid.releaseNotes, contains('Streak home calendar'));
    });
  });
}
