import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/app_lock_gate.dart';
import 'package:lebar_book/app/theme/app_palette.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/backup_reminder.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/backup_password_dialog.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/core/widgets/share_app_sheet.dart';
import 'package:lebar_book/core/widgets/update_dialog.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/reports_settings/widgets/salary_setup_sheet.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/state/checklist_controller.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:lebar_book/services/backup_service.dart';
import 'package:lebar_book/services/widget_bridge_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class SettingsIconButton extends StatelessWidget {
  const SettingsIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final tokens = context.tokens;
    final scheme = context.colors;

    return ExpressSquish(
      haptic: true,
      scale: 0.92,
      onTap: () => SettingsPage.open(context),
      child: Tooltip(
        message: strings.settingsTitle,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: tokens.cardBorder),
          ),
          child: Icon(LucideIcons.settings, size: 20, color: scheme.onSurface),
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
  }

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _busyBackup = false;
  bool _checkingUpdates = false;
  bool _openingReview = false;
  InstalledAppInfo _appInfo = const InstalledAppInfo(
    versionName: '1.0.22',
    versionCode: 11,
    packageName: 'com.procsctools.lebarbook',
  );

  Future<void> _pinWidget(String type) async {
    final strings = context.read<SettingsController>().strings;
    final sent = await WidgetBridgeService.requestPinWidget(type);
    if (!mounted) return;
    AppToast.show(
      context,
      sent ? strings.pinWidgetSentMsg : strings.pinWidgetFallbackMsg,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    final info = await AppUpdateService.getInstalledAppInfo();
    if (mounted) setState(() => _appInfo = info);
  }

  Future<void> _handleUpdateOutcome(
    PlayUpdateResult outcome,
    AppStrings strings, {
    required bool allowStatusSheet,
  }) async {
    if (!mounted) return;
    if (outcome == PlayUpdateResult.downloadedReady) {
      await UpdateDialog.showMandatory(
        context,
        installed: _appInfo,
        downloadedReady: true,
      );
      return;
    }
    if (AppUpdateService.requiresMandatoryBarrier(outcome)) {
      await UpdateDialog.showMandatory(context, installed: _appInfo);
      return;
    }
    if (outcome == PlayUpdateResult.updated) {
      AppToast.show(context, strings.upToDateMsg);
      return;
    }
    if (outcome == PlayUpdateResult.inProgress) {
      AppToast.show(context, strings.checkingUpdates);
      return;
    }
    if (!allowStatusSheet) return;
    final retried = await UpdateDialog.showStatusSheet(
      context,
      installed: _appInfo,
      outcome: outcome,
      onRetry: () => AppUpdateService.checkAndStartImmediateUpdate(force: true),
    );
    if (retried != null && mounted) {
      await _handleUpdateOutcome(retried, strings, allowStatusSheet: false);
    }
  }

  Future<void> _checkForUpdates() async {
    final strings = context.read<SettingsController>().strings;
    setState(() => _checkingUpdates = true);
    try {
      final outcome = await AppUpdateService.checkAndStartImmediateUpdate(
        force: true,
      );
      final info = await AppUpdateService.getInstalledAppInfo();
      if (!mounted) return;
      setState(() => _appInfo = info);
      await _handleUpdateOutcome(outcome, strings, allowStatusSheet: true);
    } finally {
      if (mounted) setState(() => _checkingUpdates = false);
    }
  }

  Future<void> _openPlayStoreReview() async {
    if (_openingReview) return;
    setState(() => _openingReview = true);
    try {
      await AppReviewService.requestManualReview(context);
    } finally {
      if (mounted) setState(() => _openingReview = false);
    }
  }

  Future<void> _openOrCopy({
    required String url,
    required String fallbackCopyText,
  }) async {
    final strings = context.read<SettingsController>().strings;
    final opened = await AppUpdateService.openExternalUrl(url);
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: fallbackCopyText));
      if (!mounted) return;
      AppToast.show(context, strings.linkCopiedMsg(fallbackCopyText));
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
    final settings = context.read<SettingsController>();
    final strings = settings.strings;
    setState(() => _busyBackup = true);
    try {
      final shared = await BackupService.exportAndShareZip(
        password: settings.backupPassword,
      );
      if (shared) await settings.markBackupDone();
      if (mounted) AppToast.show(context, strings.backupExported);
    } catch (_) {
      if (mounted) AppToast.show(context, strings.restoreFailed, isError: true);
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _configureBackupPassword() async {
    final settings = context.read<SettingsController>();
    final strings = settings.strings;
    final choice = await BackupPasswordDialog.configure(
      context,
      strings: strings,
      hasExisting: settings.hasBackupPassword,
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case BackupPasswordSet(:final password):
        await settings.setBackupPassword(password);
        if (mounted) AppToast.show(context, strings.backupPasswordSavedMsg);
      case BackupPasswordRemoved():
        await settings.setBackupPassword('');
        if (mounted) AppToast.show(context, strings.backupPasswordRemovedMsg);
    }
  }

  Future<void> _restoreBackup() async {
    final settings = context.read<SettingsController>();
    final attendance = context.read<AttendanceController>();
    final room = context.read<RoomController>();
    final checklist = context.read<ChecklistController>();
    final udhaar = context.read<UdhaarController>();
    final budget = context.read<BudgetController>();
    final strings = settings.strings;

    setState(() => _busyBackup = true);
    try {
      final restored = await BackupService.pickAndRestoreBackup(
        knownPassword: settings.backupPassword,
        askPassword: (wrong) async {
          if (!mounted) return null;
          return BackupPasswordDialog.ask(
            context,
            strings: strings,
            wrongAttempt: wrong,
          );
        },
      );
      if (!restored || !mounted) return;
      settings.load();
      attendance.load();
      room.load();
      checklist.load();
      udhaar.load();
      budget.load();
      // The user clearly has a backup file, so restart the reminder clock.
      await settings.markBackupDone();
      if (!mounted) return;
      AppToast.show(context, settings.strings.restoreSuccess);
    } catch (_) {
      if (mounted) AppToast.show(context, strings.restoreFailed, isError: true);
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  static String _formatTimeOfDay(int hour, int minute) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final amPm = hour >= 12 ? 'PM' : 'AM';
    final min = minute.toString().padLeft(2, '0');
    return '$h12:$min $amPm';
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final scheme = context.colors;
    final selectedMonth = attendance.selectedMonth;
    final effOt = settings.effectiveOtRateFor(
      selectedMonth.year,
      selectedMonth.month,
    );
    final otBadge = settings.otRateMode.shortBadge;
    final otSuffix = otBadge.isNotEmpty ? ' ($otBadge)' : '';
    final wageSummaryText = settings.wageType == WageType.daily
        ? '${strings.dailyWageShort}: ${AppFormatters.formatInr(settings.baseRate)} • OT ${AppFormatters.formatInr(effOt)}/h$otSuffix'
        : '${strings.monthlySalaryShort}: ${AppFormatters.formatInr(settings.baseRate)} • OT ${AppFormatters.formatInr(effOt)}/h$otSuffix';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(LucideIcons.arrowLeft, size: 20),
        ),
        title: Row(
          children: [
            Icon(LucideIcons.settings, size: 19, color: scheme.primary),
            const SizedBox(width: 8),
            Text(
              strings.settingsTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _SectionLabel(
              icon: LucideIcons.wallet,
              text: strings.salarySettingsTitle,
            ),
            const SizedBox(height: 8),
            Entrance(
              index: 0,
              child: ExpressGroup(
                children: [
                  ExpressGroupTile(
                    icon: LucideIcons.wallet,
                    tint: scheme.primary,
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
            _SectionLabel(
              icon: LucideIcons.slidersHorizontal,
              text: strings.appPreferencesTitle,
            ),
            const SizedBox(height: 8),
            Entrance(
              index: 1,
              child: ExpressGroup(
                children: [
                  ExpressCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              LucideIcons.languages,
                              size: 18,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              strings.languageLabel,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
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
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Icon(
                              Icons.brightness_6_rounded,
                              size: 18,
                              color: tokens.proof,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              strings.themeLabel,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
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
                            Icon(
                              Icons.palette_rounded,
                              size: 18,
                              color: tokens.halfDay,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                strings.accentColorLabel,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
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
                                        margin: const EdgeInsets.only(left: 7),
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color:
                                                settings.accentColor
                                                        .toARGB32() ==
                                                    color.toARGB32()
                                                ? scheme.onSurface
                                                : Colors.transparent,
                                            width: 2.4,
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
                      vertical: 4,
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        LucideIcons.fingerprint,
                        color: scheme.primary,
                      ),
                      title: Text(
                        strings.appLockLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(
                        strings.appLockSub,
                        style: TextStyle(fontSize: 11.5, color: tokens.muted),
                      ),
                      value: settings.appLockEnabled,
                      onChanged: _toggleAppLock,
                    ),
                  ),
                  ExpressCard(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: Icon(
                            Icons.notifications_active_outlined,
                            color: tokens.proof,
                          ),
                          title: Text(
                            strings.reminderTitle,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: Text(
                            '${strings.reminderSub} • ${_formatTimeOfDay(settings.reminderHour, settings.reminderMinute)}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: tokens.muted,
                            ),
                          ),
                          value: settings.reminderEnabled,
                          onChanged: (v) => settings.setReminder(enabled: v),
                        ),
                        if (settings.reminderEnabled)
                          Row(
                            children: [
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final picked = await showTimePicker(
                                    context: context,
                                    initialTime: TimeOfDay(
                                      hour: settings.reminderHour,
                                      minute: settings.reminderMinute,
                                    ),
                                  );
                                  if (picked != null) {
                                    await settings.setReminder(
                                      enabled: true,
                                      hour: picked.hour,
                                      minute: picked.minute,
                                    );
                                  }
                                },
                                icon: const Icon(LucideIcons.clock, size: 17),
                                label: Text(
                                  _formatTimeOfDay(
                                    settings.reminderHour,
                                    settings.reminderMinute,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: () => settings.sendTestReminder(),
                                icon: const Icon(
                                  Icons.notifications_none_rounded,
                                  size: 16,
                                ),
                                label: Text(strings.testAlertLabel),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionLabel(
              icon: LucideIcons.layoutGrid,
              text: strings.widgetsSectionTitle,
            ),
            const SizedBox(height: 8),
            Entrance(
              index: 2,
              child: ExpressGroup(
                children: [
                  ExpressGroupTile(
                    icon: LucideIcons.calendarCheck,
                    tint: tokens.present,
                    title: strings.pinAttWidgetTitle,
                    subtitle: strings.pinAttWidgetSub,
                    trailing: const Icon(LucideIcons.plus, size: 18),
                    onTap: () => _pinWidget('attendance'),
                  ),
                  ExpressGroupTile(
                    icon: LucideIcons.house,
                    tint: tokens.proof,
                    title: strings.pinRoomWidgetTitle,
                    subtitle: strings.pinRoomWidgetSub,
                    trailing: const Icon(LucideIcons.plus, size: 18),
                    onTap: () => _pinWidget('room'),
                  ),
                  ExpressGroupTile(
                    icon: LucideIcons.zap,
                    tint: scheme.primary,
                    title: strings.quickShortcutsInfoTitle,
                    subtitle: strings.quickShortcutsInfoSub,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionLabel(
              icon: LucideIcons.hardDriveDownload,
              text: strings.backupTitle,
            ),
            const SizedBox(height: 8),
            Entrance(
              index: 3,
              child: ExpressGroup(
                children: [
                  ExpressGroupTile(
                    icon: LucideIcons.hardDriveDownload,
                    tint: tokens.present,
                    title: strings.exportBackup,
                    subtitle:
                        '${strings.exportBackupSub}\n${strings.lastBackupInfo(BackupReminderPolicy.daysSince(settings.lastBackupAtMs, DateTime.now()))}',
                    busy: _busyBackup,
                    trailing: const Icon(LucideIcons.share2, size: 17),
                    onTap: _exportBackup,
                  ),
                  ExpressGroupTile(
                    icon: LucideIcons.keyRound,
                    tint: scheme.primary,
                    title: strings.backupPasswordTitle,
                    subtitle: settings.hasBackupPassword
                        ? strings.backupPasswordOnSub
                        : strings.backupPasswordOffSub,
                    trailing: Icon(
                      settings.hasBackupPassword
                          ? LucideIcons.lock
                          : LucideIcons.chevronRight,
                      size: 17,
                    ),
                    onTap: _configureBackupPassword,
                  ),
                  ExpressGroupTile(
                    icon: LucideIcons.folderInput,
                    tint: tokens.halfDay,
                    title: strings.restoreBackup,
                    subtitle: strings.restoreBackupSub,
                    busy: _busyBackup,
                    onTap: _restoreBackup,
                  ),
                  ExpressGroupTile(
                    icon: Icons.system_update_rounded,
                    tint: scheme.primary,
                    title: strings.checkForUpdates,
                    subtitle: strings.checkForUpdatesSub(_appInfo.versionName),
                    busy: _checkingUpdates,
                    trailing: const Icon(LucideIcons.arrowRight, size: 17),
                    onTap: _checkForUpdates,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionLabel(
              icon: LucideIcons.lifeBuoy,
              text: strings.supportSectionTitle,
            ),
            const SizedBox(height: 8),
            Entrance(
              index: 5,
              child: ExpressGroup(
                children: [
                  ExpressGroupTile(
                    icon: LucideIcons.share2,
                    tint: tokens.present,
                    title: strings.shareAppTitle,
                    subtitle: strings.shareAppSub,
                    trailing: const Icon(LucideIcons.qrCode, size: 17),
                    onTap: () => ShareAppSheet.show(context),
                  ),
                  ExpressGroupTile(
                    icon: LucideIcons.star,
                    tint: tokens.halfDay,
                    title: strings.rateAppTitle,
                    subtitle: strings.rateAppSub,
                    trailing: _openingReview
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(LucideIcons.externalLink, size: 17),
                    onTap: _openPlayStoreReview,
                  ),
                  ExpressGroupTile(
                    icon: LucideIcons.mail,
                    tint: scheme.primary,
                    title: strings.emailSupportTitle,
                    subtitle: AppStrings.supportEmail,
                    trailing: const Icon(LucideIcons.externalLink, size: 17),
                    onTap: () => _openOrCopy(
                      url:
                          'mailto:${AppStrings.supportEmail}?subject=Lebar%20Book%20Support%20(v${_appInfo.versionName})',
                      fallbackCopyText: AppStrings.supportEmail,
                    ),
                  ),
                  ExpressGroupTile(
                    icon: LucideIcons.globe,
                    tint: AppPalette.proofBlue,
                    title: strings.websiteSupportTitle,
                    subtitle: strings.websiteSupportSub,
                    trailing: const Icon(LucideIcons.externalLink, size: 17),
                    onTap: () => _openOrCopy(
                      url: AppStrings.supportUrl,
                      fallbackCopyText: AppStrings.supportUrl,
                    ),
                  ),
                  ExpressGroupTile(
                    icon: LucideIcons.shieldCheck,
                    tint: AppPalette.presentGreen,
                    title: strings.privacyPolicyTitle,
                    subtitle: strings.privacyPolicySub,
                    trailing: const Icon(LucideIcons.externalLink, size: 17),
                    onTap: () => _openOrCopy(
                      url: AppStrings.privacyUrl,
                      fallbackCopyText: AppStrings.privacyUrl,
                    ),
                  ),
                  ExpressGroupTile(
                    icon: LucideIcons.fileText,
                    tint: AppPalette.halfDayAmber,
                    title: strings.termsTitle,
                    subtitle: strings.termsSub,
                    trailing: const Icon(LucideIcons.externalLink, size: 17),
                    onTap: () => _openOrCopy(
                      url: AppStrings.termsUrl,
                      fallbackCopyText: AppStrings.termsUrl,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              strings.versionFooter(_appInfo.versionName),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tokens.muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${AppStrings.supportEmail} · lebarbook.procsctools.in',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: tokens.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = context.tokens.muted;
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
