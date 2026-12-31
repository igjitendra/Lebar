import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/core/widgets/photo_viewer_page.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lebar_book/services/photo_proof_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class DayEntrySheet extends StatefulWidget {
  const DayEntrySheet({
    super.key,
    required this.date,
    this.existing,
    this.autoFocusAdvance = false,
  });

  final DateTime date;
  final AttendanceEntry? existing;
  final bool autoFocusAdvance;

  static Future<void> show(
    BuildContext context, {
    required DateTime date,
    AttendanceEntry? existing,
    bool autoFocusAdvance = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => DayEntrySheet(
        date: date,
        existing: existing,
        autoFocusAdvance: autoFocusAdvance,
      ),
    );
  }

  @override
  State<DayEntrySheet> createState() => _DayEntrySheetState();
}

class _DayEntrySheetState extends State<DayEntrySheet> {
  late AttendanceStatus _status;
  late final TextEditingController _otCtrl;
  late final TextEditingController _advanceCtrl;
  late final TextEditingController _noteCtrl;
  late final TextEditingController _customDailyCtrl;
  late final TextEditingController _customOtCtrl;
  late List<String> _photos;
  bool _processingPhoto = false;
  bool _editDayRates = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final settings = context.read<SettingsController>();
    final attendance = context.read<AttendanceController>();
    final defaultDaily = (e != null && e.dailyRateSnapshot > 0)
        ? e.dailyRateSnapshot
        : attendance.effectiveDailyRateForActive(
            widget.date.year,
            widget.date.month,
            settings,
          );
    final defaultOt = (e != null && e.otRateSnapshot > 0)
        ? e.otRateSnapshot
        : attendance.effectiveOtRateForActive(
            widget.date.year,
            widget.date.month,
            settings,
          );

    final rates = attendance.activeRates(settings);
    _status =
        e?.status ??
        ((rates.sundayPaidOff && widget.date.weekday == DateTime.sunday)
            ? AttendanceStatus.paidHoliday
            : AttendanceStatus.present);
    _otCtrl = TextEditingController(
      text: (e != null && e.otHours > 0) ? _trimNum(e.otHours) : '0',
    );
    _advanceCtrl = TextEditingController(
      text: (e != null && e.advanceAmount > 0) ? _trimNum(e.advanceAmount) : '',
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _customDailyCtrl = TextEditingController(text: _trimNum(defaultDaily));
    _customOtCtrl = TextEditingController(text: _trimNum(defaultOt));
    _photos = List<String>.from(e?.photoPaths ?? const []);
  }

  String _trimNum(double v) {
    final rounded = (v * 100).round() / 100.0;
    if ((rounded - rounded.roundToDouble()).abs() < 0.005) {
      return rounded.round().toString();
    }
    if (((rounded * 10) - (rounded * 10).roundToDouble()).abs() < 0.05) {
      return rounded.toStringAsFixed(1);
    }
    return rounded.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _otCtrl.dispose();
    _advanceCtrl.dispose();
    _noteCtrl.dispose();
    _customDailyCtrl.dispose();
    _customOtCtrl.dispose();
    super.dispose();
  }

  void _setOtHours(double hours) {
    HapticFeedback.selectionClick();
    setState(() {
      _otCtrl.text = _trimNum(hours.clamp(0, 24));
      if (hours > 0 && _status == AttendanceStatus.absent) {
        _status = AttendanceStatus.present;
      }
    });
  }

  void _addAdvance(double add) {
    HapticFeedback.selectionClick();
    final curr = double.tryParse(_advanceCtrl.text.trim()) ?? 0;
    setState(() {
      _advanceCtrl.text = _trimNum(curr + add);
    });
  }

  Future<void> _capturePhoto(ImageSource source) async {
    final strings = context.read<SettingsController>().strings;
    setState(() => _processingPhoto = true);
    try {
      final path = await PhotoProofService.captureAndStamp(
        source: source,
        folderName: 'proofs',
        tag: _noteCtrl.text.trim().isNotEmpty
            ? _noteCtrl.text.trim()
            : _status.shortCode,
      );
      if (!mounted) return;
      if (path != null) {
        setState(() => _photos.add(path));
        AppToast.show(context, strings.photoAdded);
      }
    } catch (_) {
      if (mounted) AppToast.show(context, strings.photoFailed, isError: true);
    } finally {
      if (mounted) setState(() => _processingPhoto = false);
    }
  }

  Future<void> _save() async {
    final settings = context.read<SettingsController>();
    final attendance = context.read<AttendanceController>();
    final ot = double.tryParse(_otCtrl.text.trim()) ?? 0;
    final adv = double.tryParse(_advanceCtrl.text.trim()) ?? 0;
    final customDaily = _editDayRates
        ? double.tryParse(_customDailyCtrl.text.trim())
        : null;
    final customOt = _editDayRates
        ? double.tryParse(_customOtCtrl.text.trim())
        : null;

    await attendance.saveEntry(
      date: widget.date,
      status: _status,
      otHours: ot,
      advanceAmount: adv,
      note: _noteCtrl.text,
      photoPaths: _photos,
      settings: settings,
      customDailyRate: customDaily,
      customOtRate: customOt,
    );
    if (mounted) {
      AppReviewService.triggerFromContext(context);
      Navigator.of(context).pop();
    }
  }

