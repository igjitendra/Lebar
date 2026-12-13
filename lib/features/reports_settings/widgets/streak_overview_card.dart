import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class StreakOverviewCard extends StatelessWidget {
  const StreakOverviewCard({
    super.key,
    required this.insights,
    required this.periodPoints,
    required this.strings,
    required this.periodLabel,
  });

  final AttendanceInsights insights;
  final List<MonthlyChartPoint> periodPoints;
  final AppStrings strings;
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final tokens = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;

    var totalEarn = 0.0;
    var totalSpend = 0.0;
    var totalOtPay = 0.0;
    var totalOtHours = 0.0;
    var totalAdv = 0.0;
    var eqDays = 0.0;

    for (final p in periodPoints) {
      totalEarn += p.grossEarnings;
      totalSpend += p.roomExpense;
      totalOtPay += p.otPay;
      totalOtHours += p.otHours;
      totalAdv += p.advanceAmount;
      eqDays += p.equivalentDays;
    }

    final netCashflow = ((totalEarn - totalSpend) * 100).round() / 100.0;
    final avgPerDay = eqDays > 0
        ? ((totalEarn / eqDays) * 100).round() / 100.0
        : 0.0;
    final otPct = totalEarn > 0 ? (totalOtPay / totalEarn) * 100.0 : 0.0;

    final heroSurface = Color.alphaBlend(
      scheme.primary.withValues(alpha: dark ? 0.16 : 0.09),
      scheme.surfaceContainer,
    );
    final innerSurface = scheme.surface.withValues(alpha: dark ? 0.45 : 0.72);
    final pctValue = insights.consistencyPercent.round();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: heroSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.primary.withValues(alpha: dark ? 0.34 : 0.25),
          width: 1.2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _ConsistencyRing(
                percent: insights.consistencyPercent,
                color: scheme.primary,
                trackColor: scheme.surfaceContainerHighest.withValues(
                  alpha: 0.65,
                ),
                centerTop: '$pctValue%',
                centerBottom: strings.consistencyLabel,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.halfDay.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.flame,
                                size: 16,
                                color: tokens.halfDay,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                strings.hindi
                                    ? '${insights.currentStreak} दिन'
                                    : '${insights.currentStreak}d',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                  color: tokens.halfDay,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: innerSurface,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${strings.bestStreakLabel}: ${insights.bestStreak}d',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: tokens.muted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${strings.netSavingsLabel} • $periodLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.muted,
                      ),
                    ),
                    const SizedBox(height: 1),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: AnimatedNumberText(
                        value: netCashflow,
                        formatter: (v) => AppFormatters.formatInr(v),
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                          color: netCashflow >= 0
                              ? scheme.primary
                              : tokens.absent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Text(
                      '${AppFormatters.formatInr(totalEarn, decimalIfNeeded: false)} − ${AppFormatters.formatInr(totalSpend, decimalIfNeeded: false)}',
                      style: TextStyle(
                        fontSize: 11,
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
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: innerSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tokens.cardBorder),
            ),
            child: MiniStatRow(
              children: [
                MiniStatTile(
                  icon: LucideIcons.trendingUp,
                  value: AppFormatters.formatInr(
                    avgPerDay,
                    decimalIfNeeded: false,
                  ),
                  label: strings.avgPerDayLabel,
                  tint: tokens.present,
                ),
                MiniStatTile(
                  icon: LucideIcons.clock,
                  value:
                      '${AppFormatters.formatHours(totalOtHours)} (${otPct.round()}%)',
                  label: strings.overtime,
                  tint: tokens.proof,
                ),
                MiniStatTile(
                  icon: LucideIcons.handCoins,
                  value: AppFormatters.formatInr(
                    totalAdv,
                    decimalIfNeeded: false,
                  ),
                  label: strings.advance,
                  tint: tokens.halfDay,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsistencyRing extends StatelessWidget {
  const _ConsistencyRing({
    required this.percent,
    required this.color,
    required this.trackColor,
    required this.centerTop,
    required this.centerBottom,
  });

  final double percent;
  final Color color;
  final Color trackColor;
  final String centerTop;
  final String centerBottom;

  @override
  Widget build(BuildContext context) {
    final target = (percent / 100.0).clamp(0.0, 1.0);
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      width: 90,
      height: 90,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: disableAnim ? target : 0.0, end: target),
        duration: disableAnim ? Duration.zero : Express.slow,
        curve: Express.settle,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _RingPainter(
              progress: value,
              activeColor: color,
              trackColor: trackColor,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerTop,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: color,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        centerBottom,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: context.tokens.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final Color activeColor;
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

    final fgPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, 0, math.pi * 2, false, bgPaint);
    if (progress > 0.001) {
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}
