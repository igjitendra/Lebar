import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

/// Neutral, Play-Store-policy-compliant fallback rating dialog shown only when
/// native Google Play In-App Review is unavailable or suppressed cleanly.
class ReviewPromptDialog extends StatelessWidget {
  const ReviewPromptDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const ReviewPromptDialog(),
    );
  }

  Future<void> _openPlayStore(BuildContext context, AppStrings strings) async {
    Navigator.of(context).pop();
    final opened = await AppUpdateService.openPlayStore();
    if (!opened && context.mounted) {
      await Clipboard.setData(const ClipboardData(text: AppStrings.playStoreUrl));
      if (context.mounted) {
        AppToast.show(context, strings.linkCopiedMsg(AppStrings.playStoreUrl));
      }
    }
  }

  Future<void> _sendFeedback(BuildContext context, AppStrings strings) async {
    Navigator.of(context).pop();
    final opened = await AppUpdateService.openExternalUrl(
      'mailto:${AppStrings.supportEmail}?subject=Lebar%20Book%20Feedback',
    );
    if (!opened && context.mounted) {
      await Clipboard.setData(const ClipboardData(text: AppStrings.supportEmail));
      if (context.mounted) {
        AppToast.show(context, strings.linkCopiedMsg(AppStrings.supportEmail));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final scheme = context.colors;
    final tokens = context.tokens;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      backgroundColor: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: tokens.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: tokens.halfDay.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  LucideIcons.star,
                  size: 27,
                  color: tokens.halfDay,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              strings.reviewPopupTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              strings.reviewPopupDesc,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: tokens.muted,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _openPlayStore(context, strings),
              icon: const Icon(LucideIcons.star, size: 17),
              label: Text(
                strings.reviewRateNowBtn,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _sendFeedback(context, strings),
                    icon: const Icon(LucideIcons.mail, size: 15),
                    label: Text(
                      strings.reviewFeedbackBtn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(strings.reviewLaterBtn),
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
