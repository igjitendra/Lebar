import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:lebar_book/core/calc/room_settlement.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/data/room_settlement_record.dart';
import 'package:lebar_book/features/room_book/sync/room_sync_codec.dart';
import 'package:uuid/uuid.dart';

class RoomMergeStats {
  const RoomMergeStats({
    required this.roomCreated,
    required this.addedMembers,
    required this.addedExpenses,
    required this.updatedExpenses,
    required this.removedExpenses,
    required this.addedSettlements,
    required this.totalExpenses,
  });

  final bool roomCreated;
  final int addedMembers;
  final int addedExpenses;
  final int updatedExpenses;
  final int removedExpenses;
  final int addedSettlements;
  final int totalExpenses;

  int get changedCount =>
      addedMembers +
      addedExpenses +
      updatedExpenses +
      removedExpenses +
      addedSettlements;
}

class RoomController extends ChangeNotifier {
  RoomController() {
    load();
  }

  static const _uuid = Uuid();

  List<RoomGroup> _groups = [];
  List<RoomMember> _members = [];
  List<RoomExpense> _expenses = [];
  List<RoomSettlementRecord> _settlements = [];
  String _activeRoomId = '';
  final Map<String, RoomLiveSyncEndpoint> _liveSyncEndpoints = {};

  RoomLiveSyncEndpoint? liveSyncEndpointFor(String roomId) =>
      _liveSyncEndpoints[roomId];

  void setLiveSyncEndpoint(RoomLiveSyncEndpoint endpoint) {
    _liveSyncEndpoints[endpoint.roomId] = endpoint;
    notifyListeners();
  }

  List<RoomGroup> get activeRooms =>
      _groups.where((g) => !g.isArchived).toList();

  List<RoomGroup> get archivedRooms =>
      _groups.where((g) => g.isArchived).toList()
        ..sort((a, b) => b.archivedAtMs.compareTo(a.archivedAtMs));

  List<RoomExpense> get allExpenses => List.unmodifiable(_expenses);

  RoomGroup? get activeRoom {
    final active = activeRooms;
    if (active.isEmpty) return null;
    for (final room in active) {
      if (room.roomId == _activeRoomId) return room;
    }
    return active.first;
  }

  void load() {
    _groups = LocalStore.readRoomGroups();
    _members = LocalStore.readRoomMembers();
    _expenses = LocalStore.readRoomExpenses();
    _settlements = LocalStore.readRoomSettlements();
    _activeRoomId = LocalStore.setting('activeRoomId', '');
    if (activeRoom == null && activeRooms.isNotEmpty) {
      _activeRoomId = activeRooms.first.roomId;
    }
    notifyListeners();
  }

  Future<void> selectRoom(String roomId) async {
    _activeRoomId = roomId;
    await LocalStore.writeSetting('activeRoomId', roomId);
    notifyListeners();
  }

  List<RoomMember> membersForRoom(String roomId, {bool activeOnly = false}) =>
      _members
          .where((m) => m.roomId == roomId && (!activeOnly || m.isActive))
          .toList();

  List<RoomExpense> expensesForRoom(String roomId) =>
      _expenses.where((e) => e.roomId == roomId).toList();

  List<RoomSettlementRecord> settlementsForRoom(String roomId) =>
      _settlements.where((s) => s.roomId == roomId).toList();

  RoomSettlementSummary summaryForRoom(String roomId) =>
      RoomSettlementCalculator.calculate(
        members: membersForRoom(roomId),
        expenses: expensesForRoom(roomId),
        settlements: settlementsForRoom(roomId),
      );

  Future<RoomGroup> createRoom({
    required String roomName,
    required List<({String name, String phone})> initialMembers,
  }) async {
    final roomId = _uuid.v4();
    final room = RoomGroup(
      roomId: roomId,
      roomName: roomName.trim(),
      roomCode: _generateRoomCode(),
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );

    _groups.insert(0, room);
    await LocalStore.writeRoomGroup(room);

    for (final entry in initialMembers) {
      final cleanName = entry.name.trim();
      if (cleanName.isEmpty) continue;
      final member = RoomMember(
        memberId: _uuid.v4(),
        roomId: roomId,
        name: cleanName,
        phone: entry.phone.trim(),
      );
      _members.add(member);
      await LocalStore.writeRoomMember(member);
    }

    _activeRoomId = roomId;
    await LocalStore.writeSetting('activeRoomId', roomId);
    notifyListeners();
    return room;
  }

