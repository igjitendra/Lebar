import 'package:flutter/foundation.dart' show debugPrint;
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/data/salary_payment.dart';
import 'package:lebar_book/features/lebar_book/data/worker_profile.dart';
import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/data/room_settlement_record.dart';
import 'package:lebar_book/features/tools/data/budget_plan.dart';
import 'package:lebar_book/features/tools/data/budget_transaction.dart';
import 'package:lebar_book/features/tools/data/checklist_item.dart';
import 'package:lebar_book/features/tools/data/udhaar_entry.dart';

class LocalStore {
  const LocalStore._();

  static const settingsBoxName = 'settingsBox';
  static const attendanceBoxName = 'attendanceBox';
  static const workersBoxName = 'workersBox';
  static const roomGroupsBoxName = 'roomGroupsBox';
  static const roomMembersBoxName = 'roomMembersBox';
  static const roomExpensesBoxName = 'roomExpensesBox';
  static const roomSettlementsBoxName = 'roomSettlementsBox';
  static const checklistBoxName = 'checklistBox';
  static const udhaarBoxName = 'udhaarBox';
  static const budgetTxBoxName = 'budgetTxBox';
  static const budgetConfigBoxName = 'budgetConfigBox';
  static const budgetBillsBoxName = 'budgetBillsBox';
  static const budgetGoalsBoxName = 'budgetGoalsBox';
  static const salaryPaymentsBoxName = 'salaryPaymentsBox';

  static bool _initialized = false;
  static late Box<dynamic> _settings;
  static late Box<dynamic> _attendance;
  static late Box<dynamic> _workers;
  static late Box<dynamic> _roomGroups;
  static late Box<dynamic> _roomMembers;
  static late Box<dynamic> _roomExpenses;
  static late Box<dynamic> _roomSettlements;
  static late Box<dynamic> _checklist;
  static late Box<dynamic> _udhaar;
  static late Box<dynamic> _budgetTx;
  static late Box<dynamic> _budgetConfig;
  static late Box<dynamic> _budgetBills;
  static late Box<dynamic> _budgetGoals;
  static late Box<dynamic> _salaryPayments;

  static Future<void> init({String? testDir}) async {
    if (testDir != null) {
      Hive.init(testDir);
    } else {
      await Hive.initFlutter('lebar_book');
    }
    _settings = await Hive.openBox<dynamic>(settingsBoxName);
    _attendance = await Hive.openBox<dynamic>(attendanceBoxName);
    _workers = await Hive.openBox<dynamic>(workersBoxName);
    _roomGroups = await Hive.openBox<dynamic>(roomGroupsBoxName);
    _roomMembers = await Hive.openBox<dynamic>(roomMembersBoxName);
    _roomExpenses = await Hive.openBox<dynamic>(roomExpensesBoxName);
    _roomSettlements = await Hive.openBox<dynamic>(roomSettlementsBoxName);
    _checklist = await Hive.openBox<dynamic>(checklistBoxName);
    _udhaar = await Hive.openBox<dynamic>(udhaarBoxName);
    _budgetTx = await Hive.openBox<dynamic>(budgetTxBoxName);
    _budgetConfig = await Hive.openBox<dynamic>(budgetConfigBoxName);
    _budgetBills = await Hive.openBox<dynamic>(budgetBillsBoxName);
    _budgetGoals = await Hive.openBox<dynamic>(budgetGoalsBoxName);
    _salaryPayments = await Hive.openBox<dynamic>(salaryPaymentsBoxName);
    _initialized = true;
  }

  static bool get isSettingsReady => _initialized && _settings.isOpen;

  // Settings Box
  static T setting<T>(String key, T fallback) {
    final raw = _settings.get(key, defaultValue: fallback);
    if (raw is T) return raw;
    if (T == double && raw is num) return raw.toDouble() as T;
    if (T == int && raw is num) return raw.toInt() as T;
    return fallback;
  }

  static Future<void> writeSetting(String key, Object value) =>
      _settings.put(key, value);

  static Map<String, dynamic> exportSettingsMap() => {
    for (final key in _settings.keys)
      if (key is String) key: _settings.get(key),
  };

