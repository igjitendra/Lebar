import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:provider/provider.dart';

/// Un-dismissible barrier shown if a mandatory Play Store immediate update was
/// backed out or interrupted so the user must update to continue.
class UpdateDialog extends StatefulWidget {
  const UpdateDialog({super.key, required this.installed});

  final InstalledAppInfo installed;

  static Future<void> showMandatory(
    BuildContext context, {
    required InstalledAppInfo installed,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => UpdateDialog(installed: installed),
    );
  }

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _retryPlayUpdate(AppStrings strings) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final outcome = await AppUpdateService.checkAndStartImmediateUpdate(
      force: true,
    );
    if (!mounted) return;
    if (outcome == PlayUpdateResult.updated ||
        outcome == PlayUpdateResult.upToDate) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = outcome == PlayUpdateResult.unavailable
          ? strings.updateCheckFailedMsg
          : null;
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
                          strings.updateAvailableTitle,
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
                  strings.mandatoryUpdateDesc,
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
                      onPressed: _busy ? null : AppUpdateService.openPlayStore,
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
                      onPressed: _busy ? null : () => _retryPlayUpdate(strings),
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
                                strings.updateNow,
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
