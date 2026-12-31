import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/tools/data/udhaar_entry.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class AddUdhaarSheet extends StatefulWidget {
  const AddUdhaarSheet({
    super.key,
    this.initialType = UdhaarType.given,
    this.initialName = '',
    this.initialPhone = '',
    this.existing,
  });

  final UdhaarType initialType;
  final String initialName;
  final String initialPhone;
  final UdhaarEntry? existing;

  static Future<void> show(
    BuildContext context, {
    UdhaarType initialType = UdhaarType.given,
    String initialName = '',
    String initialPhone = '',
    UdhaarEntry? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddUdhaarSheet(
        initialType: initialType,
        initialName: initialName,
        initialPhone: initialPhone,
        existing: existing,
      ),
    );
  }

  @override
  State<AddUdhaarSheet> createState() => _AddUdhaarSheetState();
}

class _AddUdhaarSheetState extends State<AddUdhaarSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;
  late UdhaarType _type;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(
      text: e?.personName ?? widget.initialName,
    );
    _phoneCtrl = TextEditingController(
      text: e?.personPhone ?? widget.initialPhone,
    );
    _amountCtrl = TextEditingController(
      text: e != null
          ? (e.amount == e.amount.roundToDouble()
                ? e.amount.round().toString()
                : e.amount.toStringAsFixed(2))
          : '',
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _type = e?.type ?? widget.initialType;
    _date = e != null
        ? AppDateUtils.parseDayKey(e.dateKey)
        : AppDateUtils.dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _addQuickAmount(double delta) {
    final current = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final next = current + delta;
    _amountCtrl.text = next.round().toString();
    setState(() {});
  }

  Future<void> _save() async {
    final strings = context.read<SettingsController>().strings;
    final name = _nameCtrl.text.trim();
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (name.isEmpty) {
      AppToast.show(context, strings.personNameHint, isError: true);
      return;
    }
    if (amount <= 0) {
      AppToast.show(context, strings.udhaarAmountLabel, isError: true);
      return;
    }

    HapticFeedback.mediumImpact();
    await context.read<UdhaarController>().saveEntry(
      existingId: widget.existing?.entryId,
      personName: name,
      personPhone: _phoneCtrl.text.trim(),
      amount: amount,
      type: _type,
      date: _date,
      note: _noteCtrl.text.trim(),
    );
    if (!mounted) return;
    AppToast.show(context, strings.entrySavedMsg);
    AppReviewService.triggerFromContext(context);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final tokens = context.tokens;
    final scheme = context.colors;
    final udhaarCtrl = context.watch<UdhaarController>();
    final roomCtrl = context.watch<RoomController>();
    final attendanceCtrl = context.watch<AttendanceController>();

    final contacts = <String, ({String name, String phone})>{};
    for (final p in udhaarCtrl.computeOverview().people) {
      contacts[p.personKey] = (name: p.displayName, phone: p.phone);
    }
    for (final w in attendanceCtrl.workers) {
      final k = UdhaarController.normalizeName(w.name);
      if (k.isNotEmpty && !contacts.containsKey(k)) {
        contacts[k] = (name: w.name, phone: w.phone);
      }
    }
    final activeRoom = roomCtrl.activeRoom;
    if (activeRoom != null) {
      for (final m in roomCtrl.membersForRoom(activeRoom.roomId)) {
        final k = UdhaarController.normalizeName(m.name);
        if (k.isNotEmpty && !contacts.containsKey(k)) {
          contacts[k] = (name: m.name, phone: m.phone);
        }
      }
    }

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final tint = _type == UdhaarType.given ? tokens.present : tokens.absent;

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
                      _type == UdhaarType.given
                          ? strings.udhaarGivenBtn
                          : strings.udhaarReceivedBtn,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: tint,
                      ),
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(LucideIcons.calendar, size: 16),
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
                      if (picked != null && mounted) {
                        setState(() => _date = picked);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SegmentedButton<UdhaarType>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: UdhaarType.given,
                    icon: const Icon(LucideIcons.arrowUpRight, size: 16),
                    label: Text(
                      strings.udhaarGivenTag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: UdhaarType.received,
                    icon: const Icon(LucideIcons.arrowDownLeft, size: 16),
                    label: Text(
                      strings.udhaarReceivedTag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (v) => setState(() => _type = v.first),
              ),
              if (contacts.isNotEmpty && widget.existing == null) ...[
                const SizedBox(height: 12),
                Text(
                  strings.quickPeopleLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.muted,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final c in contacts.values.take(8))
                      ChoiceChip(
                        label: Text(c.name),
                        selected:
                            UdhaarController.normalizeName(_nameCtrl.text) ==
                            UdhaarController.normalizeName(c.name),
                        onSelected: (_) {
                          setState(() {
                            _nameCtrl.text = c.name;
                            if (c.phone.isNotEmpty) {
                              _phoneCtrl.text = c.phone;
                            }
                          });
                        },
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: strings.personNameLabel,
                  hintText: strings.personNameHint,
                  prefixIcon: const Icon(LucideIcons.userRound, size: 18),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      autofocus:
                          widget.initialName.isNotEmpty &&
                          widget.existing == null,
                      decoration: InputDecoration(
                        labelText: strings.udhaarAmountLabel,
                        hintText: '500',
                        prefixText: AppFormatters.currencyPrefix,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: strings.memberPhoneHint,
                        prefixIcon: const Icon(LucideIcons.phone, size: 17),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                children: [
                  for (final amt in const [100.0, 200.0, 500.0, 1000.0, 2000.0])
                    ActionChip(
                      label: Text('+${AppFormatters.currencySymbol}${amt.round()}'),
                      onPressed: () => _addQuickAmount(amt),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _noteCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: strings.noteLabel,
                  hintText: strings.udhaarNoteHint,
                  prefixIcon: const Icon(LucideIcons.notebookText, size: 18),
                ),
              ),
              const SizedBox(height: 16),
              ExpressSquish(
                haptic: true,
                onTap: _save,
                child: FilledButton.icon(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: tint == tokens.present
                        ? scheme.primary
                        : tint,
                  ),
                  icon: const Icon(LucideIcons.check, size: 18),
                  label: Text(
                    strings.save,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
