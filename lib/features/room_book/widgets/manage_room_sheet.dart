import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/widgets/room_qr_scanner_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/room_qr_sync_sheet.dart';
import 'package:lebar_book/services/app_share_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class CreateRoomSheet extends StatefulWidget {
  const CreateRoomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const CreateRoomSheet(),
    );
  }

  @override
  State<CreateRoomSheet> createState() => _CreateRoomSheetState();
}

class _CreateRoomSheetState extends State<CreateRoomSheet> {
  final _roomNameCtrl = TextEditingController();
  final _memberNameCtrl = TextEditingController();
  final _memberPhoneCtrl = TextEditingController();
  final List<({String name, String phone})> _draftMembers = [];

  @override
  void initState() {
    super.initState();
    final userName = context.read<SettingsController>().userName.trim();
    if (userName.isNotEmpty) {
      _draftMembers.add((name: userName, phone: ''));
    }
  }

  @override
  void dispose() {
    _roomNameCtrl.dispose();
    _memberNameCtrl.dispose();
    _memberPhoneCtrl.dispose();
    super.dispose();
  }

  void _addDraftMember() {
    final name = _memberNameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _draftMembers.add((name: name, phone: _memberPhoneCtrl.text.trim()));
      _memberNameCtrl.clear();
      _memberPhoneCtrl.clear();
    });
  }

  Future<void> _create() async {
    final strings = context.read<SettingsController>().strings;
    final roomName = _roomNameCtrl.text.trim();
    if (roomName.isEmpty) {
      AppToast.show(context, strings.roomNameHint, isError: true);
      return;
    }
    if (_memberNameCtrl.text.trim().isNotEmpty) {
      _addDraftMember();
    }
    if (_draftMembers.isEmpty) {
      AppToast.show(context, strings.addMember, isError: true);
      return;
    }

    await context.read<RoomController>().createRoom(
      roomName: roomName,
      initialMembers: _draftMembers,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.newRoom,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _roomNameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: strings.roomNameLabel,
                  hintText: strings.roomNameHint,
                  prefixIcon: const Icon(LucideIcons.house, size: 18),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${strings.membersLabel} (${_draftMembers.length})',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              if (_draftMembers.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _draftMembers.length; i++)
                      InputChip(
                        label: Text(_draftMembers[i].name),
                        onDeleted: () =>
                            setState(() => _draftMembers.removeAt(i)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _memberNameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: strings.memberNameHint,
                      ),
                      onSubmitted: (_) => _addDraftMember(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _memberPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: strings.memberPhoneHint,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _addDraftMember,
                    icon: const Icon(LucideIcons.plus, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _create,
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text(strings.createRoom),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ManageRoomSheet extends StatefulWidget {
  const ManageRoomSheet({super.key, required this.room});

  final RoomGroup room;

  static Future<void> show(BuildContext context, RoomGroup room) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ManageRoomSheet(room: room),
    );
  }

  static Future<bool> confirmAndDeleteRoom(
    BuildContext context,
    RoomGroup room,
  ) async {
    final strings = context.read<SettingsController>().strings;
    final roomCtrl = context.read<RoomController>();
    final tokens = context.tokens;
    final expenseCount = roomCtrl.expensesForRoom(room.roomId).length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(LucideIcons.trash2, size: 20, color: tokens.absent),
            const SizedBox(width: 8),
            Expanded(child: Text(strings.deleteRoomTitle)),
          ],
        ),
        content: Text(strings.deleteRoomConfirm(room.roomName, expenseCount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: tokens.absent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    await roomCtrl.deleteRoom(room.roomId);
    if (context.mounted) {
      AppToast.show(context, strings.roomDeletedMsg(room.roomName));
    }
    return true;
  }

  static Future<void> showRenameDialog(
    BuildContext context,
    RoomGroup room,
  ) async {
    final roomCtrl = context.read<RoomController>();
    final strings = context.read<SettingsController>().strings;
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _RenameRoomDialog(initialName: room.roomName),
    );
    if (newName == null || newName.trim().isEmpty) return;
    final clean = newName.trim();
    if (clean == room.roomName) return;
    await roomCtrl.renameRoom(room.roomId, clean);
    if (context.mounted) {
      AppToast.show(context, strings.roomRenamedMsg(clean));
    }
  }

  static Future<void> showEditMemberDialog(
    BuildContext context,
    RoomMember member,
  ) async {
    final roomCtrl = context.read<RoomController>();
    final strings = context.read<SettingsController>().strings;
    final edited = await showDialog<({String name, String phone})>(
      context: context,
      builder: (_) => _EditMemberDialog(member: member),
    );
    if (edited == null) return;
    final cleanName = edited.name.trim();
    if (cleanName.isEmpty) return;
    final ok = await roomCtrl.updateMember(
      memberId: member.memberId,
      name: cleanName,
      phone: edited.phone.trim(),
    );
    if (ok && context.mounted) {
      AppToast.show(context, strings.memberUpdatedMsg(cleanName));
    }
  }

  static Future<bool> confirmAndDeleteMember(
    BuildContext context,
    RoomGroup room,
    RoomMember member,
  ) async {
    final strings = context.read<SettingsController>().strings;
    final roomCtrl = context.read<RoomController>();
    final tokens = context.tokens;
    final stats = roomCtrl.memberUsageStats(room.roomId, member.memberId);
    final hasLinks = stats.expenseCount > 0 || stats.settlementCount > 0;

    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(LucideIcons.userMinus, size: 20, color: tokens.absent),
            const SizedBox(width: 8),
            Expanded(child: Text(strings.deleteMemberTitle)),
          ],
        ),
        content: Text(
          hasLinks
              ? strings.deleteMemberLinkedConfirm(
                  member.name,
                  stats.expenseCount,
                  stats.settlementCount,
                )
              : strings.deleteMemberSimpleConfirm(member.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('cancel'),
            child: Text(strings.cancel),
          ),
          if (hasLinks && member.isActive)
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop('pause'),
              child: Text(strings.deactivateMemberBtn),
            ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: tokens.absent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop('delete'),
            child: Text(hasLinks ? strings.deleteForeverBtn : strings.delete),
          ),
        ],
      ),
    );

    if (action == 'pause') {
      await roomCtrl.toggleMemberActive(member);
      return false;
    }
    if (action != 'delete') return false;

    await roomCtrl.deleteMember(room.roomId, member.memberId);
    if (context.mounted) {
      AppToast.show(context, strings.memberDeletedMsg(member.name));
    }
    return true;
  }

  @override
  State<ManageRoomSheet> createState() => _ManageRoomSheetState();
}

