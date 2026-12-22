import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

/// Un-dismissible barrier shown if a mandatory Play Store update was cancelled,
/// interrupted, downloaded ready to install, or disallowed inline preconditions.
class UpdateDialog extends StatefulWidget {
  const UpdateDialog({
    super.key,
    required this.installed,
    this.downloadedReady = false,
  });

  final InstalledAppInfo installed;
  final bool downloadedReady;

  static Future<void> showMandatory(
    BuildContext context, {
    required InstalledAppInfo installed,
    bool downloadedReady = false,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          UpdateDialog(installed: installed, downloadedReady: downloadedReady),
    );
  }

  /// Informative manual update check dialog shown from Settings when no inline
  /// update flow took over the screen (upToDate, notOwned APK, or unavailable).
  static Future<PlayUpdateResult?> showStatusSheet(
    BuildContext context, {
    required InstalledAppInfo installed,
    required PlayUpdateResult outcome,
    required Future<PlayUpdateResult> Function() onRetry,
  }) {
    return showDialog<PlayUpdateResult>(
      context: context,
      builder: (_) => _UpdateStatusDialog(
        installed: installed,
        initialOutcome: outcome,
        onRetry: onRetry,
      ),
    );
  }

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool _busy = false;
  late bool _downloadedReady = widget.downloadedReady;
  String? _error;

  @override
  void didUpdateWidget(covariant UpdateDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.downloadedReady != widget.downloadedReady) {
      _downloadedReady = widget.downloadedReady;
    }
  }

  Future<void> _openPlayStoreSafe(AppStrings strings) async {
    final opened = await AppUpdateService.openPlayStore();
    if (!opened && mounted) {
      await Clipboard.setData(const ClipboardData(text: AppStrings.playStoreUrl));
      if (mounted) {
        AppToast.show(context, strings.linkCopiedMsg(AppStrings.playStoreUrl));
      }
    }
  }

  Future<void> _triggerUpdate(AppStrings strings) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    if (_downloadedReady) {
      final ok = await AppUpdateService.completeFlexibleUpdate();
      if (!mounted) return;
      if (ok) {
        Navigator.of(context).pop();
        return;
      }
    }

    final outcome = await AppUpdateService.checkAndStartImmediateUpdate(
      force: true,
    );
    if (!mounted) return;
    if (outcome == PlayUpdateResult.updated ||
        outcome == PlayUpdateResult.upToDate) {
      Navigator.of(context).pop();
      return;
    }
    if (outcome == PlayUpdateResult.downloadedReady) {
      setState(() {
        _busy = false;
        _downloadedReady = true;
      });
      return;
    }
    if (outcome == PlayUpdateResult.storeUpdateAvailable ||
        outcome == PlayUpdateResult.unavailable) {
      setState(() {
        _busy = false;
        _error = outcome == PlayUpdateResult.unavailable
            ? strings.updateCheckFailedMsg
            : null;
      });
      if (outcome == PlayUpdateResult.storeUpdateAvailable) {
        await _openPlayStoreSafe(strings);
      }
      return;
    }
    setState(() {
      _busy = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final scheme = context.colors;
    final tokens = context.tokens;

    return PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: tokens.cardBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.system_update_rounded,
                      size: 22,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _downloadedReady
                              ? strings.updateReadyTitle
                              : strings.updateAvailableTitle,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.present.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'v${widget.installed.versionName} • Google Play',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: tokens.present,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: tokens.cardBorder),
                ),
                child: Text(
                  _downloadedReady
                      ? strings.flexibleUpdateReadyDesc
                      : strings.mandatoryUpdateDesc,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.42,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.absent,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () => _openPlayStoreSafe(strings),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        maximumSize: const Size(double.infinity, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          strings.openPlayStoreLabel,
                          maxLines: 1,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _busy ? null : () => _triggerUpdate(strings),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        maximumSize: const Size(double.infinity, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _downloadedReady
                                    ? strings.restartAndInstall
                                    : strings.updateNow,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpdateStatusDialog extends StatefulWidget {
  const _UpdateStatusDialog({
    required this.installed,
    required this.initialOutcome,
    required this.onRetry,
  });

  final InstalledAppInfo installed;
  final PlayUpdateResult initialOutcome;
  final Future<PlayUpdateResult> Function() onRetry;

  @override
  State<_UpdateStatusDialog> createState() => _UpdateStatusDialogState();
}

class _UpdateStatusDialogState extends State<_UpdateStatusDialog> {
  late PlayUpdateResult _outcome = widget.initialOutcome;
  bool _busy = false;

  Future<void> _retry() async {
    setState(() => _busy = true);
    try {
      final res = await widget.onRetry();
      if (!mounted) return;
      if (AppUpdateService.requiresMandatoryBarrier(res) ||
          res == PlayUpdateResult.downloadedReady ||
          res == PlayUpdateResult.updated) {
        Navigator.of(context).pop(res);
        return;
      }
      setState(() => _outcome = res);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openPlayStore(AppStrings strings) async {
    final opened = await AppUpdateService.openPlayStore();
    if (!opened && mounted) {
      await Clipboard.setData(const ClipboardData(text: AppStrings.playStoreUrl));
      if (mounted) {
        AppToast.show(context, strings.linkCopiedMsg(AppStrings.playStoreUrl));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final tokens = context.tokens;
    final scheme = context.colors;
    final isUpToDate = _outcome == PlayUpdateResult.upToDate;
    final isNotOwned = _outcome == PlayUpdateResult.notOwned;

    final Color tint = isUpToDate
        ? tokens.present
        : (isNotOwned ? tokens.halfDay : scheme.primary);
    final IconData icon = isUpToDate
        ? LucideIcons.circleCheck
        : (isNotOwned ? LucideIcons.package : LucideIcons.refreshCw);
    final String bodyText = isUpToDate
        ? strings.upToDateMsg
        : (isNotOwned
              ? strings.updateNotOwnedDesc
              : (_outcome == PlayUpdateResult.playStoreMissing
                    ? strings.updatePlayMissingDesc
                    : strings.updateCheckFailedMsg));

    return AlertDialog(
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: tint),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.checkForUpdates,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'v${widget.installed.versionName} • ${widget.installed.isPlayStoreInstall ? strings.playSourceLabel : strings.apkSourceLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: Text(
        bodyText,
        style: TextStyle(fontSize: 13.5, height: 1.4, color: scheme.onSurface),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        if (!isUpToDate && !isNotOwned)
          OutlinedButton(
            onPressed: _busy ? null : _retry,
            child: Text(strings.retryCheckLabel),
          ),
        FilledButton.icon(
          onPressed: () => _openPlayStore(strings),
          icon: const Icon(LucideIcons.externalLink, size: 15),
          label: Text(strings.openPlayStoreLabel),
        ),
      ],
    );
  }
}
