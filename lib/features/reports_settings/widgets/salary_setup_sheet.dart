import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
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

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsController>();
    _nameCtrl = TextEditingController(text: settings.userName);
    _baseRateCtrl = TextEditingController(
      text: settings.baseRate.toStringAsFixed(0),
    );
    _otRateCtrl = TextEditingController(
      text: settings.otRatePerHour.toStringAsFixed(0),
    );
    _wageType = settings.wageType;
    _monthlyBasis = settings.monthlyBasis;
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
    final base =
        double.tryParse(_baseRateCtrl.text.trim()) ?? settings.baseRate;
    final ot =
        double.tryParse(_otRateCtrl.text.trim()) ?? settings.otRatePerHour;
    await settings.updateSalaryProfile(
      userName: _nameCtrl.text,
      wageType: _wageType,
      baseRate: base < 0 ? 0 : base,
      otRatePerHour: ot < 0 ? 0 : ot,
      monthlyBasis: _monthlyBasis,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                  Icon(LucideIcons.wallet, color: context.colors.primary),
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
              const SizedBox(height: 16),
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
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.tokens.muted,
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
                        setState(() {
                          _wageType = WageType.monthly;
                          if ((double.tryParse(_baseRateCtrl.text) ?? 0) <
                              3000) {
                            _baseRateCtrl.text = '18000';
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _baseRateCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: _wageType == WageType.daily
                            ? strings.dailyRateLabel
                            : strings.monthlyRateLabel,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _otRateCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: strings.otRateLabel,
                      ),
                    ),
                  ),
                ],
              ),
              if (_wageType == WageType.monthly) ...[
                const SizedBox(height: 14),
                Text(
                  strings.monthlyDaysBasis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.tokens.muted,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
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
              const SizedBox(height: 20),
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
