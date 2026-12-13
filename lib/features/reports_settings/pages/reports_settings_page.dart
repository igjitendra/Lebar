import 'package:flutter/material.dart';
import 'package:lebar_book/app/app_lock_gate.dart';
import 'package:lebar_book/app/theme/app_palette.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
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
        otRate: settings.otRatePerHour,
        monthlyBasis: settings.monthlyBasis,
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
    );

    final wageSummaryText = settings.wageType == WageType.daily
        ? '${strings.dailyWageShort}: ${AppFormatters.formatInr(settings.baseRate, decimalIfNeeded: false)} • OT ${AppFormatters.formatInr(settings.otRatePerHour, decimalIfNeeded: false)}/h'
        : '${strings.monthlySalaryShort}: ${AppFormatters.formatInr(settings.baseRate, decimalIfNeeded: false)} • OT ${AppFormatters.formatInr(settings.otRatePerHour, decimalIfNeeded: false)}/h';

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
              EarningsChartCard(points: trendPoints, strings: strings),
              const SizedBox(height: 16),
              Text(
                strings.exportSectionTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              ExpressCard(
                padding: const EdgeInsets.all(14),
                radius: 18,
                onTap: _busyPdf ? null : _exportContractorPdf,
                child: Row(
                  children: [
                    _TileIcon(icon: LucideIcons.fileText, color: tokens.absent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.exportContractorPdf,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            _busyPdf
                                ? strings.pdfGenerating
                                : strings.exportContractorPdfSub,
                            style: TextStyle(fontSize: 12, color: tokens.muted),
                          ),
                        ],
                      ),
                    ),
                    if (_busyPdf)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      const Icon(LucideIcons.share2, size: 18),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ExpressCard(
                padding: const EdgeInsets.all(14),
                radius: 18,
                onTap: () => AttendanceShareCardDialog.show(
                  context,
                  workerName: settings.userName,
                  summary: currentSummary,
                  strings: strings,
                ),
                child: Row(
                  children: [
                    _TileIcon(icon: LucideIcons.image, color: tokens.proof),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.shareSummaryCard,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            strings.shareSummaryCardSub,
                            style: TextStyle(fontSize: 12, color: tokens.muted),
                          ),
                        ],
                      ),
                    ),
                    const Icon(LucideIcons.chevronRight, size: 18),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                strings.salarySettingsTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              ExpressCard(
                padding: const EdgeInsets.all(14),
                radius: 18,
                onTap: () => SalarySetupSheet.show(context),
                child: Row(
                  children: [
                    _TileIcon(
                      icon: LucideIcons.wallet,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.userName.isEmpty
                                ? strings.salarySettingsTitle
                                : settings.userName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            wageSummaryText,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: tokens.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(LucideIcons.pencil, size: 17),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                strings.appPreferencesTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              ExpressCard(
                padding: const EdgeInsets.all(14),
                radius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.languageLabel,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: 'hi', label: Text('हिंदी')),
                            ButtonSegment(value: 'en', label: Text('English')),
                          ],
                          selected: {settings.languageCode},
                          onSelectionChanged: (v) =>
                              settings.setLanguage(v.first),
                        ),
                      ],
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
                        ButtonSegment(value: 2, label: Text(strings.themeDark)),
                      ],
                      selected: {settings.themeModeIndex},
                      onSelectionChanged: (v) =>
                          settings.setThemeModeIndex(v.first),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.accentColorLabel,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Row(
                          children: [
                            for (final color in AppPalette.accentOptions)
                              GestureDetector(
                                onTap: () => settings.setAccentColor(color),
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  margin: const EdgeInsets.only(left: 8),
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          settings.accentColor.toARGB32() ==
                                              color.toARGB32()
                                          ? context.colors.onSurface
                                          : Colors.transparent,
                                      width: 2.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(),
                    SwitchListTile(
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
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                strings.backupTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              ExpressCard(
                padding: const EdgeInsets.all(14),
                radius: 18,
                onTap: _busyBackup ? null : _exportBackup,
                child: Row(
                  children: [
                    _TileIcon(
                      icon: LucideIcons.hardDriveDownload,
                      color: tokens.present,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.exportBackup,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            strings.exportBackupSub,
                            style: TextStyle(fontSize: 12, color: tokens.muted),
                          ),
                        ],
                      ),
                    ),
                    const Icon(LucideIcons.share2, size: 17),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ExpressCard(
                padding: const EdgeInsets.all(14),
                radius: 18,
                onTap: _busyBackup ? null : _restoreBackup,
                child: Row(
                  children: [
                    _TileIcon(
                      icon: LucideIcons.folderInput,
                      color: tokens.halfDay,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.restoreBackup,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            strings.restoreBackupSub,
                            style: TextStyle(fontSize: 12, color: tokens.muted),
                          ),
                        ],
                      ),
                    ),
                    const Icon(LucideIcons.chevronRight, size: 17),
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

class _TileIcon extends StatelessWidget {
  const _TileIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 19, color: color),
    );
  }
}
