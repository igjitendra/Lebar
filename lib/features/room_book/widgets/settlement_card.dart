import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/room_settlement.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/widgets/room_share_card.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lebar_book/services/app_share_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class SettlementCard extends StatelessWidget {
  const SettlementCard({
    super.key,
    required this.room,
    required this.summary,
    required this.strings,
  });

  final RoomGroup room;
  final RoomSettlementSummary summary;
  final AppStrings strings;

  Future<void> _shareWhatsAppText(BuildContext context) async {
    final buf = StringBuffer()
      ..writeln(
        '*${room.roomName}* (${AppDateUtils.formatShortDate(DateTime.now(), hindi: strings.hindi)})',
      )
      ..writeln(
        '${strings.totalSpend}: ${AppFormatters.formatInr(summary.totalSpend)}',
      )
      ..writeln(
        '${strings.perPersonAvg}: ${AppFormatters.formatInr(summary.perPersonAverage)}',
      )
      ..writeln('');

    if (summary.transfers.isEmpty) {
      buf.writeln(strings.allSettled);
    } else {
      buf.writeln('*${strings.settlementTitle}:*');
      for (final t in summary.transfers) {
        buf.writeln(
          '• ${strings.owesSentence(t.fromMember.name, t.toMember.name, AppFormatters.formatInr(t.amount))}',
        );
      }
    }
    buf
      ..writeln('')
      ..writeln(AppShareService.textShareFooter(hindi: strings.hindi));

    await Share.share(buf.toString().trim());
    if (context.mounted) {
      AppReviewService.triggerFromContext(context, positiveExport: true);
    }
  }

  Future<void> _confirmArchive(BuildContext context) async {
    final roomCtrl = context.read<RoomController>();
    final now = DateTime.now();
    final cycleLabel = AppDateUtils.formatMonthYear(
      now.year,
      now.month,
      hindi: strings.hindi,
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.closeAndArchiveMonth),
        content: Text(strings.closeArchiveConfirm),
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
    if (ok == true) {
      await roomCtrl.closeAndArchiveRoom(
        roomId: room.roomId,
        cycleLabel: cycleLabel,
        startFreshCycle: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final roomCtrl = context.watch<RoomController>();
    final settlements = roomCtrl.settlementsForRoom(room.roomId);
    final members = roomCtrl.membersForRoom(room.roomId);
    final nameById = <String, String>{
      for (final m in members) m.memberId: m.name,
    };

    return ExpressCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.handshake,
                size: 21,
                color: context.colors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.settlementTitle,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: strings.shareImageCard,
                onPressed: () => RoomShareCardDialog.show(
                  context,
                  room: room,
                  summary: summary,
                  strings: strings,
                ),
                icon: const Icon(LucideIcons.image, size: 20),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                tooltip: strings.whatsappShareHisab,
                onPressed: () => _shareWhatsAppText(context),
                icon: const Icon(LucideIcons.share2, size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedSize(
            duration: Express.quick,
            curve: Express.settle,
            child: AnimatedSwitcher(
              duration: Express.quick,
              child: summary.transfers.isEmpty
                  ? Container(
                      key: const ValueKey('settled'),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.present.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.circleCheckBig,
                            size: 20,
                            color: tokens.present,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              strings.allSettled,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: tokens.present,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      key: ValueKey('transfers_${summary.transfers.length}'),
                      children: [
                        for (final transfer in summary.transfers)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: context.colors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: tokens.absent.withValues(
                                      alpha: 0.16,
                                    ),
                                    child: Text(
                                      transfer.fromMember.name.isNotEmpty
                                          ? transfer.fromMember.name[0]
                                                .toUpperCase()
                                          : '?',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        color: tokens.absent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      strings.owesSentence(
                                        transfer.fromMember.name,
                                        transfer.toMember.name,
                                        AppFormatters.formatInr(
                                          transfer.amount,
                                        ),
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ExpressSquish(
                                    onTap: () async {
                                      HapticFeedback.mediumImpact();
                                      await roomCtrl.recordSettlementPayment(
                                        roomId: room.roomId,
                                        fromMemberId:
                                            transfer.fromMember.memberId,
                                        toMemberId: transfer.toMember.memberId,
                                        amount: transfer.amount,
                                      );
                                      if (context.mounted) {
                                        AppToast.show(
                                          context,
                                          strings.allSettled,
                                        );
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tokens.present.withValues(
                                          alpha: 0.18,
                                        ),
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Text(
                                        strings.paidButton,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: tokens.present,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 6),
          if (settlements.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              strings.settledPaymentsTitle,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: tokens.muted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final rec in settlements)
                  InputChip(
                    avatar: Icon(
                      LucideIcons.circleCheckBig,
                      size: 16,
                      color: tokens.present,
                    ),
                    label: Text(
                      '${nameById[rec.fromMemberId] ?? '?'} ➔ ${nameById[rec.toMemberId] ?? '?'} ${AppFormatters.formatInr(rec.amount)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    deleteIcon: const Icon(LucideIcons.undo2, size: 16),
                    deleteButtonTooltipMessage: strings.undoLabel,
                    onDeleted: () {
                      HapticFeedback.selectionClick();
                      roomCtrl.undoSettlementPayment(rec.settlementId);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _shareWhatsAppText(context),
                  icon: const Icon(LucideIcons.send, size: 17),
                  label: Text(
                    strings.whatsappShareHisab,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              ),
              if (summary.expenseCount > 0) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => _confirmArchive(context),
                  icon: const Icon(LucideIcons.archive, size: 17),
                  label: Text(
                    strings.closeAndArchiveMonth,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
