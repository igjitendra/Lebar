import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/core/widgets/share_app_sheet.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/lebar_book/widgets/contractor_team_sheet.dart';
import 'package:lebar_book/features/reports_settings/pages/settings_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/reports_settings/widgets/attendance_heatmap_card.dart';
import 'package:lebar_book/features/reports_settings/widgets/attendance_share_card.dart';
import 'package:lebar_book/features/reports_settings/widgets/earnings_chart.dart';
import 'package:lebar_book/features/reports_settings/widgets/month_breakdown_card.dart';
import 'package:lebar_book/features/reports_settings/widgets/salary_setup_sheet.dart';
import 'package:lebar_book/features/reports_settings/widgets/streak_overview_card.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lebar_book/services/pdf_report_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class ReportsSettingsPage extends StatefulWidget {
  const ReportsSettingsPage({super.key});

  @override
  State<ReportsSettingsPage> createState() => _ReportsSettingsPageState();
}

class _ReportsSettingsPageState extends State<ReportsSettingsPage> {
  bool _busyPdf = false;
  int _periodMonths = 6; // 1, 3, 6, 12

  Future<void> _exportContractorPdf() async {
    final settings = context.read<SettingsController>();
    final attendance = context.read<AttendanceController>();
    final month = attendance.selectedMonth;

    setState(() => _busyPdf = true);
    try {
      final monthEntries = attendance.effectiveEntriesForMonth(
        month.year,
        month.month,
        settings,
        autoSundayNote: settings.strings.autoPaidSunBadge,
      );
      final summary = attendance.summarizeMonth(
        month.year,
        month.month,
        settings,
      );
      final activeWorker = attendance.activeWorker;
      final rates = attendance.activeRates(settings);
      final workerDisplay = activeWorker != null
          ? activeWorker.name
          : settings.userName;
      final file = await PdfReportService.generateContractorReport(
        year: month.year,
        month: month.month,
        workerName: workerDisplay,
        wageType: rates.wageType,
        baseRate: rates.baseRate,
        otRate: attendance.effectiveOtRateForActive(
          month.year,
          month.month,
          settings,
        ),
        monthlyBasis: rates.monthlyBasis,
        otRateMode: rates.otRateMode,
        shiftHours: rates.shiftHours,
        monthEntries: monthEntries,
        summary: summary,
      );
      await PdfReportService.sharePdf(
        file,
        title:
            'Lebar Book - ${AppDateUtils.formatMonthYear(month.year, month.month)}',
      );
      if (mounted) {
        AppReviewService.triggerFromContext(context, positiveExport: true);
      }
    } catch (_) {
      if (mounted) {
        AppToast.show(
          context,
          settings.strings.hindi
              ? 'PDF रिपोर्ट नहीं बन पाई'
              : 'PDF export failed',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busyPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final roomCtrl = context.watch<RoomController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final scheme = context.colors;

    final selectedMonth = attendance.selectedMonth;
    final selectedMonthLabel = AppDateUtils.formatMonthYear(
      selectedMonth.year,
      selectedMonth.month,
      hindi: strings.hindi,
    );
    final currentSummary = attendance.summarizeMonth(
      selectedMonth.year,
      selectedMonth.month,
      settings,
    );
    final activeEntries = attendance.allEntries;
    final activeWorker = attendance.activeWorker;
    final rates = attendance.activeRates(settings);

    final insights = SalaryCalculator.computeInsights(entries: activeEntries);
    final periodPoints = SalaryCalculator.trendForMonths(
      monthCount: _periodMonths,
      anchorMonth: _periodMonths == 1 ? selectedMonth : DateTime.now(),
      entries: activeEntries,
      expenses: roomCtrl.allExpenses,
      fallbackWageType: rates.wageType,
      fallbackBaseRate: rates.baseRate,
      fallbackOtRate: rates.otRatePerHour,
      monthlyBasis: rates.monthlyBasis,
      otRateMode: rates.otRateMode,
      shiftHours: rates.shiftHours,
      sundayPaidOff: rates.sundayPaidOff,
    );

    final chartMonths = _periodMonths == 1 ? 6 : _periodMonths;
    final chartPoints = _periodMonths == 1
        ? SalaryCalculator.trendForMonths(
            monthCount: chartMonths,
            anchorMonth: DateTime.now(),
            entries: activeEntries,
            expenses: roomCtrl.allExpenses,
            fallbackWageType: rates.wageType,
            fallbackBaseRate: rates.baseRate,
            fallbackOtRate: rates.otRatePerHour,
            monthlyBasis: rates.monthlyBasis,
            otRateMode: rates.otRateMode,
            shiftHours: rates.shiftHours,
            sundayPaidOff: rates.sundayPaidOff,
          )
        : periodPoints;

    final periodLabel = switch (_periodMonths) {
      1 => selectedMonthLabel,
      3 => strings.period3M,
      12 => strings.period1Y,
      _ => strings.period6M,
    };

    final effOt = attendance.effectiveOtRateForActive(
      selectedMonth.year,
      selectedMonth.month,
      settings,
    );
    final otBadge = rates.otRateMode.shortBadge;
    final otSuffix = otBadge.isNotEmpty ? ' ($otBadge)' : '';
    final wageSummaryText = rates.wageType == WageType.daily
        ? '${strings.dailyWageShort}: ${AppFormatters.formatInr(rates.baseRate)} • OT ${AppFormatters.formatInr(effOt)}/h$otSuffix'
        : '${strings.monthlySalaryShort}: ${AppFormatters.formatInr(rates.baseRate)} • OT ${AppFormatters.formatInr(effOt)}/h$otSuffix';
    final ownerLabel = activeWorker != null
        ? activeWorker.name
        : (settings.userName.isEmpty
              ? strings.salarySettingsTitle
              : settings.userName);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 115),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.reportsPageTitle,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        if (activeWorker != null ||
                            settings.userName.isNotEmpty)
                          Text(
                            '$ownerLabel • ${insights.totalMarkedDays}d',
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
                  if (attendance.workers.isNotEmpty) ...[
                    ExpressSquish(
                      haptic: true,
                      onTap: () => ContractorTeamSheet.show(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: activeWorker != null
                              ? scheme.primary.withValues(alpha: 0.14)
                              : scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(12),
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
                              size: 17,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 5),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 96),
                              child: Text(
                                activeWorker?.name ?? strings.myLedgerLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const SettingsIconButton(),
                ],
              ),
              const SizedBox(height: 12),
              _PeriodBar(
                selectedMonths: _periodMonths,
                labels: [
                  (1, strings.period1M),
                  (3, strings.period3M),
                  (6, strings.period6M),
                  (12, strings.period1Y),
                ],
                onSelect: (m) {
                  HapticFeedback.selectionClick();
                  setState(() => _periodMonths = m);
                },
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 0,
                child: StreakOverviewCard(
                  insights: insights,
                  periodPoints: periodPoints,
                  strings: strings,
                  periodLabel: periodLabel,
                ),
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 1,
                child: AttendanceHeatmapCard(
                  entries: activeEntries,
                  strings: strings,
                  currentStreak: insights.currentStreak,
                  weekStart: settings.weekStart,
                ),
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 2,
                child: EarningsChartCard(points: chartPoints, strings: strings),
              ),
              const SizedBox(height: 16),
              Entrance(
                index: 3,
                child: MonthBreakdownCard(
                  monthLabel: selectedMonthLabel,
                  summary: currentSummary,
                  strings: strings,
                  onShiftMonth: attendance.shiftMonth,
                  workers: attendance.workers,
                  attendance: attendance,
                  settings: settings,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(LucideIcons.share2, size: 17, color: tokens.muted),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      strings.exportSectionTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: tokens.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Entrance(
                index: 4,
                child: ExpressGroup(
                  children: [
                    ExpressGroupTile(
                      icon: LucideIcons.fileText,
                      tint: tokens.absent,
                      title: strings.exportContractorPdf,
                      subtitle: _busyPdf
                          ? strings.pdfGenerating
                          : selectedMonthLabel,
                      busy: _busyPdf,
                      trailing: const Icon(LucideIcons.share2, size: 19),
                      onTap: _exportContractorPdf,
                    ),
                    ExpressGroupTile(
                      icon: LucideIcons.image,
                      tint: tokens.proof,
                      title: strings.shareSummaryCard,
                      subtitle:
                          '${AppFormatters.formatInr(currentSummary.netPayable)} • ${currentSummary.presentDays}P ${currentSummary.halfDays}HD',
                      onTap: () => AttendanceShareCardDialog.show(
                        context,
                        workerName: ownerLabel,
                        summary: currentSummary,
                        strings: strings,
                      ),
                    ),
                    ExpressGroupTile(
                      icon: LucideIcons.userPlus,
                      tint: tokens.present,
                      title: strings.shareAppTitle,
                      subtitle: strings.shareAppSub,
                      trailing: const Icon(LucideIcons.share2, size: 17),
                      onTap: () => ShareAppSheet.show(context),
                    ),
                    ExpressGroupTile(
                      icon: LucideIcons.wallet,
                      tint: scheme.primary,
                      title: ownerLabel,
                      subtitle: wageSummaryText,
                      trailing: const Icon(LucideIcons.pencil, size: 17),
                      onTap: () => SalarySetupSheet.show(context),
                    ),
                    ExpressGroupTile(
                      icon: LucideIcons.settings,
                      tint: tokens.muted,
                      title: strings.settingsTitle,
                      subtitle:
                          '${settings.languageCode.toUpperCase()} • ${strings.themeLabel}',
                      trailing: const Icon(LucideIcons.chevronRight, size: 17),
                      onTap: () => SettingsPage.open(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PeriodBar extends StatelessWidget {
  const _PeriodBar({
    required this.selectedMonths,
    required this.labels,
    required this.onSelect,
  });

  final int selectedMonths;
  final List<(int, String)> labels;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final tokens = context.tokens;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.cardBorder),
      ),
      child: Row(
        children: [
          for (final item in labels)
            Expanded(
              child: ExpressSquish(
                scale: 0.96,
                onTap: () => onSelect(item.$1),
                child: AnimatedContainer(
                  duration: Express.fast,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selectedMonths == item.$1
                        ? scheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.$2,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: selectedMonths == item.$1
                          ? scheme.onPrimary
                          : tokens.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
