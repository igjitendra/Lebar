import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/core/widgets/photo_viewer_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lebar_book/services/photo_proof_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({
    super.key,
    required this.roomId,
    required this.members,
    this.existing,
  });

  final String roomId;
  final List<RoomMember> members;
  final RoomExpense? existing;

  static Future<void> show(
    BuildContext context, {
    required String roomId,
    required List<RoomMember> members,
    RoomExpense? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          AddExpenseSheet(roomId: roomId, members: members, existing: existing),
    );
  }

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  late final TextEditingController _itemCtrl;
  late final TextEditingController _amountCtrl;
  late ExpenseCategory _category;
  late DateTime _date;
  late String _paidById;
  late Set<String> _splitIds;
  late String _billPhotoPath;
  bool _processingPhoto = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _itemCtrl = TextEditingController(text: e?.itemName ?? '');
    _amountCtrl = TextEditingController(
      text: e != null ? e.amount.toStringAsFixed(0) : '',
    );
    _category = e?.category ?? ExpenseCategory.ration;
    _date = e != null
        ? AppDateUtils.parseDayKey(e.dateKey)
        : AppDateUtils.dateOnly(DateTime.now());
    final activeIds = widget.members
        .where((m) => m.isActive)
        .map((m) => m.memberId)
        .toList();
    final fallbackIds = activeIds.isNotEmpty
        ? activeIds
        : widget.members.map((m) => m.memberId).toList();

    _paidById =
        e?.paidById ?? (fallbackIds.isNotEmpty ? fallbackIds.first : '');
    _splitIds = e != null ? e.splitMemberIds.toSet() : fallbackIds.toSet();
    _billPhotoPath = e?.billPhotoPath ?? '';
  }

  @override
  void dispose() {
    _itemCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBillPhoto(ImageSource source) async {
    final strings = context.read<SettingsController>().strings;
    setState(() => _processingPhoto = true);
    try {
      final path = await PhotoProofService.captureAndStamp(
        source: source,
        folderName: 'bills',
        tag: _itemCtrl.text.trim().isNotEmpty ? _itemCtrl.text.trim() : 'Bill',
      );
      if (!mounted) return;
      if (path != null) {
        setState(() => _billPhotoPath = path);
        AppToast.show(context, strings.photoAdded);
      }
    } catch (_) {
      if (mounted) AppToast.show(context, strings.photoFailed, isError: true);
    } finally {
      if (mounted) setState(() => _processingPhoto = false);
    }
  }

  Future<void> _save() async {
    final strings = context.read<SettingsController>().strings;
    final item = _itemCtrl.text.trim();
    final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0;

    if (item.isEmpty) {
      AppToast.show(context, strings.enterItemName, isError: true);
      return;
    }
    if (amt <= 0) {
      AppToast.show(context, strings.enterValidAmount, isError: true);
      return;
    }
    if (_paidById.isEmpty || _splitIds.isEmpty) {
      AppToast.show(context, strings.needAtLeastOneSplit, isError: true);
      return;
    }

    await context.read<RoomController>().saveExpense(
      existingId: widget.existing?.expenseId,
      roomId: widget.roomId,
      date: _date,
      itemName: item,
      category: _category,
      amount: amt,
      paidById: _paidById,
      splitMemberIds: _splitIds.toList(),
      billPhotoPath: _billPhotoPath,
    );
    if (mounted) {
      AppReviewService.triggerFromContext(context);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final tokens = context.tokens;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final currentAmount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final perShare = _splitIds.isNotEmpty && currentAmount > 0
        ? currentAmount / _splitIds.length
        : 0.0;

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
                    child: Text(
                      widget.existing == null
                          ? strings.addExpense
                          : strings.editExpense,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(LucideIcons.calendar, size: 17),
                    label: Text(
                      AppDateUtils.formatShortDate(_date, hindi: strings.hindi),
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in ExpenseCategory.values)
                    ChoiceChip(
                      label: Text(strings.categoryLabel(cat)),
                      selected: _category == cat,
                      onSelected: (_) {
                        setState(() {
                          _category = cat;
                          if (_itemCtrl.text.trim().isEmpty &&
                              cat != ExpenseCategory.other) {
                            _itemCtrl.text = strings.categoryLabel(cat);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _itemCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: strings.itemNameLabel,
                        hintText: strings.itemNameHint,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: strings.amountLabel,
                        prefixText: AppFormatters.currencyPrefix,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                strings.paidByLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in widget.members)
                    ChoiceChip(
                      label: Text(m.name),
                      selected: _paidById == m.memberId,
                      onSelected: (_) => setState(() => _paidById = m.memberId),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.splitAmongLabel,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.muted,
                          ),
                        ),
                        Text(
                          strings.villageExcludeHint,
                          style: TextStyle(fontSize: 11, color: tokens.muted),
                        ),
                      ],
                    ),
                  ),
                  if (perShare > 0) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${AppFormatters.formatInr(perShare)} / ${strings.t('व्यक्ति', 'each')}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  TextButton(
                    onPressed: () {
                      setState(() {
                        if (_splitIds.length == widget.members.length) {
                          _splitIds.clear();
                        } else {
                          _splitIds = widget.members
                              .map((m) => m.memberId)
                              .toSet();
                        }
                      });
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      _splitIds.length == widget.members.length
                          ? strings.clearAllLabel
                          : strings.selectAllLabel,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in widget.members)
                    FilterChip(
                      label: Text(m.name),
                      selected: _splitIds.contains(m.memberId),
                      onSelected: (checked) {
                        setState(() {
                          if (checked) {
                            _splitIds.add(m.memberId);
                          } else {
                            _splitIds.remove(m.memberId);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                strings.billPhotoOptional,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _processingPhoto
                          ? null
                          : () => _pickBillPhoto(ImageSource.camera),
                      icon: const Icon(LucideIcons.camera, size: 17),
                      label: Text(
                        strings.takePhoto,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _processingPhoto
                          ? null
                          : () => _pickBillPhoto(ImageSource.gallery),
                      icon: const Icon(LucideIcons.imagePlus, size: 17),
                      label: Text(
                        strings.fromGallery,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              if (_billPhotoPath.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PhotoViewerPage(
                              filePath: _billPhotoPath,
                              heroTag: _billPhotoPath,
                              title: _itemCtrl.text.trim(),
                              onDelete: () {
                                PhotoProofService.deletePhotoIfExists(
                                  _billPhotoPath,
                                );
                                setState(() => _billPhotoPath = '');
                              },
                            ),
                          ),
                        );
                      },
                      child: Hero(
                        tag: _billPhotoPath,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: File(_billPhotoPath).existsSync()
                              ? Image.file(
                                  File(_billPhotoPath),
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                )
                              : const SizedBox(width: 70, height: 70),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton.icon(
                      onPressed: () {
                        PhotoProofService.deletePhotoIfExists(_billPhotoPath);
                        setState(() => _billPhotoPath = '');
                      },
                      icon: Icon(
                        LucideIcons.trash2,
                        size: 16,
                        color: tokens.absent,
                      ),
                      label: Text(
                        strings.delete,
                        style: TextStyle(color: tokens.absent),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _processingPhoto ? null : _save,
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text(strings.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