class _ManageRoomSheetState extends State<ManageRoomSheet> {
  final _memberNameCtrl = TextEditingController();
  final _memberPhoneCtrl = TextEditingController();

  @override
  void dispose() {
    _memberNameCtrl.dispose();
    _memberPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _addMember() async {
    final name = _memberNameCtrl.text.trim();
    if (name.isEmpty) return;
    final roomCtrl = context.read<RoomController>();
    final targetRoom = roomCtrl.activeRoom ?? widget.room;
    await roomCtrl.addMember(
      roomId: targetRoom.roomId,
      name: name,
      phone: _memberPhoneCtrl.text.trim(),
    );
    _memberNameCtrl.clear();
    _memberPhoneCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;
    final roomCtrl = context.watch<RoomController>();
    final activeRooms = roomCtrl.activeRooms;
    final currentRoom = roomCtrl.activeRoom ?? widget.room;
    final members = roomCtrl.membersForRoom(currentRoom.roomId);
    final summary = roomCtrl.summaryForRoom(currentRoom.roomId);
    final balanceMap = <String, double>{
      for (final mb in summary.memberBalances) mb.member.memberId: mb.netBalance,
    };
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            currentRoom.roomName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: strings.renameRoom,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => ManageRoomSheet.showRenameDialog(
                            context,
                            currentRoom,
                          ),
                          icon: Icon(
                            LucideIcons.pencil,
                            size: 16,
                            color: context.tokens.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      CreateRoomSheet.show(context);
                    },
                    icon: const Icon(LucideIcons.plus, size: 16),
                    label: Text(strings.newRoom),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ExpressCard(
                padding: const EdgeInsets.all(12),
                radius: 16,
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.keyRound,
                      size: 18,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.inviteCode,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: context.tokens.muted,
                            ),
                          ),
                          Text(
                            currentRoom.roomCode,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: currentRoom.roomCode),
                        );
                        AppToast.show(context, currentRoom.roomCode);
                      },
                      icon: const Icon(LucideIcons.copy, size: 17),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      tooltip: strings.newRoomCodeTooltip,
                      onPressed: () async {
                        final code = await roomCtrl.regenerateRoomCode(
                          currentRoom.roomId,
                        );
                        if (code != null && context.mounted) {
                          AppToast.show(context, strings.newRoomCodeMsg(code));
                        }
                      },
                      icon: const Icon(LucideIcons.refreshCw, size: 16),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      onPressed: () {
                        final msg = strings.t('हमारा रूम "${currentRoom.roomName}" Lebar Book पर है।\nरूम कोड: ${currentRoom.roomCode}\n\n${AppShareService.textShareFooter(hindi: true)}', 'Join our room "${currentRoom.roomName}" on Lebar Book.\nRoom Code: ${currentRoom.roomCode}\n\n${AppShareService.textShareFooter(hindi: false)}', 'Join our room "{0}" on Lebar Book.\nRoom Code: {1}\n\n{2}', [currentRoom.roomName, currentRoom.roomCode, AppShareService.textShareFooter(hindi: false)]);
                        Share.share(msg);
                      },
                      icon: const Icon(LucideIcons.share2, size: 17),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        RoomQrSyncSheet.show(context, currentRoom);
                      },
                      icon: const Icon(LucideIcons.qrCode, size: 17),
                      label: Text(
                        strings.qrShareAndSync,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        RoomQrScannerSheet.show(context);
                      },
                      icon: const Icon(LucideIcons.scanLine, size: 17),
                      label: Text(
                        strings.scanQrShort,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              if (activeRooms.length > 1) ...[
                const SizedBox(height: 16),
                Text(
                  strings.switchRoom,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: context.tokens.muted,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in activeRooms)
                      ChoiceChip(
                        label: Text(r.roomName),
                        selected: r.roomId == currentRoom.roomId,
                        onSelected: (_) => roomCtrl.selectRoom(r.roomId),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Text(
                '${strings.membersLabel} (${members.length})',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: context.tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              for (final m in members)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: () {
                    final net = balanceMap[m.memberId] ?? 0.0;
                    final pos = net > 0.5;
                    final neg = net < -0.5;
                    final balColor = pos
                        ? context.tokens.present
                        : (neg ? context.tokens.absent : context.tokens.muted);
                    final balLabel = net.abs() <= 0.5
                        ? AppFormatters.formatInr(0)
                        : '${pos ? '+' : '−'}${AppFormatters.formatInr(net.abs(), decimalIfNeeded: false)}';
                    return ExpressCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      radius: 14,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor:
                                (m.isActive
                                        ? context.colors.primary
                                        : context.tokens.muted)
                                    .withValues(alpha: 0.14),
                            child: Text(
                              m.name.isNotEmpty ? m.name[0].toUpperCase() : '?',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: m.isActive
                                    ? context.colors.primary
                                    : context.tokens.muted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        m.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: m.isActive
                                              ? null
                                              : context.tokens.muted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: balColor.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        balLabel,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: balColor,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (m.phone.isNotEmpty || !m.isActive)
                                  Text(
                                    [
                                      if (!m.isActive)
                                        strings.memberInactiveTag,
                                      if (m.phone.isNotEmpty) m.phone,
                                    ].join(' • '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: !m.isActive
                                          ? context.tokens.halfDay
                                          : context.tokens.muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: strings.editMemberTitle,
                            onPressed: () =>
                                ManageRoomSheet.showEditMemberDialog(
                                  context,
                                  m,
                                ),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              LucideIcons.pencil,
                              size: 15,
                              color: context.tokens.muted,
                            ),
                          ),
                          Transform.scale(
                            scale: 0.80,
                            child: Switch(
                              value: m.isActive,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              onChanged: (_) => roomCtrl.toggleMemberActive(m),
                            ),
                          ),
                          IconButton(
                            tooltip: strings.delete,
                            onPressed: () =>
                                ManageRoomSheet.confirmAndDeleteMember(
                                  context,
                                  currentRoom,
                                  m,
                                ),
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              LucideIcons.trash2,
                              size: 15,
                              color: context.tokens.absent,
                            ),
                          ),
                        ],
                      ),
                    );
                  }(),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _memberNameCtrl,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addMember(),
                      decoration: InputDecoration(
                        hintText: strings.memberNameHint,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _memberPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: strings.memberPhoneHint,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _addMember,
                    icon: const Icon(LucideIcons.userPlus, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => ManageRoomSheet.showRenameDialog(
                        context,
                        currentRoom,
                      ),
                      icon: const Icon(LucideIcons.pencil, size: 16),
                      label: Text(
                        strings.renameRoom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.tokens.absent,
                        side: BorderSide(
                          color: context.tokens.absent.withValues(alpha: 0.45),
                        ),
                      ),
                      onPressed: () async {
                        final deleted =
                            await ManageRoomSheet.confirmAndDeleteRoom(
                              context,
                              currentRoom,
                            );
                        if (deleted && context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(LucideIcons.trash2, size: 16),
                      label: Text(
                        strings.deleteRoom,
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
      ),
    );
  }
}

class _RenameRoomDialog extends StatefulWidget {
  const _RenameRoomDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameRoomDialog> createState() => _RenameRoomDialogState();
}

class _RenameRoomDialogState extends State<_RenameRoomDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final clean = _controller.text.trim();
    if (clean.isEmpty) return;
    Navigator.of(context).pop(clean);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    return AlertDialog(
      title: Text(strings.renameRoom),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: strings.roomNameLabel,
          hintText: strings.roomNameHint,
          prefixIcon: const Icon(LucideIcons.house, size: 18),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(strings.save)),
      ],
    );
  }
}

class _EditMemberDialog extends StatefulWidget {
  const _EditMemberDialog({required this.member});

  final RoomMember member;

  @override
  State<_EditMemberDialog> createState() => _EditMemberDialogState();
}

class _EditMemberDialogState extends State<_EditMemberDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.member.name);
    _phoneCtrl = TextEditingController(text: widget.member.phone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final cleanName = _nameCtrl.text.trim();
    if (cleanName.isEmpty) return;
    Navigator.of(context).pop((
      name: cleanName,
      phone: _phoneCtrl.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    return AlertDialog(
      title: Text(strings.editMemberTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: strings.memberNameHint,
              prefixIcon: const Icon(LucideIcons.user, size: 17),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: strings.memberPhoneHint,
              prefixIcon: const Icon(LucideIcons.phone, size: 17),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(strings.save)),
      ],
    );
  }
}