  Future<void> renameRoom(String roomId, String newName) async {
    final clean = newName.trim();
    if (clean.isEmpty) return;
    final idx = _groups.indexWhere((g) => g.roomId == roomId);
    if (idx < 0) return;
    final updated = _groups[idx].copyWith(roomName: clean);
    _groups[idx] = updated;
    await LocalStore.writeRoomGroup(updated);
    notifyListeners();
  }

  Future<void> deleteRoom(String roomId) async {
    final idx = _groups.indexWhere((g) => g.roomId == roomId);
    if (idx < 0) return;

    final removedMemberIds = _members
        .where((m) => m.roomId == roomId)
        .map((m) => m.memberId)
        .toList();
    final removedExpenseIds = _expenses
        .where((e) => e.roomId == roomId)
        .map((e) => e.expenseId)
        .toList();
    final removedSettlementIds = _settlements
        .where((s) => s.roomId == roomId)
        .map((s) => s.settlementId)
        .toList();

    _members.removeWhere((m) => m.roomId == roomId);
    _expenses.removeWhere((e) => e.roomId == roomId);
    _settlements.removeWhere((s) => s.roomId == roomId);
    _liveSyncEndpoints.remove(roomId);
    _groups.removeAt(idx);

    var writeActiveSetting = false;
    if (_activeRoomId == roomId || activeRoom == null) {
      final remaining = activeRooms;
      _activeRoomId = remaining.isNotEmpty ? remaining.first.roomId : '';
      writeActiveSetting = true;
    }

    await Future.wait<void>([
      for (final memberId in removedMemberIds)
        LocalStore.removeRoomMember(memberId),
      for (final expenseId in removedExpenseIds)
        LocalStore.removeRoomExpense(expenseId),
      for (final settlementId in removedSettlementIds)
        LocalStore.removeRoomSettlement(settlementId),
      LocalStore.removeRoomGroup(roomId),
      if (writeActiveSetting)
        LocalStore.writeSetting('activeRoomId', _activeRoomId),
    ]);
    notifyListeners();
  }

  Future<void> addMember({
    required String roomId,
    required String name,
    String phone = '',
  }) async {
    final clean = name.trim();
    if (clean.isEmpty) return;
    final member = RoomMember(
      memberId: _uuid.v4(),
      roomId: roomId,
      name: clean,
      phone: phone.trim(),
    );
    _members.add(member);
    await LocalStore.writeRoomMember(member);
    notifyListeners();
  }

  Future<void> toggleMemberActive(RoomMember member) async {
    final idx = _members.indexWhere((m) => m.memberId == member.memberId);
    if (idx < 0) return;
    final updated = member.copyWith(isActive: !member.isActive);
    _members[idx] = updated;
    await LocalStore.writeRoomMember(updated);
    notifyListeners();
  }

