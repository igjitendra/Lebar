import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/widgets/manage_room_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class ArchivedRoomsSheet extends StatelessWidget {
  const ArchivedRoomsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const ArchivedRoomsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final roomCtrl = context.watch<RoomController>();
    final archived = roomCtrl.archivedRooms;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.history, color: context.colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      strings.archivedHistory,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: archived.isEmpty
                    ? Center(
                        child: Text(
                          strings.noArchivedRooms,
                          style: TextStyle(color: context.tokens.muted),
                        ),
                      )
                    : ListView.separated(
                        itemCount: archived.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final room = archived[idx];
                          final summary = roomCtrl.summaryForRoom(room.roomId);
                          final archivedDate =
                              DateTime.fromMillisecondsSinceEpoch(
                                room.archivedAtMs > 0
                                    ? room.archivedAtMs
                                    : room.createdAtMs,
                              );
                          return ExpressCard(
                            padding: const EdgeInsets.all(14),
                            radius: 18,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        room.roomName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.formatInr(
                                        summary.totalSpend,
                                      ),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: context.colors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      tooltip: strings.deleteRoom,
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () =>
                                          ManageRoomSheet.confirmAndDeleteRoom(
                                            context,
                                            room,
                                          ),
                                      icon: Icon(
                                        LucideIcons.trash2,
                                        size: 18,
                                        color: context.tokens.absent,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${room.cycleLabel.isNotEmpty ? '${room.cycleLabel} • ' : ''}'
                                  '${AppDateUtils.formatShortDate(archivedDate, hindi: strings.hindi)} • '
                                  '${summary.expenseCount} ${strings.expenseCount}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: context.tokens.muted,
                                  ),
                                ),
                                if (summary.transfers.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  for (final t in summary.transfers)
                                    Text(
                                      '• ${strings.owesSentence(t.fromMember.name, t.toMember.name, AppFormatters.formatInr(t.amount))}',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: context.tokens.halfDay,
                                      ),
                                    ),
                                ] else ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    strings.allSettled,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: context.tokens.present,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
