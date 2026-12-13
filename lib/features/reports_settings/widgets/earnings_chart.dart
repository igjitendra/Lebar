import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EarningsChartCard extends StatefulWidget {
  const EarningsChartCard({
    super.key,
    required this.points,
    required this.strings,
  });

  final List<MonthlyChartPoint> points;
  final AppStrings strings;

  @override
  State<EarningsChartCard> createState() => _EarningsChartCardState();
}

class _EarningsChartCardState extends State<EarningsChartCard> {
  bool _showAdvance = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = context.colors;
    final strings = widget.strings;
    final points = widget.points;
    final earningsColor = tokens.present;
    final expenseColor = _showAdvance ? tokens.halfDay : tokens.proof;

    var maxVal = 1000.0;
    var periodEarn = 0.0;
    var periodSecond = 0.0;
    for (final p in points) {
      final second = _showAdvance ? p.advanceAmount : p.roomExpense;
      periodEarn += p.grossEarnings;
      periodSecond += second;
      maxVal = math.max(maxVal, math.max(p.grossEarnings, second));
    }
    final topY = (maxVal * 1.2).ceilToDouble();
    final barW = points.length > 8 ? 5.5 : 10.0;

    return ExpressCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.chartColumn, size: 16, color: scheme.primary),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  strings.chartTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ExpressSquish(
                haptic: true,
                scale: 0.94,
                onTap: () => setState(() => _showAdvance = !_showAdvance),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: expenseColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: expenseColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    _showAdvance
                        ? strings.chartLegendAdvance
                        : strings.chartLegendExpense,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: expenseColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendItem(
                color: earningsColor,
                label:
                    '${strings.chartLegendEarnings}: ${AppFormatters.formatInr(periodEarn, decimalIfNeeded: false)}',
              ),
              _LegendItem(
                color: expenseColor,
                label:
                    '${_showAdvance ? strings.chartLegendAdvance : strings.chartLegendExpense}: ${AppFormatters.formatInr(periodSecond, decimalIfNeeded: false)}',
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 180,
            child: BarChart(
              duration: Express.normal,
              curve: Express.settle,
              BarChartData(
                maxY: topY,
                alignment: BarChartAlignment.spaceAround,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: topY / 3,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: tokens.cardBorder, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final label = rodIndex == 0
                          ? strings.chartLegendEarnings
                          : (_showAdvance
                                ? strings.chartLegendAdvance
                                : strings.chartLegendExpense);
                      return BarTooltipItem(
                        '$label\n${AppFormatters.formatInr(rod.toY, decimalIfNeeded: false)}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: topY / 3,
                      getTitlesWidget: (value, _) {
                        final text = value >= 1000
                            ? '${(value / 1000).toStringAsFixed(0)}k'
                            : value.round().toString();
                        return Text(
                          text,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: tokens.muted,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= points.length) {
                          return const SizedBox.shrink();
                        }
                        if (points.length > 8 && idx.isOdd) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            AppDateUtils.formatMonthShort(
                              points[idx].month,
                              hindi: strings.hindi,
                            ),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.muted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < points.length; i++)
                    BarChartGroupData(
                      x: i,
                      barsSpace: points.length > 8 ? 2 : 4,
                      barRods: [
                        BarChartRodData(
                          toY: points[i].grossEarnings,
                          color: earningsColor,
                          width: barW,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                        BarChartRodData(
                          toY: _showAdvance
                              ? points[i].advanceAmount
                              : points[i].roomExpense,
                          color: expenseColor,
                          width: barW,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: context.tokens.muted,
          ),
        ),
      ],
    );
  }
}