  Future<bool> updateMember({
    required String memberId,
    required String name,
    String? phone,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return false;
    final idx = _members.indexWhere((m) => m.memberId == memberId);
    if (idx < 0) return false;
    final updated = _members[idx].copyWith(
      name: cleanName,
      phone: phone != null ? phone.trim() : _members[idx].phone,
    );
    _members[idx] = updated;
    await LocalStore.writeRoomMember(updated);
    notifyListeners();
    return true;
  }

  ({int expenseCount, int settlementCount, double netBalance}) memberUsageStats(
    String roomId,
    String memberId,
  ) {
    final expCount = _expenses
        .where(
          (e) =>
              e.roomId == roomId &&
              (e.paidById == memberId ||
                  e.splitMemberIds.contains(memberId)),
        )
        .length;
    final setCount = _settlements
        .where(
          (s) =>
              s.roomId == roomId &&
              (s.fromMemberId == memberId || s.toMemberId == memberId),
        )
        .length;
    final summary = summaryForRoom(roomId);
    var balance = 0.0;
    for (final mb in summary.memberBalances) {
      if (mb.member.memberId == memberId) {
        balance = mb.netBalance;
        break;
      }
    }
    return (
      expenseCount: expCount,
      settlementCount: setCount,
      netBalance: balance,
    );
  }

  Future<void> deleteMember(String roomId, String memberId) async {
    final existed = _members.any(
      (m) => m.roomId == roomId && m.memberId == memberId,
    );
    if (!existed) return;

    _members.removeWhere((m) => m.roomId == roomId && m.memberId == memberId);

    final writes = <Future<void>>[LocalStore.removeRoomMember(memberId)];
    final removedSettlementIds = <String>[];
    final removedExpenseIds = <String>[];
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    _settlements.removeWhere((s) {
      final hit =
          s.roomId == roomId &&
          (s.fromMemberId == memberId || s.toMemberId == memberId);
      if (hit) {
        removedSettlementIds.add(s.settlementId);
        writes.add(LocalStore.removeRoomSettlement(s.settlementId));
      }
      return hit;
    });

    final nextExpenses = <RoomExpense>[];
    for (final e in _expenses) {
      if (e.roomId != roomId) {
        nextExpenses.add(e);
        continue;
      }
      if (e.paidById == memberId) {
        removedExpenseIds.add(e.expenseId);
        writes.add(LocalStore.removeRoomExpense(e.expenseId));
        continue;
      }
      if (e.splitMemberIds.contains(memberId)) {
        final remainingSplits = e.splitMemberIds
            .where((id) => id != memberId)
            .toList();
        if (remainingSplits.isEmpty) {
          removedExpenseIds.add(e.expenseId);
          writes.add(LocalStore.removeRoomExpense(e.expenseId));
          continue;
        }
        final updated = e.copyWith(
          splitMemberIds: remainingSplits,
          updatedAtMs: nowMs,
        );
        nextExpenses.add(updated);
        writes.add(LocalStore.writeRoomExpense(updated));
        continue;
      }
      nextExpenses.add(e);
    }
    _expenses = nextExpenses;

    final gIdx = _groups.indexWhere((g) => g.roomId == roomId);
    if (gIdx >= 0) {
      final room = _groups[gIdx];
      final delMembers = room.deletedMemberIds.contains(memberId)
          ? room.deletedMemberIds
          : _capIds([...room.deletedMemberIds, memberId]);
      final delExps = _capIds([
        ...room.deletedExpenseIds,
        for (final id in removedExpenseIds)
          if (!room.deletedExpenseIds.contains(id)) id,
      ]);
      final delSets = _capIds([
        ...room.deletedSettlementIds,
        for (final id in removedSettlementIds)
          if (!room.deletedSettlementIds.contains(id)) id,
      ]);
      final updatedRoom = room.copyWith(
        deletedMemberIds: delMembers,
        deletedExpenseIds: delExps,
        deletedSettlementIds: delSets,
      );
      _groups[gIdx] = updatedRoom;
      writes.add(LocalStore.writeRoomGroup(updatedRoom));
    }

    await Future.wait(writes);
    notifyListeners();
  }

  Future<String?> regenerateRoomCode(String roomId) async {
    final idx = _groups.indexWhere((g) => g.roomId == roomId);
    if (idx < 0) return null;
    final nextCode = _generateRoomCode();
    final updated = _groups[idx].copyWith(roomCode: nextCode);
    _groups[idx] = updated;
    await LocalStore.writeRoomGroup(updated);
    notifyListeners();
    return nextCode;
  }

  Future<void> saveExpense({
    String? existingId,
    required String roomId,
    required DateTime date,
    required String itemName,
    required ExpenseCategory category,
    required double amount,
    required String paidById,
    required List<String> splitMemberIds,
    String billPhotoPath = '',
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final id = existingId ?? _uuid.v4();
    final idx = _expenses.indexWhere((e) => e.expenseId == id);
    final expense = RoomExpense(
      expenseId: id,
      roomId: roomId,
      dateKey: AppDateUtils.dayKey(date),
      itemName: itemName.trim(),
      category: category,
      amount: amount,
      paidById: paidById,
      splitMemberIds: List<String>.from(splitMemberIds),
      billPhotoPath: billPhotoPath,
      isSettled: false,
      createdAtMs: idx >= 0 ? _expenses[idx].createdAtMs : nowMs,
      updatedAtMs: nowMs,
    );

    if (idx >= 0) {
      _expenses[idx] = expense;
    } else {
      _expenses.insert(0, expense);
    }
    _expenses.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });
    await LocalStore.writeRoomExpense(expense);
    notifyListeners();
  }

