import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/data/worker_profile.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_share_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ContractorTeamSheet extends StatelessWidget {
  const ContractorTeamSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const ContractorTeamSheet(),
    );
  }

  void _shareTeamPayroll(
    BuildContext context,
    AttendanceController attendance,
    SettingsController settings,
  ) {
    final s = settings.strings;
    final m = attendance.selectedMonth;
    final monthTitle = AppDateUtils.formatMonthYear(
      m.year,
      m.month,
      hindi: s.hindi,
    );
    final total = attendance.teamPayrollNetForMonth(m.year, m.month, settings);
    final buf = StringBuffer()
      ..writeln('*${s.teamContractorTitle} • $monthTitle*')
      ..writeln('${s.totalPayrollLabel}: *${AppFormatters.formatInr(total)}*')
      ..writeln('');
    for (final w in attendance.workers) {
      final sum = attendance.summarizeMonth(
        m.year,
        m.month,
        settings,
        workerId: w.workerId,
      );
      buf.writeln(
        '• ${w.name}${w.role.isNotEmpty ? ' (${w.role})' : ''}: '
        '${sum.equivalentDays.toStringAsFixed(1)}d, '
        'OT ${AppFormatters.formatHours(sum.totalOtHours)}, '
        'Adv ${AppFormatters.formatInr(sum.totalAdvance)} ➔ *${AppFormatters.formatInr(sum.netPayable)}*',
      );
    }
    buf
      ..writeln('')
      ..writeln(AppShareService.textShareFooter(hindi: s.hindi));
    Share.share(buf.toString().trim());
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final scheme = context.colors;

    final month = attendance.selectedMonth;
    final monthLabel = AppDateUtils.formatMonthYear(
      month.year,
      month.month,
      hindi: strings.hindi,
    );
    final workers = attendance.workers;
    final totalPayroll = attendance.teamPayrollNetForMonth(
      month.year,
      month.month,
      settings,
    );
    final today = AppDateUtils.dateOnly(DateTime.now());
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.users, size: 20, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      strings.teamContractorTitle,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _WorkerEditorSheet.show(context),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(LucideIcons.userPlus, size: 17),
                    label: Text(
                      strings.addWorkerLabel,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${strings.totalPayrollLabel} • $monthLabel',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${AppFormatters.formatInr(totalPayroll)}  •  ${workers.length}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: scheme.primary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (workers.isNotEmpty)
                      IconButton.filledTonal(
                        onPressed: () =>
                            _shareTeamPayroll(context, attendance, settings),
                        icon: const Icon(LucideIcons.share2, size: 18),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ExpressCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                radius: 16,
                borderColor: attendance.isSelfLedger
                    ? scheme.primary
                    : tokens.cardBorder,
                haptic: true,
                onTap: () {
                  attendance.selectWorker('');
                  Navigator.of(context).pop();
                },
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.userRound,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        settings.userName.isNotEmpty
                            ? '${settings.userName} (${strings.myLedgerLabel})'
                            : strings.myLedgerLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (attendance.isSelfLedger)
                      Icon(
                        LucideIcons.circleCheckBig,
                        size: 18,
                        color: scheme.primary,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: workers.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 22),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.hammer,
                                size: 32,
                                color: tokens.muted,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                strings.hindi
                                    ? 'टीम के मजदूर जोड़ें व रोज़ की हाजिरी लगाएँ'
                                    : 'Add site workers for fast daily roll-call',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: tokens.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: workers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final w = workers[idx];
                          final sum = attendance.summarizeMonth(
                            month.year,
                            month.month,
                            settings,
                            workerId: w.workerId,
                          );
                          final todayEntry = attendance.entryForDate(
                            today,
                            workerId: w.workerId,
                          );
                          final isSelected =
                              attendance.activeWorkerId == w.workerId;

                          return ExpressCard(
                            padding: const EdgeInsets.all(12),
                            radius: 18,
                            borderColor: isSelected
                                ? scheme.primary
                                : tokens.cardBorder,
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: scheme.primary
                                          .withValues(alpha: 0.14),
                                      child: Text(
                                        w.name.isNotEmpty
                                            ? w.name[0].toUpperCase()
                                            : 'W',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                          color: scheme.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          attendance.selectWorker(w.workerId);
                                          Navigator.of(context).pop();
                                        },
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              w.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            Text(
                                              '${w.role.isNotEmpty ? '${w.role} • ' : ''}'
                                              '${sum.equivalentDays.toStringAsFixed(1)}d • '
                                              'OT ${AppFormatters.formatHours(sum.totalOtHours)}',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                color: tokens.muted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          AppFormatters.formatInr(
                                            sum.netPayable,
                                          ),
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w900,
                                            color: scheme.primary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            GestureDetector(
                                              onTap: () =>
                                                  _WorkerEditorSheet.show(
                                                    context,
                                                    existing: w,
                                                  ),
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  4,
                                                ),
                                                child: Icon(
                                                  LucideIcons.pencil,
                                                  size: 17,
                                                  color: tokens.muted,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            GestureDetector(
                                              onTap: () {
                                                attendance.selectWorker(
                                                  w.workerId,
                                                );
                                                Navigator.of(context).pop();
                                              },
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  4,
                                                ),
                                                child: Icon(
                                                  LucideIcons.calendarDays,
                                                  size: 18,
                                                  color: scheme.primary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 9),
                                Row(
                                  children: [
                                    for (final btn in [
                                      (
                                        AttendanceStatus.present,
                                        'P',
                                        tokens.present,
                                      ),
                                      (
                                        AttendanceStatus.halfDay,
                                        'HD',
                                        tokens.halfDay,
                                      ),
                                      (
                                        AttendanceStatus.paidHoliday,
                                        'PH',
                                        tokens.holiday,
                                      ),
                                      (
                                        AttendanceStatus.absent,
                                        'A',
                                        tokens.absent,
                                      ),
                                    ])
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            right: 5,
                                          ),
                                          child: _RollCallPill(
                                            label: btn.$2,
                                            color: btn.$3,
                                            selected:
                                                todayEntry?.status == btn.$1,
                                            onTap: () {
                                              HapticFeedback.selectionClick();
                                              attendance.quickMarkToday(
                                                btn.$1,
                                                settings,
                                                workerId: w.workerId,
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    _RollCallPill(
                                      label: '+1h',
                                      color: tokens.proof,
                                      selected: (todayEntry?.otHours ?? 0) > 0,
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        attendance.quickAddTodayOt(
                                          1,
                                          settings,
                                          workerId: w.workerId,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RollCallPill extends StatelessWidget {
  const _RollCallPill({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExpressSquish(
      scale: 0.94,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.22)
              : context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? color : context.tokens.cardBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: selected ? color : context.colors.onSurface,
          ),
        ),
      ),
    );
  }
}

class _WorkerEditorSheet extends StatefulWidget {
  const _WorkerEditorSheet({this.existing});

  final WorkerProfile? existing;

  static Future<void> show(BuildContext context, {WorkerProfile? existing}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _WorkerEditorSheet(existing: existing),
    );
  }

  @override
  State<_WorkerEditorSheet> createState() => _WorkerEditorSheetState();
}

class _WorkerEditorSheetState extends State<_WorkerEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _roleCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _otCtrl;
  late WageType _wageType;
  late MonthlyBasis _monthlyBasis;
  late OtRateMode _otMode;
  late double _shiftHours;
  late bool _sundayPaidOff;

  @override
  void initState() {
    super.initState();
    final w = widget.existing;
    _nameCtrl = TextEditingController(text: w?.name ?? '');
    _roleCtrl = TextEditingController(text: w?.role ?? '');
    _rateCtrl = TextEditingController(
      text: (w?.baseRate ?? 600).toStringAsFixed(0),
    );
    _otCtrl = TextEditingController(
      text: (w?.otRatePerHour ?? 100).toStringAsFixed(0),
    );
    _wageType = w?.wageType ?? WageType.daily;
    _monthlyBasis = w?.monthlyBasis ?? MonthlyBasis.calendarDays;
    _otMode = w?.otRateMode ?? OtRateMode.fixedHourly;
    _shiftHours = w?.shiftHours ?? 8.0;
    _sundayPaidOff = w?.sundayPaidOff ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _rateCtrl.dispose();
    _otCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final attendance = context.read<AttendanceController>();
    final rate = double.tryParse(_rateCtrl.text.trim()) ?? 600;
    final ot = double.tryParse(_otCtrl.text.trim()) ?? 100;

    if (widget.existing == null) {
      await attendance.addWorker(
        name: name,
        role: _roleCtrl.text,
        wageType: _wageType,
        baseRate: rate,
        otRatePerHour: ot,
        monthlyBasis: _monthlyBasis,
        otRateMode: _otMode,
        shiftHours: _shiftHours,
        sundayPaidOff: _sundayPaidOff,
      );
    } else {
      await attendance.updateWorker(
        widget.existing!.copyWith(
          name: name,
          role: _roleCtrl.text.trim(),
          wageType: _wageType,
          baseRate: rate,
          otRatePerHour: ot,
          monthlyBasis: _monthlyBasis,
          otRateMode: _otMode,
          shiftHours: _shiftHours,
          sundayPaidOff: _sundayPaidOff,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.existing == null
                          ? strings.addWorkerLabel
                          : strings.editWorkerLabel,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (widget.existing != null)
                    IconButton(
                      onPressed: () async {
                        await context.read<AttendanceController>().deleteWorker(
                          widget.existing!.workerId,
                        );
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: Icon(
                        LucideIcons.trash2,
                        color: context.tokens.absent,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: strings.memberNameHint,
                  hintText: strings.workerNameHint,
                  prefixIcon: const Icon(LucideIcons.userRound, size: 17),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _roleCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: strings.optional,
                  hintText: strings.workerRoleHint,
                  prefixIcon: const Icon(LucideIcons.hammer, size: 17),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(strings.dailyWageShort),
                    selected: _wageType == WageType.daily,
                    onSelected: (_) => setState(() {
                      _wageType = WageType.daily;
                      if ((double.tryParse(_rateCtrl.text) ?? 0) >= 3000) {
                        _rateCtrl.text = '600';
                      }
                    }),
                  ),
                  ChoiceChip(
                    label: Text(strings.monthlySalaryShort),
                    selected: _wageType == WageType.monthly,
                    onSelected: (_) => setState(() {
                      final switching = _wageType != WageType.monthly;
                      _wageType = WageType.monthly;
                      if (switching) {
                        _monthlyBasis = MonthlyBasis.calendarDays;
                        if (_otMode == OtRateMode.fixedHourly) {
                          _otMode = OtRateMode.single1x;
                        }
                        _sundayPaidOff = true;
                      }
                      if ((double.tryParse(_rateCtrl.text) ?? 0) < 3000) {
                        _rateCtrl.text = '14000';
                      }
                    }),
                  ),
                ],
              ),
              if (_wageType == WageType.monthly) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: [
                    for (final b in MonthlyBasis.values)
                      ChoiceChip(
                        label: Text(strings.wageBasisLabel(b)),
                        selected: _monthlyBasis == b,
                        onSelected: (_) => setState(() => _monthlyBasis = b),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _rateCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: _wageType == WageType.daily
                            ? strings.dailyRateLabel
                            : strings.monthlyRateLabel,
                        prefixText: '₹ ',
                      ),
                    ),
                  ),
                  if (_otMode == OtRateMode.fixedHourly) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _otCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: strings.otRateLabel,
                          prefixText: '₹ ',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                children: [
                  for (final m in OtRateMode.values)
                    ChoiceChip(
                      label: Text(strings.otModeLabel(m)),
                      selected: _otMode == m,
                      onSelected: (_) => setState(() => _otMode = m),
                    ),
                ],
              ),
              if (_otMode != OtRateMode.fixedHourly) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 7,
                  children: [
                    for (final s in [8.0, 9.0, 10.0, 12.0])
                      ChoiceChip(
                        label: Text('${s.round()}h'),
                        selected: (_shiftHours - s).abs() < 0.05,
                        onSelected: (_) => setState(() => _shiftHours = s),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  strings.sundayPaidOffTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  strings.sundayPaidOffSub,
                  style: const TextStyle(fontSize: 11),
                ),
                value: _sundayPaidOff,
                onChanged: (v) => setState(() => _sundayPaidOff = v),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text(strings.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
