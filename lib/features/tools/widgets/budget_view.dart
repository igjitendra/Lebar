import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_palette.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/tools/data/budget_plan.dart';
import 'package:lebar_book/features/tools/data/budget_transaction.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/widgets/add_budget_tx_sheet.dart';
import 'package:lebar_book/features/tools/widgets/budget_category_meta.dart';
import 'package:lebar_book/features/tools/widgets/budget_setup_sheet.dart';
import 'package:lebar_book/features/tools/widgets/budget_share_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

enum _TxFilter { all, expense, income }

class BudgetView extends StatefulWidget {
  const BudgetView({super.key});

  @override
  State<BudgetView> createState() => _BudgetViewState();
}

class _BudgetViewState extends State<BudgetView> {
  _TxFilter _txFilter = _TxFilter.all;
  BudgetCategory? _catFilter;

  Future<void> _openAddBillDialog() async {
    final strings = context.read<SettingsController>().strings;
    final budgetCtrl = context.read<BudgetController>();
    final titleCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final dayCtrl = TextEditingController(text: '5');
    var cat = BudgetCategory.billsRecharge;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(strings.budgetAddBillBtn),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: strings.budgetBillTitleHint,
                    prefixIcon: const Icon(LucideIcons.receipt, size: 17),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: amtCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: strings.amountLabel,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: dayCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: strings.budgetDueDayLabel,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final c in const [
                      BudgetCategory.rentRoom,
                      BudgetCategory.billsRecharge,
                      BudgetCategory.familyHome,
                      BudgetCategory.other,
                    ])
                      ChoiceChip(
                        label: Text(strings.budgetCatLabel(c)),
                        selected: cat == c,
                        onSelected: (_) => setModalState(() => cat = c),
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
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (titleCtrl.text.trim().isEmpty || amt <= 0) return;
                Navigator.of(ctx).pop(true);
              },
              child: Text(strings.save),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      await budgetCtrl.saveBill(
        title: titleCtrl.text.trim(),
        amount: double.tryParse(amtCtrl.text.trim()) ?? 0,
        category: cat,
        dueDay: int.tryParse(dayCtrl.text.trim()) ?? 5,
      );
    }
    titleCtrl.dispose();
    amtCtrl.dispose();
    dayCtrl.dispose();
  }

  Future<void> _openAddGoalDialog() async {
    final strings = context.read<SettingsController>().strings;
    final budgetCtrl = context.read<BudgetController>();
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final savedCtrl = TextEditingController();
    var accentVal = AppPalette.accentOptions.first.toARGB32();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(strings.budgetAddGoalBtn),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    hintText: strings.budgetGoalTitleHint,
                    prefixIcon: const Icon(LucideIcons.piggyBank, size: 17),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: targetCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: strings.budgetTargetLabel,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: savedCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: strings.budgetSavedSoFarLabel,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final c in AppPalette.accentOptions)
                      GestureDetector(
                        onTap: () =>
                            setModalState(() => accentVal = c.toARGB32()),
                        child: Container(
                          width: 26,
                          height: 26,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: accentVal == c.toARGB32()
                                  ? Theme.of(ctx).colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2.2,
                            ),
                          ),
                        ),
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
                final target = double.tryParse(targetCtrl.text.trim()) ?? 0;
                if (titleCtrl.text.trim().isEmpty || target <= 0) return;
                Navigator.of(ctx).pop(true);
              },
              child: Text(strings.save),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      await budgetCtrl.saveGoal(
        title: titleCtrl.text.trim(),
        targetAmount: double.tryParse(targetCtrl.text.trim()) ?? 0,
        initialSaved: double.tryParse(savedCtrl.text.trim()) ?? 0,
        colorValue: accentVal,
      );
    }
    titleCtrl.dispose();
    targetCtrl.dispose();
    savedCtrl.dispose();
  }

  Future<void> _openGoalDepositDialog(SavingsGoal goal) async {
    final strings = context.read<SettingsController>().strings;
    final budgetCtrl = context.read<BudgetController>();
    final amtCtrl = TextEditingController(text: '500');
    var trackAsExpense = true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(goal.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amtCtrl,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: strings.amountLabel,
                  prefixIcon: const Icon(LucideIcons.indianRupee, size: 17),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  strings.budgetSpentLabel,
                  style: const TextStyle(fontSize: 13),
                ),
                value: trackAsExpense,
                onChanged: (v) => setModalState(() => trackAsExpense = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () {
                final v = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (v <= 0) return;
                Navigator.of(ctx).pop(true);
              },
              child: Text(strings.save),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final v = double.tryParse(amtCtrl.text.trim()) ?? 0;
      await budgetCtrl.depositToGoal(
        goal,
        v,
        recordAsExpense: trackAsExpense,
      );
    }
    amtCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final room = context.watch<RoomController>();
    final budgetCtrl = context.watch<BudgetController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final scheme = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final snap = budgetCtrl.buildSnapshot(
      attendance: attendance,
      room: room,
      settings: settings,
    );
    final monthLabel = AppDateUtils.formatMonthYear(
      snap.year,
      snap.month,
      hindi: strings.hindi,
    );

    final statusColor = snap.isOverBudget
        ? tokens.absent
        : (snap.isNearBudget ? tokens.halfDay : tokens.present);
    final statusTag = snap.isOverBudget
        ? strings.budgetOverTag
        : (snap.isNearBudget ? strings.budgetWarnTag : strings.budgetSafeTag);

    final filteredTx = snap.monthTransactions.where((tx) {
      if (_txFilter == _TxFilter.expense && tx.type != BudgetTxType.expense) {
        return false;
      }
      if (_txFilter == _TxFilter.income && tx.type != BudgetTxType.income) {
        return false;
      }
      if (_catFilter != null && tx.category != _catFilter) return false;
      return true;
    }).toList();

    final heroSurface = Color.alphaBlend(
      statusColor.withValues(alpha: dark ? 0.14 : 0.08),
      scheme.surfaceContainer,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Month Switcher + Setup / Share Actions
        Row(
          children: [
            ExpressCard(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              radius: 14,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      budgetCtrl.shiftMonth(-1);
                    },
                    icon: const Icon(LucideIcons.chevronLeft, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                  Text(
                    monthLabel,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      budgetCtrl.shiftMonth(1);
                    },
                    icon: const Icon(LucideIcons.chevronRight, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            const Spacer(),
            ExpressSquish(
              haptic: true,
              scale: 0.92,
              onTap: () => BudgetShareCardDialog.show(
                context,
                ctrl: budgetCtrl,
                snapshot: snap,
                strings: strings,
              ),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tokens.cardBorder),
                ),
                child: Icon(LucideIcons.share2, size: 17, color: scheme.primary),
              ),
            ),
            const SizedBox(width: 8),
            ExpressSquish(
              haptic: true,
              scale: 0.92,
              onTap: () => BudgetSetupSheet.show(context, config: snap.config),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  LucideIcons.slidersHorizontal,
                  size: 17,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Hero Budget Card
        Entrance(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: heroSurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: statusColor.withValues(alpha: dark ? 0.34 : 0.26),
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    _BudgetGaugeRing(
                      percent: snap.spentPercent,
                      color: statusColor,
                      trackColor: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.7,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              statusTag,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: statusColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            snap.effectiveLimit > 0
                                ? strings.budgetRemainingLabel
                                : strings.budgetSpentLabel,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.muted,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: AnimatedNumberText(
                              value: snap.effectiveLimit > 0
                                  ? snap.remainingBudget
                                  : snap.totalSpent,
                              formatter: (v) => AppFormatters.formatInr(v),
                              style: TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.w900,
                                color: snap.effectiveLimit > 0
                                    ? statusColor
                                    : scheme.onSurface,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          Text(
                            snap.effectiveLimit > 0
                                ? '${AppFormatters.formatInr(snap.totalSpent)} / ${AppFormatters.formatInr(snap.effectiveLimit)}'
                                : AppFormatters.formatInr(snap.totalSpent),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: tokens.muted,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                MiniStatRow(
                  children: [
                    MiniStatTile(
                      icon: LucideIcons.arrowDownLeft,
                      value: AppFormatters.formatInr(
                        snap.totalIncome,
                        decimalIfNeeded: false,
                      ),
                      label: strings.budgetIncomeLabel,
                      tint: tokens.present,
                    ),
                    MiniStatTile(
                      icon: LucideIcons.calendarClock,
                      value: AppFormatters.formatInr(
                        snap.dailySafeSpend,
                        decimalIfNeeded: false,
                      ),
                      label: strings.budgetDailySafeLabel,
                      tint: scheme.primary,
                    ),
                    MiniStatTile(
                      icon: LucideIcons.piggyBank,
                      value: AppFormatters.formatInr(
                        snap.netBalance,
                        decimalIfNeeded: false,
                      ),
                      label: strings.budgetCashSavedLabel,
                      tint: snap.netBalance >= 0 ? tokens.present : tokens.absent,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => AddBudgetTxSheet.show(
                          context,
                          initialType: BudgetTxType.expense,
                          defaultMonth: budgetCtrl.selectedMonth,
                        ),
                        icon: const Icon(LucideIcons.minusCircle, size: 16),
                        label: Text(strings.budgetAddExpenseBtn),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => AddBudgetTxSheet.show(
                          context,
                          initialType: BudgetTxType.income,
                          defaultMonth: budgetCtrl.selectedMonth,
                        ),
                        icon: Icon(
                          LucideIcons.plusCircle,
                          size: 16,
                          color: tokens.present,
                        ),
                        label: Text(strings.budgetAddIncomeBtn),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Spend Breakdown Donut & Category Caps
        if (snap.categoryBreakdowns.isNotEmpty) ...[
          Entrance(
            index: 1,
            child: ExpressCard(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.pieChart,
                        size: 17,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          strings.budgetBreakdownTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (snap.syncedWorkIncome > 0 || snap.syncedRoomShare > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.proof.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.refreshCw,
                                size: 11,
                                color: tokens.proof,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                strings.budgetAutoTag,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: tokens.proof,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (snap.totalSpent > 0) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SizedBox(
                          width: 112,
                          height: 112,
                          child: PieChart(
                            PieChartData(
                              centerSpaceRadius: 30,
                              sectionsSpace: 2,
                              sections: [
                                for (final b in snap.categoryBreakdowns)
                                  if (b.spent > 0)
                                    PieChartSectionData(
                                      value: b.spent,
                                      radius: 20,
                                      showTitle: false,
                                      color: BudgetCategoryMeta.color(
                                        b.category,
                                        scheme,
                                        tokens,
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            children: [
                              for (final b in snap.categoryBreakdowns.take(4))
                                if (b.spent > 0)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 9,
                                          height: 9,
                                          decoration: BoxDecoration(
                                            color: BudgetCategoryMeta.color(
                                              b.category,
                                              scheme,
                                              tokens,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            strings.budgetCatLabel(b.category),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${((b.spent / math.max(1, snap.totalSpent)) * 100).round()}%',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w800,
                                            color: tokens.muted,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  for (final b in snap.categoryBreakdowns)
                    _CategoryCapRow(
                      breakdown: b,
                      totalSpent: snap.totalSpent,
                      strings: strings,
                      selected: _catFilter == b.category,
                      onTap: () => setState(() {
                        _catFilter = _catFilter == b.category
                            ? null
                            : b.category;
                      }),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Fixed Bills Section
        Entrance(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.calendarClock, size: 17, color: scheme.primary),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      strings.budgetFixedBillsTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (snap.totalBillsCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Text(
                        '${snap.paidBillsCount}/${snap.totalBillsCount}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: tokens.muted,
                        ),
                      ),
                    ),
                  TextButton.icon(
                    onPressed: _openAddBillDialog,
                    icon: const Icon(LucideIcons.plus, size: 15),
                    label: Text(strings.budgetAddBillBtn.replaceFirst('+ ', '')),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (budgetCtrl.bills.isEmpty)
                ExpressCard(
                  onTap: _openAddBillDialog,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.receipt,
                        size: 20,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.budgetEmptyBills,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: tokens.muted,
                          ),
                        ),
                      ),
                      const Icon(LucideIcons.plus, size: 18),
                    ],
                  ),
                )
              else
                ExpressGroup(
                  children: [
                    for (final bill in budgetCtrl.bills)
                      _BillRow(
                        bill: bill,
                        monthKey: snap.monthKey,
                        strings: strings,
                        onTogglePaid: () {
                          HapticFeedback.mediumImpact();
                          budgetCtrl.toggleBillPaid(
                            bill,
                            year: snap.year,
                            month: snap.month,
                          );
                        },
                        onDelete: () => budgetCtrl.deleteBill(bill.billId),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Savings Goals (Gullak)
        Entrance(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.piggyBank, size: 17, color: tokens.present),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      strings.budgetGoalsTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _openAddGoalDialog,
                    icon: const Icon(LucideIcons.plus, size: 15),
                    label: Text(strings.budgetAddGoalBtn.replaceFirst('+ ', '')),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (budgetCtrl.goals.isEmpty)
                ExpressCard(
                  onTap: _openAddGoalDialog,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.target,
                        size: 20,
                        color: tokens.present,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.budgetEmptyGoals,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: tokens.muted,
                          ),
                        ),
                      ),
                      const Icon(LucideIcons.plus, size: 18),
                    ],
                  ),
                )
              else
                for (final goal in budgetCtrl.goals) ...[
                  _GoalCard(
                    goal: goal,
                    onQuickDeposit: () {
                      HapticFeedback.mediumImpact();
                      budgetCtrl.depositToGoal(
                        goal,
                        500,
                        recordAsExpense: true,
                      );
                    },
                    onCustomDeposit: () => _openGoalDepositDialog(goal),
                    onDelete: () => budgetCtrl.deleteGoal(goal.goalId),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Transactions List
        Row(
          children: [
            Icon(LucideIcons.listOrdered, size: 17, color: scheme.primary),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                strings.budgetRecentTxTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (_catFilter != null)
              InputChip(
                label: Text(strings.budgetCatLabel(_catFilter!)),
                onDeleted: () => setState(() => _catFilter = null),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: Text(strings.filterAll),
                selected: _txFilter == _TxFilter.all,
                onSelected: (_) => setState(() => _txFilter = _TxFilter.all),
              ),
              const SizedBox(width: 6),
              FilterChip(
                label: Text(strings.budgetFilterExp),
                selected: _txFilter == _TxFilter.expense,
                onSelected: (_) =>
                    setState(() => _txFilter = _TxFilter.expense),
              ),
              const SizedBox(width: 6),
              FilterChip(
                label: Text(strings.budgetFilterInc),
                selected: _txFilter == _TxFilter.income,
                onSelected: (_) => setState(() => _txFilter = _TxFilter.income),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (filteredTx.isEmpty)
          ExpressCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Column(
              children: [
                Icon(
                  LucideIcons.walletCards,
                  size: 28,
                  color: scheme.primary.withValues(alpha: 0.7),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.budgetEmptyTx,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: tokens.muted),
                ),
              ],
            ),
          )
        else
          ExpressGroup(
            children: [
              for (final tx in filteredTx)
                _TxRow(
                  tx: tx,
                  strings: strings,
                  onTap: () => AddBudgetTxSheet.show(context, existing: tx),
                  onDelete: () => budgetCtrl.deleteTransaction(tx.txId),
                ),
            ],
          ),
      ],
    );
  }
}

class _BudgetGaugeRing extends StatelessWidget {
  const _BudgetGaugeRing({
    required this.percent,
    required this.color,
    required this.trackColor,
  });

  final double percent;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final pct = percent.round();
    return SizedBox(
      width: 78,
      height: 78,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: (percent / 100.0).clamp(0.0, 1.0)),
            duration: Express.slow,
            curve: Express.settle,
            builder: (_, val, __) => CustomPaint(
              size: const Size(78, 78),
              painter: _RingPainter(
                progress: val,
                color: color,
                trackColor: trackColor,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                '$pct%',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final bgPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, bgPaint);

    if (progress > 0) {
      final fgPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        math.pi * 2 * progress.clamp(0.0, 1.0),
        false,
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}

class _CategoryCapRow extends StatelessWidget {
  const _CategoryCapRow({
    required this.breakdown,
    required this.totalSpent,
    required this.strings,
    required this.selected,
    required this.onTap,
  });

  final BudgetCategoryBreakdown breakdown;
  final double totalSpent;
  final AppStrings strings;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = context.colors;
    final tint = BudgetCategoryMeta.color(breakdown.category, scheme, tokens);
    final barValue = breakdown.limit > 0
        ? breakdown.usageRatio.clamp(0.0, 1.0)
        : (totalSpent > 0
              ? (breakdown.spent / totalSpent).clamp(0.0, 1.0)
              : 0.0);
    final barColor = breakdown.isOverLimit ? tokens.absent : tint;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 7),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? tint.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: selected ? Border.all(color: tint.withValues(alpha: 0.35)) : null,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  BudgetCategoryMeta.icon(breakdown.category),
                  size: 15,
                  color: tint,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          strings.budgetCatLabel(breakdown.category),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (breakdown.syncedPart > 0) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.proof.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            'Room',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: tokens.proof,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Text(
                  breakdown.limit > 0
                      ? '${AppFormatters.formatInr(breakdown.spent, decimalIfNeeded: false)} / ${AppFormatters.formatInr(breakdown.limit, decimalIfNeeded: false)}'
                      : AppFormatters.formatInr(
                          breakdown.spent,
                          decimalIfNeeded: false,
                        ),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: breakdown.isOverLimit ? tokens.absent : null,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: barValue,
                minHeight: 5,
                backgroundColor: scheme.surfaceContainerHighest,
                color: barColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.bill,
    required this.monthKey,
    required this.strings,
    required this.onTogglePaid,
    required this.onDelete,
  });

  final FixedBillItem bill;
  final String monthKey;
  final AppStrings strings;
  final VoidCallback onTogglePaid;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = context.colors;
    final paid = bill.isPaidForMonth(monthKey);
    final tint = paid ? tokens.present : tokens.halfDay;

    return ExpressCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              '${bill.dueDay}',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                color: tint,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bill.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  AppFormatters.formatInr(bill.amount, decimalIfNeeded: false),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          FilledButton.tonal(
            onPressed: onTogglePaid,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              backgroundColor: tint.withValues(alpha: 0.16),
              foregroundColor: tint,
            ),
            child: Text(
              paid ? strings.budgetPaidTag : strings.budgetDueTag,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(LucideIcons.trash2, size: 15, color: tokens.muted),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.onQuickDeposit,
    required this.onCustomDeposit,
    required this.onDelete,
  });

  final SavingsGoal goal;
  final VoidCallback onQuickDeposit;
  final VoidCallback onCustomDeposit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = context.colors;
    final color = Color(goal.colorValue);
    final pct = (goal.progress * 100).round();

    return ExpressCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(LucideIcons.piggyBank, size: 17, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${AppFormatters.formatInr(goal.savedAmount, decimalIfNeeded: false)} / ${AppFormatters.formatInr(goal.targetAmount, decimalIfNeeded: false)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tokens.muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$pct%',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              IconButton(
                onPressed: onDelete,
                icon: Icon(LucideIcons.trash2, size: 15, color: tokens.muted),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 6,
              backgroundColor: scheme.surfaceContainerHighest,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ActionChip(
                avatar: Icon(LucideIcons.plus, size: 13, color: color),
                label: Text('${AppFormatters.currencySymbol}500'),
                visualDensity: VisualDensity.compact,
                onPressed: onQuickDeposit,
              ),
              const SizedBox(width: 6),
              ActionChip(
                avatar: Icon(LucideIcons.indianRupee, size: 13, color: color),
                label: const Text('+'),
                visualDensity: VisualDensity.compact,
                onPressed: onCustomDeposit,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TxRow extends StatelessWidget {
  const _TxRow({
    required this.tx,
    required this.strings,
    required this.onTap,
    required this.onDelete,
  });

  final BudgetTransaction tx;
  final AppStrings strings;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = context.colors;
    final isIncome = tx.type == BudgetTxType.income;
    final catColor = BudgetCategoryMeta.color(tx.category, scheme, tokens);
    final dt = AppDateUtils.parseDayKey(tx.dateKey);

    return ExpressCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              BudgetCategoryMeta.icon(tx.category),
              size: 17,
              color: catColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${strings.budgetCatLabel(tx.category)} • ${AppDateUtils.formatShortDate(dt, hindi: strings.hindi)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: tokens.muted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isIncome ? '+' : '−'}${AppFormatters.formatInr(tx.amount, decimalIfNeeded: false)}',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: isIncome ? tokens.present : scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: Icon(LucideIcons.trash2, size: 15, color: tokens.muted),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
