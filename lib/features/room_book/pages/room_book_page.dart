import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/core/widgets/photo_viewer_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/widgets/add_expense_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/archived_rooms_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/manage_room_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/settlement_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class RoomBookPage extends StatelessWidget {
  const RoomBookPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;
    final roomCtrl = context.watch<RoomController>();
    final tokens = context.tokens;
    final room = roomCtrl.activeRoom;

    if (room == null) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      strings.tabRoomBook,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (roomCtrl.archivedRooms.isNotEmpty)
                    IconButton(
                      onPressed: () => ArchivedRoomsSheet.show(context),
                      icon: const Icon(LucideIcons.history),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              Entrance(
                index: 0,
                child: ExpressCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: context.colors.primary.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          LucideIcons.house,
                          size: 32,
                          color: context.colors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        strings.noRoomYetTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        strings.noRoomYetSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13.5, color: tokens.muted),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: context.colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _GuideStep(
                              icon: LucideIcons.users,
                              text: strings.roomGuideStep1,
                              color: context.colors.primary,
                            ),
                            const SizedBox(height: 8),
                            _GuideStep(
                              icon: LucideIcons.receipt,
                              text: strings.roomGuideStep2,
                              color: tokens.proof,
                            ),
                            const SizedBox(height: 8),
                            _GuideStep(
                              icon: LucideIcons.handshake,
                              text: strings.roomGuideStep3,
                              color: tokens.present,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ExpressSquish(
                        haptic: true,
                        onTap: () => CreateRoomSheet.show(context),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => CreateRoomSheet.show(context),
                            icon: const Icon(LucideIcons.plus, size: 18),
                            label: Text(strings.newRoom),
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
      );
    }

    final members = roomCtrl.membersForRoom(room.roomId);
    final memberById = <String, RoomMember>{
      for (final m in members) m.memberId: m,
    };
    final expenses = roomCtrl.expensesForRoom(room.roomId);
    final summary = roomCtrl.summaryForRoom(room.roomId);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 115),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => ManageRoomSheet.show(context, room),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  room.roomName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(LucideIcons.chevronDown, size: 18),
                            ],
                          ),
                          Text(
                            '${members.length} ${strings.membersLabel} • ${strings.inviteCode}: ${room.roomCode}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tokens.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (roomCtrl.archivedRooms.isNotEmpty)
                    IconButton(
                      onPressed: () => ArchivedRoomsSheet.show(context),
                      icon: const Icon(LucideIcons.history, size: 20),
                    ),
                  IconButton.filledTonal(
                    onPressed: () => ManageRoomSheet.show(context, room),
                    icon: const Icon(LucideIcons.users, size: 19),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 0,
                child: ExpressCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 8,
                  ),
                  child: MiniStatRow(
                    children: [
                      MiniStatTile(
                        icon: LucideIcons.wallet,
                        value: AppFormatters.formatInr(
                          summary.totalSpend,
                          decimalIfNeeded: false,
                        ),
                        label: strings.totalSpend,
                        tint: context.colors.primary,
                      ),
                      MiniStatTile(
                        icon: LucideIcons.users,
                        value: AppFormatters.formatInr(
                          summary.perPersonAverage,
                          decimalIfNeeded: false,
                        ),
                        label: strings.perPersonAvg,
                        tint: tokens.proof,
                      ),
                      MiniStatTile(
                        icon: LucideIcons.receipt,
                        value: '${summary.expenseCount}',
                        label: strings.expenseCount,
                        tint: tokens.halfDay,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 1,
                child: ExpressSquish(
                  haptic: true,
                  onTap: () => AddExpenseSheet.show(
                    context,
                    roomId: room.roomId,
                    members: members,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => AddExpenseSheet.show(
                        context,
                        roomId: room.roomId,
                        members: members,
                      ),
                      icon: const Icon(LucideIcons.plus, size: 19),
                      label: Text(strings.addExpense),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 2,
                child: SettlementCard(
                  room: room,
                  summary: summary,
                  strings: strings,
                ),
              ),
              const SizedBox(height: 12),
              if (summary.memberBalances.isNotEmpty) ...[
                Text(
                  strings.memberBalances,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: summary.memberBalances.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final mb = summary.memberBalances[idx];
                      final pos = mb.netBalance > 0.5;
                      final neg = mb.netBalance < -0.5;
                      final color = pos
                          ? tokens.present
                          : (neg ? tokens.absent : tokens.muted);
                      final statusTag = pos
                          ? strings.toReceive
                          : (neg ? strings.toPay : strings.settledZero);
                      return ExpressCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        radius: 16,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mb.member.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${AppFormatters.formatInr(mb.paidAmount, decimalIfNeeded: false)} / ${AppFormatters.formatInr(mb.shareAmount, decimalIfNeeded: false)}',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: tokens.muted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${AppFormatters.formatInr(mb.netBalance, showPlus: true, decimalIfNeeded: false)} • $statusTag',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Text(
                '${strings.expensesFeedTitle} (${expenses.length})',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (expenses.isEmpty)
                ExpressCard(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    strings.noExpensesYet,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: tokens.muted),
                  ),
                )
              else
                for (var i = 0; i < expenses.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Entrance(
                      index: i,
                      child: _ExpenseTile(
                        expense: expenses[i],
                        paidByName:
                            memberById[expenses[i].paidById]?.name ?? '?',
                        totalMembers: members.length,
                        strings: strings,
                        onEdit: () => AddExpenseSheet.show(
                          context,
                          roomId: room.roomId,
                          members: members,
                          existing: expenses[i],
                        ),
                        onDelete: () =>
                            roomCtrl.deleteExpense(expenses[i].expenseId),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    required this.expense,
    required this.paidByName,
    required this.totalMembers,
    required this.strings,
    required this.onEdit,
    required this.onDelete,
  });

  final RoomExpense expense;
  final String paidByName;
  final int totalMembers;
  final AppStrings strings;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  IconData _iconFor(ExpenseCategory cat) => switch (cat) {
    ExpenseCategory.ration => LucideIcons.shoppingBag,
    ExpenseCategory.vegetables => LucideIcons.carrot,
    ExpenseCategory.gas => LucideIcons.flame,
    ExpenseCategory.electricity => LucideIcons.zap,
    ExpenseCategory.rent => LucideIcons.house,
    ExpenseCategory.milk => LucideIcons.milk,
    ExpenseCategory.water => LucideIcons.droplet,
    ExpenseCategory.other => LucideIcons.receipt,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final date = AppDateUtils.parseDayKey(expense.dateKey);

    return ExpressCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 18,
      haptic: true,
      onTap: onEdit,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconFor(expense.category),
              size: 19,
              color: context.colors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.itemName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$paidByName • ${AppDateUtils.formatDayMonth(date, hindi: strings.hindi)} • '
                  '${strings.splitBadge(expense.splitMemberIds.length, totalMembers)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: tokens.muted),
                ),
              ],
            ),
          ),
          if (expense.billPhotoPath.isNotEmpty)
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PhotoViewerPage(
                      filePath: expense.billPhotoPath,
                      heroTag: expense.billPhotoPath,
                      title: expense.itemName,
                    ),
                  ),
                );
              },
              icon: Icon(LucideIcons.camera, size: 17, color: tokens.proof),
              visualDensity: VisualDensity.compact,
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppFormatters.formatInr(expense.amount),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(
                    LucideIcons.trash2,
                    size: 14,
                    color: tokens.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
