import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class LebarSummaryCard extends StatelessWidget {
  const LebarSummaryCard({
    super.key,
    required this.summary,
    required this.strings,
    required this.monthLabel,
  });

  final MonthlySalarySummary summary;
  final AppStrings strings;
  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final tokens = context.tokens;
    final net = summary.netPayable;
    final netColor = net >= 0 ? scheme.primary : tokens.absent;

    return ExpressCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${strings.netPayable} • $monthLabel',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedNumberText(
                      value: net,
                      formatter: (v) => AppFormatters.formatInr(v),
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.6,
                        color: netColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${summary.presentDays}P • ${summary.halfDays}HD • ${summary.absentDays}A',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                    if (summary.proofPhotoCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '${summary.proofPhotoCount} ${strings.proofCountBadge}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.proof,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(16),
            ),
            child: MiniStatRow(
              children: [
                MiniStatTile(
                  icon: LucideIcons.calendarCheck,
                  value: summary.equivalentDays.toStringAsFixed(1),
                  label: strings.daysWorked,
                  tint: tokens.present,
                ),
                MiniStatTile(
                  icon: LucideIcons.clock,
                  value: AppFormatters.formatHours(summary.totalOtHours),
                  label: strings.overtime,
                  tint: tokens.proof,
                ),
                MiniStatTile(
                  icon: LucideIcons.trendingUp,
                  value: AppFormatters.formatInr(
                    summary.grossEarnings,
                    decimalIfNeeded: false,
                  ),
                  label: strings.totalEarned,
                  tint: scheme.primary,
                ),
                MiniStatTile(
                  icon: LucideIcons.handCoins,
                  value: AppFormatters.formatInr(
                    summary.totalAdvance,
                    decimalIfNeeded: false,
                  ),
                  label: strings.advance,
                  tint: tokens.halfDay,
                ),
              ],
            ),
          ),
          if (summary.grossEarnings > 0 || summary.totalAdvance > 0) ...[
            const SizedBox(height: 10),
            Text(
              strings.hindi
                  ? 'बेस ${AppFormatters.formatInr(summary.basePay, decimalIfNeeded: false)} + '
                        'OT ${AppFormatters.formatInr(summary.otPay, decimalIfNeeded: false)} − '
                        'एडवांस ${AppFormatters.formatInr(summary.totalAdvance, decimalIfNeeded: false)}'
                  : 'Base ${AppFormatters.formatInr(summary.basePay, decimalIfNeeded: false)} + '
                        'OT ${AppFormatters.formatInr(summary.otPay, decimalIfNeeded: false)} − '
                        'Advance ${AppFormatters.formatInr(summary.totalAdvance, decimalIfNeeded: false)}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: tokens.muted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
