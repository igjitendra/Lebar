import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/app_lock_gate.dart';
import 'package:lebar_book/app/theme/app_palette.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/reports_settings/widgets/attendance_share_card.dart';
import 'package:lebar_book/features/reports_settings/widgets/earnings_chart.dart';
import 'package:lebar_book/features/reports_settings/widgets/salary_setup_sheet.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/services/backup_service.dart';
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
  bool _busyBackup = false;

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
      final file = await PdfReportService.generateContractorReport(
        year: month.year,
        month: month.month,
        workerName: settings.userName,
        wageType: settings.wageType,
        baseRate: settings.baseRate,
        otRate: settings.effectiveOtRateFor(month.year, month.month),
        monthlyBasis: settings.monthlyBasis,
        otRateMode: settings.otRateMode,
        shiftHours: settings.shiftHours,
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

  Future<void> _toggleAppLock(bool enable) async {
    final settings = context.read<SettingsController>();
    final strings = settings.strings;
    if (!enable) {
      await settings.setAppLockEnabled(false);
      await AppLockService.setSecure(false);
      return;
    }

    final pin = await _askPinDialog(strings.setPinTitle);
    if (pin == null) return;
    await settings.setPin(pin);
    await settings.setAppLockEnabled(true);
    await AppLockService.setSecure(true);
  }

  Future<String?> _askPinDialog(String title) {
    final pinCtrl = TextEditingController();
    final strings = context.read<SettingsController>().strings;
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          textAlign: TextAlign.center,
          autofocus: true,
          style: const TextStyle(
            fontSize: 22,
            letterSpacing: 8,
            fontWeight: FontWeight.w800,
          ),
          decoration: const InputDecoration(hintText: '1234', counterText: ''),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () {
              final val = pinCtrl.text.trim();
              if (val.length == 4) {
                Navigator.of(ctx).pop(val);
              }
            },
            child: Text(strings.save),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBackup() async {
    final strings = context.read<SettingsController>().strings;
    setState(() => _busyBackup = true);
    try {
      await BackupService.exportAndShareZip();
      if (mounted) AppToast.show(context, strings.backupExported);
    } catch (_) {
      if (mounted) AppToast.show(context, strings.restoreFailed, isError: true);
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _restoreBackup() async {
    final settings = context.read<SettingsController>();
    final attendance = context.read<AttendanceController>();
    final room = context.read<RoomController>();
    final strings = settings.strings;

    setState(() => _busyBackup = true);
    try {
      final restored = await BackupService.pickAndRestoreBackup();
      if (!restored || !mounted) return;
      settings.load();
      attendance.load();
      room.load();
      AppToast.show(context, settings.strings.restoreSuccess);
    } catch (_) {
      if (mounted) AppToast.show(context, strings.restoreFailed, isError: true);
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final roomCtrl = context.watch<RoomController>();
    final strings = settings.strings;
    final tokens = context.tokens;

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

    final effOt = settings.effectiveOtRateFor(
      selectedMonth.year,
      selectedMonth.month,
    );
    final otBadge = settings.otRateMode.shortBadge;
    final otSuffix = otBadge.isNotEmpty ? ' ($otBadge)' : '';
    final wageSummaryText = settings.wageType == WageType.daily
        ? '${strings.dailyWageShort}: ${AppFormatters.formatInr(settings.baseRate)} • OT ${AppFormatters.formatInr(effOt)}/h$otSuffix'
        : '${strings.monthlySalaryShort}: ${AppFormatters.formatInr(settings.baseRate)} • OT ${AppFormatters.formatInr(effOt)}/h$otSuffix';

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 115),
          sliver: SliverList.list(
            children: [
              Text(
                strings.reportsTitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 14),
              Entrance(
                index: 0,
                child: EarningsChartCard(points: trendPoints, strings: strings),
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                    strings.exportSectionTitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: tokens.muted,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainer,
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
                          : '$selectedMonthLabel • ${strings.exportContractorPdfSub}',
                      busy: _busyPdf,
                      trailing: const Icon(LucideIcons.share2, size: 18),
                      onTap: _exportContractorPdf,
                    ),
                    ExpressGroupTile(
                      icon: LucideIcons.image,
                      tint: tokens.proof,
                      title: strings.shareSummaryCard,
                      subtitle: strings.shareSummaryCardSub,
                      onTap: () => AttendanceShareCardDialog.show(
                        context,
                        workerName: settings.userName,
                        summary: currentSummary,
                        strings: strings,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                strings.salarySettingsTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              Entrance(
                index: 2,
                child: ExpressGroup(
                  children: [
                    ExpressGroupTile(
                      icon: LucideIcons.wallet,
                      tint: context.colors.primary,
                      title: settings.userName.isEmpty
                          ? strings.salarySettingsTitle
                          : settings.userName,
                      subtitle: wageSummaryText,
                      trailing: const Icon(LucideIcons.pencil, size: 17),
                      onTap: () => SalarySetupSheet.show(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                strings.appPreferencesTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              Entrance(
                index: 3,
                child: ExpressGroup(
                  children: [
                    ExpressCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.languageLabel,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(value: 'hi', label: Text('हिंदी')),
                              ButtonSegment(
                                value: 'en',
                                label: Text('English'),
                              ),
                            ],
                            selected: {settings.languageCode},
                            onSelectionChanged: (v) =>
                                settings.setLanguage(v.first),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            strings.themeLabel,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SegmentedButton<int>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: 0,
                                label: Text(strings.themeSystem),
                              ),
                              ButtonSegment(
                                value: 1,
                                label: Text(strings.themeLight),
                              ),
                              ButtonSegment(
                                value: 2,
                                label: Text(strings.themeDark),
                              ),
                            ],
                            selected: {settings.themeModeIndex},
                            onSelectionChanged: (v) =>
                                settings.setThemeModeIndex(v.first),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  strings.accentColorLabel,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (final color in AppPalette.accentOptions)
                                    GestureDetector(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        settings.setAccentColor(color);
                                      },
                                      child: AnimatedScale(
                                        scale:
                                            settings.accentColor.toARGB32() ==
                                                color.toARGB32()
                                            ? 1.15
                                            : 1.0,
                                        duration: Express.fast,
                                        child: Container(
                                          width: 26,
                                          height: 26,
                                          margin: const EdgeInsets.only(
                                            left: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: color,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color:
                                                  settings.accentColor
                                                          .toARGB32() ==
                                                      color.toARGB32()
                                                  ? context.colors.onSurface
                                                  : Colors.transparent,
                                              width: 2.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    ExpressCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          LucideIcons.fingerprint,
                          color: context.colors.primary,
                        ),
                        title: Text(
                          strings.appLockLabel,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Text(
                          strings.appLockSub,
                          style: TextStyle(fontSize: 12, color: tokens.muted),
                        ),
                        value: settings.appLockEnabled,
                        onChanged: _toggleAppLock,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                strings.backupTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              Entrance(
                index: 4,
                child: ExpressGroup(
                  children: [
                    ExpressGroupTile(
                      icon: LucideIcons.hardDriveDownload,
                      tint: tokens.present,
                      title: strings.exportBackup,
                      subtitle: strings.exportBackupSub,
                      busy: _busyBackup,
                      trailing: const Icon(LucideIcons.share2, size: 17),
                      onTap: _exportBackup,
                    ),
                    ExpressGroupTile(
                      icon: LucideIcons.folderInput,
                      tint: tokens.halfDay,
                      title: strings.restoreBackup,
                      subtitle: strings.restoreBackupSub,
                      busy: _busyBackup,
                      onTap: _restoreBackup,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                strings.appVersionFooter,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tokens.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
