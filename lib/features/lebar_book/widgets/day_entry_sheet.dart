import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/core/widgets/photo_viewer_page.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/photo_proof_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class DayEntrySheet extends StatefulWidget {
  const DayEntrySheet({super.key, required this.date, this.existing});

  final DateTime date;
  final AttendanceEntry? existing;

  static Future<void> show(
    BuildContext context, {
    required DateTime date,
    AttendanceEntry? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => DayEntrySheet(date: date, existing: existing),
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
  late List<String> _photos;
  bool _processingPhoto = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _status = e?.status ?? AttendanceStatus.present;
    _otCtrl = TextEditingController(
      text: (e != null && e.otHours > 0) ? _trimNum(e.otHours) : '0',
    );
    _advanceCtrl = TextEditingController(
      text: (e != null && e.advanceAmount > 0) ? _trimNum(e.advanceAmount) : '',
    );
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _photos = List<String>.from(e?.photoPaths ?? const []);
  }

  String _trimNum(double v) => (v - v.roundToDouble()).abs() < 0.01
      ? v.round().toString()
      : v.toString();

  @override
  void dispose() {
    _otCtrl.dispose();
    _advanceCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _setOtHours(double hours) {
    setState(() {
      _otCtrl.text = _trimNum(hours.clamp(0, 24));
    });
  }

  void _addAdvance(double add) {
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

    await attendance.saveEntry(
      date: widget.date,
      status: _status,
      otHours: ot,
      advanceAmount: adv,
      note: _noteCtrl.text,
      photoPaths: _photos,
      settings: settings,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _clearDay() async {
    final attendance = context.read<AttendanceController>();
    await attendance.deleteEntry(widget.date);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final dateTitle = AppDateUtils.formatShortDate(
      widget.date,
      hindi: strings.hindi,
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
              const SizedBox(height: 12),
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
                      label: strings.halfDay,
                      color: tokens.halfDay,
                      selected: _status == AttendanceStatus.halfDay,
                      onTap: () =>
                          setState(() => _status = AttendanceStatus.halfDay),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatusChip(
                      label: strings.absent,
                      color: tokens.absent,
                      selected: _status == AttendanceStatus.absent,
                      onTap: () =>
                          setState(() => _status = AttendanceStatus.absent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                strings.otHoursLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final hrs in [0.0, 1.0, 2.0, 3.0, 4.0])
                    ActionChip(
                      label: Text(
                        hrs == 0 ? '0h' : '+${hrs.round()}h',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      onPressed: () => _setOtHours(hrs),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () {
                      final curr = double.tryParse(_otCtrl.text.trim()) ?? 0;
                      _setOtHours(curr - 0.5);
                    },
                    icon: const Icon(LucideIcons.minus, size: 18),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _otCtrl,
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
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: () {
                      final curr = double.tryParse(_otCtrl.text.trim()) ?? 0;
                      _setOtHours(curr + 0.5);
                    },
                    icon: const Icon(LucideIcons.plus, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _advanceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: strings.advanceKharchi,
                  hintText: '0',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final amt in [200.0, 500.0, 1000.0])
                    ActionChip(
                      label: Text('+₹${amt.round()}'),
                      onPressed: () => _addAdvance(amt),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _noteCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: strings.noteLabel,
                  hintText: strings.noteHint,
                  prefixIcon: const Icon(LucideIcons.notebookText, size: 18),
                ),
              ),
              const SizedBox(height: 16),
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
                      label: Text(strings.takePhoto),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _processingPhoto
                          ? null
                          : () => _capturePhoto(ImageSource.gallery),
                      icon: const Icon(LucideIcons.imagePlus, size: 17),
                      label: Text(strings.fromGallery),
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
                      Text(
                        strings.processingPhoto,
                        style: TextStyle(fontSize: 12.5, color: tokens.muted),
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
                                        color:
                                            context.colors.surfaceContainerHigh,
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
                                  size: 13,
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
              const SizedBox(height: 20),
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
      haptic: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Express.fast,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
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
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: selected ? color : context.colors.onSurface,
          ),
        ),
      ),
    );
  }
}
