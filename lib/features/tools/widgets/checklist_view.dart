import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/widgets/manage_room_sheet.dart';
import 'package:lebar_book/features/tools/data/checklist_item.dart';
import 'package:lebar_book/features/tools/state/checklist_controller.dart';
import 'package:lebar_book/features/tools/widgets/checklist_share_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class ChecklistView extends StatefulWidget {
  const ChecklistView({super.key});

  @override
  State<ChecklistView> createState() => _ChecklistViewState();
}

class _ChecklistViewState extends State<ChecklistView> {
  final _titleCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  ChecklistCategory _newCategory = ChecklistCategory.ration;
  ChecklistCategory? _filterCategory;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _qtyCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  static IconData _iconFor(ChecklistCategory cat) => switch (cat) {
    ChecklistCategory.ration => LucideIcons.shoppingBag,
    ChecklistCategory.vegetables => LucideIcons.carrot,
    ChecklistCategory.siteTools => LucideIcons.hammer,
    ChecklistCategory.other => LucideIcons.listChecks,
  };

  static Color _colorFor(
    ChecklistCategory cat,
    ColorScheme scheme,
    AppTokens tokens,
  ) => switch (cat) {
    ChecklistCategory.ration => scheme.primary,
    ChecklistCategory.vegetables => tokens.present,
    ChecklistCategory.siteTools => tokens.halfDay,
    ChecklistCategory.other => tokens.proof,
  };

  static ExpenseCategory _toExpenseCategory(List<ChecklistItem> items) {
    if (items.isEmpty) return ExpenseCategory.ration;
    final allVeg = items.every(
      (i) => i.category == ChecklistCategory.vegetables,
    );
    if (allVeg) return ExpenseCategory.vegetables;
    final hasRation = items.any((i) => i.category == ChecklistCategory.ration);
    if (hasRation) return ExpenseCategory.ration;
    return ExpenseCategory.other;
  }

  Future<void> _submitQuickAdd() async {
    final strings = context.read<SettingsController>().strings;
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      AppToast.show(context, strings.enterItemName, isError: true);
      return;
    }
    final qty = _qtyCtrl.text.trim();
    final cost = double.tryParse(_costCtrl.text.trim()) ?? 0;

