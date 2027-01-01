import 'package:flutter/foundation.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/features/tools/data/checklist_item.dart';
import 'package:lebar_book/services/app_share_service.dart';
import 'package:uuid/uuid.dart';

class ChecklistController extends ChangeNotifier {
  ChecklistController() {
    load();
  }

  static const _uuid = Uuid();

  List<ChecklistItem> _items = [];

  List<ChecklistItem> get items => List.unmodifiable(_items);
  List<ChecklistItem> get doneItems =>
      _items.where((e) => e.isDone).toList(growable: false);
  List<ChecklistItem> get pendingItems =>
      _items.where((e) => !e.isDone).toList(growable: false);

  int get totalCount => _items.length;
  int get doneCount => _items.where((e) => e.isDone).length;
  int get pendingCount => _items.where((e) => !e.isDone).length;

  double get totalEstimated =>
      _items.fold<double>(0, (sum, e) => sum + e.estimatedCost);
  double get doneEstimated => _items
      .where((e) => e.isDone)
      .fold<double>(0, (sum, e) => sum + e.estimatedCost);

  void load() {
    _items = LocalStore.readChecklist();
    notifyListeners();
  }

  void _sortItems() {
    _items.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      return b.createdAtMs.compareTo(a.createdAtMs);
    });
  }

  Future<ChecklistItem?> addItem({
    required String title,
    String quantity = '',
    double estimatedCost = 0,
    ChecklistCategory category = ChecklistCategory.ration,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return null;

    final item = ChecklistItem(
      itemId: _uuid.v4(),
      title: cleanTitle,
      quantity: quantity.trim(),
      estimatedCost: estimatedCost < 0 ? 0 : estimatedCost,
      category: category,
      isDone: false,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    _items.insert(0, item);
    _sortItems();
    notifyListeners();
    await LocalStore.writeChecklistItem(item);
    return item;
  }

  Future<void> toggleDone(ChecklistItem item) async {
    final idx = _items.indexWhere((e) => e.itemId == item.itemId);
    if (idx < 0) return;
    final updated = item.copyWith(isDone: !item.isDone);
    _items[idx] = updated;
    _sortItems();
    notifyListeners();
    await LocalStore.writeChecklistItem(updated);
  }

  Future<void> updateItem(ChecklistItem item) async {
    final idx = _items.indexWhere((e) => e.itemId == item.itemId);
    if (idx < 0) return;
    _items[idx] = item;
    _sortItems();
    notifyListeners();
    await LocalStore.writeChecklistItem(item);
  }

  Future<void> removeItem(String itemId) async {
    _items.removeWhere((e) => e.itemId == itemId);
    notifyListeners();
    await LocalStore.removeChecklistItem(itemId);
  }

  Future<int> clearCompleted() async {
    final completed = _items.where((e) => e.isDone).toList();
    if (completed.isEmpty) return 0;
    _items.removeWhere((e) => e.isDone);
    notifyListeners();
    for (final item in completed) {
      await LocalStore.removeChecklistItem(item.itemId);
    }
    return completed.length;
  }

  String formatWhatsAppText({required bool hindi, bool pendingOnly = false}) {
    final target = pendingOnly ? pendingItems : _items;
    final buf = StringBuffer();
    buf.writeln(
      pendingOnly
          ? AppStrings.current.t(
              '🛒 *खरीदना बाकी सामान (Lebar Book)*',
              '🛒 *Pending Shopping List (Lebar Book)*',
            )
          : AppStrings.current.t(
              '🛒 *खरीददारी चेकलिस्ट (Lebar Book)*',
              '🛒 *Shopping Checklist (Lebar Book)*',
            ),
    );
    buf.writeln('');
    for (final item in target) {
      final box = item.isDone ? '☑' : '☐';
      final qty = item.quantity.isNotEmpty ? ' (${item.quantity})' : '';
      final price = item.estimatedCost > 0
          ? ' — ${AppFormatters.formatInr(item.estimatedCost)}'
          : '';
      buf.writeln('$box ${item.title}$qty$price');
    }
    final est = target.fold<double>(0, (sum, e) => sum + e.estimatedCost);
    if (est > 0) {
      buf.writeln('');
      buf.writeln(
        AppStrings.current.t('कुल अनुमानित खर्च: ${AppFormatters.formatInr(est)}', 'Estimated Total: ${AppFormatters.formatInr(est)}', 'Estimated Total: {0}', [AppFormatters.formatInr(est)]),
      );
    }
    buf.writeln('');
    buf.write(AppShareService.textShareFooter(hindi: hindi));
    return buf.toString();
  }
}
