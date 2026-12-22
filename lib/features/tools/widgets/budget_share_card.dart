import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/tools/state/budget_controller.dart';
import 'package:lebar_book/features/tools/widgets/budget_category_meta.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BudgetShareCardDialog extends StatefulWidget {
  const BudgetShareCardDialog({
    super.key,
    required this.ctrl,
    required this.snapshot,
    required this.strings,
  });

  final BudgetController ctrl;
  final MonthlyBudgetSnapshot snapshot;
  final AppStrings strings;

  static Future<void> show(
    BuildContext context, {
    required BudgetController ctrl,
    required MonthlyBudgetSnapshot snapshot,
    required AppStrings strings,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => BudgetShareCardDialog(
        ctrl: ctrl,
        snapshot: snapshot,
        strings: strings,
      ),
    );
  }

  @override
  State<BudgetShareCardDialog> createState() => _BudgetShareCardDialogState();
}

class _BudgetShareCardDialogState extends State<BudgetShareCardDialog> {
  final _cardKey = GlobalKey();
  bool _sharingImage = false;

  Future<void> _shareAsImage() async {
    setState(() => _sharingImage = true);
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final tmpDir = await getTemporaryDirectory();
      final outFile = File(
        '${tmpDir.path}/lebar_budget_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await outFile.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      await Share.shareXFiles([
        XFile(outFile.path, mimeType: 'image/png'),
      ], subject: widget.strings.budgetCardTitle);
      if (mounted) {
        AppReviewService.triggerFromContext(context, positiveExport: true);
      }
    } finally {
      if (mounted) setState(() => _sharingImage = false);
    }
  }

  Future<void> _shareText() async {
    final s = widget.strings;
    final monthLabel = AppDateUtils.formatMonthYear(
      widget.snapshot.year,
      widget.snapshot.month,
      hindi: s.hindi,
    );
    await Share.share(
      widget.ctrl.formatWhatsAppSummary(
        snap: widget.snapshot,
        monthLabel: monthLabel,
        hindi: s.hindi,
        catName: s.budgetCatLabel,
      ),
    );
    if (mounted) {
      AppReviewService.triggerFromContext(context, positiveExport: true);
    }
  }

  Future<void> _copyText() async {
    final s = widget.strings;
    final monthLabel = AppDateUtils.formatMonthYear(
      widget.snapshot.year,
      widget.snapshot.month,
      hindi: s.hindi,
    );
    final text = widget.ctrl.formatWhatsAppSummary(
      snap: widget.snapshot,
      monthLabel: monthLabel,
      hindi: s.hindi,
      catName: s.budgetCatLabel,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    HapticFeedback.selectionClick();
    AppToast.show(context, s.linkCopiedMsg(s.budgetCardTitle));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final snap = widget.snapshot;
    final monthLabel = AppDateUtils.formatMonthYear(
      snap.year,
      snap.month,
      hindi: s.hindi,
    );
    final topCats = snap.categoryBreakdowns
        .where((b) => b.spent > 0)
        .take(5)
        .toList();

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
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
                    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.pieChart,
                          color: Color(0xFF4ADE80),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${s.budgetCardTitle} • $monthLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _CardMetric(
                            label: s.budgetIncomeLabel,
                            value: AppFormatters.formatInr(snap.totalIncome),
                            color: const Color(0xFF4ADE80),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CardMetric(
                            label: s.budgetSpentLabel,
                            value: AppFormatters.formatInr(snap.totalSpent),
                            color: const Color(0xFFFBBF24),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CardMetric(
                            label: s.budgetCashSavedLabel,
                            value: AppFormatters.formatInr(snap.netBalance),
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    if (topCats.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      for (final b in topCats) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Row(
                            children: [
                              Icon(
                                BudgetCategoryMeta.icon(b.category),
                                size: 13,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  s.budgetCatLabel(b.category),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                AppFormatters.formatInr(b.spent),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 8),
                    Text(
                      s.shareCardFooter,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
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
                  child: OutlinedButton.icon(
                    onPressed: _copyText,
                    icon: const Icon(LucideIcons.copy, size: 15),
                    label: Text(
                      s.copyListLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareText,
                    icon: const Icon(LucideIcons.messageCircle, size: 15),
                    label: Text(
                      s.shareTextLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _sharingImage ? null : _shareAsImage,
              icon: _sharingImage
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(LucideIcons.image, size: 16),
              label: Text(s.shareCardImageLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardMetric extends StatelessWidget {
  const _CardMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
