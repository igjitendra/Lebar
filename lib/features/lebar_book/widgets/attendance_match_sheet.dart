import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/core/widgets/qr_code_box.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/lebar_book/sync/attendance_match_codec.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

enum _MatchMode { showMine, scan }

/// "हाजिरी मिलान": contractor & worker compare a month's attendance by QR.
class AttendanceMatchSheet extends StatefulWidget {
  const AttendanceMatchSheet({super.key, required this.month});

  final DateTime month;

  static Future<void> show(BuildContext context, {required DateTime month}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AttendanceMatchSheet(month: month),
    );
  }

  @override
  State<AttendanceMatchSheet> createState() => _AttendanceMatchSheetState();
}

class _AttendanceMatchSheetState extends State<AttendanceMatchSheet> {
  _MatchMode _mode = _MatchMode.showMine;
  MobileScannerController? _scanner;
  AttendanceMonthShare? _theirs;
  bool _handling = false;

  @override
  void dispose() {
    _scanner?.dispose();
    super.dispose();
  }

  String _ledgerName(AttendanceController a, SettingsController s) {
    final w = a.activeWorker;
    if (w != null) return w.name;
    return s.userName.isNotEmpty ? s.userName : (s.isHindi ? 'मैं' : 'Me');
  }

  AttendanceMonthShare _mineFor(
    AttendanceController a,
    SettingsController s,
    int year,
    int month,
  ) {
    return AttendanceMatchCodec.fromEntries(
      name: _ledgerName(a, s),
      year: year,
      month: month,
      entries: a.entriesForMonth(year, month),
    );
  }

  void _setMode(_MatchMode mode) {
    setState(() {
      _mode = mode;
      _theirs = null;
      if (mode == _MatchMode.scan) {
        _scanner ??= MobileScannerController(
          formats: const [BarcodeFormat.qrCode],
          detectionSpeed: DetectionSpeed.normal,
        );
      }
    });
  }

  Future<void> _handleRaw(String raw) async {
    if (_handling || _theirs != null) return;
    final strings = context.read<SettingsController>().strings;
    final parsed = AttendanceMatchCodec.decode(raw);
    if (parsed == null) {
      _handling = true;
      AppToast.show(context, strings.matchInvalidCode, isError: true);
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      _handling = false;
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _theirs = parsed);
  }