  Future<void> deleteExpense(String expenseId) async {
    final idx = _expenses.indexWhere((e) => e.expenseId == expenseId);
    final roomId = idx >= 0 ? _expenses[idx].roomId : '';
    _expenses.removeWhere((e) => e.expenseId == expenseId);
    await LocalStore.removeRoomExpense(expenseId);
    if (roomId.isNotEmpty) {
      await _recordDeletedId(roomId: roomId, expenseId: expenseId);
    }
    notifyListeners();
  }

  Future<void> recordSettlementPayment({
    required String roomId,
    required String fromMemberId,
    required String toMemberId,
    required double amount,
    String note = '',
  }) async {
    final record = RoomSettlementRecord(
      settlementId: _uuid.v4(),
      roomId: roomId,
      fromMemberId: fromMemberId,
      toMemberId: toMemberId,
      amount: amount,
      dateKey: AppDateUtils.dayKey(DateTime.now()),
      note: note,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    _settlements.insert(0, record);
    await LocalStore.writeRoomSettlement(record);
    notifyListeners();
  }

  Future<void> undoSettlementPayment(String settlementId) async {
    final idx = _settlements.indexWhere((s) => s.settlementId == settlementId);
    final roomId = idx >= 0 ? _settlements[idx].roomId : '';
    _settlements.removeWhere((s) => s.settlementId == settlementId);
    await LocalStore.removeRoomSettlement(settlementId);
    if (roomId.isNotEmpty) {
      await _recordDeletedId(roomId: roomId, settlementId: settlementId);
    }
    notifyListeners();
  }

  Future<void> _recordDeletedId({
    required String roomId,
    String? expenseId,
    String? settlementId,
  }) async {
    final gIdx = _groups.indexWhere((g) => g.roomId == roomId);
    if (gIdx < 0) return;
    final room = _groups[gIdx];
    final expIds =
        expenseId != null && !room.deletedExpenseIds.contains(expenseId)
        ? _capIds([...room.deletedExpenseIds, expenseId])
        : room.deletedExpenseIds;
    final setIds =
        settlementId != null &&
            !room.deletedSettlementIds.contains(settlementId)
        ? _capIds([...room.deletedSettlementIds, settlementId])
        : room.deletedSettlementIds;
    final updated = room.copyWith(
      deletedExpenseIds: expIds,
      deletedSettlementIds: setIds,
    );
    _groups[gIdx] = updated;
    await LocalStore.writeRoomGroup(updated);
  }

  static List<String> _capIds(List<String> ids, {int max = 250}) {
    if (ids.length <= max) return ids;
    return ids.sublist(ids.length - max);
  }

  RoomSyncBundle? exportRoomBundle(String roomId) {
    final idx = _groups.indexWhere((g) => g.roomId == roomId);
    if (idx < 0) return null;
    return RoomSyncBundle(
      room: _groups[idx],
      members: membersForRoom(roomId),
      expenses: expensesForRoom(roomId),
      settlements: settlementsForRoom(roomId),
    );
  }

  Future<RoomMergeStats> mergeRoomBundle(
    RoomSyncBundle incoming, {
    bool activateRoom = true,
  }) async {
    final targetRoomId = incoming.room.roomId;
    final gIdx = _groups.indexWhere((g) => g.roomId == targetRoomId);
    final roomCreated = gIdx < 0;

    final deletedExpSet = <String>{...incoming.room.deletedExpenseIds};
    final deletedSetSet = <String>{...incoming.room.deletedSettlementIds};
    final deletedMemberSet = <String>{...incoming.room.deletedMemberIds};

    late RoomGroup mergedRoom;
    if (gIdx >= 0) {
      final local = _groups[gIdx];
      deletedExpSet.addAll(local.deletedExpenseIds);
      deletedSetSet.addAll(local.deletedSettlementIds);
      deletedMemberSet.addAll(local.deletedMemberIds);
      final adoptRemoteMeta = incoming.room.createdAtMs > 0;
      mergedRoom = local.copyWith(
        roomName: adoptRemoteMeta && incoming.room.roomName.trim().isNotEmpty
            ? incoming.room.roomName.trim()
            : local.roomName,
        roomCode: local.roomCode.isNotEmpty
            ? local.roomCode
            : incoming.room.roomCode,
        createdAtMs: local.createdAtMs > 0
            ? local.createdAtMs
            : incoming.room.createdAtMs,
        isArchived: local.isArchived || incoming.room.isArchived,
        archivedAtMs: max(local.archivedAtMs, incoming.room.archivedAtMs),
        cycleLabel: local.cycleLabel.isNotEmpty
            ? local.cycleLabel
            : incoming.room.cycleLabel,
        deletedExpenseIds: _capIds(deletedExpSet.toList()),
        deletedSettlementIds: _capIds(deletedSetSet.toList()),
        deletedMemberIds: _capIds(deletedMemberSet.toList()),
      );
      _groups[gIdx] = mergedRoom;
    } else {
      mergedRoom = incoming.room.copyWith(
        roomCode: incoming.room.roomCode.isNotEmpty
            ? incoming.room.roomCode
            : _generateRoomCode(),
        deletedExpenseIds: _capIds(deletedExpSet.toList()),
        deletedSettlementIds: _capIds(deletedSetSet.toList()),
        deletedMemberIds: _capIds(deletedMemberSet.toList()),
      );
      _groups.insert(0, mergedRoom);
    }
    await LocalStore.writeRoomGroup(mergedRoom);

    for (final delMid in deletedMemberSet) {
      final existedLocally = _members.any(
        (m) => m.roomId == targetRoomId && m.memberId == delMid,
      );
      if (existedLocally) {
        _members.removeWhere(
          (m) => m.roomId == targetRoomId && m.memberId == delMid,
        );
        await LocalStore.removeRoomMember(delMid);
      }
    }

    var addedMembers = 0;
    for (final remoteMember in incoming.members) {
      final normalized = remoteMember.copyWith(roomId: targetRoomId);
      if (deletedMemberSet.contains(normalized.memberId)) continue;
      final mIdx = _members.indexWhere(
        (m) => m.memberId == normalized.memberId && m.roomId == targetRoomId,
      );
      if (mIdx < 0) {
        _members.add(normalized);
        await LocalStore.writeRoomMember(normalized);
        addedMembers++;
      } else {
        final local = _members[mIdx];
        if (local.name != normalized.name ||
            local.phone != normalized.phone ||
            local.isActive != normalized.isActive) {
          final updated = local.copyWith(
            name: normalized.name.isNotEmpty ? normalized.name : local.name,
            phone: normalized.phone.isNotEmpty ? normalized.phone : local.phone,
            isActive: normalized.isActive,
          );
          _members[mIdx] = updated;
          await LocalStore.writeRoomMember(updated);
        }
      }
    }

    // Apply deletions from merged tombstones first.
    var removedExpenses = 0;
    for (final delId in deletedExpSet) {
      final countBefore = _expenses.length;
      _expenses.removeWhere(
        (e) => e.roomId == targetRoomId && e.expenseId == delId,
      );
      if (_expenses.length != countBefore) {
        removedExpenses += countBefore - _expenses.length;
        await LocalStore.removeRoomExpense(delId);
      }
    }
    for (final delSid in deletedSetSet) {
      final had = _settlements.any(
        (s) => s.roomId == targetRoomId && s.settlementId == delSid,
      );
      if (had) {
        _settlements.removeWhere(
          (s) => s.roomId == targetRoomId && s.settlementId == delSid,
        );
        await LocalStore.removeRoomSettlement(delSid);
      }
    }

    var addedExpenses = 0;
    var updatedExpenses = 0;
    for (final remoteExp in incoming.expenses) {
      if (deletedExpSet.contains(remoteExp.expenseId)) continue;
      final normalized = remoteExp.copyWith(roomId: targetRoomId);
      final eIdx = _expenses.indexWhere(
        (e) => e.expenseId == normalized.expenseId,
      );
      if (eIdx < 0) {
        _expenses.add(normalized);
        await LocalStore.writeRoomExpense(normalized);
        addedExpenses++;
      } else {
        final local = _expenses[eIdx];
        if (normalized.effectiveUpdatedAtMs > local.effectiveUpdatedAtMs) {
          final mergedExp = normalized.copyWith(
            billPhotoPath: local.billPhotoPath.isNotEmpty
                ? local.billPhotoPath
                : normalized.billPhotoPath,
          );
          _expenses[eIdx] = mergedExp;
          await LocalStore.writeRoomExpense(mergedExp);
          updatedExpenses++;
        }
      }
    }

    _expenses.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });

