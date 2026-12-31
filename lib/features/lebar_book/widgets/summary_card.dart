import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class LebarSummaryCard extends StatelessWidget {
  const LebarSummaryCard({
    super.key,
    required this.summary,
    required this.strings,
    required this.monthLabel,
    this.onShareTap,
  });

  final MonthlySalarySummary summary;
  final AppStrings strings;
  final String monthLabel;
  final VoidCallback? onShareTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final tokens = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final net = summary.netPayable;
    final netColor = net >= 0 ? scheme.primary : tokens.absent;

    final heroSurface = Color.alphaBlend(
      scheme.primary.withValues(alpha: dark ? 0.15 : 0.08),
      scheme.surfaceContainer,
    );
    final innerSurface = scheme.surface.withValues(alpha: dark ? 0.45 : 0.72);
    final dayRateText = AppFormatters.formatInr(summary.effectiveDailyRate);
    final otRateText = AppFormatters.formatInr(summary.effectiveOtRate);
    final avgText = AppFormatters.formatInr(summary.avgPerWorkedDay);
    final baseText = AppFormatters.formatInr(summary.basePay);
    final otText = AppFormatters.formatInr(summary.otPay);
    final grossText = AppFormatters.formatInr(summary.grossEarnings);
    final advText = AppFormatters.formatInr(summary.totalAdvance);

    return Container(
      decoration: BoxDecoration(
        color: heroSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.primary.withValues(alpha: dark ? 0.34 : 0.25),
          width: 1.2,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${strings.netPayable} • $monthLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: tokens.muted,
                  ),
                ),
              ),
              if (onShareTap != null) ...[
                const SizedBox(width: 8),
                ExpressSquish(
                  haptic: true,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onShareTap!();
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: innerSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.cardBorder),
                    ),
                    child: Icon(
                      LucideIcons.share2,
                      size: 18,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AnimatedNumberText(
                    value: net,
                    formatter: (v) => AppFormatters.formatInr(v),
                    style: TextStyle(
                      fontSize: 33,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.7,
                      color: netColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          summary.paidHolidays > 0
                              ? '${summary.presentDays}P • ${summary.paidHolidays}PH • ${summary.halfDays}HD • ${summary.absentDays}A'
                              : '${summary.presentDays}P • ${summary.halfDays}HD • ${summary.absentDays}A',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    if (summary.proofPhotoCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.camera,
                              size: 15,
                              color: tokens.proof,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                '${summary.proofPhotoCount} ${strings.proofCountBadge}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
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
              ),
            ],
          ),
          const SizedBox(height: 12),
          _AttendanceProgressStrip(summary: summary, strings: strings),
          if (summary.equivalentDays > 0 || summary.totalOtHours > 0) ...[
            const SizedBox(height: 6),
            Text(
              strings.t('${summary.equivalentDays.toStringAsFixed(1)}/${summary.targetDays} दिन • '
                        'कुल ${AppFormatters.formatHours(summary.totalWorkedHours)} काम • '
                        'औसत $avgText/दिन', '${summary.equivalentDays.toStringAsFixed(1)}/${summary.targetDays}d • '
                        '${AppFormatters.formatHours(summary.totalWorkedHours)} worked • '
                        'Avg $avgText/d', '{0}/{1}d • {2} worked • Avg {3}/d', [summary.equivalentDays.toStringAsFixed(1), summary.targetDays, AppFormatters.formatHours(summary.totalWorkedHours), avgText]),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: tokens.muted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _LedgerStatBox(
                  surface: innerSurface,
                  icon: LucideIcons.calendarCheck,
                  tint: tokens.present,
                  label: strings.basePayLabel,
                  value: baseText,
                  sublabel: summary.equivalentDays > 0
                      ? '${summary.equivalentDays.toStringAsFixed(1)}d × $dayRateText'
                      : dayRateText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _LedgerStatBox(
                  surface: innerSurface,
                  icon: LucideIcons.clock,
                  tint: tokens.proof,
                  label: strings.otPayLabel,
                  value: otText,
                  sublabel:
                      '${AppFormatters.formatHours(summary.totalOtHours)} × $otRateText/h',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _LedgerStatBox(
                  surface: innerSurface,
                  icon: LucideIcons.trendingUp,
                  tint: scheme.primary,
                  label: strings.totalEarned,
                  value: grossText,
                  sublabel: summary.grossEarnings > 0
                      ? 'OT ${summary.otSharePercent.toStringAsFixed(0)}%'
                      : '${AppFormatters.formatHours(summary.shiftHours)} shift',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _LedgerStatBox(
                  surface: innerSurface,
                  icon: LucideIcons.handCoins,
                  tint: tokens.halfDay,
                  label: strings.advance,
                  value: summary.totalAdvance > 0 ? '-$advText' : advText,
                  sublabel: strings.t('खर्ची कटौती', 'Deducted'),
                ),
              ),
            ],
          ),
          if (summary.grossEarnings > 0 || summary.totalAdvance > 0) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: innerSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  strings.t('बेस $baseText + OT $otText − एडवांस $advText = ${AppFormatters.formatInr(net)}', 'Base $baseText + OT $otText − Advance $advText = ${AppFormatters.formatInr(net)}', 'Base {0} + OT {1} − Advance {2} = {3}', [baseText, otText, advText, AppFormatters.formatInr(net)]),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface.withValues(alpha: 0.85),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AttendanceProgressStrip extends StatelessWidget {
  const _AttendanceProgressStrip({
    required this.summary,
    required this.strings,
  });

  final MonthlySalarySummary summary;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final target = summary.targetDays > 0
        ? summary.targetDays.toDouble()
        : 26.0;
    final pFrac = (summary.presentDays / target).clamp(0.0, 1.0);
    final phFrac = (summary.paidHolidays / target).clamp(0.0, 1.0 - pFrac);
    final hdFrac = ((summary.halfDays * 0.5) / target).clamp(
      0.0,
      1.0 - pFrac - phFrac,
    );
    final aFrac = (summary.absentDays / target).clamp(
      0.0,
      1.0 - pFrac - phFrac - hdFrac,
    );
    final rest = (1.0 - pFrac - phFrac - hdFrac - aFrac).clamp(0.0, 1.0);

    final pFlex = (pFrac * 1000).round();
    final phFlex = (phFrac * 1000).round();
    final hdFlex = (hdFrac * 1000).round();
    final aFlex = (aFrac * 1000).round();
    final restFlex = (rest * 1000).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 6,
        child: Row(
          children: [
            if (pFlex > 0)
              Expanded(
                flex: pFlex,
                child: Container(color: tokens.present),
              ),
            if (phFlex > 0)
              Expanded(
                flex: phFlex,
                child: Container(color: tokens.holiday),
              ),
            if (hdFlex > 0)
              Expanded(
                flex: hdFlex,
                child: Container(color: tokens.halfDay),
              ),
            if (aFlex > 0)
              Expanded(
                flex: aFlex,
                child: Container(color: tokens.absent),
              ),
            if (restFlex > 0)
              Expanded(
                flex: restFlex,
                child: Container(
                  color: context.colors.surfaceContainerHighest.withValues(
                    alpha: 0.7,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LedgerStatBox extends StatelessWidget {
  const _LedgerStatBox({
    required this.surface,
    required this.icon,
    required this.tint,
    required this.label,
    required this.value,
    required this.sublabel,
  });

  final Color surface;
  final IconData icon;
  final Color tint;
  final String label;
  final String value;
  final String sublabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: tokens.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: tint),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sublabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: tokens.muted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
