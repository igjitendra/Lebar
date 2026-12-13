import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/lebar_book/widgets/attendance_calendar.dart';
import 'package:lebar_book/features/lebar_book/widgets/day_entry_sheet.dart';
import 'package:lebar_book/features/lebar_book/widgets/summary_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/reports_settings/widgets/salary_setup_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class LebarBookPage extends StatelessWidget {
  const LebarBookPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final month = attendance.selectedMonth;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final todayEntry = attendance.entryForDate(today);
    final monthEntries = attendance.entriesForMonth(month.year, month.month);
    final summary = attendance.summarizeMonth(
      month.year,
      month.month,
      settings,
    );
    final monthLabel = AppDateUtils.formatMonthYear(
      month.year,
      month.month,
      hindi: strings.hindi,
    );

    final entryMap = <String, AttendanceEntry>{
      for (final e in monthEntries) e.dateKey: e,
    };

    final rateSuffix = settings.wageType == WageType.daily
        ? (strings.hindi ? '/दिन' : '/day')
        : (strings.hindi ? '/माह' : '/mo');
    final modeLabel = settings.wageType == WageType.daily
        ? strings.dailyWageShort
        : strings.monthlySalaryShort;
    final subtitleText = settings.userName.isNotEmpty
        ? '${settings.userName} • $modeLabel'
        : modeLabel;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          sliver: SliverList.list(
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.tabLebarBook,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        subtitleText,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: tokens.muted,
                        ),
                      ),
                    ],
                  ),
                  ActionChip(
                    avatar: Icon(
                      LucideIcons.wallet,
                      size: 15,
                      color: context.colors.primary,
                    ),
                    label: Text(
                      '${AppFormatters.formatInr(settings.baseRate, decimalIfNeeded: false)}$rateSuffix • '
                      'OT ${AppFormatters.formatInr(settings.otRatePerHour, decimalIfNeeded: false)}/h',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () => SalarySetupSheet.show(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Entrance(
                index: 0,
                child: ExpressCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  '${strings.today} • ${AppDateUtils.formatDayMonth(today, hindi: strings.hindi)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          (todayEntry == null
                                                  ? tokens.halfDay
                                                  : tokens.present)
                                              .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      todayEntry == null
                                          ? strings.pendingTodayBadge
                                          : strings.statusText(
                                              todayEntry.status,
                                            ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: todayEntry == null
                                            ? tokens.halfDay
                                            : tokens.present,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => DayEntrySheet.show(
                              context,
                              date: today,
                              existing: todayEntry,
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(LucideIcons.camera, size: 15),
                            label: Text(
                              strings.hindi ? 'OT / प्रूफ' : 'OT / Proof',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickStatusBtn(
                              label: 'P',
                              sublabel: strings.hindi ? 'हाजिर' : 'Present',
                              color: tokens.present,
                              selected:
                                  todayEntry?.status ==
                                  AttendanceStatus.present,
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                attendance.quickMarkToday(
                                  AttendanceStatus.present,
                                  settings,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _QuickStatusBtn(
                              label: 'HD',
                              sublabel: strings.hindi ? 'आधा दिन' : 'Half',
                              color: tokens.halfDay,
                              selected:
                                  todayEntry?.status ==
                                  AttendanceStatus.halfDay,
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                attendance.quickMarkToday(
                                  AttendanceStatus.halfDay,
                                  settings,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _QuickStatusBtn(
                              label: 'A',
                              sublabel: strings.hindi ? 'छुट्टी' : 'Absent',
                              color: tokens.absent,
                              selected:
                                  todayEntry?.status == AttendanceStatus.absent,
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                attendance.quickMarkToday(
                                  AttendanceStatus.absent,
                                  settings,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 1,
                child: LebarSummaryCard(
                  summary: summary,
                  strings: strings,
                  monthLabel: monthLabel,
                ),
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 2,
                child: AttendanceCalendar(
                  month: month,
                  entriesByKey: entryMap,
                  strings: strings,
                  weekStart: settings.weekStart,
                  onShiftMonth: attendance.shiftMonth,
                  onJumpToday: attendance.jumpToTodayMonth,
                  onTapDay: (date) => DayEntrySheet.show(
                    context,
                    date: date,
                    existing: attendance.entryForDate(date),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                strings.tapDayHint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: tokens.muted),
              ),
              const SizedBox(height: 16),
              Text(
                '${strings.monthLogTitle} (${monthEntries.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              if (monthEntries.isEmpty)
                ExpressCard(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    strings.noEntriesYet,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: tokens.muted),
                  ),
                )
              else
                for (var i = 0; i < monthEntries.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Entrance(
                      index: i,
                      child: _EntryLogTile(
                        entry: monthEntries[i],
                        hindi: strings.hindi,
                        onTap: () => DayEntrySheet.show(
                          context,
                          date: AppDateUtils.parseDayKey(
                            monthEntries[i].dateKey,
                          ),
                          existing: monthEntries[i],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickStatusBtn extends StatelessWidget {
  const _QuickStatusBtn({
    required this.label,
    required this.sublabel,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExpressSquish(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Express.fast,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.22)
              : context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : context.tokens.cardBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              Icon(LucideIcons.circleCheckBig, size: 14, color: color),
              const SizedBox(width: 4),
            ] else ...[
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                sublabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? color : context.colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryLogTile extends StatelessWidget {
  const _EntryLogTile({
    required this.entry,
    required this.hindi,
    required this.onTap,
  });

  final AttendanceEntry entry;
  final bool hindi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final date = AppDateUtils.parseDayKey(entry.dateKey);
    final statusColor = switch (entry.status) {
      AttendanceStatus.present => tokens.present,
      AttendanceStatus.halfDay => tokens.halfDay,
      AttendanceStatus.absent => tokens.absent,
    };

    return ExpressCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 18,
      haptic: true,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              entry.status.shortCode,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: statusColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppDateUtils.formatShortDate(date, hindi: hindi),
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (entry.note.isNotEmpty)
                  Text(
                    entry.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: tokens.muted),
                  ),
              ],
            ),
          ),
          Wrap(
            spacing: 6,
            children: [
              if (entry.otHours > 0)
                _MiniBadge(
                  text: '+${AppFormatters.formatHours(entry.otHours)}',
                  color: tokens.proof,
                ),
              if (entry.advanceAmount > 0)
                _MiniBadge(
                  text:
                      '-${AppFormatters.formatInr(entry.advanceAmount, decimalIfNeeded: false)}',
                  color: tokens.halfDay,
                ),
              if (entry.photoPaths.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: tokens.proof.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    LucideIcons.camera,
                    size: 13,
                    color: tokens.proof,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
