import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AttendanceHeatmapCard extends StatefulWidget {
  const AttendanceHeatmapCard({
    super.key,
    required this.entries,
    required this.strings,
    required this.currentStreak,
    required this.weekStart,
  });

  final Iterable<AttendanceEntry> entries;
  final AppStrings strings;
  final int currentStreak;
  final int weekStart;

  @override
  State<AttendanceHeatmapCard> createState() => _AttendanceHeatmapCardState();
}

class _AttendanceHeatmapCardState extends State<AttendanceHeatmapCard> {
  String? _selectedDayKey;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = context.colors;
    final strings = widget.strings;
    final byKey = <String, AttendanceEntry>{
      for (final e in widget.entries) e.dateKey: e,
    };

    const totalWeeks = 12;
    final today = AppDateUtils.dateOnly(DateTime.now());
    final offsetFromWeekStart = (today.weekday - widget.weekStart + 7) % 7;
    final endWeekStart = today.subtract(Duration(days: offsetFromWeekStart));
    final gridStart = endWeekStart.subtract(
      const Duration(days: (totalWeeks - 1) * 7),
    );
    final weekdayNames = AppDateUtils.weekdayLabels(
      hindi: strings.hindi,
      weekStart: widget.weekStart,
    );

    final selectedEntry = _selectedDayKey != null
        ? byKey[_selectedDayKey!]
        : null;

    return ExpressCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(LucideIcons.calendarDays, size: 16, color: scheme.primary),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  strings.heatmapTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  strings.hindi ? '12 सप्ताह' : '12W',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: tokens.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              const labelColW = 24.0;
              const colGap = 4.0;
              final gridW = (box.maxWidth - labelColW - 4).clamp(160.0, 500.0);
              final cellSize =
                  ((gridW - colGap * (totalWeeks - 1)) / totalWeeks).clamp(
                    11.0,
                    26.0,
                  );

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: labelColW,
                    child: Column(
                      children: [
                        for (var r = 0; r < 7; r++)
                          SizedBox(
                            height: cellSize + (r == 6 ? 0 : colGap),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: r.isEven
                                  ? Text(
                                      weekdayNames[r].characters.first,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.muted,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var w = 0; w < totalWeeks; w++)
                          Column(
                            children: [
                              for (var r = 0; r < 7; r++)
                                () {
                                  final dt = gridStart.add(
                                    Duration(days: w * 7 + r),
                                  );
                                  final isFuture = dt.isAfter(today);
                                  final key = AppDateUtils.dayKey(dt);
                                  final entry = isFuture ? null : byKey[key];
                                  final selected = _selectedDayKey == key;

                                  final Color fill;
                                  if (isFuture) {
                                    fill = Colors.transparent;
                                  } else if (entry == null) {
                                    fill = scheme.surfaceContainerHigh;
                                  } else {
                                    fill = switch (entry.status) {
                                      AttendanceStatus.present =>
                                        entry.otHours > 0
                                            ? scheme.primary
                                            : tokens.present.withValues(
                                                alpha: 0.65,
                                              ),
                                      AttendanceStatus.paidHoliday =>
                                        tokens.holiday.withValues(alpha: 0.78),
                                      AttendanceStatus.halfDay =>
                                        tokens.halfDay.withValues(alpha: 0.8),
                                      AttendanceStatus.absent =>
                                        tokens.absent.withValues(alpha: 0.72),
                                    };
                                  }

                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: r == 6 ? 0 : colGap,
                                    ),
                                    child: GestureDetector(
                                      onTap: isFuture
                                          ? null
                                          : () {
                                              HapticFeedback.selectionClick();
                                              setState(() {
                                                _selectedDayKey = selected
                                                    ? null
                                                    : key;
                                              });
                                            },
                                      child: AnimatedContainer(
                                        duration: Express.fast,
                                        width: cellSize,
                                        height: cellSize,
                                        decoration: BoxDecoration(
                                          color: fill,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: selected
                                                ? scheme.onSurface
                                                : (AppDateUtils.isSameDay(
                                                        dt,
                                                        today,
                                                      )
                                                      ? scheme.primary
                                                      : Colors.transparent),
                                            width: selected ? 1.5 : 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }(),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          AnimatedSize(
            duration: Express.quick,
            curve: Express.settle,
            child: _selectedDayKey != null
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.calendarCheck,
                            size: 13.5,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              selectedEntry == null
                                  ? '${AppDateUtils.formatShortDate(AppDateUtils.parseDayKey(_selectedDayKey!), hindi: strings.hindi)} • ${strings.pendingTodayBadge}'
                                  : '${AppDateUtils.formatShortDate(AppDateUtils.parseDayKey(_selectedDayKey!), hindi: strings.hindi)} • ${strings.statusText(selectedEntry.status)}'
                                        '${selectedEntry.otHours > 0 ? ' • +${AppFormatters.formatHours(selectedEntry.otHours)} OT' : ''}'
                                        '${selectedEntry.advanceAmount > 0 ? ' • -${AppFormatters.formatInr(selectedEntry.advanceAmount)}' : ''}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HeatLegendBox(color: tokens.absent, label: 'A'),
                  const SizedBox(width: 8),
                  _HeatLegendBox(color: tokens.halfDay, label: 'HD'),
                  const SizedBox(width: 8),
                  _HeatLegendBox(color: tokens.holiday, label: 'PH'),
                  const SizedBox(width: 8),
                  _HeatLegendBox(
                    color: tokens.present.withValues(alpha: 0.65),
                    label: 'P',
                  ),
                  const SizedBox(width: 8),
                  _HeatLegendBox(color: scheme.primary, label: 'P+OT'),
                ],
              ),
              Text(
                '${strings.currentStreakLabel}: ${widget.currentStreak}d',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeatLegendBox extends StatelessWidget {
  const _HeatLegendBox({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2.5),
          ),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: context.tokens.muted,
          ),
        ),
      ],
    );
  }
}
