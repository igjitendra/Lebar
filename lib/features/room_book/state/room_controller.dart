import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:lebar_book/core/calc/room_settlement.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/data/room_settlement_record.dart';
import 'package:uuid/uuid.dart';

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
    final idx = _groups.indexWhere((g) => g.roomId == roomId);
    if (idx < 0) return;
    final updated = _groups[idx].copyWith(roomName: newName.trim());
    _groups[idx] = updated;
    await LocalStore.writeRoomGroup(updated);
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
    _expenses.removeWhere((e) => e.expenseId == expenseId);
    await LocalStore.removeRoomExpense(expenseId);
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
    _settlements.removeWhere((s) => s.settlementId == settlementId);
    await LocalStore.removeRoomSettlement(settlementId);
    notifyListeners();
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
