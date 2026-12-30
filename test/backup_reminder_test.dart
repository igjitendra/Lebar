import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/core/utils/backup_reminder.dart';

void main() {
  final now = DateTime(2026, 12, 30, 12);
  int daysAgo(int d) => now.subtract(Duration(days: d)).millisecondsSinceEpoch;

  group('BackupReminderPolicy', () {
    test('silent for new users with little data', () {
      expect(
        BackupReminderPolicy.shouldRemind(
          lastBackupAtMs: 0,
          snoozeUntilMs: 0,
          recordCount: 3,
          now: now,
        ),
        isFalse,
      );
    });

    test('reminds when never backed up and data exists', () {
      expect(
        BackupReminderPolicy.shouldRemind(
          lastBackupAtMs: 0,
          snoozeUntilMs: 0,
          recordCount: 10,
          now: now,
        ),
        isTrue,
      );
    });

    test('reminds only after 7 days since last backup', () {
      bool remind(int d) => BackupReminderPolicy.shouldRemind(
        lastBackupAtMs: daysAgo(d),
        snoozeUntilMs: 0,
        recordCount: 10,
        now: now,
      );
      expect(remind(6), isFalse);
      expect(remind(7), isTrue);
      expect(remind(30), isTrue);
    });

    test('snooze hides the reminder until it expires', () {
      expect(
        BackupReminderPolicy.shouldRemind(
          lastBackupAtMs: daysAgo(20),
          snoozeUntilMs: now
              .add(const Duration(days: 1))
              .millisecondsSinceEpoch,
          recordCount: 10,
          now: now,
        ),
        isFalse,
      );
    });

    test('daysSince returns -1 when never backed up', () {
      expect(BackupReminderPolicy.daysSince(0, now), -1);
      expect(BackupReminderPolicy.daysSince(daysAgo(3), now), 3);
    });
  });
}
