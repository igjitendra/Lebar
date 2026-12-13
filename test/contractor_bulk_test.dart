import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDir;

  setUp(() async {
    testDir = await Directory.systemTemp.createTemp('lebar_contractor_test');
    await LocalStore.init(testDir: testDir.path);
  });

  tearDown(() async {
    await Hive.close().timeout(
      const Duration(seconds: 2),
      onTimeout: () => const <void>[],
    );
    try {
      if (testDir.existsSync()) {
        testDir.deleteSync(recursive: true);
      }
    } on FileSystemException {
      // Ignore cleanup race.
    }
  });

  test(
    'Bulk mark & multi-worker ledgers isolate entries and compute team payroll',
    () async {
      final settings = SettingsController();
      final attendance = AttendanceController();

      // Mark Dec 2 as half-day first, then bulk mark Dec 1..5 with onlyUnmarked=true.
      await attendance.saveEntry(
        date: DateTime(2026, 12, 2),
        status: AttendanceStatus.halfDay,
        otHours: 1,
        advanceAmount: 0,
        note: 'Existing',
        photoPaths: const [],
        settings: settings,
      );

      final markedCount = await attendance.bulkMarkDates(
        dates: [
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 2),
          DateTime(2026, 12, 3),
          DateTime(2026, 12, 4),
          DateTime(2026, 12, 5),
        ],
        status: AttendanceStatus.present,
        otHours: 0,
        onlyUnmarked: true,
        settings: settings,
      );
      expect(markedCount, 4);
      expect(
        attendance.entryForDate(DateTime(2026, 12, 2))?.status,
        AttendanceStatus.halfDay,
      );

      // Add 2 contractor workers with different wages and mark days independently.
      final ramesh = await attendance.addWorker(
        name: 'Ramesh',
        role: 'Mason',
        baseRate: 800,
        otRatePerHour: 120,
      );
      final suresh = await attendance.addWorker(
        name: 'Suresh',
        role: 'Helper',
        baseRate: 500,
        otRateMode: OtRateMode.double2x,
        shiftHours: 8, // 500 / 8 * 2 = 125/hr OT
      );

      await attendance.selectWorker(ramesh.workerId);
      await attendance.saveEntry(
        date: DateTime(2026, 12, 10),
        status: AttendanceStatus.present,
        otHours: 2,
        advanceAmount: 200,
        note: '',
        photoPaths: const [],
        settings: settings,
      );

      await attendance.selectWorker(suresh.workerId);
      await attendance.saveEntry(
        date: DateTime(2026, 12, 10),
        status: AttendanceStatus.paidHoliday,
        otHours: 0,
        advanceAmount: 0,
        note: '',
        photoPaths: const [],
        settings: settings,
      );
      await attendance.saveEntry(
        date: DateTime(2026, 12, 11),
        status: AttendanceStatus.present,
        otHours: 2, // 2 * 125 = 250
        advanceAmount: 0,
        note: '',
        photoPaths: const [],
        settings: settings,
      );

      final rameshSum = attendance.summarizeMonth(
        2026,
        12,
        settings,
        workerId: ramesh.workerId,
      );
      final sureshSum = attendance.summarizeMonth(
        2026,
        12,
        settings,
        workerId: suresh.workerId,
      );

      // Ramesh: 800 + 240 - 200 = 840
      expect(rameshSum.netPayable, 840.0);
      // Suresh: (500 + 500) + 250 = 1250
      expect(sureshSum.paidHolidays, 1);
      expect(sureshSum.netPayable, 1250.0);
      // Total contractor team payroll = 2090
      expect(attendance.teamPayrollNetForMonth(2026, 12, settings), 2090.0);

      // Backup payload exports & restores workers and isolated worker entries cleanly.
      final payload = LocalStore.exportBackupPayload();
      await LocalStore.restoreBackupPayload(payload);
      final reloaded = AttendanceController();
      expect(reloaded.workers.length, 2);
      expect(reloaded.teamPayrollNetForMonth(2026, 12, settings), 2090.0);
    },
  );
}
