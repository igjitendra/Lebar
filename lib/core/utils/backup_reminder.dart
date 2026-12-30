/// Decides when to nudge the user to take an off-phone backup.
class BackupReminderPolicy {
  const BackupReminderPolicy._();

  static const remindAfterDays = 7;
  static const snoozeDays = 3;

  /// Users with fewer records than this have little to lose yet.
  static const minRecords = 5;

  static bool shouldRemind({
    required int lastBackupAtMs,
    required int snoozeUntilMs,
    required int recordCount,
    required DateTime now,
  }) {
    if (recordCount < minRecords) return false;
    final nowMs = now.millisecondsSinceEpoch;
    if (snoozeUntilMs > nowMs) return false;
    if (lastBackupAtMs <= 0) return true;
    return daysSince(lastBackupAtMs, now) >= remindAfterDays;
  }

  /// Whole days since [ms]; -1 if no backup was ever taken.
  static int daysSince(int ms, DateTime now) {
    if (ms <= 0) return -1;
    final diff = now.difference(DateTime.fromMillisecondsSinceEpoch(ms));
    return diff.isNegative ? 0 : diff.inDays;
  }
}