    var addedSettlements = 0;
    for (final remoteSet in incoming.settlements) {
      if (deletedSetSet.contains(remoteSet.settlementId)) continue;
      final sIdx = _settlements.indexWhere(
        (s) => s.settlementId == remoteSet.settlementId,
      );
      if (sIdx < 0) {
        final normalized = RoomSettlementRecord(
          settlementId: remoteSet.settlementId,
          roomId: targetRoomId,
          fromMemberId: remoteSet.fromMemberId,
          toMemberId: remoteSet.toMemberId,
          amount: remoteSet.amount,
          dateKey: remoteSet.dateKey,
          note: remoteSet.note,
          createdAtMs: remoteSet.createdAtMs,
        );
        _settlements.add(normalized);
        await LocalStore.writeRoomSettlement(normalized);
        addedSettlements++;
      }
    }

    _settlements.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));

    if (activateRoom && !mergedRoom.isArchived) {
      _activeRoomId = targetRoomId;
      await LocalStore.writeSetting('activeRoomId', targetRoomId);
    }
    notifyListeners();

    return RoomMergeStats(
      roomCreated: roomCreated,
      addedMembers: addedMembers,
      addedExpenses: addedExpenses,
      updatedExpenses: updatedExpenses,
      removedExpenses: removedExpenses,
      addedSettlements: addedSettlements,
      totalExpenses: expensesForRoom(targetRoomId).length,
    );
  }

  Future<void> closeAndArchiveRoom({
    required String roomId,
    required String cycleLabel,
    bool startFreshCycle = true,
  }) async {
    final idx = _groups.indexWhere((g) => g.roomId == roomId);
    if (idx < 0) return;

    final existing = _groups[idx];
    final archived = existing.copyWith(
      isArchived: true,
      archivedAtMs: DateTime.now().millisecondsSinceEpoch,
      cycleLabel: cycleLabel,
    );
    _groups[idx] = archived;
    await LocalStore.writeRoomGroup(archived);

    if (startFreshCycle) {
      final existingMembers = membersForRoom(
        roomId,
        activeOnly: true,
      ).map((m) => (name: m.name, phone: m.phone)).toList();
      await createRoom(
        roomName: existing.roomName,
        initialMembers: existingMembers,
      );
    } else {
      final remaining = activeRooms;
      _activeRoomId = remaining.isNotEmpty ? remaining.first.roomId : '';
      await LocalStore.writeSetting('activeRoomId', _activeRoomId);
      notifyListeners();
    }
  }

  static String _generateRoomCode() {
    final rnd = Random.secure();
    const digits = '0123456789';
    return List.generate(6, (_) => digits[rnd.nextInt(digits.length)]).join();
  }
}