    HapticFeedback.lightImpact();
    await context.read<ChecklistController>().addItem(
      title: title,
      quantity: qty,
      estimatedCost: cost,
      category: _newCategory,
    );
    _titleCtrl.clear();
    _qtyCtrl.clear();
    _costCtrl.clear();
    if (mounted) FocusScope.of(context).unfocus();
  }

  Future<void> _quickPick(String pickTitle) async {
    HapticFeedback.selectionClick();
    final cat = switch (pickTitle) {
      'सब्ज़ी' ||
      'Vegetables' ||
      'दूध' ||
      'Milk' => ChecklistCategory.vegetables,
      'सीमेंट' ||
      'Cement' ||
      'कील/तार' ||
      'Nails' => ChecklistCategory.siteTools,
      _ => ChecklistCategory.ration,
    };
    await context.read<ChecklistController>().addItem(
      title: pickTitle,
      category: cat,
    );
  }

  static String _rawAmount(double v) => (v - v.roundToDouble()).abs() < 0.005
      ? v.round().toString()
      : v.toStringAsFixed(2);

  Future<void> _editItemDialog(ChecklistItem item) async {
    final strings = context.read<SettingsController>().strings;
    final ctrl = context.read<ChecklistController>();
    final titleEdit = TextEditingController(text: item.title);
    final qtyEdit = TextEditingController(text: item.quantity);
    final costEdit = TextEditingController(
      text: item.estimatedCost > 0 ? _rawAmount(item.estimatedCost) : '',
    );
    var catEdit = item.category;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(strings.edit),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleEdit,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: strings.itemNameLabel),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyEdit,
                        decoration: InputDecoration(labelText: strings.qtyHint),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: costEdit,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: strings.estCostHint,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final c in ChecklistCategory.values)
                      ChoiceChip(
                        label: Text(strings.checklistCatLabel(c)),
                        selected: catEdit == c,
                        onSelected: (_) => setModalState(() => catEdit = c),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () {
                if (titleEdit.text.trim().isEmpty) return;
                Navigator.of(ctx).pop(true);
              },
              child: Text(strings.save),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      await ctrl.updateItem(
        item.copyWith(
          title: titleEdit.text.trim(),
          quantity: qtyEdit.text.trim(),
          estimatedCost: double.tryParse(costEdit.text.trim()) ?? 0,
          category: catEdit,
        ),
      );
    }
    titleEdit.dispose();
    qtyEdit.dispose();
    costEdit.dispose();
  }

  Future<void> _sendBoughtToRoomBook() async {
    final strings = context.read<SettingsController>().strings;
    final checklistCtrl = context.read<ChecklistController>();
    final roomCtrl = context.read<RoomController>();
    final doneItems = checklistCtrl.doneItems;
    if (doneItems.isEmpty) return;

    final room = roomCtrl.activeRoom;
    if (room == null) {
      await CreateRoomSheet.show(context);
      return;
    }

    final activeMembers = roomCtrl.membersForRoom(
      room.roomId,
      activeOnly: true,
    );
    final members = activeMembers.isNotEmpty
        ? activeMembers
        : roomCtrl.membersForRoom(room.roomId);
    if (members.isEmpty) {
      AppToast.show(context, strings.needAtLeastOneSplit, isError: true);
      return;
    }

    final defaultSummary = doneItems
        .map(
          (i) => i.quantity.isNotEmpty ? '${i.title} (${i.quantity})' : i.title,
        )
        .join(', ');
    final nameCtrl = TextEditingController(text: defaultSummary);
    final amtCtrl = TextEditingController(
      text: checklistCtrl.doneEstimated > 0
          ? _rawAmount(checklistCtrl.doneEstimated)
          : '',
    );
    var paidById = members.first.memberId;
    final splitIds = members.map((m) => m.memberId).toSet();
    var clearAfter = true;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.viewInsetsOf(ctx).bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.sendToRoomBookLabel,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    room.roomName,
                    style: TextStyle(
                      fontSize: 13,
                      color: context.tokens.muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: strings.itemNameLabel,
                      prefixIcon: const Icon(
                        LucideIcons.shoppingCart,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: amtCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    autofocus: amtCtrl.text.isEmpty,
                    decoration: InputDecoration(
                      labelText: strings.amountLabel,
                      prefixIcon: const Icon(LucideIcons.indianRupee, size: 18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.paidByLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in members)
                        ChoiceChip(
                          label: Text(m.name),
                          selected: paidById == m.memberId,
                          onSelected: (_) =>
                              setModalState(() => paidById = m.memberId),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.splitAmongLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in members)
                        FilterChip(
                          label: Text(m.name),
                          selected: splitIds.contains(m.memberId),
                          onSelected: (val) => setModalState(() {
                            if (val) {
                              splitIds.add(m.memberId);
                            } else if (splitIds.length > 1) {
                              splitIds.remove(m.memberId);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    value: clearAfter,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (v) =>
                        setModalState(() => clearAfter = v ?? true),
                    title: Text(
                      strings.hindi
                          ? 'रूम में जोड़ने के बाद खरीदे आइटम लिस्ट से हटाएँ'
                          : 'Clear bought items from checklist after saving',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () {
                      final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                      if (amt <= 0) {
                        AppToast.show(
                          ctx,
                          strings.enterValidAmount,
                          isError: true,
                        );
                        return;
                      }
                      if (nameCtrl.text.trim().isEmpty) {
                        AppToast.show(
                          ctx,
                          strings.enterItemName,
                          isError: true,
                        );
                        return;
                      }
                      Navigator.of(ctx).pop(true);
                    },
                    icon: const Icon(LucideIcons.check, size: 18),
                    label: Text(strings.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed == true) {
      final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
      await roomCtrl.saveExpense(
        roomId: room.roomId,
        date: DateTime.now(),
        itemName: nameCtrl.text.trim(),
        category: _toExpenseCategory(doneItems),
        amount: amt,
        paidById: paidById,
        splitMemberIds: splitIds.toList(),
      );
      if (clearAfter) {
        await checklistCtrl.clearCompleted();
      }
      if (mounted) {
        HapticFeedback.mediumImpact();
        AppToast.show(context, strings.sentToRoomSuccess);
      }
    }

    nameCtrl.dispose();
    amtCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final ctrl = context.watch<ChecklistController>();
    final tokens = context.tokens;
    final scheme = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final filteredItems = _filterCategory == null
        ? ctrl.items
        : ctrl.items.where((i) => i.category == _filterCategory).toList();
    final progress = ctrl.totalCount == 0
        ? 0.0
        : ctrl.doneCount / ctrl.totalCount;

    final heroSurface = Color.alphaBlend(
      scheme.primary.withValues(alpha: dark ? 0.14 : 0.08),
      scheme.surfaceContainer,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Entrance(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: heroSurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: scheme.primary.withValues(alpha: dark ? 0.34 : 0.24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.shoppingBasket,
                      size: 19,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        strings.checklistTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.present.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${ctrl.doneCount}/${ctrl.totalCount} ${strings.boughtLabel}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: tokens.present,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (ctrl.totalCount > 0) ...[
                      const SizedBox(width: 6),
                      ExpressSquish(
                        haptic: true,
                        scale: 0.92,
                        onTap: () => ChecklistShareCardDialog.show(
                          context,
                          ctrl: ctrl,
                          strings: strings,
                        ),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            LucideIcons.share2,
                            size: 16,
                            color: scheme.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color:
                        ctrl.totalCount > 0 && ctrl.doneCount == ctrl.totalCount
                        ? tokens.present
                        : scheme.primary,
                  ),
                ),
                if (ctrl.totalEstimated > 0 || ctrl.totalCount > 0) ...[
                  const SizedBox(height: 10),
                  MiniStatRow(
                    children: [
                      MiniStatTile(
                        icon: LucideIcons.circleDashed,
                        value: '${ctrl.pendingCount}',
                        label: strings.pendingTodayBadge,
                        tint: tokens.halfDay,
                      ),
                      MiniStatTile(
                        icon: LucideIcons.circleCheck,
                        value: '${ctrl.doneCount}',
                        label: strings.boughtLabel,
                        tint: tokens.present,
                      ),
                      MiniStatTile(
                        icon: LucideIcons.indianRupee,
                        value: AppFormatters.formatInr(ctrl.totalEstimated),
                        label: strings.estimatedLabel,
                        tint: scheme.primary,
                      ),
                    ],
                  ),
                ],
                if (ctrl.totalCount > 0) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () => ChecklistShareCardDialog.show(
                          context,
                          ctrl: ctrl,
                          strings: strings,
                        ),
                        icon: const Icon(LucideIcons.share2, size: 15),
                        label: Text(strings.shareChecklistLabel),
                      ),
                      if (ctrl.doneCount > 0) ...[
                        FilledButton.tonalIcon(
                          onPressed: _sendBoughtToRoomBook,
                          icon: const Icon(LucideIcons.housePlus, size: 15),
                          label: Text(strings.sendToRoomBookLabel),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await ctrl.clearCompleted();
                            if (context.mounted) {
                              AppToast.show(context, strings.clearDoneLabel);
                            }
                          },
                          icon: const Icon(LucideIcons.trash2, size: 15),
                          label: Text(strings.clearDoneLabel),
                        ),
                      ],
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
          child: ExpressCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _titleCtrl,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submitQuickAdd(),
                        decoration: InputDecoration(
                          hintText: strings.itemTitleHint,
                          prefixIcon: const Icon(
                            LucideIcons.plusCircle,
                            size: 18,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 46,
                      child: FilledButton(
                        onPressed: _submitQuickAdd,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        child: Text(strings.add),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _qtyCtrl,
                        decoration: InputDecoration(
                          hintText: strings.qtyHint,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _costCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          hintText: strings.estCostHint,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in ChecklistCategory.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            avatar: Icon(
                              _iconFor(cat),
                              size: 14,
                              color: _newCategory == cat
                                  ? scheme.onPrimary
                                  : _colorFor(cat, scheme, tokens),
                            ),
                            label: Text(strings.checklistCatLabel(cat)),
                            selected: _newCategory == cat,
                            onSelected: (_) =>
                                setState(() => _newCategory = cat),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.quickPicksLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: tokens.muted,
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final pick in strings.checklistQuickPicks)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            avatar: const Icon(LucideIcons.plus, size: 13),
                            label: Text(pick),
                            onPressed: () => _quickPick(pick),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (ctrl.items.isNotEmpty) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text('${strings.filterAll} (${ctrl.totalCount})'),
                    selected: _filterCategory == null,
                    onSelected: (_) => setState(() => _filterCategory = null),
                  ),
                ),
                for (final cat in ChecklistCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(strings.checklistCatLabel(cat)),
                      selected: _filterCategory == cat,
                      onSelected: (_) => setState(
                        () => _filterCategory = _filterCategory == cat
                            ? null
                            : cat,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        if (filteredItems.isEmpty)
          ExpressCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              children: [
                Icon(
                  LucideIcons.listTodo,
                  size: 32,
                  color: scheme.primary.withValues(alpha: 0.7),
                ),
                const SizedBox(height: 10),
                Text(
                  strings.checklistEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: tokens.muted),
                ),
              ],
            ),
          )
        else
          for (final item in filteredItems) ...[
            _ChecklistItemTile(
              item: item,
              strings: strings,
              tint: _colorFor(item.category, scheme, tokens),
              icon: _iconFor(item.category),
              onToggle: () {
                HapticFeedback.selectionClick();
                ctrl.toggleDone(item);
              },
              onEdit: () => _editItemDialog(item),
              onDelete: () {
                HapticFeedback.lightImpact();
                ctrl.removeItem(item.itemId);
              },
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _ChecklistItemTile extends StatelessWidget {
  const _ChecklistItemTile({
    required this.item,
    required this.strings,
    required this.tint,
    required this.icon,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final ChecklistItem item;
  final AppStrings strings;
  final Color tint;
  final IconData icon;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final doneColor = tokens.present;

    return ExpressCard(
      onTap: onToggle,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: item.isDone ? doneColor.withValues(alpha: 0.06) : null,
      borderColor: item.isDone ? doneColor.withValues(alpha: 0.32) : null,
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: item.isDone ? doneColor : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: item.isDone ? doneColor : tokens.muted,
                width: 1.8,
              ),
            ),
            child: item.isDone
                ? const Icon(LucideIcons.check, size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    decoration: item.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: item.isDone ? tokens.muted : null,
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
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 11, color: tint),
                          const SizedBox(width: 4),
                          Text(
                            strings.checklistCatLabel(item.category),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: tint,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.quantity.isNotEmpty)
                      Text(
                        '• ${item.quantity}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.muted,
                        ),
                      ),
                    if (item.estimatedCost > 0)
                      Text(
                        '• ${AppFormatters.formatInr(item.estimatedCost)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: item.isDone ? doneColor : tint,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: Icon(LucideIcons.pencil, size: 16, color: tokens.muted),
            tooltip: strings.edit,
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(LucideIcons.trash2, size: 16, color: tokens.absent),
            tooltip: strings.delete,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
