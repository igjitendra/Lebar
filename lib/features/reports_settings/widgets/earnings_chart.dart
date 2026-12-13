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

class EarningsChartCard extends StatelessWidget {
  const EarningsChartCard({
    super.key,
    required this.points,
    required this.strings,
  });

  final List<MonthlyChartPoint> points;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final earningsColor = tokens.present;
    final expenseColor = tokens.proof;

    var maxVal = 1000.0;
    var sixMonthEarn = 0.0;
    var sixMonthSpend = 0.0;
    for (final p in points) {
      sixMonthEarn += p.grossEarnings;
      sixMonthSpend += p.roomExpense;
      maxVal = math.max(maxVal, math.max(p.grossEarnings, p.roomExpense));
    }
    final topY = (maxVal * 1.2).ceilToDouble();

    return ExpressCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.chartTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendItem(
                color: earningsColor,
                label:
                    '${strings.chartLegendEarnings}: ${AppFormatters.formatInr(sixMonthEarn, decimalIfNeeded: false)}',
              ),
              _LegendItem(
                color: expenseColor,
                label:
                    '${strings.chartLegendExpense}: ${AppFormatters.formatInr(sixMonthSpend, decimalIfNeeded: false)}',
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 185,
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
                          : strings.chartLegendExpense;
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
                      reservedSize: 44,
                      interval: topY / 3,
                      getTitlesWidget: (value, _) {
                        final text = value >= 1000
                            ? '${(value / 1000).toStringAsFixed(0)}k'
                            : value.round().toString();
                        return Text(
                          text,
                          style: TextStyle(
                            fontSize: 10.5,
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
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            AppDateUtils.formatMonthShort(
                              points[idx].month,
                              hindi: strings.hindi,
                            ),
                            style: TextStyle(
                              fontSize: 11,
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
                      barsSpace: 4,
                      barRods: [
                        BarChartRodData(
                          toY: points[i].grossEarnings,
                          color: earningsColor,
                          width: 10,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5),
                          ),
                        ),
                        BarChartRodData(
                          toY: points[i].roomExpense,
                          color: expenseColor,
                          width: 10,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5),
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
