import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class BulkMarkSheet extends StatefulWidget {
  const BulkMarkSheet({super.key, required this.month});

  final DateTime month;

  static Future<void> show(BuildContext context, {required DateTime month}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BulkMarkSheet(month: month),
    );
  }

  @override
  State<BulkMarkSheet> createState() => _BulkMarkSheetState();
}

class _BulkMarkSheetState extends State<BulkMarkSheet> {
  final Set<String> _selectedKeys = {};
  AttendanceStatus _status = AttendanceStatus.present;
  double _otHours = 0;
  bool _onlyUnmarked = true;

  @override
  void initState() {
    super.initState();
    _selectMonthTillToday();
  }

  void _selectLast7Days() {
    HapticFeedback.selectionClick();
    final today = AppDateUtils.dateOnly(DateTime.now());
    setState(() {
      _selectedKeys.clear();
      for (var i = 0; i < 7; i++) {
        final d = today.subtract(Duration(days: i));
        if (d.year == widget.month.year && d.month == widget.month.month) {
          _selectedKeys.add(AppDateUtils.dayKey(d));
        }
      }
    });
  }

  void _selectMonthTillToday() {
    final now = AppDateUtils.dateOnly(DateTime.now());
    final total = AppDateUtils.daysInMonth(
      widget.month.year,
      widget.month.month,
    );
    final isCurrentMonth =
        now.year == widget.month.year && now.month == widget.month.month;
    final maxDay = isCurrentMonth ? now.day : total;
    setState(() {
      _selectedKeys.clear();
      for (var d = 1; d <= maxDay; d++) {
        _selectedKeys.add(
          AppDateUtils.dayKey(
            DateTime(widget.month.year, widget.month.month, d),
          ),
        );
      }
    });
  }

  void _selectAllSundays() {
    HapticFeedback.selectionClick();
    final total = AppDateUtils.daysInMonth(
      widget.month.year,
      widget.month.month,
    );
    setState(() {
      _selectedKeys.clear();
      for (var d = 1; d <= total; d++) {
        final dt = DateTime(widget.month.year, widget.month.month, d);
        if (dt.weekday == DateTime.sunday) {
          _selectedKeys.add(AppDateUtils.dayKey(dt));
        }
      }
    });
  }

  Future<void> _apply(
    AttendanceController attendance,
    SettingsController settings,
  ) async {
    final dates = _selectedKeys.map(AppDateUtils.parseDayKey).toList();
    final count = await attendance.bulkMarkDates(
      dates: dates,
      status: _status,
      otHours: _otHours,
      onlyUnmarked: _onlyUnmarked,
      settings: settings,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    final s = settings.strings;
    AppToast.show(
      context,
      s.t('$count दिनों की हाजिरी सेव हुई', 'Saved $count days', 'Saved {0} days', [count]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final scheme = context.colors;

    final totalDays = AppDateUtils.daysInMonth(
      widget.month.year,
      widget.month.month,
    );
    final entries = attendance.entriesForMonth(
      widget.month.year,
      widget.month.month,
    );
    final existingKeys = {for (final e in entries) e.dateKey: e.status};

    final effectiveCount = _onlyUnmarked
        ? _selectedKeys.where((k) => !existingKeys.containsKey(k)).length
        : _selectedKeys.length;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    LucideIcons.calendarDays,
                    size: 20,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${strings.bulkMarkTitle} • ${AppDateUtils.formatMonthYear(widget.month.year, widget.month.month, hindi: strings.hindi)}',
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 19),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  ActionChip(
                    label: Text(strings.last7DaysLabel),
                    onPressed: _selectLast7Days,
                  ),
                  ActionChip(
                    label: Text(strings.monthTillTodayLabel),
                    onPressed: _selectMonthTillToday,
                  ),
                  ActionChip(
                    label: Text(strings.allSundaysLabel),
                    onPressed: _selectAllSundays,
                  ),
                  ActionChip(
                    label: Text(strings.clear),
                    onPressed: () => setState(_selectedKeys.clear),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: totalDays,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                  childAspectRatio: 1.25,
                ),
                itemBuilder: (context, idx) {
                  final day = idx + 1;
                  final dt = DateTime(
                    widget.month.year,
                    widget.month.month,
                    day,
                  );
                  final key = AppDateUtils.dayKey(dt);
                  final selected = _selectedKeys.contains(key);
                  final existing = existingKeys[key];
                  final dotColor = switch (existing) {
                    AttendanceStatus.present => tokens.present,
                    AttendanceStatus.paidHoliday => tokens.holiday,
                    AttendanceStatus.halfDay => tokens.halfDay,
                    AttendanceStatus.absent => tokens.absent,
                    null => null,
                  };

                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        if (selected) {
                          _selectedKeys.remove(key);
                        } else {
                          _selectedKeys.add(key);
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: Express.fast,
                      decoration: BoxDecoration(
                        color: selected
                            ? scheme.primary.withValues(alpha: 0.22)
                            : scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? scheme.primary : tokens.cardBorder,
                          width: selected ? 1.6 : 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          if (dotColor != null)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          Center(
                            child: Text(
                              '$day',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: selected
                                    ? FontWeight.w900
                                    : FontWeight.w700,
                                color: selected
                                    ? scheme.primary
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  strings.onlyUnmarkedLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                value: _onlyUnmarked,
                onChanged: (v) => setState(() => _onlyUnmarked = v),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final s in [
                    (AttendanceStatus.present, 'P', tokens.present),
                    (AttendanceStatus.paidHoliday, 'PH', tokens.holiday),
                    (AttendanceStatus.halfDay, 'HD', tokens.halfDay),
                    (AttendanceStatus.absent, 'A', tokens.absent),
                  ])
                    ChoiceChip(
                      label: Text(
                        strings.statusText(s.$1),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _status == s.$1 ? s.$3 : null,
                        ),
                      ),
                      selected: _status == s.$1,
                      onSelected: (_) => setState(() {
                        _status = s.$1;
                        if (_status == AttendanceStatus.absent) {
                          _otHours = 0;
                        }
                      }),
                    ),
                ],
              ),
              if (_status == AttendanceStatus.present ||
                  _status == AttendanceStatus.halfDay ||
                  _status == AttendanceStatus.paidHoliday) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 7,
                  children: [
                    for (final hrs in [0.0, 1.0, 2.0, 3.0, 4.0])
                      ChoiceChip(
                        label: Text(hrs == 0 ? '0h OT' : '+${hrs.round()}h OT'),
                        selected: (_otHours - hrs).abs() < 0.01,
                        onSelected: (_) => setState(() => _otHours = hrs),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: effectiveCount > 0
                    ? () => _apply(attendance, settings)
                    : null,
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text(
                  strings.t('$effectiveCount दिन सेव करें', 'Save $effectiveCount Days', 'Save {0} Days', [effectiveCount]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
