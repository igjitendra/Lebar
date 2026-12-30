import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/utils/backup_reminder.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/backup_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

/// Shows a gentle "take a backup" nudge when the last off-phone backup is
/// older than [BackupReminderPolicy.remindAfterDays]. Renders nothing otherwise.
class BackupReminderBanner extends StatefulWidget {
  const BackupReminderBanner({super.key});

  @override
  State<BackupReminderBanner> createState() => _BackupReminderBannerState();
}

class _BackupReminderBannerState extends State<BackupReminderBanner> {
  bool _busy = false;

  Future<void> _backupNow() async {
    final settings = context.read<SettingsController>();
    final strings = settings.strings;
    setState(() => _busy = true);
    try {
      final shared = await BackupService.exportAndShareZip(
        password: settings.backupPassword,
      );
      if (shared) await settings.markBackupDone();
      if (mounted && shared) AppToast.show(context, strings.backupExported);
    } catch (_) {
      if (mounted) AppToast.show(context, strings.restoreFailed, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final now = DateTime.now();
    final show = BackupReminderPolicy.shouldRemind(
      lastBackupAtMs: settings.lastBackupAtMs,
      snoozeUntilMs: settings.backupSnoozeUntilMs,
      recordCount: attendance.totalRecordCount,
      now: now,
    );
    if (!show) return const SizedBox.shrink();

    final strings = settings.strings;
    final tokens = context.tokens;
    final days = BackupReminderPolicy.daysSince(settings.lastBackupAtMs, now);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ExpressCard(
        color: Color.alphaBlend(
          tokens.halfDay.withValues(alpha: 0.12),
          context.colors.surfaceContainer,
        ),
        borderColor: tokens.halfDay.withValues(alpha: 0.4),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  LucideIcons.hardDriveDownload,
                  size: 20,
                  color: tokens.halfDay,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.backupReminderTitle,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.backupReminderBody(days),
                        style: TextStyle(fontSize: 12.5, color: tokens.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Wrap (not Row) so large system font sizes push the main button
            // to the next line instead of overflowing on 360dp phones.
            Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => settings.snoozeBackupReminder(
                          days: BackupReminderPolicy.snoozeDays,
                        ),
                  child: Text(strings.backupLaterBtn),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : _backupNow,
                  icon: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.share2, size: 16),
                  label: Text(strings.backupNowBtn),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
