import 'dart:math' as math;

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

/// Streak-inspired month calendar with continuous gradient capsules connecting
/// consecutive full working days (`P` and `PH`) across each week row.
class AttendanceCalendar extends StatefulWidget {
  const AttendanceCalendar({
    super.key,
    required this.month,
    required this.entriesByKey,
    this.autoPaidSundays = const <String>{},
    required this.strings,
    required this.weekStart,
    required this.onShiftMonth,
    required this.onJumpToday,
    required this.onTapDay,
    this.onBulkMarkTap,
  });

  final DateTime month;
  final Map<String, AttendanceEntry> entriesByKey;
  final Set<String> autoPaidSundays;
  final AppStrings strings;
  final int weekStart;
  final ValueChanged<int> onShiftMonth;
  final VoidCallback onJumpToday;
  final ValueChanged<DateTime> onTapDay;
  final VoidCallback? onBulkMarkTap;

  @override
  State<AttendanceCalendar> createState() => _AttendanceCalendarState();
}

class _AttendanceCalendarState extends State<AttendanceCalendar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: Express.normal,
    value: 1,
  );
  int _direction = 1;
  String _signature = '';

  @override
  void dispose() {
    _morph.dispose();
    super.dispose();
  }

  void _shift(int delta) {
    HapticFeedback.selectionClick();
    setState(() => _direction = delta >= 0 ? 1 : -1);
    widget.onShiftMonth(delta);
  }

  void _replayMorphIfChanged(String signature) {
    if (_signature.isEmpty || _signature == signature) {
      _signature = signature;
      return;
    }
    _signature = signature;
    if (MediaQuery.disableAnimationsOf(context)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _morph.forward(from: 0);
    });
  }

  _CellKind _kindFor(DateTime date, DateTime now) {
    if (date.month != widget.month.month || date.year != widget.month.year) {
      return _CellKind.blank;
    }
    final dayKey = AppDateUtils.dayKey(date);
    final entry = widget.entriesByKey[dayKey];
    if (entry != null) {
      return switch (entry.status) {
        AttendanceStatus.present => _CellKind.present,
        AttendanceStatus.paidHoliday => _CellKind.paidHoliday,
        AttendanceStatus.halfDay => _CellKind.halfDay,
        AttendanceStatus.absent => _CellKind.absent,
      };
    }
    if (widget.autoPaidSundays.contains(dayKey)) {
      return _CellKind.paidHoliday;
    }
    if (date.isAfter(now)) return _CellKind.future;
    return _CellKind.empty;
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

    final days = List<DateTime>.generate(
      weeks * 7,
      (i) => startGrid.add(Duration(days: i)),
    );
    final kinds = [for (final d in days) _kindFor(d, now)];
    final todayIndex = days.indexWhere((d) => AppDateUtils.isSameDay(d, now));
    final signature =
        '${month.year}-${month.month}:${kinds.map((k) => k.index).join()}';
    _replayMorphIfChanged(signature);

    final scheme = context.colors;
    final tokens = context.tokens;

    return ExpressCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              _CircleNavButton(
                icon: LucideIcons.chevronLeft,
                onTap: () => _shift(-1),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: isCurrentMonth
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          widget.onJumpToday();
                        },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppDateUtils.formatMonthYear(
                          month.year,
                          month.month,
                          hindi: strings.hindi,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _CircleNavButton(
                icon: LucideIcons.chevronRight,
                onTap: () => _shift(1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child: Text(
                    w.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: tokens.muted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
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
            child: AnimatedBuilder(
              key: ValueKey('${month.year}-${month.month}'),
              animation: _morph,
              builder: (context, _) {
                final progress = Express.bouncy.transform(_morph.value);
                return Column(
                  children: [
                    for (var row = 0; row < weeks; row++)
                      SizedBox(
                        height: 50,
                        child: CustomPaint(
                          painter: _StreakWeekPainter(
                            kinds: kinds.sublist(row * 7, row * 7 + 7),
                            todayColumn:
                                todayIndex >= row * 7 &&
                                    todayIndex < row * 7 + 7
                                ? todayIndex - row * 7
                                : -1,
                            presentColor: tokens.present,
                            holidayColor: tokens.holiday,
                            halfDayColor: tokens.halfDay,
                            absentColor: tokens.absent,
                            todayRingColor: scheme.primary,
                            trackColor: tokens.muted.withValues(alpha: 0.16),
                            fadedColor: tokens.muted.withValues(alpha: 0.08),
                            progress: progress,
                          ),
                          child: Row(
                            children: [
                              for (var col = 0; col < 7; col++)
                                Expanded(
                                  child: _StreakDayCell(
                                    date: days[row * 7 + col],
                                    kind: kinds[row * 7 + col],
                                    isToday: todayIndex == row * 7 + col,
                                    isAutoPaidSunday: widget.autoPaidSundays
                                        .contains(
                                          AppDateUtils.dayKey(
                                            days[row * 7 + col],
                                          ),
                                        ),
                                    entry:
                                        widget.entriesByKey[AppDateUtils.dayKey(
                                          days[row * 7 + col],
                                        )],
                                    onTap: widget.onTapDay,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    _LegendDot(color: tokens.present, label: 'P'),
                    _LegendDot(color: tokens.halfDay, label: 'HD'),
                    _LegendDot(color: tokens.holiday, label: 'PH'),
                    _LegendDot(color: tokens.absent, label: 'A'),
                    _LegendDot(color: tokens.proof, label: 'OT/📷'),
                  ],
                ),
              ),
              if (!isCurrentMonth) ...[
                const SizedBox(width: 6),
                ExpressSquish(
                  haptic: true,
                  scale: 0.94,
                  onTap: widget.onJumpToday,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: tokens.cardBorder),
                    ),
                    child: Text(
                      strings.today,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
              if (widget.onBulkMarkTap != null) ...[
                const SizedBox(width: 6),
                Tooltip(
                  message: strings.bulkMarkTitle,
                  child: ExpressSquish(
                    haptic: true,
                    scale: 0.94,
                    onTap: widget.onBulkMarkTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.calendarDays,
                            size: 16,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            strings.hindi ? 'एक साथ' : 'Bulk',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

enum _CellKind {
  present,
  paidHoliday,
  halfDay,
  absent,
  empty,
  future,
  blank;

  bool get isStreakKept => this == present || this == paidHoliday;
}

class _CircleNavButton extends StatelessWidget {
  const _CircleNavButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return ExpressSquish(
      haptic: true,
      scale: 0.9,
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          shape: BoxShape.circle,
          border: Border.all(color: context.tokens.cardBorder),
        ),
        child: Icon(icon, size: 20, color: scheme.onSurface),
      ),
    );
  }
}

class _StreakWeekPainter extends CustomPainter {
  const _StreakWeekPainter({
    required this.kinds,
    required this.todayColumn,
    required this.presentColor,
    required this.holidayColor,
    required this.halfDayColor,
    required this.absentColor,
    required this.todayRingColor,
    required this.trackColor,
    required this.fadedColor,
    required this.progress,
  });

  final List<_CellKind> kinds;
  final int todayColumn;
  final Color presentColor;
  final Color holidayColor;
  final Color halfDayColor;
  final Color absentColor;
  final Color todayRingColor;
  final Color trackColor;
  final Color fadedColor;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (kinds.isEmpty) return;
    final cellW = size.width / kinds.length;
    final centerY = size.height / 2;
    const gap = 4.0;
    const edge = 2.0;
    final cellH = math.min(size.height, cellW * 1.18);

    // 1. Paint non-streak individual day tiles (`HD`, `A`, empty, future).
    for (var i = 0; i < kinds.length; i++) {
      final kind = kinds[i];
      if (kind.isStreakKept || kind == _CellKind.blank) continue;

      final h = cellH - gap;
      final w = math.min(cellW - gap, h * 1.45);
      final rect = Rect.fromCenter(
        center: Offset(cellW * (i + 0.5), centerY),
        width: w,
        height: h,
      );
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(h / 2));

      final Color fill = switch (kind) {
        _CellKind.halfDay => halfDayColor.withValues(alpha: 0.22),
        _CellKind.absent => absentColor.withValues(alpha: 0.20),
        _CellKind.future => fadedColor,
        _ => trackColor,
      };
      canvas.drawRRect(rrect, Paint()..color = fill);

      if (kind == _CellKind.halfDay || kind == _CellKind.absent) {
        final stroke = kind == _CellKind.halfDay ? halfDayColor : absentColor;
        canvas.drawRRect(
          rrect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = stroke.withValues(alpha: 0.65),
        );
      }
    }

    // 2. Paint continuous Streak capsules connecting consecutive `P` / `PH` days.
    final grow = (0.93 + 0.07 * progress).clamp(0.85, 1.08);
    var i = 0;
    while (i < kinds.length) {
      if (!kinds[i].isStreakKept) {
        i++;
        continue;
      }
      var end = i;
      while (end + 1 < kinds.length && kinds[end + 1].isStreakKept) {
        end++;
      }

      final left = cellW * i + (i == 0 ? edge : 2.0);
      final right = cellW * (end + 1) - (end == kinds.length - 1 ? edge : 2.0);
      final h = (cellH - edge * 2) * grow;
      final rect = Rect.fromCenter(
        center: Offset((left + right) / 2, centerY),
        width: right - left,
        height: h,
      );
      final pill = RRect.fromRectAndRadius(rect, Radius.circular(h / 2));

      // Paint full connected gradient pill in `presentColor`.
      canvas.drawRRect(
        pill,
        Paint()
          ..shader = LinearGradient(
            colors: [presentColor.withValues(alpha: 0.85), presentColor],
          ).createShader(rect),
      );

      // Paint contiguous `paidHoliday` runs clipped cleanly inside the pill.
      canvas.save();
      canvas.clipRRect(pill);
      for (var k = i; k <= end; k++) {
        if (kinds[k] != _CellKind.paidHoliday) continue;
        var lastPh = k;
        while (lastPh + 1 <= end &&
            kinds[lastPh + 1] == _CellKind.paidHoliday) {
          lastPh++;
        }
        final phLeft = math.max(cellW * k, rect.left);
        final phRight = math.min(cellW * (lastPh + 1), rect.right);
        final phRect = Rect.fromLTRB(phLeft, rect.top, phRight, rect.bottom);
        canvas.drawRect(
          phRect,
          Paint()
            ..shader = LinearGradient(
              colors: [holidayColor.withValues(alpha: 0.86), holidayColor],
            ).createShader(phRect),
        );
        k = lastPh;
      }
      canvas.restore();

      i = end + 1;
    }

    // 3. Highlight today with an unmistakable ring.
    if (todayColumn >= 0 && todayColumn < kinds.length) {
      final tKind = kinds[todayColumn];
      final h = tKind.isStreakKept ? (cellH - edge * 2) * grow : cellH - gap;
      final w = math.min(cellW - gap, h * 1.45);
      final rect = Rect.fromCenter(
        center: Offset(cellW * (todayColumn + 0.5), centerY),
        width: w,
        height: h,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(h / 2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = tKind.isStreakKept
              ? Colors.white.withValues(alpha: 0.92)
              : todayRingColor,
      );
    }
  }

  @override
  bool shouldRepaint(_StreakWeekPainter old) {
    if (old.progress != progress ||
        old.todayColumn != todayColumn ||
        old.presentColor != presentColor ||
        old.holidayColor != holidayColor ||
        old.todayRingColor != todayRingColor ||
        old.trackColor != trackColor) {
      return true;
    }
    if (old.kinds.length != kinds.length) return true;
    for (var i = 0; i < kinds.length; i++) {
      if (old.kinds[i] != kinds[i]) return true;
    }
    return false;
  }
}

class _StreakDayCell extends StatelessWidget {
  const _StreakDayCell({
    required this.date,
    required this.kind,
    required this.isToday,
    this.isAutoPaidSunday = false,
    required this.entry,
    required this.onTap,
  });

  final DateTime date;
  final _CellKind kind;
  final bool isToday;
  final bool isAutoPaidSunday;
  final AttendanceEntry? entry;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    if (kind == _CellKind.blank) return const SizedBox.shrink();

    final scheme = context.colors;
    final tokens = context.tokens;

    final solidFillColor = switch (kind) {
      _CellKind.present => tokens.present,
      _CellKind.paidHoliday => tokens.holiday,
      _ => null,
    };

    final Color textInk;
    if (solidFillColor != null) {
      textInk = solidFillColor.computeLuminance() > 0.55
          ? Colors.black
          : Colors.white;
    } else if (kind == _CellKind.halfDay) {
      textInk = tokens.halfDay;
    } else if (kind == _CellKind.absent) {
      textInk = tokens.absent;
    } else if (isToday) {
      textInk = scheme.primary;
    } else if (kind == _CellKind.future) {
      textInk = tokens.muted.withValues(alpha: 0.48);
    } else {
      textInk = scheme.onSurface;
    }

    final hasOtOrProof =
        entry != null &&
        (entry!.otHours > 0 ||
            entry!.photoPaths.isNotEmpty ||
            entry!.note.trim().isNotEmpty);
    final hasAdvance = entry != null && entry!.advanceAmount > 0;

    final subText = entry != null
        ? (entry!.otHours > 0
              ? '+${AppFormatters.formatHours(entry!.otHours)}'
              : entry!.status.shortCode)
        : (isAutoPaidSunday ? 'PH' : null);

    return ExpressSquish(
      haptic: true,
      scale: 0.9,
      onTap: () => onTap(date),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.05,
                  fontWeight: kind.isStreakKept || isToday
                      ? FontWeight.w900
                      : FontWeight.w700,
                  color: textInk,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (subText != null)
                Text(
                  subText,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: TextStyle(
                    fontSize: 9.5,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                    color: solidFillColor != null
                        ? textInk.withValues(alpha: 0.92)
                        : textInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          if (hasOtOrProof)
            Positioned(
              top: 5,
              right: 6,
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: solidFillColor != null
                      ? Colors.white.withValues(alpha: 0.92)
                      : tokens.proof,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          if (hasAdvance)
            Positioned(
              bottom: 5,
              right: 6,
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: tokens.halfDay,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: context.tokens.muted,
          ),
        ),
      ],
    );
  }
}
