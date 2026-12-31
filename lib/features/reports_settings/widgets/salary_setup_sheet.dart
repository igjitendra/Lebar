import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class SalarySetupSheet extends StatefulWidget {
  const SalarySetupSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const SalarySetupSheet(),
    );
  }

  @override
  State<SalarySetupSheet> createState() => _SalarySetupSheetState();
}

class _SalarySetupSheetState extends State<SalarySetupSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _baseRateCtrl;
  late final TextEditingController _otRateCtrl;
  late WageType _wageType;
  late MonthlyBasis _monthlyBasis;
  late OtRateMode _otMode;
  late double _shiftHours;
  late bool _sundayPaidOff;
  bool _applyToMonth = true;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsController>();
    final attendance = context.read<AttendanceController>();
    final worker = attendance.activeWorker;

    _nameCtrl = TextEditingController(text: worker?.name ?? settings.userName);
    _baseRateCtrl = TextEditingController(
      text: (worker?.baseRate ?? settings.baseRate).toStringAsFixed(0),
    );
    _otRateCtrl = TextEditingController(
      text: (worker?.otRatePerHour ?? settings.otRatePerHour).toStringAsFixed(
        0,
      ),
    );
    _wageType = worker?.wageType ?? settings.wageType;
    _monthlyBasis = worker?.monthlyBasis ?? settings.monthlyBasis;
    _otMode = worker?.otRateMode ?? settings.otRateMode;
    _shiftHours = worker?.shiftHours ?? settings.shiftHours;
    _sundayPaidOff = worker?.sundayPaidOff ?? settings.sundayPaidOff;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _baseRateCtrl.dispose();
    _otRateCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final settings = context.read<SettingsController>();
    final attendance = context.read<AttendanceController>();
    final strings = settings.strings;
    final worker = attendance.activeWorker;

    final fallbackBase = worker?.baseRate ?? settings.baseRate;
    final fallbackOt = worker?.otRatePerHour ?? settings.otRatePerHour;
    final base = double.tryParse(_baseRateCtrl.text.trim()) ?? fallbackBase;
    final ot = double.tryParse(_otRateCtrl.text.trim()) ?? fallbackOt;
    final cleanBase = base < 0 ? 0.0 : base;
    final cleanOt = ot < 0 ? 0.0 : ot;

    if (worker != null) {
      final cleanName = _nameCtrl.text.trim();
      await attendance.updateWorker(
        worker.copyWith(
          name: cleanName.isNotEmpty ? cleanName : worker.name,
          wageType: _wageType,
          baseRate: cleanBase,
          otRatePerHour: cleanOt,
          monthlyBasis: _monthlyBasis,
          otRateMode: _otMode,
          shiftHours: _shiftHours,
          sundayPaidOff: _sundayPaidOff,
        ),
      );
    } else {
      await settings.updateSalaryProfile(
        userName: _nameCtrl.text,
        wageType: _wageType,
        baseRate: cleanBase,
        otRatePerHour: cleanOt,
        monthlyBasis: _monthlyBasis,
        otRateMode: _otMode,
        shiftHours: _shiftHours,
        sundayPaidOff: _sundayPaidOff,
      );
    }

    final selMonth = attendance.selectedMonth;
    var updated = 0;
    if (_applyToMonth) {
      updated = await attendance.reapplyRatesForMonth(
        selMonth.year,
        selMonth.month,
        settings,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    if (updated > 0) {
      AppToast.show(context, strings.ratesUpdatedToast(updated));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final scheme = context.colors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final selMonth = attendance.selectedMonth;
    final monthEntriesCount = attendance
        .entriesForMonth(selMonth.year, selMonth.month)
        .length;
    final monthLabel = AppDateUtils.formatMonthYear(
      selMonth.year,
      selMonth.month,
      hindi: strings.hindi,
    );

    final parsedBase = double.tryParse(_baseRateCtrl.text.trim()) ?? 0.0;
    final parsedOt = double.tryParse(_otRateCtrl.text.trim()) ?? 0.0;
    final previewDaily = SalaryCalculator.effectiveDailyRate(
      wageType: _wageType,
      baseRate: parsedBase < 0 ? 0 : parsedBase,
      monthlyBasis: _monthlyBasis,
      year: selMonth.year,
      month: selMonth.month,
    );
    final previewHourly = SalaryCalculator.effectiveHourlyWage(
      wageType: _wageType,
      baseRate: parsedBase < 0 ? 0 : parsedBase,
      monthlyBasis: _monthlyBasis,
      year: selMonth.year,
      month: selMonth.month,
      shiftHours: _shiftHours,
    );
    final previewOtRate = SalaryCalculator.effectiveOtRate(
      wageType: _wageType,
      baseRate: parsedBase < 0 ? 0 : parsedBase,
      monthlyBasis: _monthlyBasis,
      otRateMode: _otMode,
      customOtRate: parsedOt,
      shiftHours: _shiftHours,
      year: selMonth.year,
      month: selMonth.month,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.wallet, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      strings.salarySettingsTitle,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: strings.yourNameLabel,
                  hintText: strings.yourNameHint,
                  prefixIcon: const Icon(LucideIcons.userRound, size: 18),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                strings.salaryModeTitle,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _ModeChoice(
                      label: strings.dailyWageShort,
                      selected: _wageType == WageType.daily,
                      onTap: () {
                        setState(() {
                          _wageType = WageType.daily;
                          if ((double.tryParse(_baseRateCtrl.text) ?? 0) >=
                              3000) {
                            _baseRateCtrl.text = '600';
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ModeChoice(
                      label: strings.monthlySalaryShort,
                      selected: _wageType == WageType.monthly,
                      onTap: () {
                        final switching = _wageType != WageType.monthly;
                        setState(() {
                          _wageType = WageType.monthly;
                          if (switching) {
                            _monthlyBasis = MonthlyBasis.calendarDays;
                            if (_otMode == OtRateMode.fixedHourly) {
                              _otMode = OtRateMode.single1x;
                            }
                            _sundayPaidOff = true;
                          }
                          if ((double.tryParse(_baseRateCtrl.text) ?? 0) <
                              3000) {
                            _baseRateCtrl.text = '14000';
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _baseRateCtrl,
                onChanged: (_) => setState(() {}),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: _wageType == WageType.daily
                      ? strings.dailyRateLabel
                      : strings.monthlyRateLabel,
                  prefixText: AppFormatters.currencyPrefix,
                ),
              ),
              if (_wageType == WageType.monthly) ...[
                const SizedBox(height: 12),
                Text(
                  strings.monthlyDaysBasis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.muted,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final basis in MonthlyBasis.values)
                      ChoiceChip(
                        label: Text(strings.wageBasisLabel(basis)),
                        selected: _monthlyBasis == basis,
                        onSelected: (_) =>
                            setState(() => _monthlyBasis = basis),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Text(
                strings.shiftHoursLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final s in [8.0, 9.0, 10.0, 12.0])
                    ChoiceChip(
                      label: Text('${s.round()}h'),
                      selected: (_shiftHours - s).abs() < 0.05,
                      onSelected: (_) => setState(() => _shiftHours = s),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                strings.otModeTitle,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final mode in OtRateMode.values)
                    ChoiceChip(
                      label: Text(strings.otModeLabel(mode)),
                      selected: _otMode == mode,
                      onSelected: (_) => setState(() => _otMode = mode),
                    ),
                ],
              ),
              if (_otMode == OtRateMode.fixedHourly) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _otRateCtrl,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: strings.otRateLabel,
                    prefixText: AppFormatters.currencyPrefix,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _sundayPaidOff
                        ? tokens.holiday.withValues(alpha: 0.45)
                        : tokens.cardBorder,
                  ),
                ),
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  title: Text(
                    strings.sundayPaidOffTitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    strings.sundayPaidOffSub,
                    style: TextStyle(fontSize: 11.5, color: tokens.muted),
                  ),
                  value: _sundayPaidOff,
                  onChanged: (v) => setState(() => _sundayPaidOff = v),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.t('लाइव रेट गणना ($monthLabel)', 'Calculated Rates ($monthLabel)', 'Calculated Rates ({0})', [monthLabel]),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.t('1 दिन = ${AppFormatters.formatInr(previewDaily)} • '
                                '1 घंटा = ${AppFormatters.formatInr(previewHourly)} • '
                                'OT = ${AppFormatters.formatInr(previewOtRate)}/घं', '1 Day = ${AppFormatters.formatInr(previewDaily)} • '
                                '1 Hour = ${AppFormatters.formatInr(previewHourly)} • '
                                'OT = ${AppFormatters.formatInr(previewOtRate)}/hr', '1 Day = {0} • 1 Hour = {1} • OT = {2}/hr', [AppFormatters.formatInr(previewDaily), AppFormatters.formatInr(previewHourly), AppFormatters.formatInr(previewOtRate)]),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (_wageType == WageType.monthly &&
                        _monthlyBasis == MonthlyBasis.calendarDays &&
                        parsedBase > 0) ...[
                      const SizedBox(height: 5),
                      Builder(
                        builder: (_) {
                          final cleanBase = parsedBase < 0 ? 0.0 : parsedBase;
                          final d31 = SalaryCalculator.effectiveDailyRate(
                            wageType: WageType.monthly,
                            baseRate: cleanBase,
                            monthlyBasis: MonthlyBasis.calendarDays,
                            year: 2026,
                            month: 1,
                          );
                          final ot31 = SalaryCalculator.effectiveOtRate(
                            wageType: WageType.monthly,
                            baseRate: cleanBase,
                            monthlyBasis: MonthlyBasis.calendarDays,
                            otRateMode: _otMode,
                            customOtRate: parsedOt,
                            shiftHours: _shiftHours,
                            year: 2026,
                            month: 1,
                          );
                          final d28 = SalaryCalculator.effectiveDailyRate(
                            wageType: WageType.monthly,
                            baseRate: cleanBase,
                            monthlyBasis: MonthlyBasis.calendarDays,
                            year: 2026,
                            month: 2,
                          );
                          final ot28 = SalaryCalculator.effectiveOtRate(
                            wageType: WageType.monthly,
                            baseRate: cleanBase,
                            monthlyBasis: MonthlyBasis.calendarDays,
                            otRateMode: _otMode,
                            customOtRate: parsedOt,
                            shiftHours: _shiftHours,
                            year: 2026,
                            month: 2,
                          );
                          return Text(
                            strings.t('31 दिन: ${AppFormatters.formatInr(d31)}/द (OT ${AppFormatters.formatInr(ot31)}/h) • 28 दिन: ${AppFormatters.formatInr(d28)}/द (OT ${AppFormatters.formatInr(ot28)}/h)', '31d: ${AppFormatters.formatInr(d31)}/d (OT ${AppFormatters.formatInr(ot31)}/h) • 28d: ${AppFormatters.formatInr(d28)}/d (OT ${AppFormatters.formatInr(ot28)}/h)', '31d: {0}/d (OT {1}/h) • 28d: {2}/d (OT {3}/h)', [AppFormatters.formatInr(d31), AppFormatters.formatInr(ot31), AppFormatters.formatInr(d28), AppFormatters.formatInr(ot28)]),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: tokens.muted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              if (monthEntriesCount > 0) ...[
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: tokens.cardBorder),
                  ),
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 2,
                    ),
                    title: Text(
                      strings.applyRateToMonthTitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    subtitle: Text(
                      strings.applyRateToMonthSub(
                        monthLabel,
                        monthEntriesCount,
                      ),
                      style: TextStyle(fontSize: 11.5, color: tokens.muted),
                    ),
                    value: _applyToMonth,
                    onChanged: (v) => setState(() => _applyToMonth = v),
                  ),
                ),
              ],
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

class _ModeChoice extends StatelessWidget {
  const _ModeChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.14)
              : scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : context.tokens.cardBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              Icon(LucideIcons.check, size: 16, color: scheme.primary),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: selected ? scheme.primary : scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
