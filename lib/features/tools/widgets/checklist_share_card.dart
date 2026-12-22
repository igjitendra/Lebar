import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/tools/data/checklist_item.dart';
import 'package:lebar_book/features/tools/state/checklist_controller.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ChecklistShareCardDialog extends StatefulWidget {
  const ChecklistShareCardDialog({
    super.key,
    required this.ctrl,
    required this.strings,
  });

  final ChecklistController ctrl;
  final AppStrings strings;

  static Future<void> show(
    BuildContext context, {
    required ChecklistController ctrl,
    required AppStrings strings,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ChecklistShareCardDialog(ctrl: ctrl, strings: strings),
    );
  }

  @override
  State<ChecklistShareCardDialog> createState() =>
      _ChecklistShareCardDialogState();
}

class _ChecklistShareCardDialogState extends State<ChecklistShareCardDialog> {
  final _cardKey = GlobalKey();
  late bool _pendingOnly = widget.ctrl.pendingCount > 0;
  bool _sharingImage = false;

  List<ChecklistItem> get _visibleItems =>
      _pendingOnly ? widget.ctrl.pendingItems : widget.ctrl.items;

  double get _visibleEst =>
      _visibleItems.fold<double>(0, (sum, e) => sum + e.estimatedCost);

  Future<void> _shareAsImage() async {
    if (_visibleItems.isEmpty) return;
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
        '${tmpDir.path}/lebar_list_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await outFile.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      await Share.shareXFiles([
        XFile(outFile.path, mimeType: 'image/png'),
      ], subject: widget.strings.checklistTitle);
      if (mounted) {
        AppReviewService.triggerFromContext(context, positiveExport: true);
      }
    } finally {
      if (mounted) setState(() => _sharingImage = false);
    }
  }

  Future<void> _shareAsText() async {
    if (_visibleItems.isEmpty) return;
    await Share.share(
      widget.ctrl.formatWhatsAppText(
        hindi: widget.strings.hindi,
        pendingOnly: _pendingOnly,
      ),
    );
    if (mounted) {
      AppReviewService.triggerFromContext(context, positiveExport: true);
    }
  }

  Future<void> _copyText() async {
    if (_visibleItems.isEmpty) return;
    final text = widget.ctrl.formatWhatsAppText(
      hindi: widget.strings.hindi,
      pendingOnly: _pendingOnly,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    HapticFeedback.selectionClick();
    AppToast.show(context, widget.strings.linkCopiedMsg(widget.strings.checklistTabLabel));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final ctrl = widget.ctrl;
    final items = _visibleItems;
    final est = _visibleEst;
    final dateText = AppDateUtils.formatShortDate(
      DateTime.now(),
      hindi: s.hindi,
    );

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ChoiceChip(
                          label: Text(
                            '${s.pendingOnlyLabel} (${ctrl.pendingCount})',
                          ),
                          selected: _pendingOnly,
                          onSelected: ctrl.pendingCount > 0
                              ? (_) => setState(() => _pendingOnly = true)
                              : null,
                        ),
                        ChoiceChip(
                          label: Text('${s.allItemsLabel} (${ctrl.totalCount})'),
                          selected: !_pendingOnly,
                          onSelected: (_) =>
                              setState(() => _pendingOnly = false),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: RepaintBoundary(
                    key: _cardKey,
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0F172A), Color(0xFF14532D)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  LucideIcons.shoppingBasket,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.checklistTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    Text(
                                      dateText,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.7,
                                        ),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF22C55E),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  '${items.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          for (var i = 0; i < items.length; i++) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    items[i].isDone
                                        ? LucideIcons.circleCheck
                                        : LucideIcons.circle,
                                    size: 16,
                                    color: items[i].isDone
                                        ? const Color(0xFF4ADE80)
                                        : Colors.white70,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      items[i].quantity.isNotEmpty
                                          ? '${items[i].title} (${items[i].quantity})'
                                          : items[i].title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: items[i].isDone
                                            ? Colors.white60
                                            : Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        decoration: items[i].isDone
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                  if (items[i].estimatedCost > 0)
                                    Text(
                                      AppFormatters.formatInr(
                                        items[i].estimatedCost,
                                      ),
                                      style: const TextStyle(
                                        color: Color(0xFF86EFAC),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (i != items.length - 1)
                              const SizedBox(height: 6),
                          ],
                          if (est > 0) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    s.estimatedLabel,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.formatInr(est),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            s.shareCardFooter,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: items.isEmpty ? null : _copyText,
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
                      onPressed: items.isEmpty ? null : _shareAsText,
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
                onPressed: _sharingImage || items.isEmpty ? null : _shareAsImage,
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
                label: Text(
                  s.shareCardImageLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
