import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/worker_profile.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/lebar_book/widgets/contractor_team_sheet.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MonthBreakdownCard extends StatelessWidget {
  const MonthBreakdownCard({
    super.key,
    required this.monthLabel,
    required this.summary,
    required this.strings,
    required this.onShiftMonth,
    required this.workers,
    required this.attendance,
    required this.settings,
  });

  final String monthLabel;
  final MonthlySalarySummary summary;
  final AppStrings strings;
  final ValueChanged<int> onShiftMonth;
  final List<WorkerProfile> workers;
  final AttendanceController attendance;
  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = context.colors;

    final totalFlow = summary.basePay + summary.otPay + summary.totalAdvance;
    final baseFlex = totalFlow > 0
        ? ((summary.basePay / totalFlow) * 1000).round()
        : 1;
    final otFlex = totalFlow > 0
        ? ((summary.otPay / totalFlow) * 1000).round()
        : 0;
    final advFlex = totalFlow > 0
        ? ((summary.totalAdvance / totalFlow) * 1000).round()
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(LucideIcons.calculator, size: 14, color: tokens.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                strings.monthBreakdownTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: tokens.muted,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tokens.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onShiftMonth(-1);
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(LucideIcons.chevronLeft, size: 15),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      monthLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onShiftMonth(1);
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(LucideIcons.chevronRight, size: 15),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ExpressGroup(
          children: [
            ExpressCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MiniStatRow(
                    children: [
                      MiniStatTile(
                        icon: LucideIcons.calendarCheck,
                        value: summary.equivalentDays.toStringAsFixed(1),
                        label: strings.daysWorked,
                        tint: tokens.present,
                      ),
                      MiniStatTile(
                        icon: LucideIcons.hammer,
                        value: AppFormatters.formatHours(
                          summary.totalRegularHours,
                        ),
                        label: strings.regularHoursLabel,
                        tint: scheme.primary,
                      ),
                      MiniStatTile(
                        icon: LucideIcons.clock,
                        value: AppFormatters.formatHours(summary.totalOtHours),
                        label: strings.overtime,
                        tint: tokens.proof,
                      ),
                      MiniStatTile(
                        icon: LucideIcons.camera,
                        value: '${summary.proofPhotoCount}',
                        label: strings.proofCountBadge,
                        tint: tokens.holiday,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: SizedBox(
                      height: 7,
                      child: totalFlow <= 0
                          ? Container(color: scheme.surfaceContainerHigh)
                          : Row(
                              children: [
                                if (baseFlex > 0)
                                  Expanded(
                                    flex: baseFlex,
                                    child: Container(color: tokens.present),
                                  ),
                                if (otFlex > 0)
                                  Expanded(
                                    flex: otFlex,
                                    child: Container(color: tokens.proof),
                                  ),
                                if (advFlex > 0)
                                  Expanded(
                                    flex: advFlex,
                                    child: Container(color: tokens.halfDay),
                                  ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      _PillAmt(
                        dot: tokens.present,
                        text:
                            '${strings.basePayLabel} ${AppFormatters.formatInr(summary.basePay)}',
                      ),
                      _PillAmt(
                        dot: tokens.proof,
                        text:
                            '${strings.otPayLabel} ${AppFormatters.formatInr(summary.otPay)}',
                      ),
                      _PillAmt(
                        dot: tokens.halfDay,
                        text:
                            '${strings.advance} ${AppFormatters.formatInr(summary.totalAdvance)}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (workers.isNotEmpty)
              ExpressGroupTile(
                icon: LucideIcons.users,
                tint: scheme.primary,
                title: '${strings.totalPayrollLabel} (${workers.length})',
                subtitle: AppFormatters.formatInr(
                  attendance.teamPayrollNetForMonth(
                    summary.year,
                    summary.month,
                    settings,
                  ),
                ),
                trailing: const Icon(LucideIcons.chevronRight, size: 17),
                onTap: () => ContractorTeamSheet.show(context),
              ),
          ],
        ),
      ],
    );
  }
}

class _PillAmt extends StatelessWidget {
  const _PillAmt({required this.dot, required this.text});

  final Color dot;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