  Future<void> _clearDay() async {
    final attendance = context.read<AttendanceController>();
    await attendance.deleteEntry(widget.date);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final scheme = context.colors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final dateTitle =
        '${AppDateUtils.formatShortDate(widget.date, hindi: strings.hindi)} • '
        '${AppDateUtils.weekdayShort(widget.date, hindi: strings.hindi)}';

    final existing = widget.existing;
    final rates = attendance.activeRates(settings);
    final fallbackDaily = (existing != null && existing.dailyRateSnapshot > 0)
        ? existing.dailyRateSnapshot
        : attendance.effectiveDailyRateForActive(
            widget.date.year,
            widget.date.month,
            settings,
          );
    final fallbackOt = (existing != null && existing.otRateSnapshot > 0)
        ? existing.otRateSnapshot
        : attendance.effectiveOtRateForActive(
            widget.date.year,
            widget.date.month,
            settings,
          );

    final activeDaily = _editDayRates
        ? (double.tryParse(_customDailyCtrl.text.trim()) ?? fallbackDaily)
        : fallbackDaily;
    final activeOtRate = _editDayRates
        ? (double.tryParse(_customOtCtrl.text.trim()) ?? fallbackOt)
        : fallbackOt;

    final otHours = (double.tryParse(_otCtrl.text.trim()) ?? 0).clamp(
      0.0,
      24.0,
    );
    final advance = (double.tryParse(_advanceCtrl.text.trim()) ?? 0).clamp(
      0.0,
      double.infinity,
    );
    final preview = SalaryCalculator.previewDayBreakdown(
      status: _status,
      otHours: otHours,
      advanceAmount: advance,
      dailyRate: activeDaily,
      otRate: activeOtRate,
    );

    final halfShift = ((rates.shiftHours / 2) * 2).round() / 2.0;
    final fullShift = rates.shiftHours;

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
                  Expanded(
                    child: Text(
                      dateTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (widget.existing != null)
                    TextButton.icon(
                      onPressed: _clearDay,
                      icon: Icon(
                        LucideIcons.trash2,
                        size: 16,
                        color: tokens.absent,
                      ),
                      label: Text(
                        strings.clearEntry,
                        style: TextStyle(color: tokens.absent),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                strings.statusLabel,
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
                    child: _StatusChip(
                      icon: LucideIcons.circleCheckBig,
                      label: strings.present,
                      color: tokens.present,
                      selected: _status == AttendanceStatus.present,
                      onTap: () =>
                          setState(() => _status = AttendanceStatus.present),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatusChip(
                      icon: LucideIcons.clock,
                      label: strings.halfDay,
                      color: tokens.halfDay,
                      selected: _status == AttendanceStatus.halfDay,
                      onTap: () =>
                          setState(() => _status = AttendanceStatus.halfDay),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _StatusChip(
                      icon: LucideIcons.calendarCheck,
                      label: strings.paidHoliday,
                      color: tokens.holiday,
                      selected: _status == AttendanceStatus.paidHoliday,
                      onTap: () {
                        setState(() {
                          _status = AttendanceStatus.paidHoliday;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatusChip(
                      icon: LucideIcons.x,
                      label: strings.absent,
                      color: tokens.absent,
                      selected: _status == AttendanceStatus.absent,
                      onTap: () {
                        setState(() {
                          _status = AttendanceStatus.absent;
                          _otCtrl.text = '0';
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _editDayRates = !_editDayRates),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _editDayRates ? scheme.primary : tokens.cardBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.wallet, size: 17, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          strings.t('रेट: ${AppFormatters.formatInr(activeDaily)}/दिन • OT ${AppFormatters.formatInr(activeOtRate)}/घं', 'Rate: ${AppFormatters.formatInr(activeDaily)}/d • OT ${AppFormatters.formatInr(activeOtRate)}/h', 'Rate: {0}/d • OT {1}/h', [AppFormatters.formatInr(activeDaily), AppFormatters.formatInr(activeOtRate)]),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Text(
                        _editDayRates ? strings.done : strings.edit,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: Express.quick,
                curve: Express.settle,
                child: _editDayRates
                    ? Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _customDailyCtrl,
                                onChanged: (_) => setState(() {}),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  labelText: strings.dailyRateLabel,
                                  prefixText: AppFormatters.currencyPrefix,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _customOtCtrl,
                                onChanged: (_) => setState(() {}),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: InputDecoration(
                                  labelText: strings.otRateLabel,
                                  prefixText: AppFormatters.currencyPrefix,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              if ((widget.date.weekday == DateTime.sunday &&
                      rates.sundayPaidOff) ||
                  _status == AttendanceStatus.paidHoliday) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.holiday.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: tokens.holiday.withValues(alpha: 0.30),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.sparkles,
                        size: 15,
                        color: tokens.holiday,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          strings.sundayPaidBanner,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.holiday,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _status == AttendanceStatus.paidHoliday
                          ? strings.holidayDutyOtLabel
                          : strings.otHoursLabel,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.muted,
                      ),
                    ),
                  ),
                  if (otHours > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.proof.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${AppFormatters.formatHoursVerbose(otHours, hindi: strings.hindi)} = ${AppFormatters.formatInr(preview.otPay)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: tokens.proof,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final hrs in <double>{
                    0.0,
                    1.0,
                    2.0,
                    3.0,
                    halfShift,
                    fullShift,
                  })
                    ChoiceChip(
                      label: Text(
                        hrs == 0
                            ? '0h'
                            : hrs == halfShift && halfShift >= 4
                            ? '+${_trimNum(hrs)}h (½)'
                            : hrs == fullShift
                            ? '+${_trimNum(hrs)}h (1d)'
                            : '+${_trimNum(hrs)}h',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      selected: (otHours - hrs).abs() < 0.01,
                      onSelected: (_) => _setOtHours(hrs),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => _setOtHours(otHours - 0.5),
                    tooltip: '-30m',
                    icon: const Icon(LucideIcons.minus, size: 18),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _otCtrl,
                      onChanged: (_) => setState(() {}),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: strings.customOtHint,
                        suffixText: 'hrs',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filledTonal(
                    onPressed: () => _setOtHours(otHours + 0.5),
                    tooltip: '+30m',
                    icon: const Icon(LucideIcons.plus, size: 18),
                  ),
                  const SizedBox(width: 6),
                  ActionChip(
                    label: const Text(
                      '+15m',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onPressed: () => _setOtHours(otHours + 0.25),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _advanceCtrl,
                autofocus: widget.autoFocusAdvance,
                onChanged: (_) => setState(() {}),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: strings.advanceKharchi,
                  hintText: '0',
                  prefixText: AppFormatters.currencyPrefix,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final amt in [100.0, 200.0, 500.0, 1000.0])
                    ActionChip(
                      label: Text('+${AppFormatters.currencySymbol}${amt.round()}'),
                      onPressed: () => _addAdvance(amt),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: strings.noteLabel,
                  hintText: strings.noteHint,
                  prefixIcon: const Icon(LucideIcons.notebookText, size: 18),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                strings.photoProof,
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
                    child: OutlinedButton.icon(
                      onPressed: _processingPhoto
                          ? null
                          : () => _capturePhoto(ImageSource.camera),
                      icon: const Icon(LucideIcons.camera, size: 17),
                      label: Text(
                        strings.takePhoto,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _processingPhoto
                          ? null
                          : () => _capturePhoto(ImageSource.gallery),
                      icon: const Icon(LucideIcons.imagePlus, size: 17),
                      label: Text(
                        strings.fromGallery,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              if (_processingPhoto)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.processingPhoto,
                          style: TextStyle(fontSize: 12.5, color: tokens.muted),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_photos.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 86,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _photos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, idx) {
                      final path = _photos[idx];
                      final file = File(path);
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => PhotoViewerPage(
                                    filePath: path,
                                    heroTag: path,
                                    title: dateTitle,
                                    onDelete: () {
                                      setState(() => _photos.removeAt(idx));
                                      PhotoProofService.deletePhotoIfExists(
                                        path,
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                            child: Hero(
                              tag: path,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: file.existsSync()
                                    ? Image.file(
                                        file,
                                        width: 84,
                                        height: 84,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 84,
                                        height: 84,
                                        color: scheme.surfaceContainerHigh,
                                        child: const Icon(LucideIcons.imageOff),
                                      ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: -6,
                            right: -6,
                            child: GestureDetector(
                              onTap: () {
                                setState(() => _photos.removeAt(idx));
                                PhotoProofService.deletePhotoIfExists(path);
                              },
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: tokens.absent,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  LucideIcons.x,
                                  size: 15,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.liveReceiptTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppFormatters.formatInr(preview.netEarnings),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: preview.netEarnings >= 0
                                ? scheme.primary
                                : tokens.absent,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.t('बेस ${AppFormatters.formatInr(preview.basePay)} + OT ${AppFormatters.formatInr(preview.otPay)} − एडवांस ${AppFormatters.formatInr(preview.advanceAmount)}', 'Base ${AppFormatters.formatInr(preview.basePay)} + OT ${AppFormatters.formatInr(preview.otPay)} − Advance ${AppFormatters.formatInr(preview.advanceAmount)}', 'Base {0} + OT {1} − Advance {2}', [AppFormatters.formatInr(preview.basePay), AppFormatters.formatInr(preview.otPay), AppFormatters.formatInr(preview.advanceAmount)]),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _processingPhoto ? null : _save,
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

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExpressSquish(
      haptic: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Express.fast,
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.2)
              : context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : context.tokens.cardBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? color : context.tokens.muted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: selected ? color : context.colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
