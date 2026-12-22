import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class AttendanceShareCardDialog extends StatefulWidget {
  const AttendanceShareCardDialog({
    super.key,
    required this.workerName,
    required this.summary,
    required this.strings,
  });

  final String workerName;
  final MonthlySalarySummary summary;
  final AppStrings strings;

  static Future<void> show(
    BuildContext context, {
    required String workerName,
    required MonthlySalarySummary summary,
    required AppStrings strings,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => AttendanceShareCardDialog(
        workerName: workerName,
        summary: summary,
        strings: strings,
      ),
    );
  }

  @override
  State<AttendanceShareCardDialog> createState() =>
      _AttendanceShareCardDialogState();
}

class _AttendanceShareCardDialogState extends State<AttendanceShareCardDialog> {
  final _cardKey = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final tmpDir = await getTemporaryDirectory();
      final outFile = File(
        '${tmpDir.path}/lebar_hajiri_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await outFile.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      await Share.shareXFiles([
        XFile(outFile.path, mimeType: 'image/png'),
      ], subject: 'Lebar Book - Hajiri Summary');
      if (mounted) {
        AppReviewService.triggerFromContext(
          context,
          positiveExport: true,
          fallbackActivityCount: widget.summary.presentDays.ceil(),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final sum = widget.summary;
    final monthTitle = AppDateUtils.formatMonthYear(
      sum.year,
      sum.month,
      hindi: s.hindi,
    );

    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RepaintBoundary(
              key: _cardKey,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF111827), Color(0xFF1E3A8A)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.workerName.isEmpty
                          ? s.appTitle
                          : widget.workerName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      monthTitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.netPayable,
                      style: const TextStyle(
                        color: Color(0xFF93C5FD),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      AppFormatters.formatInr(sum.netPayable),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          _LineRow(
                            label: s.daysWorked,
                            value: sum.paidHolidays > 0
                                ? '${sum.equivalentDays.toStringAsFixed(1)} (${sum.presentDays}P / ${sum.paidHolidays}PH / ${sum.halfDays}HD / ${sum.absentDays}A)'
                                : '${sum.equivalentDays.toStringAsFixed(1)} (${sum.presentDays}P / ${sum.halfDays}HD / ${sum.absentDays}A)',
                          ),
                          const SizedBox(height: 6),
                          _LineRow(
                            label: s.overtime,
                            value:
                                '${AppFormatters.formatHours(sum.totalOtHours)} (${AppFormatters.formatInr(sum.otPay)})',
                          ),
                          const SizedBox(height: 6),
                          _LineRow(
                            label: s.totalEarned,
                            value: AppFormatters.formatInr(sum.grossEarnings),
                          ),
                          const SizedBox(height: 6),
                          _LineRow(
                            label: s.advance,
                            value: AppFormatters.formatInr(sum.totalAdvance),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Colors.white24, height: 1),
                    const SizedBox(height: 8),
                    Text(
                      s.shareCardFooter,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(s.close),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _sharing ? null : _share,
                    icon: const Icon(LucideIcons.share2, size: 17),
                    label: Text(
                      s.shareImageCard,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
