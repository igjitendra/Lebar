import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/backup_reminder_banner.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/lebar_book/widgets/attendance_calendar.dart';
import 'package:lebar_book/features/lebar_book/widgets/attendance_match_sheet.dart';
import 'package:lebar_book/features/lebar_book/widgets/bulk_mark_sheet.dart';
import 'package:lebar_book/features/lebar_book/widgets/contractor_team_sheet.dart';
import 'package:lebar_book/features/lebar_book/widgets/day_entry_sheet.dart';
import 'package:lebar_book/features/lebar_book/widgets/salary_ledger_card.dart';
import 'package:lebar_book/features/lebar_book/widgets/summary_card.dart';
import 'package:lebar_book/features/lebar_book/widgets/voice_entry_button.dart';
import 'package:lebar_book/features/reports_settings/pages/settings_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/reports_settings/widgets/attendance_share_card.dart';
import 'package:lebar_book/features/reports_settings/widgets/salary_setup_sheet.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

part 'lebar_book_page_widgets.dart';

enum _LogFilter { all, ot, advance, photos }

class LebarBookPage extends StatefulWidget {
  const LebarBookPage({super.key});

  @override
  State<LebarBookPage> createState() => _LebarBookPageState();
}

class _LebarBookPageState extends State<LebarBookPage> {
  _LogFilter _filter = _LogFilter.all;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final scheme = context.colors;
    final month = attendance.selectedMonth;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final todayEntry = attendance.entryForDate(today);
    final monthEntries = attendance.entriesForMonth(month.year, month.month);
    final autoPaidSundays = attendance.autoPaidSundayKeysForMonth(
      month.year,
      month.month,
      settings,
    );
    final effectiveEntries = attendance.effectiveEntriesForMonth(
      month.year,
      month.month,
      settings,
      autoSundayNote: strings.autoPaidSunBadge,
    );
    final summary = attendance.summarizeMonth(
      month.year,
      month.month,
      settings,
    );
    final ledger = attendance.ledgerForMonth(month.year, month.month, settings);
    final monthLabel = AppDateUtils.formatMonthYear(
      month.year,
      month.month,
      hindi: strings.hindi,
    );

    final entryMap = <String, AttendanceEntry>{
      for (final e in monthEntries) e.dateKey: e,
    };

    final filteredEntries = switch (_filter) {
      _LogFilter.all => effectiveEntries,
      _LogFilter.ot => effectiveEntries.where((e) => e.otHours > 0).toList(),
      _LogFilter.advance =>
        effectiveEntries.where((e) => e.advanceAmount > 0).toList(),
      _LogFilter.photos =>
        effectiveEntries.where((e) => e.photoPaths.isNotEmpty).toList(),
    };

    final activeWorker = attendance.activeWorker;
    final rates = attendance.activeRates(settings);
    final ownerName = activeWorker != null
        ? activeWorker.name
        : settings.userName;
    final workers = attendance.workers;

    final divisor = SalaryCalculator.divisorForMonth(
      basis: rates.monthlyBasis,
      year: month.year,
      month: month.month,
    );
    final currentDailyRate = attendance.effectiveDailyRateForActive(
      month.year,
      month.month,
      settings,
    );
    final rateSuffix = rates.wageType == WageType.daily
        ? (strings.hindi ? '/दिन' : '/day')
        : (strings.hindi ? '/माह' : '/mo');
    final modeDetail = rates.wageType == WageType.daily
        ? '${strings.dailyWageShort} • ${AppFormatters.formatHours(rates.shiftHours)}'
        : '${strings.monthlySalaryShort} (${divisor}d${rates.sundayPaidOff ? ' • Sun✓' : ''})';
    final subtitleText = ownerName.isNotEmpty
        ? '$ownerName • $modeDetail'
        : modeDetail;

    final currentOtRate = attendance.effectiveOtRateForActive(
      month.year,
      month.month,
      settings,
    );
    final otBadge = rates.otRateMode.shortBadge;
    final otRateDisplay =
        '${AppFormatters.formatInr(currentOtRate)}/h${otBadge.isNotEmpty ? ' ($otBadge)' : ''}';
    final rateHeadline = rates.wageType == WageType.daily
        ? '${AppFormatters.formatInr(rates.baseRate)}$rateSuffix • OT $otRateDisplay'
        : '${AppFormatters.formatInr(rates.baseRate)}$rateSuffix • ${AppFormatters.formatInr(currentDailyRate)}/${strings.hindi ? 'द' : 'd'} • OT $otRateDisplay';

