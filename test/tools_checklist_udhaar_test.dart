import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/tools/data/checklist_item.dart';
import 'package:lebar_book/features/tools/data/udhaar_entry.dart';
import 'package:lebar_book/features/tools/state/checklist_controller.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory testDir;

  setUp(() async {
    testDir = await Directory.systemTemp.createTemp('lebar_tools_test');
    await LocalStore.init(testDir: testDir.path);
  });

  tearDown(() async {
    await Hive.close().timeout(
      const Duration(seconds: 2),
      onTimeout: () => const <void>[],
    );
    try {
      if (testDir.existsSync()) {
        testDir.deleteSync(recursive: true);
      }
    } on FileSystemException {
      // Ignore locked temp files on teardown.
    }
  });

  test(
    'ChecklistController CRUD, sorting, estimates & WhatsApp text',
    () async {
      final ctrl = ChecklistController();
      expect(ctrl.totalCount, 0);

      final atta = await ctrl.addItem(
        title: 'Atta',
        quantity: '5kg',
        estimatedCost: 220,
        category: ChecklistCategory.ration,
      );
      final cement = await ctrl.addItem(
        title: 'Cement',
        quantity: '2 bag',
        estimatedCost: 760,
        category: ChecklistCategory.siteTools,
      );

      expect(atta, isNotNull);
      expect(cement, isNotNull);
      expect(ctrl.totalCount, 2);
      expect(ctrl.pendingCount, 2);
      expect(ctrl.doneCount, 0);
      expect(ctrl.totalEstimated, 980);

      await ctrl.toggleDone(atta!);
      expect(ctrl.doneCount, 1);
      expect(ctrl.doneEstimated, 220);
      // Done items move below pending items cleanly.
      expect(ctrl.items.first.title, 'Cement');
      expect(ctrl.items.last.title, 'Atta');
      expect(ctrl.items.last.isDone, isTrue);

      await ctrl.updateItem(
        cement!.copyWith(estimatedCost: 800, title: 'Cement Bag'),
      );
      expect(ctrl.totalEstimated, 1020);

      final waTextHi = ctrl.formatWhatsAppText(hindi: true);
      expect(waTextHi, contains('खरीददारी चेकलिस्ट'));
      expect(waTextHi, contains('☑ Atta (5kg)'));
      expect(waTextHi, contains('☐ Cement Bag (2 bag)'));

      final pendingOnlyHi = ctrl.formatWhatsAppText(
        hindi: true,
        pendingOnly: true,
      );
      expect(pendingOnlyHi, contains('खरीदना बाकी सामान'));
      expect(pendingOnlyHi, isNot(contains('Atta (5kg)')));
      expect(pendingOnlyHi, contains('☐ Cement Bag (2 bag)'));

      final cleared = await ctrl.clearCompleted();
      expect(cleared, 1);
      expect(ctrl.totalCount, 1);
      expect(ctrl.items.single.title, 'Cement Bag');

      await ctrl.removeItem(cement.itemId);
      expect(ctrl.totalCount, 0);
    },
  );

  test(
    'UdhaarController multi-person balance, normalization & settle full',
    () async {
      final ctrl = UdhaarController();

      await ctrl.saveEntry(
        personName: '  Ramesh   Kumar ',
        personPhone: '9876543210',
        amount: 1000,
        type: UdhaarType.given,
        date: DateTime(2026, 12, 10),
        note: 'Advance',
      );
      await ctrl.saveEntry(
        personName: 'ramesh kumar',
        amount: 350,
        type: UdhaarType.received,
        date: DateTime(2026, 12, 11),
        note: 'Cash returned',
      );
      await ctrl.saveEntry(
        personName: 'Kirana Shop',
        amount: 420,
        type: UdhaarType.received,
        date: DateTime(2026, 12, 12),
        note: 'Ration credit',
      );

      final overview = ctrl.computeOverview();
      expect(overview.people.length, 2);
      expect(overview.totalToReceive, 650);
      expect(overview.totalToGive, 420);
      expect(overview.netPosition, 230);

      final ramesh = overview.people.firstWhere(
        (p) => p.personKey == 'ramesh kumar',
      );
      expect(ramesh.givenTotal, 1000);
      expect(ramesh.receivedTotal, 350);
      expect(ramesh.netBalance, 650);
      expect(ramesh.phone, '9876543210');

      final msg = ctrl.formatPersonWhatsAppText(ramesh, hindi: true);
      expect(msg, contains('बाकी लेना है: ₹650'));
      expect(msg, contains('Lebar Book App'));

      await ctrl.settlePersonFull(ramesh, note: 'Settled');
      final afterSettle = ctrl.computeOverview();
      expect(afterSettle.totalToReceive, 0);
      expect(afterSettle.totalToGive, 420);
      final rameshSettled = afterSettle.people.firstWhere(
        (p) => p.personKey == 'ramesh kumar',
      );
      expect(rameshSettled.netBalance, 0);

      await ctrl.deleteEntry(rameshSettled.entries.first.entryId);
      expect(ctrl.allEntries.length, 3);
    },
  );

  test(
    'LocalStore v4 backup export & restore preserves checklist & udhaar',
    () async {
      final checklistCtrl = ChecklistController();
      final udhaarCtrl = UdhaarController();

      await checklistCtrl.addItem(
        title: 'Dal',
        quantity: '2kg',
        estimatedCost: 260,
        category: ChecklistCategory.ration,
      );
      await udhaarCtrl.saveEntry(
        personName: 'Sonu',
        amount: 750,
        type: UdhaarType.given,
        date: DateTime(2026, 12, 12),
        note: 'Ticket',
      );

      final payload = LocalStore.exportBackupPayload();
      expect(payload['version'], 4);
      expect((payload['checklist'] as List).length, 1);
      expect((payload['udhaar'] as List).length, 1);

      await checklistCtrl.removeItem(checklistCtrl.items.single.itemId);
      await udhaarCtrl.deleteEntry(udhaarCtrl.allEntries.single.entryId);
      expect(LocalStore.readChecklist(), isEmpty);
      expect(LocalStore.readUdhaarEntries(), isEmpty);

      await LocalStore.restoreBackupPayload(Map<String, dynamic>.from(payload));
      checklistCtrl.load();
      udhaarCtrl.load();

      expect(checklistCtrl.items.length, 1);
      expect(checklistCtrl.items.single.title, 'Dal');
      expect(checklistCtrl.items.single.estimatedCost, 260);
      expect(udhaarCtrl.allEntries.length, 1);
      expect(udhaarCtrl.allEntries.single.personName, 'Sonu');
      expect(udhaarCtrl.allEntries.single.amount, 750);
    },
  );
}
