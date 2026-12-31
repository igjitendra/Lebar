import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/tools/data/budget_plan.dart';
import 'package:lebar_book/features/tools/data/budget_transaction.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/widgets/budget_category_meta.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class BudgetSetupSheet extends StatefulWidget {
  const BudgetSetupSheet({super.key, required this.config});

  final MonthlyBudgetConfig config;

  static Future<void> show(
    BuildContext context, {
    required MonthlyBudgetConfig config,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BudgetSetupSheet(config: config),
    );
  }

  @override
  State<BudgetSetupSheet> createState() => _BudgetSetupSheetState();
}

class _BudgetSetupSheetState extends State<BudgetSetupSheet> {
  static const _capCategories = [
    BudgetCategory.foodRation,
    BudgetCategory.rentRoom,
    BudgetCategory.transport,
    BudgetCategory.billsRecharge,
    BudgetCategory.familyHome,
    BudgetCategory.shopping,
  ];

  final _limitCtrl = TextEditingController();
  final _savingsCtrl = TextEditingController();
  final Map<BudgetCategory, TextEditingController> _catCtrls = {};
  late bool _syncSalary;
  late bool _syncRoom;
  late String _selfMemberId;

  static String _rawNum(double v) => v <= 0
      ? ''
      : ((v - v.roundToDouble()).abs() < 0.005
            ? v.round().toString()
            : v.toStringAsFixed(0));

  @override
  void initState() {
    super.initState();
    final c = widget.config;
    _limitCtrl.text = _rawNum(c.monthlyLimit);
    _savingsCtrl.text = _rawNum(c.savingsTarget);
    _syncSalary = c.syncSalaryIncome;
    _syncRoom = c.syncRoomExpense;
    _selfMemberId = c.selfMemberId;
    for (final cat in _capCategories) {
      _catCtrls[cat] = TextEditingController(
        text: _rawNum(c.categoryLimits[cat.name] ?? 0),
      );
    }
  }

  @override
  void dispose() {
    _limitCtrl.dispose();
    _savingsCtrl.dispose();
    for (final c in _catCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final limit = double.tryParse(_limitCtrl.text.trim()) ?? 0;
    final savings = double.tryParse(_savingsCtrl.text.trim()) ?? 0;
    final nextCatCaps = <String, double>{};
    for (final entry in _catCtrls.entries) {
      final v = double.tryParse(entry.value.text.trim()) ?? 0;
      if (v > 0) nextCatCaps[entry.key.name] = v;
    }

    await context.read<BudgetController>().saveConfig(
      widget.config.copyWith(
        monthlyLimit: limit < 0 ? 0 : limit,
        savingsTarget: savings < 0 ? 0 : savings,
        syncSalaryIncome: _syncSalary,
        syncRoomExpense: _syncRoom,
        selfMemberId: _selfMemberId,
        categoryLimits: nextCatCaps,
      ),
    );
    if (mounted) {
      HapticFeedback.mediumImpact();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final roomCtrl = context.watch<RoomController>();
    final tokens = context.tokens;
    final scheme = context.colors;
    final activeRoom = roomCtrl.activeRoom;
    final members = activeRoom == null
        ? const <RoomMember>[]
        : roomCtrl.membersForRoom(activeRoom.roomId, activeOnly: true);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, 4, 18, bottomInset + 18),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.slidersHorizontal, size: 19, color: scheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    strings.budgetSetupTitle,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _limitCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: strings.budgetLimitLabel,
                        prefixIcon: const Icon(LucideIcons.shield, size: 17),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _savingsCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: strings.budgetSavingsTargetLabel,
                        prefixIcon: const Icon(LucideIcons.piggyBank, size: 17),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in const [5000, 8000, 10000, 15000])
                    ActionChip(
                      label: Text('${AppFormatters.currencySymbol}$preset'),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        _limitCtrl.text = '$preset';
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                secondary: Icon(
                  LucideIcons.wallet,
                  size: 18,
                  color: tokens.present,
                ),
                title: Text(
                  strings.budgetSyncSalaryLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                value: _syncSalary,
                onChanged: (v) => setState(() => _syncSalary = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                secondary: Icon(
                  LucideIcons.house,
                  size: 18,
                  color: tokens.proof,
                ),
                title: Text(
                  strings.budgetSyncRoomLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                value: _syncRoom,
                onChanged: (v) => setState(() => _syncRoom = v),
              ),
              if (_syncRoom && members.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  strings.budgetWhoAmILabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: tokens.muted,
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
                        selected: _selfMemberId == m.memberId,
                        onSelected: (_) => setState(
                          () => _selfMemberId = _selfMemberId == m.memberId
                              ? ''
                              : m.memberId,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Text(
                strings.budgetCategoryCapLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final halfW = (constraints.maxWidth - 8) / 2;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final cat in _capCategories)
                        SizedBox(
                          width: halfW,
                          child: TextField(
                            controller: _catCtrls[cat],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: strings.budgetCatLabel(cat),
                              prefixIcon: Icon(
                                BudgetCategoryMeta.icon(cat),
                                size: 16,
                                color: BudgetCategoryMeta.color(
                                  cat,
                                  scheme,
                                  tokens,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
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
