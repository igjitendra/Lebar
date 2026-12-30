import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/data/room_settlement_record.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/sync/room_lan_sync_service.dart';
import 'package:lebar_book/features/room_book/sync/room_sync_codec.dart';

void main() {
  group('RoomSyncCodec & RoomController 2-way merge', () {
    test(
      'Offline QR codec round-trips room, members, expenses & tombstones',
      () {
        const bundle = RoomSyncBundle(
          room: RoomGroup(
            roomId: 'room-1',
            roomName: 'Noida Sec 62',
            roomCode: '482910',
            createdAtMs: 1700000000000,
            deletedExpenseIds: ['exp-deleted-1'],
            deletedSettlementIds: ['set-deleted-1'],
          ),
          members: [
            RoomMember(memberId: 'm1', roomId: 'room-1', name: 'Rahul'),
            RoomMember(memberId: 'm2', roomId: 'room-1', name: 'Amit'),
          ],
          expenses: [
            RoomExpense(
              expenseId: 'exp-1',
              roomId: 'room-1',
              dateKey: '2026-12-13',
              itemName: 'Atta 10kg',
              category: ExpenseCategory.ration,
              amount: 450,
              paidById: 'm1',
              splitMemberIds: ['m1', 'm2'],
              billPhotoPath: '/phone/private/photo.jpg',
              createdAtMs: 1700000100000,
              updatedAtMs: 1700000200000,
            ),
          ],
          settlements: [
            RoomSettlementRecord(
              settlementId: 's1',
              roomId: 'room-1',
              fromMemberId: 'm2',
              toMemberId: 'm1',
              amount: 100,
              dateKey: '2026-12-13',
              createdAtMs: 1700000300000,
            ),
          ],
        );

        final encoded = RoomSyncCodec.encodeOfflineQr(bundle);
        expect(encoded.isTruncated, isFalse);
        expect(encoded.includedExpenses, 1);

        final decoded = RoomSyncCodec.decodeQrPayload(encoded.payload);
        expect(decoded, isA<RoomQrParsedOffline>());
        final out = (decoded as RoomQrParsedOffline).bundle;
        expect(out.room.roomId, 'room-1');
        expect(out.room.roomName, 'Noida Sec 62');
        expect(out.room.deletedExpenseIds, ['exp-deleted-1']);
        expect(out.members.length, 2);
        expect(out.expenses.single.itemName, 'Atta 10kg');
        // Private device file path should not be embedded in QR payload.
        expect(out.expenses.single.billPhotoPath, isEmpty);
        expect(out.settlements.single.amount, 100);
      },
    );

    test(
      'Offline QR encoder caps oversized payloads cleanly while full text keeps all',
      () {
        final manyExpenses = [
          for (var i = 0; i < 140; i++)
            RoomExpense(
              expenseId: 'exp-$i',
              roomId: 'room-big',
              dateKey: '2026-12-${((i % 28) + 1).toString().padLeft(2, '0')}',
              itemName: 'Daily Groceries Item Number $i Extra Description',
              category: ExpenseCategory.ration,
              amount: 120 + i.toDouble(),
              paidById: i.isEven ? 'm1' : 'm2',
              splitMemberIds: const ['m1', 'm2'],
              createdAtMs: 1700000000000 + i,
              updatedAtMs: 1700000000000 + i,
            ),
        ];
        final bigBundle = RoomSyncBundle(
          room: const RoomGroup(
            roomId: 'room-big',
            roomName: 'Big Room',
            roomCode: '112233',
            createdAtMs: 1700000000000,
          ),
          members: const [
            RoomMember(memberId: 'm1', roomId: 'room-big', name: 'Rahul'),
            RoomMember(memberId: 'm2', roomId: 'room-big', name: 'Amit'),
          ],
          expenses: manyExpenses,
          settlements: const [],
        );

        final qrResult = RoomSyncCodec.encodeOfflineQr(bigBundle);
        expect(
          qrResult.payload.length,
          lessThanOrEqualTo(RoomSyncCodec.defaultMaxQrChars),
        );
        expect(qrResult.isTruncated, isTrue);
        expect(qrResult.includedExpenses, greaterThan(0));
        expect(qrResult.includedExpenses, lessThan(140));

        final fullText = RoomSyncCodec.encodeFullTransferText(bigBundle);
        final fullParsed =
            RoomSyncCodec.decodeQrPayload(fullText) as RoomQrParsedOffline;
        expect(fullParsed.bundle.expenses.length, 140);
      },
    );

    test('Live Sync QR encodes & decodes endpoint cleanly', () {
      const endpoint = RoomLiveSyncEndpoint(
        hosts: ['192.168.43.1', '192.168.1.50'],
        port: 45123,
        token: 'ABCD1234EFGH5678',
        roomId: 'room-9',
        roomName: 'Room 9',
      );
      final payload = RoomSyncCodec.encodeLiveSyncQr(endpoint);
      final parsed = RoomSyncCodec.decodeQrPayload(payload);
      expect(parsed, isA<RoomQrParsedLiveSync>());
      final out = (parsed as RoomQrParsedLiveSync).endpoint;
      expect(out.hosts, ['192.168.43.1', '192.168.1.50']);
      expect(out.port, 45123);
      expect(out.token, 'ABCD1234EFGH5678');
      expect(out.roomId, 'room-9');
    });

    test(
      '2-way Wi-Fi LAN HTTP server merges expenses, preserves local photos & deletes tombstones',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('lebar_lan_sync');
        await LocalStore.init(testDir: tempDir.path);
        Directory? tempDirB;
        addTearDown(() async {
          await Hive.close().timeout(
            const Duration(seconds: 2),
            onTimeout: () => const <void>[],
          );
          try {
            if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
          } on FileSystemException {
            // Ignore locked temp files on teardown.
          }
          try {
            if (tempDirB != null && tempDirB.existsSync()) {
              tempDirB.deleteSync(recursive: true);
            }
          } on FileSystemException {
            // Ignore locked temp files on teardown.
          }
        });

        // Phone A state inside RoomController + Hive
        final hostCtrl = RoomController();
        final room = await hostCtrl.createRoom(
          roomName: 'Site B Room',
          initialMembers: const [
            (name: 'Rahul', phone: ''),
            (name: 'Amit', phone: ''),
          ],
        );
        final members = hostCtrl.membersForRoom(room.roomId);
        final rahulId = members[0].memberId;
        final amitId = members[1].memberId;

        await hostCtrl.saveExpense(
          existingId: 'exp-a1',
          roomId: room.roomId,
          date: DateTime(2026, 12, 13),
          itemName: 'Rice Bag Updated',
          category: ExpenseCategory.ration,
          amount: 650,
          paidById: rahulId,
          splitMemberIds: [rahulId, amitId],
        );
        await hostCtrl.saveExpense(
          existingId: 'exp-del',
          roomId: room.roomId,
          date: DateTime(2026, 12, 11),
          itemName: 'Deleted Mistake',
          category: ExpenseCategory.other,
          amount: 50,
          paidById: rahulId,
          splitMemberIds: [rahulId, amitId],
        );
        await hostCtrl.deleteExpense('exp-del');

        final server = await RoomLanSyncServer.start(
          roomId: room.roomId,
          roomName: room.roomName,
          overrideHosts: const ['127.0.0.1'],
          bindAddress: InternetAddress.loopbackIPv4,
          onMergeIncoming: (incoming) async {
            final stats = await hostCtrl.mergeRoomBundle(
              incoming,
              activateRoom: false,
            );
            return (
              merged: hostCtrl.exportRoomBundle(room.roomId)!,
              logSummary: 'synced ${stats.addedExpenses}',
            );
          },
        );
        expect(server, isNotNull);
        addTearDown(server!.close);

        // Phone B has stale deleted exp-del, older exp-a1 WITH local photo path, plus new exp-b1!
        final phoneBBundle = RoomSyncBundle(
          room: room,
          members: members,
          expenses: [
            RoomExpense(
              expenseId: 'exp-a1',
              roomId: room.roomId,
              dateKey: '2026-12-13',
              itemName: 'Rice Bag Old',
              category: ExpenseCategory.ration,
              amount: 600,
              paidById: rahulId,
              splitMemberIds: [rahulId, amitId],
              billPhotoPath: '/phone_b/bill_a1.jpg',
              createdAtMs: 100,
              updatedAtMs: 100,
            ),
            RoomExpense(
              expenseId: 'exp-del',
              roomId: room.roomId,
              dateKey: '2026-12-11',
              itemName: 'Deleted Mistake',
              category: ExpenseCategory.other,
              amount: 50,
              paidById: rahulId,
              splitMemberIds: [rahulId, amitId],
              createdAtMs: 100,
              updatedAtMs: 100,
            ),
            RoomExpense(
              expenseId: 'exp-b1',
              roomId: room.roomId,
              dateKey: '2026-12-13',
              itemName: 'Gas Cylinder',
              category: ExpenseCategory.gas,
              amount: 950,
              paidById: amitId,
              splitMemberIds: [rahulId, amitId],
              createdAtMs: 200,
              updatedAtMs: 200,
            ),
          ],
          settlements: const [],
        );

        // Wrong token must fail cleanly.
        final badEndpoint = RoomLiveSyncEndpoint(
          hosts: const ['127.0.0.1'],
          port: server.port,
          token: 'WRONG_TOKEN',
          roomId: room.roomId,
          roomName: room.roomName,
        );
        expect(
          await RoomLanSyncClient.syncWithHost(
            endpoint: badEndpoint,
            localBundle: phoneBBundle,
          ),
          isNull,
        );

        // Valid sync merges both phones 2-way cleanly.
        final returnedFromHost = await RoomLanSyncClient.syncWithHost(
          endpoint: server.endpoint,
          localBundle: phoneBBundle,
        );
        expect(returnedFromHost, isNotNull);

        // Host A must now have Rice Bag Updated + Gas Cylinder, and NOT exp-del.
        final hostExpenses = hostCtrl.expensesForRoom(room.roomId);
        expect(hostExpenses.map((e) => e.expenseId).toSet(), {
          'exp-a1',
          'exp-b1',
        });
        expect(
          hostExpenses.firstWhere((e) => e.expenseId == 'exp-a1').amount,
          650,
        );

        // Simulate Phone B running on a separate isolated phone database.
        await Hive.close();
        final dirB = await Directory.systemTemp.createTemp('lebar_phone_b');
        tempDirB = dirB;
        await LocalStore.init(testDir: dirB.path);

        final phoneBCtrl = RoomController();
        await phoneBCtrl.mergeRoomBundle(phoneBBundle);
        await phoneBCtrl.mergeRoomBundle(returnedFromHost!);
        final phoneBExpenses = phoneBCtrl.expensesForRoom(room.roomId);
        expect(phoneBExpenses.map((e) => e.expenseId).toSet(), {
          'exp-a1',
          'exp-b1',
        });
        final mergedA1 = phoneBExpenses.firstWhere(
          (e) => e.expenseId == 'exp-a1',
        );
        expect(mergedA1.amount, 650);
        expect(mergedA1.billPhotoPath, '/phone_b/bill_a1.jpg');
      },
    );

    test(
      'RoomController renameRoom & deleteRoom cascade cleans members, expenses & settlements',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'lebar_room_delete',
        );
        await LocalStore.init(testDir: tempDir.path);
        addTearDown(() async {
          await Hive.close().timeout(
            const Duration(seconds: 2),
            onTimeout: () => const <void>[],
          );
          try {
            if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
          } on FileSystemException {
            // Ignore locked temp files on teardown.
          }
        });

        final ctrl = RoomController();
        final roomA = await ctrl.createRoom(
          roomName: 'Room Alpha',
          initialMembers: const [(name: 'Raju', phone: '')],
        );
        final roomB = await ctrl.createRoom(
          roomName: 'Room Beta',
          initialMembers: const [
            (name: 'Aman', phone: ''),
            (name: 'Vikram', phone: ''),
          ],
        );
        expect(ctrl.activeRoom?.roomId, roomB.roomId);

        await ctrl.renameRoom(roomB.roomId, 'Room Beta Renamed');
        expect(ctrl.activeRoom?.roomName, 'Room Beta Renamed');

        final bMembers = ctrl.membersForRoom(roomB.roomId);
        await ctrl.saveExpense(
          roomId: roomB.roomId,
          date: DateTime(2026, 12, 15),
          itemName: 'Gas',
          category: ExpenseCategory.gas,
          amount: 900,
          paidById: bMembers.first.memberId,
          splitMemberIds: bMembers.map((m) => m.memberId).toList(),
        );
        await ctrl.recordSettlementPayment(
          roomId: roomB.roomId,
          fromMemberId: bMembers.last.memberId,
          toMemberId: bMembers.first.memberId,
          amount: 450,
        );

        await ctrl.deleteRoom(roomB.roomId);
        expect(ctrl.activeRoom?.roomId, roomA.roomId);
        expect(ctrl.activeRooms.map((r) => r.roomId), [roomA.roomId]);
        expect(ctrl.membersForRoom(roomB.roomId), isEmpty);
        expect(ctrl.expensesForRoom(roomB.roomId), isEmpty);
        expect(ctrl.settlementsForRoom(roomB.roomId), isEmpty);
        expect(LocalStore.readRoomGroups().map((g) => g.roomId), [
          roomA.roomId,
        ]);

        // Archiving the last active room and deleting the archived room cleans up Hive completely.
        await ctrl.closeAndArchiveRoom(
          roomId: roomA.roomId,
          cycleLabel: 'Dec 2026',
          startFreshCycle: false,
        );
        expect(ctrl.activeRoom, isNull);
        expect(ctrl.activeRooms, isEmpty);
        expect(ctrl.archivedRooms.map((r) => r.roomId), [roomA.roomId]);

        await ctrl.deleteRoom(roomA.roomId);
        expect(ctrl.activeRoom, isNull);
        expect(ctrl.activeRooms, isEmpty);
        expect(ctrl.archivedRooms, isEmpty);
        expect(LocalStore.readRoomGroups(), isEmpty);
        expect(LocalStore.setting('activeRoomId', ''), isEmpty);
      },
    );

    test(
      'LAN sync rejects ?token= on data endpoints but allows ping',
      () async {
        final server = await RoomLanSyncServer.start(
          roomId: 'room-token-test',
          roomName: 'Token Test',
          overrideHosts: const ['127.0.0.1'],
          bindAddress: InternetAddress.loopbackIPv4,
          onMergeIncoming: (incoming) async =>
              throw StateError('merge must not run without header token'),
        );
        expect(server, isNotNull);
        final srv = server!;
        final client = HttpClient();
        try {
          Future<int> status(
            String method,
            String path, {
            bool header = false,
          }) async {
            final uri = Uri(
              scheme: 'http',
              host: '127.0.0.1',
              port: srv.port,
              path: path,
              queryParameters: header ? null : {'token': srv.token},
            );
            final req = await client.openUrl(method, uri);
            if (header) req.headers.set('x-lebar-token', srv.token);
            if (method == 'POST') req.write('{}');
            final res = await req.close();
            await res.drain<void>();
            return res.statusCode;
          }

          expect(await status('POST', '/sync'), HttpStatus.forbidden);
          expect(await status('GET', '/ping'), HttpStatus.ok);
          expect(await status('GET', '/ping', header: true), HttpStatus.ok);
          // Header token reaches the handler (bad body → 400, not 403).
          expect(
            await status('POST', '/sync', header: true),
            HttpStatus.badRequest,
          );
        } finally {
          client.close(force: true);
          await srv.close();
        }
      },
    );
  });
}
