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

class AttendanceCalendar extends StatefulWidget {
  const AttendanceCalendar({
    super.key,
    required this.month,
    required this.entriesByKey,
    required this.strings,
    required this.weekStart,
    required this.onShiftMonth,
    required this.onJumpToday,
    required this.onTapDay,
    this.onBulkMarkTap,
  });

  final DateTime month;
  final Map<String, AttendanceEntry> entriesByKey;
  final AppStrings strings;
  final int weekStart;
  final ValueChanged<int> onShiftMonth;
  final VoidCallback onJumpToday;
  final ValueChanged<DateTime> onTapDay;
  final VoidCallback? onBulkMarkTap;

  @override
  State<AttendanceCalendar> createState() => _AttendanceCalendarState();
}

class _AttendanceCalendarState extends State<AttendanceCalendar> {
  int _direction = 1;

  void _shift(int delta) {
    HapticFeedback.selectionClick();
    setState(() => _direction = delta >= 0 ? 1 : -1);
    widget.onShiftMonth(delta);
  }

  @override
  Widget build(BuildContext context) {
    final month = widget.month;
    final strings = widget.strings;
    final now = AppDateUtils.dateOnly(DateTime.now());
    final isCurrentMonth = month.year == now.year && month.month == now.month;
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final leading = (firstOfMonth.weekday - widget.weekStart + 7) % 7;
    final totalDays = AppDateUtils.daysInMonth(month.year, month.month);
    final weeks = ((leading + totalDays) / 7).ceil();
    final startGrid = firstOfMonth.subtract(Duration(days: leading));
    final weekdays = AppDateUtils.weekdayLabels(
      hindi: strings.hindi,
      weekStart: widget.weekStart,
    );
    final tokens = context.tokens;

    return ExpressCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppDateUtils.formatMonthYear(
                    month.year,
                    month.month,
                    hindi: strings.hindi,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (!isCurrentMonth)
                TextButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    widget.onJumpToday();
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    strings.today,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              if (widget.onBulkMarkTap != null)
                Tooltip(
                  message: strings.bulkMarkTitle,
                  child: ExpressSquish(
                    haptic: true,
                    scale: 0.94,
                    onTap: widget.onBulkMarkTap,
                    child: Container(
                      margin: const EdgeInsets.only(right: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.calendarDays,
                            size: 13.5,
                            color: context.colors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            strings.hindi ? 'एक साथ' : 'Bulk',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: context.colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              IconButton(
                onPressed: () => _shift(-1),
                icon: const Icon(LucideIcons.chevronLeft, size: 20),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: () => _shift(1),
                icon: const Icon(LucideIcons.chevronRight, size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: tokens.muted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: Express.quick,
            switchInCurve: Express.settle,
            switchOutCurve: Express.settle,
            transitionBuilder: (child, animation) {
              final offset = Tween<Offset>(
                begin: Offset(0.08 * _direction, 0),
                end: Offset.zero,
              ).animate(animation);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(position: offset, child: child),
              );
            },
            child: Column(
              key: ValueKey('${month.year}-${month.month}'),
              children: [
                for (var row = 0; row < weeks; row++)
                  Padding(
                    padding: EdgeInsets.only(bottom: row == weeks - 1 ? 0 : 6),
                    child: Row(
                      children: [
                        for (var col = 0; col < 7; col++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2.5,
                              ),
                              child: _DayCell(
                                date: startGrid.add(
                                  Duration(days: row * 7 + col),
                                ),
                                inMonth:
                                    startGrid
                                        .add(Duration(days: row * 7 + col))
                                        .month ==
                                    month.month,
                                isToday: AppDateUtils.isSameDay(
                                  startGrid.add(Duration(days: row * 7 + col)),
                                  now,
                                ),
                                entry:
                                    widget.entriesByKey[AppDateUtils.dayKey(
                                      startGrid.add(
                                        Duration(days: row * 7 + col),
                                      ),
                                    )],
                                onTap: widget.onTapDay,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              _LegendDot(color: tokens.present, label: 'P'),
              _LegendDot(color: tokens.halfDay, label: 'HD'),
              _LegendDot(color: tokens.holiday, label: 'PH'),
              _LegendDot(color: tokens.absent, label: 'A'),
              _LegendDot(color: tokens.proof, label: 'OT/📷'),
              _LegendDot(color: tokens.halfDay, isSquare: true, label: '₹'),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.inMonth,
    required this.isToday,
    required this.entry,
    required this.onTap,
  });

  final DateTime date;
  final bool inMonth;
  final bool isToday;
  final AttendanceEntry? entry;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    if (!inMonth) {
      return const SizedBox(height: 50);
    }

    final scheme = context.colors;
    final tokens = context.tokens;

    Color? statusColor;
    if (entry != null) {
      statusColor = switch (entry!.status) {
        AttendanceStatus.present => tokens.present,
        AttendanceStatus.paidHoliday => tokens.holiday,
        AttendanceStatus.halfDay => tokens.halfDay,
        AttendanceStatus.absent => tokens.absent,
      };
    }

    final hasBlueDot =
        entry != null &&
        (entry!.otHours > 0 ||
            entry!.photoPaths.isNotEmpty ||
            entry!.note.trim().isNotEmpty);
    final hasAdvance = entry != null && entry!.advanceAmount > 0;
    final bgColor = statusColor != null
        ? statusColor.withValues(alpha: 0.18)
        : (isToday
              ? scheme.primary.withValues(alpha: 0.12)
              : scheme.surfaceContainerHigh.withValues(alpha: 0.45));
    final borderColor = isToday
        ? scheme.primary
        : (statusColor != null
              ? statusColor.withValues(alpha: 0.55)
              : Colors.transparent);

    return ExpressSquish(
      haptic: true,
      scale: 0.92,
      onTap: () => onTap(date),
      child: AnimatedContainer(
        duration: Express.fast,
        height: 50,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: borderColor, width: isToday ? 1.8 : 1),
        ),
        child: Stack(
          children: [
            if (hasBlueDot)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: tokens.proof,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            if (hasAdvance)
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: tokens.halfDay,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            if (isToday && entry == null)
              Positioned(
                bottom: 5,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: isToday ? FontWeight.w900 : FontWeight.w700,
                      color:
                          statusColor ??
                          (isToday ? scheme.primary : scheme.onSurface),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (entry != null)
                    Text(
                      entry!.otHours > 0
                          ? '${entry!.status.shortCode} +${AppFormatters.formatHours(entry!.otHours)}'
                          : entry!.status.shortCode,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    this.isSquare = false,
  });

  final Color color;
  final String label;
  final bool isSquare;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: isSquare ? BorderRadius.circular(2) : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: context.tokens.muted,
          ),
        ),
      ],
    );
  }
}
