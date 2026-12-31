import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/core/i18n/app_languages.dart';
import 'package:lebar_book/core/widgets/locale_pickers.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/formatters.dart';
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
  static const _lastPage = 3;

  final _pageController = PageController();
  final _nameCtrl = TextEditingController();
  final _baseRateCtrl = TextEditingController(text: '600');
  final _otRateCtrl = TextEditingController(text: '100');

  int _page = 0;
  WageType _wageType = WageType.daily;
  MonthlyBasis _monthlyBasis = MonthlyBasis.calendarDays;
  OtRateMode _otMode = OtRateMode.fixedHourly;
  double _shiftHours = 8.0;
  bool _sundayPaidOff = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameCtrl.dispose();
    _baseRateCtrl.dispose();
    _otRateCtrl.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    HapticFeedback.lightImpact();
    _pageController.animateToPage(
      page.clamp(0, _lastPage),
      duration: Express.normal,
      curve: Express.settle,
    );
  }

  Future<void> _finish({bool skip = false}) async {
    final settings = context.read<SettingsController>();
    final base = skip
        ? 600.0
        : (double.tryParse(_baseRateCtrl.text.trim()) ??
              (_wageType == WageType.daily ? 600.0 : 18000.0));
    final ot = skip
        ? 100.0
        : (double.tryParse(_otRateCtrl.text.trim()) ?? 100.0);

    await settings.completeOnboarding(
      languageCode: settings.languageCode,
      userName: skip ? '' : _nameCtrl.text,
      wageType: skip ? WageType.daily : _wageType,
      baseRate: base < 0 ? 0 : base,
      otRatePerHour: ot < 0 ? 0 : ot,
      monthlyBasis: skip ? MonthlyBasis.calendarDays : _monthlyBasis,
      otRateMode: skip ? OtRateMode.fixedHourly : _otMode,
      shiftHours: skip ? 8.0 : _shiftHours,
      sundayPaidOff: skip ? false : _sundayPaidOff,
    );
  }

  double _previewMonthlyExample() {
    final now = DateTime.now();
    final base = double.tryParse(_baseRateCtrl.text.trim()) ?? 0;
    final ot = double.tryParse(_otRateCtrl.text.trim()) ?? 0;
    final dayRate = SalaryCalculator.effectiveDailyRate(
      wageType: _wageType,
      baseRate: base < 0 ? 0 : base,
      monthlyBasis: _monthlyBasis,
      year: now.year,
      month: now.month,
    );
    final otRate = SalaryCalculator.effectiveOtRate(
      wageType: _wageType,
      baseRate: base < 0 ? 0 : base,
      monthlyBasis: _monthlyBasis,
      otRateMode: _otMode,
      customOtRate: ot,
      shiftHours: _shiftHours,
      year: now.year,
      month: now.month,
    );
    return (26 * dayRate) + (10 * otRate);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;
    final accent = context.colors.primary;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _AmbientGlow(accent: accent, step: _page),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    _TopProgressBar(
                      page: _page,
                      last: _lastPage,
                      accent: accent,
                      languageCode: settings.languageCode,
                      skipLabel: strings.skipForNow,
                      onToggleLang: () =>
                          LocalePickerSheet.show(context, settings),
                      onSkip: () => _finish(skip: true),
                    ),
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const BouncingScrollPhysics(),
                        onPageChanged: (p) => setState(() => _page = p),
                        children: [
                          _WelcomeStep(accent: accent, strings: strings),
                          _StepLayout(
                            step: 1,
                            total: 3,
                            title: strings.onbStep1Title,
                            body: strings.onbStep1Body,
                            strings: strings,
                            preview: _AttendanceProofPreview(
                              hindi: strings.hindi,
                            ),
                          ),
                          _StepLayout(
                            step: 2,
                            total: 3,
                            title: strings.onbStep2Title,
                            body: strings.onbStep2Body,
                            strings: strings,
                            preview: _RoomSplitPreview(strings: strings),
                          ),
                          _SalarySetupStep(
                            strings: strings,
                            nameCtrl: _nameCtrl,
                            baseRateCtrl: _baseRateCtrl,
                            otRateCtrl: _otRateCtrl,
                            wageType: _wageType,
                            monthlyBasis: _monthlyBasis,
                            otMode: _otMode,
                            shiftHours: _shiftHours,
                            sundayPaidOff: _sundayPaidOff,
                            liveExampleTotal: _previewMonthlyExample(),
                            onWageTypeChanged: (next) {
                              setState(() {
                                final switchingToMonthly =
                                    _wageType != WageType.monthly &&
                                    next == WageType.monthly;
                                _wageType = next;
                                final current =
                                    double.tryParse(_baseRateCtrl.text) ?? 0;
                                if (next == WageType.daily && current >= 3000) {
                                  _baseRateCtrl.text = '600';
                                  _sundayPaidOff = false;
                                } else if (next == WageType.monthly) {
                                  if (current < 3000) {
                                    _baseRateCtrl.text = '14000';
                                  }
                                  if (switchingToMonthly) {
                                    _monthlyBasis = MonthlyBasis.calendarDays;
                                    if (_otMode == OtRateMode.fixedHourly) {
                                      _otMode = OtRateMode.single1x;
                                    }
                                    _sundayPaidOff = true;
                                  }
                                }
                              });
                            },
                            onBasisChanged: (b) =>
                                setState(() => _monthlyBasis = b),
                            onOtModeChanged: (m) => setState(() => _otMode = m),
                            onShiftChanged: (s) =>
                                setState(() => _shiftHours = s),
                            onSundayPaidChanged: (v) =>
                                setState(() => _sundayPaidOff = v),
                            onRatesTyped: () => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                      child: Row(
                        children: [
                          AnimatedSize(
                            duration: Express.quick,
                            curve: Express.settle,
                            child: _page == 0
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: ExpressSquish(
                                      haptic: true,
                                      onTap: () => _goTo(_page - 1),
                                      child: Container(
                                        width: 54,
                                        height: 54,
                                        decoration: BoxDecoration(
                                          color: context
                                              .colors
                                              .surfaceContainerHigh,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: context.tokens.cardBorder,
                                          ),
                                        ),
                                        child: Icon(
                                          LucideIcons.arrowLeft,
                                          size: 20,
                                          color: context.colors.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          Expanded(
                            child: ExpressSquish(
                              haptic: true,
                              onTap: () => _page == _lastPage
                                  ? _finish()
                                  : _goTo(_page + 1),
                              child: Container(
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: accent,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: accent.withValues(alpha: 0.28),
                                      blurRadius: 18,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: Express.fast,
                                    child: FittedBox(
                                      key: ValueKey(_page == _lastPage),
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            _page == _lastPage
                                                ? strings.startApp
                                                : strings.next,
                                            style: TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w800,
                                              color: context.colors.onPrimary,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            _page == _lastPage
                                                ? LucideIcons.check
                                                : LucideIcons.arrowRight,
                                            size: 18,
                                            color: context.colors.onPrimary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow({required this.accent, required this.step});

  final Color accent;
  final int step;

  @override
  Widget build(BuildContext context) {
    final alignment = switch (step) {
      0 => const Alignment(0.85, -0.88),
      1 => const Alignment(-0.75, -0.82),
      2 => const Alignment(0.75, -0.75),
      _ => const Alignment(0.0, -0.92),
    };
    return IgnorePointer(
      child: AnimatedContainer(
        duration: Express.slow,
        curve: Express.settle,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: alignment,
            radius: 1.15,
            colors: [
              accent.withValues(alpha: 0.16),
              accent.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopProgressBar extends StatelessWidget {
  const _TopProgressBar({
    required this.page,
    required this.last,
    required this.accent,
    required this.languageCode,
    required this.skipLabel,
    required this.onToggleLang,
    required this.onSkip,
  });

  final int page;
  final int last;
  final Color accent;
  final String languageCode;
  final String skipLabel;
  final VoidCallback onToggleLang;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 14, 4),
      child: Row(
        children: [
          for (var i = 0; i <= last; i++)
            Expanded(
              child: AnimatedContainer(
                duration: Express.quick,
                curve: Express.settle,
                margin: const EdgeInsets.only(right: 6),
                height: 4,
                decoration: BoxDecoration(
                  color: i <= page
                      ? accent
                      : context.tokens.muted.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          const SizedBox(width: 4),
          ActionChip(
            avatar: const Icon(LucideIcons.languages, size: 17),
            label: Text(
              AppLanguages.byCode(languageCode).nativeName,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            visualDensity: VisualDensity.compact,
            onPressed: onToggleLang,
          ),
          const SizedBox(width: 4),
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              skipLabel,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: context.tokens.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.accent, required this.strings});

  final Color accent;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (box.maxHeight - 32).clamp(0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Entrance(
                index: 0,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.34),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Icon(
                      LucideIcons.notebookPen,
                      size: 38,
                      color: context.colors.onPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Entrance(
                index: 1,
                child: Text(
                  strings.onbKicker.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: context.tokens.muted,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Entrance(
                index: 2,
                child: Text(
                  strings.welcomeTitle,
                  style: const TextStyle(
                    fontSize: 36,
                    height: 1.08,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.9,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Entrance(
                index: 3,
                child: Text(
                  strings.welcomeSubtitle,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.48,
                    color: context.tokens.muted,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Entrance(
                index: 4,
                child: Container(
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: context.tokens.cardBorder),
                  ),
                  child: Column(
                    children: [
                      _PromiseRow(
                        icon: LucideIcons.gift,
                        tint: context.tokens.present,
                        title: strings.onbFreeTitle,
                        body: strings.onbFreeBody,
                      ),
                      Divider(
                        height: 1,
                        indent: 54,
                        endIndent: 16,
                        color: context.tokens.cardBorder,
                      ),
                      _PromiseRow(
                        icon: LucideIcons.shieldCheck,
                        tint: context.tokens.proof,
                        title: strings.onbOfflineTitle,
                        body: strings.onbOfflineBody,
                      ),
                      Divider(
                        height: 1,
                        indent: 54,
                        endIndent: 16,
                        color: context.tokens.cardBorder,
                      ),
                      _PromiseRow(
                        icon: LucideIcons.hardDriveDownload,
                        tint: context.tokens.halfDay,
                        title: strings.onbBackupTitle,
                        body: strings.onbBackupBody,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromiseRow extends StatelessWidget {
  const _PromiseRow({
    required this.icon,
    required this.tint,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: tint),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.38,
                    color: context.tokens.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepLayout extends StatelessWidget {
  const _StepLayout({
    required this.step,
    required this.total,
    required this.title,
    required this.body,
    required this.strings,
    required this.preview,
  });

  final int step;
  final int total;
  final String title;
  final String body;
  final AppStrings strings;
  final Widget preview;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (box.maxHeight - 32).clamp(0, double.infinity),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Entrance(
                index: 0,
                child: Text(
                  strings.onbStepLabel(step, total),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: context.colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Entrance(
                index: 1,
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 29,
                    height: 1.12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Entrance(
                index: 2,
                child: Text(
                  body,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.48,
                    color: context.tokens.muted,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Entrance(
                index: 3,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: context.tokens.cardBorder),
                  ),
                  child: preview,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrowPop extends StatelessWidget {
  const _GrowPop({required this.index, required this.builder});

  final int index;
  final Widget Function(double value) builder;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return builder(1);
    final totalMs = 460 + index * 65;
    final start = (index * 65) / totalMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(start, 1, curve: Curves.easeOutBack),
      builder: (context, value, _) => builder(value),
    );
  }
}

class _AttendanceProofPreview extends StatelessWidget {
  const _AttendanceProofPreview({required this.hindi});

  final bool hindi;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final days = [
      (
        label: hindi ? 'सोम' : 'Mon',
        code: 'P',
        ot: '',
        color: tokens.present,
        dot: false,
      ),
      (
        label: hindi ? 'मंगल' : 'Tue',
        code: 'P',
        ot: '+2h',
        color: tokens.present,
        dot: true,
      ),
      (
        label: hindi ? 'बुध' : 'Wed',
        code: 'HD',
        ot: '',
        color: tokens.halfDay,
        dot: false,
      ),
      (
        label: hindi ? 'गुरु' : 'Thu',
        code: 'P',
        ot: '+4h',
        color: tokens.present,
        dot: true,
      ),
      (
        label: hindi ? 'शुक्र' : 'Fri',
        code: 'A',
        ot: '',
        color: tokens.absent,
        dot: false,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < days.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: _GrowPop(
                    index: i,
                    builder: (v) => Transform.scale(
                      scale: v.clamp(0.0, 1.15),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: days[i].color.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: days[i].color.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Stack(
                          children: [
                            if (days[i].dot)
                              Positioned(
                                top: -2,
                                right: 6,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: tokens.proof,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    days[i].label,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: tokens.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    days[i].code,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: days[i].color,
                                    ),
                                  ),
                                  if (days[i].ot.isNotEmpty)
                                    Text(
                                      days[i].ot,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: tokens.proof,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _GrowPop(
          index: 4,
          builder: (v) => Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tokens.cardBorder),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.camera, size: 18, color: tokens.proof),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            hindi
                                ? 'साइट की सेल्फी / हाजिरी रजिस्टर फोटो'
                                : 'Site Selfie / Attendance Register Proof',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    color: const Color(0xFF0E0E10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: const Text(
                      '13 Dec 2026 - 08:30 AM  |  Site B',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RoomSplitPreview extends StatelessWidget {
  const _RoomSplitPreview({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final hindi = strings.hindi;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GrowPop(
          index: 0,
          builder: (v) => Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.shoppingBag,
                    size: 16,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      hindi
                          ? 'राशन • राहुल ने दिए (3 में बंटा)'
                          : 'Ration • Paid by Rahul (Split 3)',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    AppFormatters.formatInr(900),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _GrowPop(
          index: 1,
          builder: (v) => Opacity(
            opacity: v.clamp(0.0, 1.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.carrot, size: 16, color: tokens.halfDay),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      hindi
                          ? 'सब्ज़ी • सोनू गांव गया (Excluded)'
                          : 'Sabzi • Sonu away (Excluded)',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    AppFormatters.formatInr(200),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _GrowPop(
          index: 3,
          builder: (v) => Transform.scale(
            scale: v.clamp(0.5, 1.05),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: tokens.present.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: tokens.present.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      hindi
                          ? 'अमित ➔ राहुल को ${AppFormatters.formatInr(200)} देगा'
                          : 'Amit pays Rahul ${AppFormatters.formatInr(200)}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.present,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      hindi ? 'चुकता ✓' : 'Paid ✓',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SalarySetupStep extends StatelessWidget {
  const _SalarySetupStep({
    required this.strings,
    required this.nameCtrl,
    required this.baseRateCtrl,
    required this.otRateCtrl,
    required this.wageType,
    required this.monthlyBasis,
    required this.otMode,
    required this.shiftHours,
    required this.sundayPaidOff,
    required this.liveExampleTotal,
    required this.onWageTypeChanged,
    required this.onBasisChanged,
    required this.onOtModeChanged,
    required this.onShiftChanged,
    required this.onSundayPaidChanged,
    required this.onRatesTyped,
  });

  final AppStrings strings;
  final TextEditingController nameCtrl;
  final TextEditingController baseRateCtrl;
  final TextEditingController otRateCtrl;
  final WageType wageType;
  final MonthlyBasis monthlyBasis;
  final OtRateMode otMode;
  final double shiftHours;
  final bool sundayPaidOff;
  final double liveExampleTotal;
  final ValueChanged<WageType> onWageTypeChanged;
  final ValueChanged<MonthlyBasis> onBasisChanged;
  final ValueChanged<OtRateMode> onOtModeChanged;
  final ValueChanged<double> onShiftChanged;
  final ValueChanged<bool> onSundayPaidChanged;
  final VoidCallback onRatesTyped;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final tokens = context.tokens;
    final now = DateTime.now();
    final parsedBase = double.tryParse(baseRateCtrl.text.trim()) ?? 0;
    final parsedOt = double.tryParse(otRateCtrl.text.trim()) ?? 0;
    final calcDaily = SalaryCalculator.effectiveDailyRate(
      wageType: wageType,
      baseRate: parsedBase < 0 ? 0 : parsedBase,
      monthlyBasis: monthlyBasis,
      year: now.year,
      month: now.month,
    );
    final calcOt = SalaryCalculator.effectiveOtRate(
      wageType: wageType,
      baseRate: parsedBase < 0 ? 0 : parsedBase,
      monthlyBasis: monthlyBasis,
      otRateMode: otMode,
      customOtRate: parsedOt,
      shiftHours: shiftHours,
      year: now.year,
      month: now.month,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.onbStepLabel(3, 3),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.onbStep3Title,
            style: const TextStyle(
              fontSize: 27,
              height: 1.12,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            strings.onbStep3Body,
            style: TextStyle(fontSize: 13.5, color: tokens.muted),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nameCtrl,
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
                child: _SetupOptionCard(
                  icon: LucideIcons.hammer,
                  label: strings.dailyWageShort,
                  selected: wageType == WageType.daily,
                  onTap: () => onWageTypeChanged(WageType.daily),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SetupOptionCard(
                  icon: LucideIcons.calendarDays,
                  label: strings.monthlySalaryShort,
                  selected: wageType == WageType.monthly,
                  onTap: () => onWageTypeChanged(WageType.monthly),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: baseRateCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => onRatesTyped(),
                  decoration: InputDecoration(
                    labelText: wageType == WageType.daily
                        ? strings.dailyRateLabel
                        : strings.monthlyRateLabel,
                  ),
                ),
              ),
              if (otMode == OtRateMode.fixedHourly) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: otRateCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => onRatesTyped(),
                    decoration: InputDecoration(labelText: strings.otRateLabel),
                  ),
                ),
              ],
            ],
          ),
          AnimatedSize(
            duration: Express.quick,
            curve: Express.settle,
            child: wageType == WageType.monthly
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final b in MonthlyBasis.values)
                              ChoiceChip(
                                label: Text(strings.wageBasisLabel(b)),
                                selected: monthlyBasis == b,
                                onSelected: (_) => onBasisChanged(b),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: sundayPaidOff
                                  ? tokens.holiday.withValues(alpha: 0.45)
                                  : tokens.cardBorder,
                            ),
                          ),
                          child: SwitchListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 0,
                            ),
                            title: Text(
                              strings.sundayPaidOffTitle,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            subtitle: Text(
                              strings.sundayPaidOffSub,
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.muted,
                              ),
                            ),
                            value: sundayPaidOff,
                            onChanged: onSundayPaidChanged,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 12),
          Text(
            strings.otModeTitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: tokens.muted,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 7,
            runSpacing: 6,
            children: [
              for (final m in OtRateMode.values)
                ChoiceChip(
                  label: Text(strings.otModeLabel(m)),
                  selected: otMode == m,
                  onSelected: (_) => onOtModeChanged(m),
                ),
            ],
          ),
          if (otMode != OtRateMode.fixedHourly) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              children: [
                for (final s in [8.0, 9.0, 10.0, 12.0])
                  ChoiceChip(
                    label: Text('${s.round()}h shift'),
                    selected: (shiftHours - s).abs() < 0.05,
                    onSelected: (_) => onShiftChanged(s),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.calculator, size: 17, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${strings.onbLiveExample(AppFormatters.formatInr(liveExampleTotal))} • '
                    '${AppFormatters.formatInr(calcDaily)}/${strings.t('द', 'd')} • '
                    'OT ${AppFormatters.formatInr(calcOt)}/h',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
    return ExpressSquish(
      haptic: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Express.fast,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.15)
              : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? scheme.primary : context.tokens.cardBorder,
            width: selected ? 1.7 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? LucideIcons.circleCheckBig : icon,
              size: 17,
              color: selected ? scheme.primary : context.tokens.muted,
            ),
            const SizedBox(width: 7),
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
