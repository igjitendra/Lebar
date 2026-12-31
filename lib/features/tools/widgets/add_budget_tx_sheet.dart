import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/tools/data/budget_transaction.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/widgets/budget_category_meta.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class AddBudgetTxSheet extends StatefulWidget {
  const AddBudgetTxSheet({
    super.key,
    required this.initialType,
    this.existing,
    this.defaultMonth,
  });

  final BudgetTxType initialType;
  final BudgetTransaction? existing;
  final DateTime? defaultMonth;

  static Future<void> show(
    BuildContext context, {
    BudgetTxType initialType = BudgetTxType.expense,
    BudgetTransaction? existing,
    DateTime? defaultMonth,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddBudgetTxSheet(
        initialType: existing?.type ?? initialType,
        existing: existing,
        defaultMonth: defaultMonth,
      ),
    );
  }

  @override
  State<AddBudgetTxSheet> createState() => _AddBudgetTxSheetState();
}

class _AddBudgetTxSheetState extends State<AddBudgetTxSheet> {
  late BudgetTxType _type;
  late BudgetCategory _category;
  late DateTime _date;
  final _amtCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  bool _saving = false;

  static const _quickAmounts = [50, 100, 200, 500, 1000];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? widget.initialType;
    _category =
        e?.category ??
        (_type == BudgetTxType.income
            ? BudgetCategory.extraIncome
            : BudgetCategory.foodRation);
    final now = DateTime.now();
    final defM = widget.defaultMonth;
    if (e != null) {
      _date = AppDateUtils.parseDayKey(e.dateKey);
      _amtCtrl.text = (e.amount - e.amount.roundToDouble()).abs() < 0.005
          ? e.amount.round().toString()
          : e.amount.toStringAsFixed(2);
      _titleCtrl.text = e.title;
    } else if (defM != null &&
        (defM.year != now.year || defM.month != now.month)) {
      _date = DateTime(defM.year, defM.month, 1);
    } else {
      _date = now;
    }
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    final strings = context.read<SettingsController>().strings;
    final budgetCtrl = context.read<BudgetController>();
    final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0;
    if (amt <= 0) {
      AppToast.show(context, strings.enterValidAmount, isError: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final cleanTitle = _titleCtrl.text.trim().isNotEmpty
          ? _titleCtrl.text.trim()
          : strings.budgetCatLabel(_category);
      await budgetCtrl.saveTransaction(
        txId: widget.existing?.txId,
        type: _type,
        category: _category,
        title: cleanTitle,
        amount: amt,
        date: _date,
      );
      if (mounted) {
        HapticFeedback.mediumImpact();
        AppReviewService.triggerFromContext(context);
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    await context.read<BudgetController>().deleteTransaction(existing.txId);
    if (mounted) {
      HapticFeedback.lightImpact();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final tokens = context.tokens;
    final scheme = context.colors;
    final cats = BudgetCategory.forType(_type);
    if (!cats.contains(_category)) {
      _category = cats.first;
    }

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final accent = _type == BudgetTxType.income
        ? tokens.present
        : scheme.primary;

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
                  Expanded(
                    child: SegmentedButton<BudgetTxType>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: BudgetTxType.expense,
                          icon: const Icon(LucideIcons.arrowUpRight, size: 16),
                          label: Text(strings.budgetFilterExp),
                        ),
                        ButtonSegment(
                          value: BudgetTxType.income,
                          icon: const Icon(
                            LucideIcons.arrowDownLeft,
                            size: 16,
                          ),
                          label: Text(strings.budgetFilterInc),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _type = v.first;
                          _category = BudgetCategory.forType(_type).first;
                        });
                      },
                    ),
                  ),
                  if (widget.existing != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _delete,
                      icon: Icon(
                        LucideIcons.trash2,
                        size: 20,
                        color: tokens.absent,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _amtCtrl,
                autofocus: widget.existing == null,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: accent,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: Icon(
                    LucideIcons.indianRupee,
                    size: 20,
                    color: accent,
                  ),
                  hintText: '0',
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final amt in _quickAmounts)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text('+${AppFormatters.currencySymbol}$amt'),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            final curr =
                                double.tryParse(_amtCtrl.text.trim()) ?? 0;
                            final next = curr + amt;
                            _amtCtrl.text =
                                (next - next.roundToDouble()).abs() < 0.005
                                ? next.round().toString()
                                : next.toStringAsFixed(2);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final cat in cats)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          avatar: Icon(
                            BudgetCategoryMeta.icon(cat),
                            size: 14,
                            color: _category == cat
                                ? scheme.onPrimary
                                : BudgetCategoryMeta.color(cat, scheme, tokens),
                          ),
                          label: Text(strings.budgetCatLabel(cat)),
                          selected: _category == cat,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _category = cat);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: strings.budgetTxTitleHint,
                        prefixIcon: const Icon(LucideIcons.pencilLine, size: 17),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(LucideIcons.calendar, size: 15),
                    label: Text(
                      AppDateUtils.formatShortDate(
                        _date,
                        hindi: strings.hindi,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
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
