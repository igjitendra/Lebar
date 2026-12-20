import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/core/widgets/photo_viewer_page.dart';
import 'package:lebar_book/features/reports_settings/pages/settings_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/sync/room_lan_sync_service.dart';
import 'package:lebar_book/features/room_book/sync/room_sync_codec.dart';
import 'package:lebar_book/features/room_book/widgets/add_expense_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/archived_rooms_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/manage_room_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/room_qr_scanner_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/room_qr_sync_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/settlement_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class RoomBookPage extends StatefulWidget {
  const RoomBookPage({super.key});

  @override
  State<RoomBookPage> createState() => _RoomBookPageState();
}

class _RoomBookPageState extends State<RoomBookPage> {
  ExpenseCategory? _selectedCategory;
  bool _syncingNow = false;

  Future<void> _refreshLiveSync(
    RoomController roomCtrl,
    RoomLiveSyncEndpoint endpoint,
  ) async {
    if (_syncingNow) return;
    setState(() => _syncingNow = true);
    final strings = context.read<SettingsController>().strings;
    try {
      final localBundle = roomCtrl.exportRoomBundle(endpoint.roomId);
      final merged = await RoomLanSyncClient.syncWithHost(
        endpoint: endpoint,
        localBundle: localBundle,
      );
      if (!mounted) return;
      if (merged == null) {
        AppToast.show(context, strings.liveSyncConnectFailed, isError: true);
        return;
      }
      final stats = await roomCtrl.mergeRoomBundle(merged);
      if (!mounted) return;
      AppToast.show(
        context,
        strings.roomMergedSuccess(
          roomName: merged.room.roomName,
          addedExpenses: stats.addedExpenses,
          updatedExpenses: stats.updatedExpenses,
          addedMembers: stats.addedMembers,
          totalExpenses: stats.totalExpenses,
        ),
      );
    } finally {
      if (mounted) setState(() => _syncingNow = false);
    }
  }

  static IconData _iconFor(ExpenseCategory cat) => switch (cat) {
    ExpenseCategory.ration => LucideIcons.shoppingBag,
    ExpenseCategory.vegetables => LucideIcons.carrot,
    ExpenseCategory.gas => LucideIcons.flame,
    ExpenseCategory.electricity => LucideIcons.zap,
    ExpenseCategory.rent => LucideIcons.house,
    ExpenseCategory.milk => LucideIcons.milk,
    ExpenseCategory.water => LucideIcons.droplet,
    ExpenseCategory.other => LucideIcons.receipt,
  };

  static Color _colorFor(
    ExpenseCategory cat,
    ColorScheme scheme,
    AppTokens tokens,
  ) => switch (cat) {
    ExpenseCategory.ration => scheme.primary,
    ExpenseCategory.vegetables => tokens.present,
    ExpenseCategory.gas => tokens.halfDay,
    ExpenseCategory.electricity => tokens.proof,
    ExpenseCategory.rent => tokens.absent,
    ExpenseCategory.milk => tokens.holiday,
    ExpenseCategory.water => const Color(0xFF0EA5E9),
    ExpenseCategory.other => tokens.muted,
  };

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;
    final roomCtrl = context.watch<RoomController>();
    final tokens = context.tokens;
    final scheme = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final room = roomCtrl.activeRoom;