  Future<void> _pickFromGallery() async {
    final strings = context.read<SettingsController>().strings;
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    final scanner = _scanner ??= MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
    );
    final capture = await scanner.analyzeImage(picked.path);
    if (!mounted) return;
    final code = capture?.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstWhere((v) => v.trim().isNotEmpty, orElse: () => '');
    if (code == null || code.isEmpty) {
      AppToast.show(context, strings.galleryNoQrFound, isError: true);
      return;
    }
    await _handleRaw(code);
  }

  Future<void> _pasteCode() async {
    final strings = context.read<SettingsController>().strings;
    final ctrl = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.pasteSyncCode),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'LBATT1:...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: Text(strings.matchCompareBtn),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (raw != null && raw.isNotEmpty && mounted) await _handleRaw(raw);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final attendance = context.watch<AttendanceController>();
    final strings = settings.strings;
    final tokens = context.tokens;
    final month = widget.month;
    final monthLabel = AppDateUtils.formatMonthYear(
      month.year,
      month.month,
      hindi: strings.hindi,
    );
    final ledgerName = _ledgerName(attendance, settings);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.matchTitle,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                strings.matchSubtitle,
                style: TextStyle(fontSize: 12.5, color: tokens.muted),
              ),
              const SizedBox(height: 12),
              SegmentedButton<_MatchMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _MatchMode.showMine,
                    icon: const Icon(LucideIcons.qrCode, size: 16),
                    label: Text(
                      strings.matchShowMine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: _MatchMode.scan,
                    icon: const Icon(LucideIcons.scanLine, size: 16),
                    label: Text(
                      strings.matchScanOther,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (v) => _setMode(v.first),
              ),
              const SizedBox(height: 14),
              if (_mode == _MatchMode.showMine)
                _buildMine(
                  strings,
                  tokens,
                  ledgerName,
                  monthLabel,
                  _mineFor(attendance, settings, month.year, month.month),
                )
              else if (_theirs == null)
                _buildScanner(strings, tokens, ledgerName)
              else
                _buildResult(
                  strings,
                  tokens,
                  ledgerName,
                  _mineFor(attendance, settings, _theirs!.year, _theirs!.month),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMine(
    AppStrings strings,
    AppTokens tokens,
    String ledgerName,
    String monthLabel,
    AttendanceMonthShare share,
  ) {
    final code = AttendanceMatchCodec.encode(share);
    return Column(
      children: [
        Text(
          '$ledgerName • $monthLabel • ${share.days.length} ${strings.matchDaysWord}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Center(child: QrCodeBox(data: code, size: 230)),
        const SizedBox(height: 10),
        Text(
          strings.matchShowHint,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: tokens.muted),
        ),
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          onPressed: () => Share.share(
            '${strings.matchShareText(ledgerName, monthLabel)}\n\n$code',
          ),
          icon: const Icon(LucideIcons.share2, size: 17),
          label: Text(strings.matchShareCodeBtn),
        ),
      ],
    );
  }

  Widget _buildScanner(AppStrings strings, AppTokens tokens, String ledger) {
    final scanner = _scanner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.matchScanHint(ledger),
          style: TextStyle(fontSize: 12.5, color: tokens.muted),
        ),
        const SizedBox(height: 10),
        if (scanner != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: 260,
              child: MobileScanner(
                controller: scanner,
                onDetect: (capture) {
                  for (final b in capture.barcodes) {
                    final raw = b.rawValue;
                    if (raw != null && raw.trim().isNotEmpty) {
                      _handleRaw(raw);
                      return;
                    }
                  }
                },
                errorBuilder: (ctx, err) => Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(20),
                  child: Icon(
                    LucideIcons.cameraOff,
                    size: 36,
                    color: tokens.muted,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: _pickFromGallery,
                icon: const Icon(LucideIcons.imagePlus, size: 17),
                label: Text(
                  strings.pickQrFromGallery,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: _pasteCode,
                icon: const Icon(LucideIcons.clipboardPaste, size: 17),
                label: Text(
                  strings.pasteSyncCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _dayText(SharedDay? d, AppStrings strings) {
    if (d == null) return strings.matchNotMarked;
    final parts = <String>[d.status.shortCode];
    if (d.otHours > 0) parts.add('OT ${AppFormatters.formatHours(d.otHours)}');
    if (d.advance > 0) parts.add(AppFormatters.formatInr(d.advance));
    return parts.join(' • ');
  }

  Widget _buildResult(
    AppStrings strings,
    AppTokens tokens,
    String ledger,
    AttendanceMonthShare mine,
  ) {
    final theirs = _theirs!;
    final result = AttendanceMatchCodec.compare(mine: mine, theirs: theirs);
    final monthLabel = AppDateUtils.formatMonthYear(
      theirs.year,
      theirs.month,
      hindi: strings.hindi,
    );
    final good = result.allMatch;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpressCard(
          color: (good ? tokens.present : tokens.halfDay).withValues(
            alpha: 0.12,
          ),
          borderColor: (good ? tokens.present : tokens.halfDay).withValues(
            alpha: 0.4,
          ),
          child: Row(
            children: [
              Icon(
                good ? LucideIcons.circleCheckBig : LucideIcons.listChecks,
                color: good ? tokens.present : tokens.halfDay,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  good
                      ? strings.matchAllGood(result.matchedDays)
                      : strings.matchSomeDiff(
                          result.diffs.length,
                          result.matchedDays,
                        ),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$monthLabel • ${strings.matchMineLabel}: $ledger • ${strings.matchTheirsLabel}: ${theirs.name}',
          style: TextStyle(fontSize: 12, color: tokens.muted),
        ),
        if (!good) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(width: 56),
              Expanded(
                child: Text(
                  strings.matchMineLabel,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Expanded(
                child: Text(
                  strings.matchTheirsLabel,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const Divider(height: 12),
          for (final d in result.diffs)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: Text(
                      AppDateUtils.formatDayMonth(
                        DateTime(theirs.year, theirs.month, d.day),
                        hindi: strings.hindi,
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _dayText(d.mine, strings),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _dayText(d.theirs, strings),
                      style: TextStyle(fontSize: 13, color: tokens.absent),
                    ),
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => setState(() => _theirs = null),
          icon: const Icon(LucideIcons.refreshCw, size: 16),
          label: Text(strings.matchScanAgain),
        ),
      ],
    );
  }
}
