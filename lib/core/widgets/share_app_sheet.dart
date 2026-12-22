import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/widgets/qr_code_box.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_share_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

/// Referral & friend-invite sheet featuring audience templates, a scannable
/// Play Store QR code, 1-tap WhatsApp share, and clipboard link copy.
class ShareAppSheet extends StatefulWidget {
  const ShareAppSheet({super.key, this.initialAudience = ShareAudience.worker});

  final ShareAudience initialAudience;

  static Future<void> show(
    BuildContext context, {
    ShareAudience initialAudience = ShareAudience.worker,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ShareAppSheet(initialAudience: initialAudience),
    );
  }

  @override
  State<ShareAppSheet> createState() => _ShareAppSheetState();
}

class _ShareAppSheetState extends State<ShareAppSheet> {
  late ShareAudience _audience = widget.initialAudience;

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final tokens = context.tokens;
    final scheme = context.colors;
    final inviteText = AppShareService.buildInviteMessage(
      audience: _audience,
      hindi: strings.hindi,
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 22),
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
                    color: tokens.present.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    LucideIcons.share2,
                    size: 22,
                    color: tokens.present,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.shareAppTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        strings.shareAppSheetDesc,
                        style: TextStyle(fontSize: 12, color: tokens.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Center(
              child: Column(
                children: [
                  const QrCodeBox(data: AppStrings.playStoreUrl, size: 148),
                  const SizedBox(height: 6),
                  Text(
                    strings.scanQrToDownloadHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: tokens.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in [
                    (ShareAudience.worker, strings.shareAudienceWorker),
                    (ShareAudience.roommate, strings.shareAudienceRoommate),
                    (ShareAudience.contractor, strings.shareAudienceContractor),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item.$2),
                        selected: _audience == item.$1,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _audience = item.$1);
                        },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tokens.cardBorder),
              ),
              child: Text(
                inviteText,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        AppShareService.copyPlayStoreUrl(context, strings),
                    icon: const Icon(LucideIcons.copy, size: 16),
                    label: Text(
                      strings.copyLinkBtn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: () => AppShareService.shareInvite(
                      context,
                      audience: _audience,
                      hindi: strings.hindi,
                    ),
                    icon: const Icon(LucideIcons.send, size: 17),
                    label: Text(
                      strings.shareNowBtn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
