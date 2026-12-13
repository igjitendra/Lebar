import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _nameCtrl = TextEditingController();
  final _baseRateCtrl = TextEditingController(text: '600');
  final _otRateCtrl = TextEditingController(text: '100');
  WageType _wageType = WageType.daily;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _baseRateCtrl.dispose();
    _otRateCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish({bool skip = false}) async {
    final settings = context.read<SettingsController>();
    final base = skip
        ? 600.0
        : (double.tryParse(_baseRateCtrl.text.trim()) ?? 600.0);
    final ot = skip
        ? 100.0
        : (double.tryParse(_otRateCtrl.text.trim()) ?? 100.0);

    await settings.completeOnboarding(
      languageCode: settings.languageCode,
      userName: skip ? '' : _nameCtrl.text,
      wageType: skip ? WageType.daily : _wageType,
      baseRate: base < 0 ? 0 : base,
      otRatePerHour: ot < 0 ? 0 : ot,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;
    final scheme = context.colors;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: 'hi', label: Text('हिंदी')),
                            ButtonSegment(value: 'en', label: Text('English')),
                          ],
                          selected: {settings.languageCode},
                          onSelectionChanged: (val) {
                            settings.setLanguage(val.first);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => _finish(skip: true),
                    child: Text(strings.skipForNow),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  LucideIcons.notebookPen,
                  size: 32,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                strings.welcomeTitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                strings.welcomeSubtitle,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: context.tokens.muted,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: strings.yourNameLabel,
                  hintText: strings.yourNameHint,
                  prefixIcon: const Icon(LucideIcons.userRound, size: 18),
                ),
              ),
              const SizedBox(height: 18),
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
                    child: _SetupOptionCard(
                      icon: LucideIcons.hammer,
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SetupOptionCard(
                      icon: LucideIcons.calendarDays,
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
              const SizedBox(height: 16),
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
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _finish,
                icon: const Icon(LucideIcons.arrowRight, size: 18),
                label: Text(strings.startApp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetupOptionCard extends StatelessWidget {
  const _SetupOptionCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.14)
              : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? scheme.primary : context.tokens.cardBorder,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? scheme.primary : context.tokens.muted,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: selected ? scheme.primary : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