    final todayStatusColor = todayEntry == null
        ? tokens.muted
        : switch (todayEntry.status) {
            AttendanceStatus.present => tokens.present,
            AttendanceStatus.paidHoliday => tokens.holiday,
            AttendanceStatus.halfDay => tokens.halfDay,
            AttendanceStatus.absent => tokens.absent,
          };
    final todayBreakdown = todayEntry != null
        ? attendance.breakdownForEntry(todayEntry, settings)
        : null;

    final halfShiftHours = ((rates.shiftHours / 2) * 2).round() / 2.0;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          sliver: SliverList.list(
            children: [
              const BackupReminderBanner(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.tabLebarBook,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          subtitleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: tokens.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ExpressSquish(
                    haptic: true,
                    scale: 0.92,
                    onTap: () => ContractorTeamSheet.show(context),
                    child: Tooltip(
                      message: strings.teamContractorTitle,
                      child: Container(
                        height: 42,
                        padding: EdgeInsets.symmetric(
                          horizontal: workers.isEmpty ? 11 : 12,
                        ),
                        decoration: BoxDecoration(
                          color: activeWorker != null
                              ? scheme.primary.withValues(alpha: 0.14)
                              : scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: activeWorker != null
                                ? scheme.primary
                                : tokens.cardBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.users,
                              size: 20,
                              color: activeWorker != null
                                  ? scheme.primary
                                  : scheme.onSurface,
                            ),
                            if (workers.isNotEmpty) ...[
                              const SizedBox(width: 5),
                              Text(
                                '${workers.length}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: activeWorker != null
                                      ? scheme.primary
                                      : scheme.onSurface,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const SettingsIconButton(),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (workers.isNotEmpty) ...[
                    Flexible(
                      child: ExpressSquish(
                        haptic: true,
                        onTap: () => ContractorTeamSheet.show(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: activeWorker != null
                                ? scheme.primary.withValues(alpha: 0.14)
                                : scheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: activeWorker != null
                                  ? scheme.primary.withValues(alpha: 0.45)
                                  : tokens.cardBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                activeWorker != null
                                    ? LucideIcons.hammer
                                    : LucideIcons.userRound,
                                size: 16,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  activeWorker?.name ?? strings.myLedgerLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: activeWorker != null
                                        ? scheme.primary
                                        : scheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                LucideIcons.chevronDown,
                                size: 15,
                                color: tokens.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: ExpressSquish(
                      haptic: true,
                      onTap: () => SalarySetupSheet.show(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: tokens.cardBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.wallet,
                                    size: 16,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 7),
                                  Flexible(
                                    child: Text(
                                      rateHeadline,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              LucideIcons.pencil,
                              size: 15,
                              color: tokens.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 0,
                child: ExpressCard(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${strings.today} • ${AppDateUtils.formatDayMonth(today, hindi: strings.hindi)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: todayStatusColor.withValues(
                                      alpha: todayEntry == null ? 0.14 : 0.18,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    todayEntry == null
                                        ? strings.pendingTodayBadge
                                        : strings.statusText(todayEntry.status),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: todayStatusColor,
                                    ),
                                  ),
                                ),
                                if (todayBreakdown != null &&
                                    todayBreakdown.grossEarnings > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primary.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      AppFormatters.formatInr(
                                        todayBreakdown.grossEarnings,
                                        showPlus: true,
                                      ),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: scheme.primary,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          const VoiceEntryButton(),
                          const SizedBox(width: 6),
                          ExpressSquish(
                            haptic: true,
                            onTap: () => DayEntrySheet.show(
                              context,
                              date: today,
                              existing: todayEntry,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: scheme.primary.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.slidersHorizontal,
                                    size: 16,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    strings.hindi ? 'OT / प्रूफ' : 'OT / Proof',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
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
                                AppReviewService.triggerFromContext(context);
                              },
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _QuickStatusBtn(
                              label: 'HD',
                              sublabel: strings.hindi ? 'आधा' : 'Half',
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
                                AppReviewService.triggerFromContext(context);
                              },
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _QuickStatusBtn(
                              label: 'PH',
                              sublabel: strings.paidHolidayShort,
                              color: tokens.holiday,
                              selected:
                                  todayEntry?.status ==
                                  AttendanceStatus.paidHoliday,
                              onTap: () {
                                HapticFeedback.mediumImpact();
                                attendance.quickMarkToday(
                                  AttendanceStatus.paidHoliday,
                                  settings,
                                );
                                AppReviewService.triggerFromContext(context);
                              },
                            ),
                          ),
                          const SizedBox(width: 6),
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
                                AppReviewService.triggerFromContext(context);
                              },
                            ),
                          ),
                        ],
                      ),
                      AnimatedSize(
                        duration: Express.quick,
                        curve: Express.settle,
                        child:
                            todayEntry != null &&
                                todayEntry.status != AttendanceStatus.absent
                            ? Padding(
                                padding: const EdgeInsets.only(top: 9),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      _QuickActionChip(
                                        icon: LucideIcons.clock,
                                        label: '+1h OT',
                                        tint: tokens.proof,
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          attendance.quickAddTodayOt(
                                            1,
                                            settings,
                                          );
                                          AppReviewService.triggerFromContext(
                                            context,
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 6),
                                      _QuickActionChip(
                                        icon: LucideIcons.clock,
                                        label: '+2h OT',
                                        tint: tokens.proof,
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          attendance.quickAddTodayOt(
                                            2,
                                            settings,
                                          );
                                          AppReviewService.triggerFromContext(
                                            context,
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 6),
                                      _QuickActionChip(
                                        icon: LucideIcons.zap,
                                        label:
                                            '+${AppFormatters.formatHours(halfShiftHours)} (½)',
                                        tint: scheme.primary,
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          attendance.quickAddTodayOt(
                                            halfShiftHours,
                                            settings,
                                          );
                                          AppReviewService.triggerFromContext(
                                            context,
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 6),
                                      _QuickActionChip(
                                        icon: LucideIcons.handCoins,
                                        label: strings.hindi
                                            ? '₹ खर्ची'
                                            : '₹ Advance',
                                        tint: tokens.halfDay,
                                        onTap: () => DayEntrySheet.show(
                                          context,
                                          date: today,
                                          existing: todayEntry,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _QuickActionChip(
                                        icon: LucideIcons.camera,
                                        label: strings.hindi ? 'फोटो' : 'Proof',
                                        tint: tokens.proof,
                                        onTap: () => DayEntrySheet.show(
                                          context,
                                          date: today,
                                          existing: todayEntry,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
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
                  onShareTap: () => AttendanceShareCardDialog.show(
                    context,
                    workerName: ownerName,
                    summary: summary,
                    strings: strings,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 2,
                child: SalaryLedgerCard(
                  ledger: ledger,
                  strings: strings,
                  contractor: !attendance.isSelfLedger,
                ),
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 2,
                child: AttendanceCalendar(
                  month: month,
                  entriesByKey: entryMap,
                  autoPaidSundays: autoPaidSundays,
                  strings: strings,
                  weekStart: settings.weekStart,
                  onShiftMonth: attendance.shiftMonth,
                  onJumpToday: attendance.jumpToTodayMonth,
                  onBulkMarkTap: () =>
                      BulkMarkSheet.show(context, month: month),
                  onTapDay: (date) => DayEntrySheet.show(
                    context,
                    date: date,
                    existing: attendance.entryForDate(date),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    LucideIcons.calendarCheck,
                    size: 18,
                    color: tokens.muted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${strings.monthLogTitle} (${effectiveEntries.length})',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () =>
                        AttendanceMatchSheet.show(context, month: month),
                    icon: const Icon(LucideIcons.handshake, size: 16),
                    label: Text(strings.matchBtn),
                  ),
                ],
              ),
              if (effectiveEntries.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label:
                            '${strings.filterAll} (${effectiveEntries.length})',
                        selected: _filter == _LogFilter.all,
                        onTap: () => setState(() => _filter = _LogFilter.all),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        label:
                            '${strings.filterOt} (${effectiveEntries.where((e) => e.otHours > 0).length})',
                        selected: _filter == _LogFilter.ot,
                        onTap: () => setState(() => _filter = _LogFilter.ot),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        label:
                            '${strings.filterAdvance} (${effectiveEntries.where((e) => e.advanceAmount > 0).length})',
                        selected: _filter == _LogFilter.advance,
                        onTap: () =>
                            setState(() => _filter = _LogFilter.advance),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        label:
                            '${strings.filterPhotos} (${effectiveEntries.where((e) => e.photoPaths.isNotEmpty).length})',
                        selected: _filter == _LogFilter.photos,
                        onTap: () =>
                            setState(() => _filter = _LogFilter.photos),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (filteredEntries.isEmpty)
                ExpressCard(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    strings.noEntriesYet,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: tokens.muted),
                  ),
                )
              else
                ExpressGroup(
                  children: [
                    for (final entry in filteredEntries)
                      _EntryLogTile(
                        entry: entry,
                        breakdown: attendance.breakdownForEntry(
                          entry,
                          settings,
                        ),
                        hindi: strings.hindi,
                        onTap: () => DayEntrySheet.show(
                          context,
                          date: AppDateUtils.parseDayKey(entry.dateKey),
                          existing: autoPaidSundays.contains(entry.dateKey)
                              ? null
                              : entry,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