  // Attendance Box (Key: yyyy-MM-dd for self, or <workerId>::yyyy-MM-dd)
  static Map<String, AttendanceEntry> readAttendance() {
    final map = <String, AttendanceEntry>{};
    for (final key in _attendance.keys) {
      final raw = _attendance.get(key);
      if (raw is! Map) continue;
      try {
        final entry = AttendanceEntry.fromMap(Map<String, dynamic>.from(raw));
        if (entry.dateKey.isNotEmpty) {
          map[key.toString()] = entry;
        }
      } catch (e) {
        debugPrint('Skipped unreadable attendance entry: $e');
      }
    }
    return map;
  }

  static Future<void> writeAttendance(
    AttendanceEntry entry, {
    String? storageKey,
  }) => _attendance.put(storageKey ?? entry.dateKey, entry.toMap());

  static Future<void> removeAttendance(String storageKey) =>
      _attendance.delete(storageKey);

  // Salary Payments Box (पगार मिली / दी)
  static List<SalaryPayment> readSalaryPayments() {
    final list = <SalaryPayment>[];
    for (final raw in _salaryPayments.values) {
      if (raw is! Map) continue;
      try {
        final item = SalaryPayment.fromMap(Map<String, dynamic>.from(raw));
        if (item.paymentId.isNotEmpty) list.add(item);
      } catch (e) {
        debugPrint('Skipped unreadable salary payment: $e');
      }
    }
    list.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });
    return list;
  }

  static Future<void> writeSalaryPayment(SalaryPayment payment) =>
      _salaryPayments.put(payment.paymentId, payment.toMap());

  static Future<void> removeSalaryPayment(String paymentId) =>
      _salaryPayments.delete(paymentId);

  // Workers Box (Contractor Mode)
  static List<WorkerProfile> readWorkers() {
    final list = <WorkerProfile>[];
    for (final raw in _workers.values) {
      if (raw is! Map) continue;
      try {
        final worker = WorkerProfile.fromMap(Map<String, dynamic>.from(raw));
        if (worker.workerId.isNotEmpty) list.add(worker);
      } catch (e) {
        debugPrint('Skipped unreadable worker profile: $e');
      }
    }
    list.sort((a, b) => a.createdAtMs.compareTo(b.createdAtMs));
    return list;
  }

  static Future<void> writeWorker(WorkerProfile worker) =>
      _workers.put(worker.workerId, worker.toMap());

  static Future<void> removeWorker(String workerId) =>
      _workers.delete(workerId);

  // Room Groups Box
  static List<RoomGroup> readRoomGroups() {
    final list = <RoomGroup>[];
    for (final raw in _roomGroups.values) {
      if (raw is! Map) continue;
      try {
        final room = RoomGroup.fromMap(Map<String, dynamic>.from(raw));
        if (room.roomId.isNotEmpty) list.add(room);
      } catch (e) {
        debugPrint('Skipped unreadable room: $e');
      }
    }
    list.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
    return list;
  }

  static Future<void> writeRoomGroup(RoomGroup group) =>
      _roomGroups.put(group.roomId, group.toMap());

  static Future<void> removeRoomGroup(String roomId) =>
      _roomGroups.delete(roomId);

  // Room Members Box
  static List<RoomMember> readRoomMembers() {
    final list = <RoomMember>[];
    for (final raw in _roomMembers.values) {
      if (raw is! Map) continue;
      try {
        final member = RoomMember.fromMap(Map<String, dynamic>.from(raw));
        if (member.memberId.isNotEmpty) list.add(member);
      } catch (e) {
        debugPrint('Skipped unreadable room member: $e');
      }
    }
    return list;
  }

  static Future<void> writeRoomMember(RoomMember member) =>
      _roomMembers.put(member.memberId, member.toMap());

  static Future<void> removeRoomMember(String memberId) =>
      _roomMembers.delete(memberId);

  // Room Expenses Box
  static List<RoomExpense> readRoomExpenses() {
    final list = <RoomExpense>[];
    for (final raw in _roomExpenses.values) {
      if (raw is! Map) continue;
      try {
        final expense = RoomExpense.fromMap(Map<String, dynamic>.from(raw));
        if (expense.expenseId.isNotEmpty) list.add(expense);
      } catch (e) {
        debugPrint('Skipped unreadable room expense: $e');
      }
    }
    list.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });
    return list;
  }

  static Future<void> writeRoomExpense(RoomExpense expense) =>
      _roomExpenses.put(expense.expenseId, expense.toMap());

  static Future<void> removeRoomExpense(String expenseId) =>
      _roomExpenses.delete(expenseId);

  // Room Settlements Box
  static List<RoomSettlementRecord> readRoomSettlements() {
    final list = <RoomSettlementRecord>[];
    for (final raw in _roomSettlements.values) {
      if (raw is! Map) continue;
      try {
        final rec = RoomSettlementRecord.fromMap(
          Map<String, dynamic>.from(raw),
        );
        if (rec.settlementId.isNotEmpty) list.add(rec);
      } catch (e) {
        debugPrint('Skipped unreadable settlement record: $e');
      }
    }
    list.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
    return list;
  }

  static Future<void> writeRoomSettlement(RoomSettlementRecord record) =>
      _roomSettlements.put(record.settlementId, record.toMap());

  static Future<void> removeRoomSettlement(String settlementId) =>
      _roomSettlements.delete(settlementId);

  // Shopping Checklist Box
  static List<ChecklistItem> readChecklist() {
    final list = <ChecklistItem>[];
    for (final raw in _checklist.values) {
      if (raw is! Map) continue;
      try {
        final item = ChecklistItem.fromMap(Map<String, dynamic>.from(raw));
        if (item.itemId.isNotEmpty) list.add(item);
      } catch (e) {
        debugPrint('Skipped unreadable checklist item: $e');
      }
    }
    list.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      return b.createdAtMs.compareTo(a.createdAtMs);
    });
    return list;
  }

  static Future<void> writeChecklistItem(ChecklistItem item) =>
      _checklist.put(item.itemId, item.toMap());

  static Future<void> removeChecklistItem(String itemId) =>
      _checklist.delete(itemId);

  // Udhaar Khata Box
  static List<UdhaarEntry> readUdhaarEntries() {
    final list = <UdhaarEntry>[];
    for (final raw in _udhaar.values) {
      if (raw is! Map) continue;
      try {
        final entry = UdhaarEntry.fromMap(Map<String, dynamic>.from(raw));
        if (entry.entryId.isNotEmpty) list.add(entry);
      } catch (e) {
        debugPrint('Skipped unreadable udhaar entry: $e');
      }
    }
    list.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });
    return list;
  }

  static Future<void> writeUdhaarEntry(UdhaarEntry entry) =>
      _udhaar.put(entry.entryId, entry.toMap());

  static Future<void> removeUdhaarEntry(String entryId) =>
      _udhaar.delete(entryId);

  // Personal Budget Planner Boxes
  static List<BudgetTransaction> readBudgetTransactions() {
    final list = <BudgetTransaction>[];
    for (final raw in _budgetTx.values) {
      if (raw is! Map) continue;
      try {
        final item = BudgetTransaction.fromMap(Map<String, dynamic>.from(raw));
        if (item.txId.isNotEmpty) list.add(item);
      } catch (e) {
        debugPrint('Skipped unreadable budget tx: $e');
      }
    }
    list.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });
    return list;
  }

  static Future<void> writeBudgetTransaction(BudgetTransaction tx) =>
      _budgetTx.put(tx.txId, tx.toMap());

  static Future<void> removeBudgetTransaction(String txId) =>
      _budgetTx.delete(txId);

  static Map<String, MonthlyBudgetConfig> readBudgetConfigs() {
    final map = <String, MonthlyBudgetConfig>{};
    for (final raw in _budgetConfig.values) {
      if (raw is! Map) continue;
      try {
        final cfg = MonthlyBudgetConfig.fromMap(Map<String, dynamic>.from(raw));
        if (cfg.monthKey.isNotEmpty) map[cfg.monthKey] = cfg;
      } catch (e) {
        debugPrint('Skipped unreadable budget config: $e');
      }
    }
    return map;
  }

  static Future<void> writeBudgetConfig(MonthlyBudgetConfig cfg) =>
      _budgetConfig.put(cfg.monthKey, cfg.toMap());

  static List<FixedBillItem> readFixedBills() {
    final list = <FixedBillItem>[];
    for (final raw in _budgetBills.values) {
      if (raw is! Map) continue;
      try {
        final item = FixedBillItem.fromMap(Map<String, dynamic>.from(raw));
        if (item.billId.isNotEmpty) list.add(item);
      } catch (e) {
        debugPrint('Skipped unreadable fixed bill: $e');
      }
    }
    list.sort((a, b) => a.dueDay.compareTo(b.dueDay));
    return list;
  }

  static Future<void> writeFixedBill(FixedBillItem bill) =>
      _budgetBills.put(bill.billId, bill.toMap());

  static Future<void> removeFixedBill(String billId) =>
      _budgetBills.delete(billId);

  static List<SavingsGoal> readSavingsGoals() {
    final list = <SavingsGoal>[];
    for (final raw in _budgetGoals.values) {
      if (raw is! Map) continue;
      try {
        final item = SavingsGoal.fromMap(Map<String, dynamic>.from(raw));
        if (item.goalId.isNotEmpty) list.add(item);
      } catch (e) {
        debugPrint('Skipped unreadable savings goal: $e');
      }
    }
    list.sort((a, b) => a.createdAtMs.compareTo(b.createdAtMs));
    return list;
  }

  static Future<void> writeSavingsGoal(SavingsGoal goal) =>
      _budgetGoals.put(goal.goalId, goal.toMap());

  static Future<void> removeSavingsGoal(String goalId) =>
      _budgetGoals.delete(goalId);

  // Full Backup Export / Restore
  static Map<String, Object?> exportBackupPayload() {
    final attendanceMap = readAttendance();
    return {
      'app': 'lebar_book',
      'version': 5,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': exportSettingsMap(),
      'workers': readWorkers().map((w) => w.toMap()).toList(),
      'attendance': [
        for (final pair in attendanceMap.entries)
          {'storageKey': pair.key, ...pair.value.toMap()},
      ],
      'roomGroups': readRoomGroups().map((r) => r.toMap()).toList(),
      'roomMembers': readRoomMembers().map((m) => m.toMap()).toList(),
      'roomExpenses': readRoomExpenses().map((e) => e.toMap()).toList(),
      'roomSettlements': readRoomSettlements().map((s) => s.toMap()).toList(),
      'checklist': readChecklist().map((c) => c.toMap()).toList(),
      'udhaar': readUdhaarEntries().map((u) => u.toMap()).toList(),
      'budgetTx': readBudgetTransactions().map((b) => b.toMap()).toList(),
      'budgetConfigs': readBudgetConfigs().values
          .map((c) => c.toMap())
          .toList(),
      'budgetBills': readFixedBills().map((f) => f.toMap()).toList(),
      'budgetGoals': readSavingsGoals().map((g) => g.toMap()).toList(),
      'salaryPayments': readSalaryPayments().map((p) => p.toMap()).toList(),
    };
  }

  static Future<void> restoreBackupPayload(Map<String, dynamic> payload) async {
    if (payload['app'] != 'lebar_book') {
      throw const FormatException('Not a valid Lebar Book backup');
    }

    await _attendance.clear();
    await _workers.clear();
    await _roomGroups.clear();
    await _roomMembers.clear();
    await _roomExpenses.clear();
    await _roomSettlements.clear();
    await _checklist.clear();
    await _udhaar.clear();
    await _budgetTx.clear();
    await _budgetConfig.clear();
    await _budgetBills.clear();
    await _budgetGoals.clear();
    await _salaryPayments.clear();
    await _settings.clear();

    final settings = payload['settings'];
    if (settings is Map) {
      for (final entry in settings.entries) {
        if (entry.key is String && entry.value != null) {
          await _settings.put(entry.key, entry.value);
        }
      }
    }

    final workers = payload['workers'];
    if (workers is List) {
      for (final raw in workers) {
        if (raw is Map) {
          final item = WorkerProfile.fromMap(Map<String, dynamic>.from(raw));
          if (item.workerId.isNotEmpty) {
            await writeWorker(item);
          }
        }
      }
    }

    final attendance = payload['attendance'];
    if (attendance is List) {
      for (final raw in attendance) {
        if (raw is Map) {
          final map = Map<String, dynamic>.from(raw);
          final item = AttendanceEntry.fromMap(map);
          final storageKey = (map['storageKey'] as String?) ?? item.dateKey;
          if (item.dateKey.isNotEmpty && storageKey.isNotEmpty) {
            await writeAttendance(item, storageKey: storageKey);
          }
        }
      }
    }

    final rooms = payload['roomGroups'];
    if (rooms is List) {
      for (final raw in rooms) {
        if (raw is Map) {
          final item = RoomGroup.fromMap(Map<String, dynamic>.from(raw));
          if (item.roomId.isNotEmpty) {
            await writeRoomGroup(item);
          }
        }
      }
    }

    final members = payload['roomMembers'];
    if (members is List) {
      for (final raw in members) {
        if (raw is Map) {
          final item = RoomMember.fromMap(Map<String, dynamic>.from(raw));
          if (item.memberId.isNotEmpty) {
            await writeRoomMember(item);
          }
        }
      }
    }

    final expenses = payload['roomExpenses'];
    if (expenses is List) {
      for (final raw in expenses) {
        if (raw is Map) {
          final item = RoomExpense.fromMap(Map<String, dynamic>.from(raw));
          if (item.expenseId.isNotEmpty) {
            await writeRoomExpense(item);
          }
        }
      }
    }

    final settlements = payload['roomSettlements'];
    if (settlements is List) {
      for (final raw in settlements) {
        if (raw is Map) {
          final item = RoomSettlementRecord.fromMap(
            Map<String, dynamic>.from(raw),
          );
          if (item.settlementId.isNotEmpty) {
            await writeRoomSettlement(item);
          }
        }
      }
    }

    final checklist = payload['checklist'];
    if (checklist is List) {
      for (final raw in checklist) {
        if (raw is Map) {
          final item = ChecklistItem.fromMap(Map<String, dynamic>.from(raw));
          if (item.itemId.isNotEmpty) {
            await writeChecklistItem(item);
          }
        }
      }
    }

    final udhaar = payload['udhaar'];
    if (udhaar is List) {
      for (final raw in udhaar) {
        if (raw is Map) {
          final item = UdhaarEntry.fromMap(Map<String, dynamic>.from(raw));
          if (item.entryId.isNotEmpty) {
            await writeUdhaarEntry(item);
          }
        }
      }
    }

    final budgetTx = payload['budgetTx'];
    if (budgetTx is List) {
      for (final raw in budgetTx) {
        if (raw is Map) {
          final item = BudgetTransaction.fromMap(Map<String, dynamic>.from(raw));
          if (item.txId.isNotEmpty) {
            await writeBudgetTransaction(item);
          }
        }
      }
    }

    final budgetConfigs = payload['budgetConfigs'];
    if (budgetConfigs is List) {
      for (final raw in budgetConfigs) {
        if (raw is Map) {
          final cfg = MonthlyBudgetConfig.fromMap(
            Map<String, dynamic>.from(raw),
          );
          if (cfg.monthKey.isNotEmpty) {
            await writeBudgetConfig(cfg);
          }
        }
      }
    }

    final budgetBills = payload['budgetBills'];
    if (budgetBills is List) {
      for (final raw in budgetBills) {
        if (raw is Map) {
          final bill = FixedBillItem.fromMap(Map<String, dynamic>.from(raw));
          if (bill.billId.isNotEmpty) {
            await writeFixedBill(bill);
          }
        }
      }
    }

    final budgetGoals = payload['budgetGoals'];
    if (budgetGoals is List) {
      for (final raw in budgetGoals) {
        if (raw is Map) {
          final goal = SavingsGoal.fromMap(Map<String, dynamic>.from(raw));
          if (goal.goalId.isNotEmpty) {
            await writeSavingsGoal(goal);
          }
        }
      }
    }

    final salaryPayments = payload['salaryPayments'];
    if (salaryPayments is List) {
      for (final raw in salaryPayments) {
        if (raw is Map) {
          final pay = SalaryPayment.fromMap(Map<String, dynamic>.from(raw));
          if (pay.paymentId.isNotEmpty) {
            await writeSalaryPayment(pay);
          }
        }
      }
    }
  }
}
