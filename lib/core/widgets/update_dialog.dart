import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({
    super.key,
    required this.installed,
    required this.release,
    this.initialNeedsInstallPermission = false,
  });

  final InstalledAppInfo installed;
  final AppReleaseInfo release;
  @visibleForTesting
  final bool initialNeedsInstallPermission;

  static Future<void> show(
    BuildContext context, {
    required InstalledAppInfo installed,
    required AppReleaseInfo release,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => UpdateDialog(installed: installed, release: release),
    );
  }

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool _downloading = false;
  late bool _needsInstallPermission = widget.initialNeedsInstallPermission;
  double _progress = 0;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  String? _downloadedPath;
  String? _error;

  static String _formatMb(int bytes) {
    if (bytes <= 0) return '';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _startUpdate(AppStrings strings) async {
    setState(() {
      _downloading = true;
      _error = null;
      _needsInstallPermission = false;
      _progress = 0;
    });

    try {
      final path = await AppUpdateService.downloadApk(
        widget.release,
        onProgress: (p, received, total) {
          if (!mounted) return;
          setState(() {
            _progress = p;
            _receivedBytes = received;
            _totalBytes = total;
          });
        },
      );
      if (!mounted) return;
      _downloadedPath = path;
      await _triggerInstall(path, strings);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = strings.downloadFailedMsg;
      });
    }
  }

  Future<void> _triggerInstall(String path, AppStrings strings) async {
    final canInstall = await AppUpdateService.canRequestPackageInstalls();
    if (!mounted) return;
    if (!canInstall) {
      setState(() {
        _downloading = false;
        _needsInstallPermission = true;
      });
      return;
    }

    setState(() {
      _downloading = false;
      _needsInstallPermission = false;
    });
    final ok = await AppUpdateService.installApk(path);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = strings.downloadFailedMsg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final scheme = context.colors;
    final tokens = context.tokens;
    final sizeText = _formatMb(
      _totalBytes > 0 ? _totalBytes : widget.release.asset.sizeBytes,
    );

    return Dialog(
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
                    LucideIcons.hardDriveDownload,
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
                        strings.updateAvailableTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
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
                              widget.installed.versionName ==
                                      widget.release.versionName
                                  ? 'v${widget.installed.versionName}+${widget.installed.versionCode} ➔ v${widget.release.versionName}+${widget.release.versionCode}'
                                  : 'v${widget.installed.versionName} ➔ v${widget.release.versionName}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: tokens.present,
                              ),
                            ),
                          ),
                          if (sizeText.isNotEmpty)
                            Text(
                              sizeText,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: tokens.muted,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (widget.release.releaseNotes.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                strings.whatsNewLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                constraints: const BoxConstraints(maxHeight: 140),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: tokens.cardBorder),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    widget.release.releaseNotes,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
            if (_downloading) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _progress >= 0 ? _progress : null,
                  minHeight: 7,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      strings.downloadingUpdate,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tokens.muted,
                      ),
                    ),
                  ),
                  if (_totalBytes > 0)
                    Text(
                      '${_formatMb(_receivedBytes)} / ${_formatMb(_totalBytes)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                ],
              ),
            ],
            if (_needsInstallPermission) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.halfDay.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: tokens.halfDay.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  strings.installPermissionNeeded,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.absent,
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (_needsInstallPermission) ...[
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () =>
                          AppUpdateService.openInstallPermissionSettings(),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 11,
                        ),
                        minimumSize: const Size(0, 44),
                      ),
                      icon: const Icon(LucideIcons.settings, size: 16),
                      label: Text(
                        strings.openSettingsLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ExpressSquish(
                      haptic: true,
                      onTap: _downloadedPath == null
                          ? null
                          : () => _triggerInstall(_downloadedPath!, strings),
                      child: FilledButton(
                        onPressed: _downloadedPath == null
                            ? null
                            : () => _triggerInstall(_downloadedPath!, strings),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 11,
                          ),
                          minimumSize: const Size(0, 44),
                        ),
                        child: Text(
                          strings.installApkNow,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    strings.laterLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: tokens.muted),
                  ),
                ),
              ),
            ] else if (_downloading)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    strings.laterLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: tokens.muted),
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        minimumSize: const Size(0, 44),
                      ),
                      child: Text(
                        strings.laterLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ExpressSquish(
                      haptic: true,
                      child: FilledButton.icon(
                        onPressed: () => _downloadedPath != null
                            ? _triggerInstall(_downloadedPath!, strings)
                            : _startUpdate(strings),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          minimumSize: const Size(0, 44),
                        ),
                        icon: const Icon(
                          LucideIcons.hardDriveDownload,
                          size: 16,
                        ),
                        label: Text(
                          strings.updateNow,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
