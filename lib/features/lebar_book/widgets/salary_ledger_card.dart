import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_ledger.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/widgets/salary_payment_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// "पगार का हिसाब" — previous pending + this month − received = still pending.
class SalaryLedgerCard extends StatelessWidget {
  const SalaryLedgerCard({
    super.key,
    required this.ledger,
    required this.strings,
    required this.contractor,
  });

  final SalaryLedgerMonth ledger;
  final AppStrings strings;
  final bool contractor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = context.colors;
    final month = DateTime(ledger.year, ledger.month, 1);
    final closing = ledger.closingBalance;
    final settled = ledger.isSettled && ledger.payments.isNotEmpty;
    final closingColor = settled
        ? tokens.present
        : (closing > 0 ? tokens.absent : tokens.holiday);
    final closingLabel = settled
        ? strings.ledgerSettledLabel
        : (closing >= 0
              ? strings.ledgerClosingLabel
              : strings.ledgerClosingExtraLabel);

    return ExpressCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(LucideIcons.wallet, size: 18, color: scheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  strings.salaryLedgerTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: () => SalaryPaymentSheet.show(context, month: month),
                child: Text(
                  strings.addPaymentBtn(contractor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (ledger.openingBalance.abs() >= 0.5)
            _LedgerRow(
              label: ledger.openingBalance > 0
                  ? strings.ledgerOpeningLabel
                  : strings.ledgerOpeningExtraLabel,
              value: AppFormatters.formatInr(ledger.openingBalance.abs()),
              color: tokens.muted,
            ),
          _LedgerRow(
            label: strings.ledgerMonthNetLabel,
            value: AppFormatters.formatInr(ledger.monthNetPayable),
            color: tokens.muted,
          ),
          _LedgerRow(
            label: strings.ledgerPaidLabel(contractor),
            value: '− ${AppFormatters.formatInr(ledger.monthPaid)}',
            color: tokens.present,
          ),
          const Divider(height: 14),
          _LedgerRow(
            label: closingLabel,
            value: settled ? '' : AppFormatters.formatInr(closing.abs()),
            color: closingColor,
            bold: true,
          ),
          if (ledger.payments.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (final p in ledger.payments)
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () =>
                    SalaryPaymentSheet.show(context, month: month, existing: p),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.circleCheck,
                        size: 16,
                        color: tokens.present,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          [
                            AppDateUtils.formatShortDate(
                              AppDateUtils.tryParseDayKey(p.dateKey) ?? month,
                              hindi: strings.hindi,
                            ),
                            if (p.note.isNotEmpty) p.note,
                          ].join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Text(
                        AppFormatters.formatInr(p.amount),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(LucideIcons.pencil, size: 14, color: tokens.muted),
                    ],
                  ),
                ),
              ),
          ] else ...[
            const SizedBox(height: 6),
            Text(
              strings.ledgerStartHint,
              style: TextStyle(fontSize: 11.5, color: tokens.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.label,
    required this.value,
    required this.color,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              style: TextStyle(
                fontSize: bold ? 14.5 : 13,
                fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
                color: bold ? color : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 16 : 13.5,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