    if (room == null) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.tabRoomBook,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  ExpressSquish(
                    haptic: true,
                    scale: 0.92,
                    onTap: () => RoomQrScannerSheet.show(context),
                    child: Tooltip(
                      message: strings.scanRoomQr,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: scheme.primary.withValues(alpha: 0.38),
                          ),
                        ),
                        child: Icon(
                          LucideIcons.scanLine,
                          size: 20,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (roomCtrl.archivedRooms.isNotEmpty) ...[
                    ExpressSquish(
                      haptic: true,
                      scale: 0.92,
                      onTap: () => ArchivedRoomsSheet.show(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: tokens.cardBorder),
                        ),
                        child: Icon(
                          LucideIcons.history,
                          size: 20,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const SettingsIconButton(),
                ],
              ),
              const SizedBox(height: 24),
              Entrance(
                index: 0,
                child: ExpressCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          LucideIcons.house,
                          size: 30,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        strings.noRoomYetTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.noRoomYetSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: tokens.muted),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _GuideStep(
                              icon: LucideIcons.users,
                              text: strings.roomGuideStep1,
                              color: scheme.primary,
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
                      const SizedBox(height: 18),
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
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => RoomQrScannerSheet.show(context),
                          icon: const Icon(LucideIcons.scanLine, size: 18),
                          label: Text(strings.scanRoomQr),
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

    // Category spend aggregation (active expenses only)
    final catTotals = <ExpenseCategory, double>{};
    final catCounts = <ExpenseCategory, int>{};
    for (final e in expenses) {
      if (e.isSettled || e.amount <= 0) continue;
      catTotals[e.category] = (catTotals[e.category] ?? 0) + e.amount;
      catCounts[e.category] = (catCounts[e.category] ?? 0) + 1;
    }
    final sortedCategories = catTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final activeFilter =
        _selectedCategory != null && catTotals.containsKey(_selectedCategory)
        ? _selectedCategory
        : null;
    final filteredExpenses = activeFilter == null
        ? expenses
        : expenses.where((e) => e.category == activeFilter).toList();

    final heroSurface = Color.alphaBlend(
      scheme.primary.withValues(alpha: dark ? 0.15 : 0.08),
      scheme.surfaceContainer,
    );
    final innerSurface = scheme.surface.withValues(alpha: dark ? 0.45 : 0.72);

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
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(LucideIcons.chevronDown, size: 17),
                            ],
                          ),
                          Text(
                            '${members.length} ${strings.membersLabel} • ${room.roomCode}',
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
                  ExpressSquish(
                    haptic: true,
                    scale: 0.92,
                    onTap: () => RoomQrSyncSheet.show(context, room),
                    child: Tooltip(
                      message: strings.qrShareAndSync,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: scheme.primary.withValues(alpha: 0.38),
                          ),
                        ),
                        child: Icon(
                          LucideIcons.qrCode,
                          size: 20,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (roomCtrl.archivedRooms.isNotEmpty) ...[
                    ExpressSquish(
                      haptic: true,
                      scale: 0.92,
                      onTap: () => ArchivedRoomsSheet.show(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: tokens.cardBorder),
                        ),
                        child: Icon(
                          LucideIcons.history,
                          size: 20,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  ExpressSquish(
                    haptic: true,
                    scale: 0.92,
                    onTap: () => ManageRoomSheet.show(context, room),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: tokens.cardBorder),
                      ),
                      child: Icon(
                        LucideIcons.users,
                        size: 20,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const SettingsIconButton(),
                ],
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  decoration: BoxDecoration(
                    color: heroSurface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: scheme.primary.withValues(
                        alpha: dark ? 0.34 : 0.25,
                      ),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.totalSpend,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.muted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: AnimatedNumberText(
                                    value: summary.totalSpend,
                                    formatter: (v) =>
                                        AppFormatters.formatInr(v),
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.6,
                                      color: scheme.primary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: innerSurface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: tokens.cardBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      LucideIcons.users,
                                      size: 16,
                                      color: tokens.proof,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${AppFormatters.formatInr(summary.perPersonAverage)} / ${strings.hindi ? 'व्यक्ति' : 'ea'}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${summary.expenseCount} ${strings.expenseCount}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: tokens.muted,
                                ),
                              ),
                              if (roomCtrl.liveSyncEndpointFor(room.roomId) !=
                                  null) ...[
                                const SizedBox(height: 6),
                                InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: _syncingNow
                                      ? null
                                      : () => _refreshLiveSync(
                                          roomCtrl,
                                          roomCtrl.liveSyncEndpointFor(
                                            room.roomId,
                                          )!,
                                        ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tokens.present.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: tokens.present.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.refreshCw,
                                          size: 15,
                                          color: tokens.present,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          strings.syncNowButton,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: tokens.present,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      if (sortedCategories.isNotEmpty &&
                          summary.totalSpend > 0) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: SizedBox(
                            height: 6,
                            child: Row(
                              children: [
                                for (final item in sortedCategories)
                                  Expanded(
                                    flex:
                                        ((item.value / summary.totalSpend) *
                                                1000)
                                            .round()
                                            .clamp(1, 1000),
                                    child: Container(
                                      color: _colorFor(
                                        item.key,
                                        scheme,
                                        tokens,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final item in sortedCategories.take(4))
                              () {
                                final tint = _colorFor(
                                  item.key,
                                  scheme,
                                  tokens,
                                );
                                final pct =
                                    ((item.value / summary.totalSpend) * 100)
                                        .round();
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: innerSurface,
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border.all(
                                      color: tint.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _iconFor(item.key),
                                        size: 15.5,
                                        color: tint,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${strings.categoryLabel(item.key)} ${AppFormatters.formatInr(item.value, decimalIfNeeded: false)} ($pct%)',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }(),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Entrance(
                index: 1,
                child: ExpressSquish(
                  haptic: true,
                  onTap: () {
                    if (members.isEmpty) {
                      AppToast.show(
                        context,
                        strings.addMemberFirstMsg,
                        isError: true,
                      );
                      ManageRoomSheet.show(context, room);
                      return;
                    }
                    AddExpenseSheet.show(
                      context,
                      roomId: room.roomId,
                      members: members,
                    );
                  },
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        if (members.isEmpty) {
                          AppToast.show(
                            context,
                            strings.addMemberFirstMsg,
                            isError: true,
                          );
                          ManageRoomSheet.show(context, room);
                          return;
                        }
                        AddExpenseSheet.show(
                          context,
                          roomId: room.roomId,
                          members: members,
                        );
                      },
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
                Row(
                  children: [
                    Icon(LucideIcons.users, size: 18, color: tokens.muted),
                    const SizedBox(width: 6),
                    Text(
                      strings.memberBalances,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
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
                        onTap: () => ManageRoomSheet.showEditMemberDialog(
                          context,
                          mb.member,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        radius: 16,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: color.withValues(alpha: 0.16),
                              child: Text(
                                mb.member.name.isNotEmpty
                                    ? mb.member.name[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      mb.member.name,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    if (!mb.member.isActive) ...[
                                      const SizedBox(width: 5),
                                      Text(
                                        '(${strings.memberInactiveTag})',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: tokens.halfDay,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  '${AppFormatters.formatInr(mb.paidAmount)} / ${AppFormatters.formatInr(mb.shareAmount)}',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: tokens.muted,
                                  ),
                                ),
                                Text(
                                  '${AppFormatters.formatInr(mb.netBalance, showPlus: true)} • $statusTag',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Icon(LucideIcons.receipt, size: 18, color: tokens.muted),
                  const SizedBox(width: 6),
                  Text(
                    '${strings.expensesFeedTitle} (${expenses.length})',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              if (sortedCategories.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _CategoryFilterPill(
                        label: '${strings.filterAll} (${expenses.length})',
                        selected: activeFilter == null,
                        tint: scheme.primary,
                        onTap: () => setState(() => _selectedCategory = null),
                      ),
                      for (final item in sortedCategories) ...[
                        const SizedBox(width: 6),
                        _CategoryFilterPill(
                          icon: _iconFor(item.key),
                          label:
                              '${strings.categoryLabel(item.key)} (${catCounts[item.key] ?? 0})',
                          selected: activeFilter == item.key,
                          tint: _colorFor(item.key, scheme, tokens),
                          onTap: () => setState(
                            () => _selectedCategory = activeFilter == item.key
                                ? null
                                : item.key,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (filteredExpenses.isEmpty)
                ExpressCard(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    strings.noExpensesYet,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: tokens.muted),
                  ),
                )
              else
                ExpressGroup(
                  children: [
                    for (final expense in filteredExpenses)
                      _ExpenseTile(
                        expense: expense,
                        icon: _iconFor(expense.category),
                        tint: _colorFor(expense.category, scheme, tokens),
                        paidByName: memberById[expense.paidById]?.name ?? '?',
                        totalMembers: members.length,
                        strings: strings,
                        onEdit: () => AddExpenseSheet.show(
                          context,
                          roomId: room.roomId,
                          members: members,
                          existing: expense,
                        ),
                        onDelete: () =>
                            roomCtrl.deleteExpense(expense.expenseId),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryFilterPill extends StatelessWidget {
  const _CategoryFilterPill({
    this.icon,
    required this.label,
    required this.selected,
    required this.tint,
    required this.onTap,
  });

  final IconData? icon;
  final String label;
  final bool selected;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExpressSquish(
      haptic: true,
      scale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Express.fast,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
        decoration: BoxDecoration(
          color: selected
              ? tint.withValues(alpha: 0.16)
              : context.colors.surfaceContainer,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? tint : context.tokens.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15.5,
                color: selected ? tint : context.tokens.muted,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: selected ? tint : context.tokens.muted,
              ),
            ),
          ],
        ),
      ),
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
    required this.icon,
    required this.tint,
    required this.paidByName,
    required this.totalMembers,
    required this.strings,
    required this.onEdit,
    required this.onDelete,
  });

  final RoomExpense expense;
  final IconData icon;
  final Color tint;
  final String paidByName;
  final int totalMembers;
  final AppStrings strings;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final date = AppDateUtils.parseDayKey(expense.dateKey);

    return ExpressCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      haptic: true,
      onTap: onEdit,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 21, color: tint),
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
              icon: Icon(LucideIcons.camera, size: 19, color: tokens.proof),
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
                  padding: const EdgeInsets.only(top: 5, left: 6, bottom: 2),
                  child: Icon(
                    LucideIcons.trash2,
                    size: 17,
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
