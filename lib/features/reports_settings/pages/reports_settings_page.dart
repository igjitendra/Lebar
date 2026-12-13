import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/lebar_book/widgets/contractor_team_sheet.dart';
import 'package:lebar_book/features/reports_settings/pages/settings_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/reports_settings/widgets/attendance_share_card.dart';
import 'package:lebar_book/features/reports_settings/widgets/earnings_chart.dart';
import 'package:lebar_book/features/reports_settings/widgets/salary_setup_sheet.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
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

  Future<void> _exportContractorPdf() async {
    final settings = context.read<SettingsController>();
    final attendance = context.read<AttendanceController>();
    final month = attendance.selectedMonth;

    setState(() => _busyPdf = true);
    try {
      final monthEntries = attendance.entriesForMonth(month.year, month.month);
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
    final trendPoints = SalaryCalculator.sixMonthTrend(
      anchorMonth: DateTime.now(),
      entries: attendance.allEntries,
      expenses: roomCtrl.allExpenses,
      fallbackWageType: settings.wageType,
      fallbackBaseRate: settings.baseRate,
      fallbackOtRate: settings.otRatePerHour,
      monthlyBasis: settings.monthlyBasis,
      otRateMode: settings.otRateMode,
      shiftHours: settings.shiftHours,
    );

    final activeWorker = attendance.activeWorker;
    final rates = attendance.activeRates(settings);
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
                    child: Text(
                      strings.reportsPageTitle,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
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
                              size: 14,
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
              const SizedBox(height: 14),
              Entrance(
                index: 0,
                child: EarningsChartCard(points: trendPoints, strings: strings),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(LucideIcons.share2, size: 14, color: tokens.muted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      strings.exportSectionTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: tokens.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.cardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            attendance.shiftMonth(-1);
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(LucideIcons.chevronLeft, size: 15),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            selectedMonthLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            attendance.shiftMonth(1);
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(LucideIcons.chevronRight, size: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Entrance(
                index: 1,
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
                      trailing: const Icon(LucideIcons.share2, size: 18),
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
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(LucideIcons.wallet, size: 14, color: tokens.muted),
                  const SizedBox(width: 6),
                  Text(
                    strings.salarySettingsTitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: tokens.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Entrance(
                index: 2,
                child: ExpressGroup(
                  children: [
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
