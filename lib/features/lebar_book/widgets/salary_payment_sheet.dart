import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/salary_payment.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class SalaryPaymentSheet extends StatefulWidget {
  const SalaryPaymentSheet({
    super.key,
    required this.initialMonth,
    this.existing,
  });

  final DateTime initialMonth;
  final SalaryPayment? existing;

  static Future<void> show(
    BuildContext context, {
    required DateTime month,
    SalaryPayment? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          SalaryPaymentSheet(initialMonth: month, existing: existing),
    );
  }

  @override
  State<SalaryPaymentSheet> createState() => _SalaryPaymentSheetState();
}

class _SalaryPaymentSheetState extends State<SalaryPaymentSheet> {
  late final TextEditingController _amountCtrl;
  late final TextEditingController _noteCtrl;
  late DateTime _month;
  late DateTime _paidOn;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _amountCtrl = TextEditingController(
      text: e == null ? '' : _plain(e.amount),
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    final monthDt = e != null && e.monthKey.length == 7
        ? DateTime(
            int.tryParse(e.monthKey.substring(0, 4)) ??
                widget.initialMonth.year,
            int.tryParse(e.monthKey.substring(5, 7)) ??
                widget.initialMonth.month,
            1,
          )
        : DateTime(widget.initialMonth.year, widget.initialMonth.month, 1);
    _month = monthDt;
    _paidOn =
        (e != null ? AppDateUtils.tryParseDayKey(e.dateKey) : null) ??
        AppDateUtils.dateOnly(DateTime.now());

    if (e == null) {
      // Pre-fill with the full pending amount of that month (if any).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final pending = _pendingForMonth(
          context.read<AttendanceController>(),
          context.read<SettingsController>(),
        );
        if (pending > 0 && _amountCtrl.text.isEmpty) {
          setState(() => _amountCtrl.text = _plain(pending));
        }
      });
    }
  }

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(2);

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  /// Pending amount for [_month], ignoring the entry currently being edited.
  double _pendingForMonth(
    AttendanceController attendance,
    SettingsController settings,
  ) {
    final ledger = attendance.ledgerForMonth(
      _month.year,
      _month.month,
      settings,
      workerId: widget.existing?.workerId,
    );
    var pending = ledger.closingBalance;
    final e = widget.existing;
    if (e != null && e.monthKey == AppDateUtils.monthKey(_month)) {
      pending += e.amount;
    }
    return (pending * 100).round() / 100.0;
  }

  Future<void> _save() async {
    final strings = context.read<SettingsController>().strings;
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (amount <= 0) {
      AppToast.show(context, strings.paymentAmountError, isError: true);
      return;
    }
    HapticFeedback.mediumImpact();
    await context.read<AttendanceController>().savePayment(
      existingId: widget.existing?.paymentId,
      year: _month.year,
      month: _month.month,
      paidOn: _paidOn,
      amount: amount,
      note: _noteCtrl.text,
    );
    if (!mounted) return;
    AppToast.show(context, strings.paymentSavedMsg);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final e = widget.existing;
    if (e == null) return;
    final strings = context.read<SettingsController>().strings;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.deletePaymentConfirm),
        content: Text(
          '${AppFormatters.formatInr(e.amount)} • '
          '${AppDateUtils.formatShortDate(_paidOn, hindi: strings.hindi)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<AttendanceController>().deletePayment(e.paymentId);
    if (!mounted) return;
    AppToast.show(context, strings.paymentDeletedMsg);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;
    final attendance = context.watch<AttendanceController>();
    final tokens = context.tokens;
    final contractor =
        (widget.existing?.workerId ?? attendance.activeWorkerId).isNotEmpty;
    final pending = _pendingForMonth(attendance, settings);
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
                  Icon(LucideIcons.wallet, color: tokens.present, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      strings.ledgerPaidLabel(contractor),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: tokens.present,
                      ),
                    ),
                  ),
                  if (widget.existing != null)
                    IconButton(
                      tooltip: strings.delete,
                      onPressed: _delete,
                      icon: Icon(LucideIcons.trash2, color: tokens.absent),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                strings.paymentForMonthLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1, 1),
                    ),
                    icon: const Icon(LucideIcons.chevronLeft, size: 18),
                  ),
                  Expanded(
                    child: Text(
                      AppDateUtils.formatMonthYear(
                        _month.year,
                        _month.month,
                        hindi: strings.hindi,
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1, 1),
                    ),
                    icon: const Icon(LucideIcons.chevronRight, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  avatar: const Icon(LucideIcons.calendar, size: 16),
                  label: Text(
                    '${strings.paymentDateLabel}: '
                    '${AppDateUtils.formatShortDate(_paidOn, hindi: strings.hindi)}',
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _paidOn,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null && mounted) {
                      setState(() => _paidOn = picked);
                    }
                  },
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: strings.paymentAmountLabel,
                  hintText: '5000',
                  prefixText: AppFormatters.currencyPrefix,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                runSpacing: 4,
                children: [
                  if (pending > 0)
                    ActionChip(
                      avatar: const Icon(LucideIcons.circleCheck, size: 16),
                      label: Text(
                        '${strings.ledgerSettleFullBtn} ${AppFormatters.formatInr(pending)}',
                      ),
                      onPressed: () =>
                          setState(() => _amountCtrl.text = _plain(pending)),
                    ),
                  for (final amt in const [1000.0, 2000.0, 5000.0])
                    ActionChip(
                      label: Text('+${AppFormatters.currencySymbol}${amt.round()}'),
                      onPressed: () {
                        final cur =
                            double.tryParse(_amountCtrl.text.trim()) ?? 0;
                        setState(() => _amountCtrl.text = _plain(cur + amt));
                      },
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _noteCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: strings.noteLabel,
                  hintText: strings.paymentNoteHint,
                  prefixIcon: const Icon(LucideIcons.notebookText, size: 18),
                ),
              ),
              const SizedBox(height: 16),
              ExpressSquish(
                haptic: true,
                onTap: _save,
                child: FilledButton.icon(
                  onPressed: _save,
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
