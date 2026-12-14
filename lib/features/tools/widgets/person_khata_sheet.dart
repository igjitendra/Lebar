import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/tools/data/udhaar_entry.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';
import 'package:lebar_book/features/tools/widgets/add_udhaar_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class PersonKhataSheet extends StatelessWidget {
  const PersonKhataSheet({super.key, required this.personKey});

  final String personKey;

  static Future<void> show(BuildContext context, String personKey) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PersonKhataSheet(personKey: personKey),
    );
  }

  Future<void> _confirmSettle(
    BuildContext context,
    UdhaarController ctrl,
    UdhaarPersonSummary person,
  ) async {
    final strings = context.read<SettingsController>().strings;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.settleFullBtn),
        content: Text(strings.settleConfirmMsg),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      HapticFeedback.mediumImpact();
      await ctrl.settlePersonFull(
        person,
        note: strings.hindi ? 'हिसाब चुकता' : 'Full Settlement',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final udhaarCtrl = context.watch<UdhaarController>();
    final tokens = context.tokens;
    final scheme = context.colors;

    final overview = udhaarCtrl.computeOverview();
    UdhaarPersonSummary? person;
    for (final p in overview.people) {
      if (p.personKey == personKey) {
        person = p;
        break;
      }
    }

    if (person == null) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text(strings.udhaarSettled)),
        ),
      );
    }

    final p = person;
    final isGet = p.netBalance > 0.005;
    final isGive = p.netBalance < -0.005;
    final statusColor = isGet
        ? tokens.present
        : (isGive ? tokens.absent : tokens.muted);
    final statusText = isGet
        ? '${AppFormatters.formatInr(p.netBalance)} • ${strings.udhaarWillGet}'
        : (isGive
              ? '${AppFormatters.formatInr(-p.netBalance)} • ${strings.udhaarWillGive}'
              : strings.udhaarSettled);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: statusColor.withValues(alpha: 0.16),
                    child: Text(
                      p.displayName.isNotEmpty
                          ? p.displayName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          p.phone.isNotEmpty
                              ? p.phone
                              : '${p.entries.length} ${strings.expenseCount}',
                          style: TextStyle(fontSize: 12, color: tokens.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => Share.share(
                      udhaarCtrl.formatPersonWhatsAppText(
                        p,
                        hindi: strings.hindi,
                      ),
                    ),
                    icon: const Icon(LucideIcons.send, size: 18),
                    tooltip: strings.whatsappShareHisab,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ExpressCard(
                padding: const EdgeInsets.all(14),
                radius: 18,
                color: statusColor.withValues(alpha: 0.1),
                borderColor: statusColor.withValues(alpha: 0.35),
                child: Column(
                  children: [
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: statusColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text(
                          '${strings.totalGivenLabel}: ${AppFormatters.formatInr(p.givenTotal)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: tokens.muted,
                          ),
                        ),
                        Text(
                          '${strings.totalReceivedLabel}: ${AppFormatters.formatInr(p.receivedTotal)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: tokens.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => AddUdhaarSheet.show(
                        context,
                        initialType: UdhaarType.given,
                        initialName: p.displayName,
                        initialPhone: p.phone,
                      ),
                      icon: const Icon(LucideIcons.arrowUpRight, size: 16),
                      label: Text(
                        strings.udhaarGivenBtn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => AddUdhaarSheet.show(
                        context,
                        initialType: UdhaarType.received,
                        initialName: p.displayName,
                        initialPhone: p.phone,
                      ),
                      icon: const Icon(LucideIcons.arrowDownLeft, size: 16),
                      label: Text(
                        strings.udhaarReceivedBtn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              if (p.netBalance.abs() > 0.005) ...[
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => _confirmSettle(context, udhaarCtrl, p),
                  icon: const Icon(LucideIcons.circleCheckBig, size: 17),
                  label: Text(
                    strings.settleFullBtn,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ExpressGroup(
                children: [
                  for (final entry in p.entries)
                    ExpressCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      radius: 16,
                      onTap: () =>
                          AddUdhaarSheet.show(context, existing: entry),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color:
                                  (entry.type == UdhaarType.given
                                          ? tokens.present
                                          : tokens.absent)
                                      .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(
                              entry.type == UdhaarType.given
                                  ? LucideIcons.arrowUpRight
                                  : LucideIcons.arrowDownLeft,
                              size: 18,
                              color: entry.type == UdhaarType.given
                                  ? tokens.present
                                  : tokens.absent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.note.isNotEmpty
                                      ? entry.note
                                      : (entry.type == UdhaarType.given
                                            ? strings.udhaarGivenTag
                                            : strings.udhaarReceivedTag),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${AppDateUtils.formatShortDate(AppDateUtils.parseDayKey(entry.dateKey), hindi: strings.hindi)} • ${entry.type == UdhaarType.given ? strings.udhaarGivenTag : strings.udhaarReceivedTag}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: tokens.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            AppFormatters.formatInr(entry.amount),
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: entry.type == UdhaarType.given
                                  ? scheme.primary
                                  : tokens.absent,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: () =>
                                udhaarCtrl.deleteEntry(entry.entryId),
                            icon: Icon(
                              LucideIcons.trash2,
                              size: 17,
                              color: tokens.absent,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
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
