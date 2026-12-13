import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/data/room_settlement_record.dart';

class MemberBalance {
  const MemberBalance({
    required this.member,
    required this.paidAmount,
    required this.shareAmount,
    required this.netBalance,
  });

  final RoomMember member;
  final double paidAmount;
  final double shareAmount;
  final double netBalance;
}

class SettlementTransfer {
  const SettlementTransfer({
    required this.fromMember,
    required this.toMember,
    required this.amount,
  });

  final RoomMember fromMember;
  final RoomMember toMember;
  final double amount;
}

class RoomSettlementSummary {
  const RoomSettlementSummary({
    required this.totalSpend,
    required this.perPersonAverage,
    required this.expenseCount,
    required this.memberBalances,
    required this.transfers,
  });

  final double totalSpend;
  final double perPersonAverage;
  final int expenseCount;
  final List<MemberBalance> memberBalances;
  final List<SettlementTransfer> transfers;
}

class _LedgerNode {
  _LedgerNode(this.member, this.balancePaise);

  final RoomMember member;
  int balancePaise;
}

class RoomSettlementCalculator {
  const RoomSettlementCalculator._();

  static RoomSettlementSummary calculate({
    required List<RoomMember> members,
    required List<RoomExpense> expenses,
    List<RoomSettlementRecord> settlements = const [],
  }) {
    final memberMap = <String, RoomMember>{
      for (final m in members) m.memberId: m,
    };

    final paidPaise = <String, int>{for (final m in members) m.memberId: 0};
    final sharePaise = <String, int>{for (final m in members) m.memberId: 0};
    final netPaise = <String, int>{for (final m in members) m.memberId: 0};

    void ensureMember(String id) {
      if (memberMap.containsKey(id)) return;
      memberMap[id] = RoomMember(
        memberId: id,
        roomId: '',
        name: 'Member',
        isActive: false,
      );
      paidPaise[id] = 0;
      sharePaise[id] = 0;
      netPaise[id] = 0;
    }

    var totalSpendPaise = 0;
    var activeExpenseCount = 0;

    for (final expense in expenses) {
      if (expense.isSettled || expense.amount <= 0) continue;
      final splitIds = expense.splitMemberIds
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();
      if (splitIds.isEmpty) continue;

      final amountPaise = (expense.amount * 100).round();
      if (amountPaise <= 0) continue;

      activeExpenseCount++;
      totalSpendPaise += amountPaise;

      ensureMember(expense.paidById);
      paidPaise[expense.paidById] =
          (paidPaise[expense.paidById] ?? 0) + amountPaise;
      netPaise[expense.paidById] =
          (netPaise[expense.paidById] ?? 0) + amountPaise;

      final count = splitIds.length;
      final baseShare = amountPaise ~/ count;
      final remainder = amountPaise % count;

      for (var i = 0; i < count; i++) {
        final memberId = splitIds[i];
        ensureMember(memberId);
        final memberShare = baseShare + (i < remainder ? 1 : 0);
        sharePaise[memberId] = (sharePaise[memberId] ?? 0) + memberShare;
        netPaise[memberId] = (netPaise[memberId] ?? 0) - memberShare;
      }
    }

    for (final record in settlements) {
      final amountPaise = (record.amount * 100).round();
      if (amountPaise <= 0) continue;
      ensureMember(record.fromMemberId);
      ensureMember(record.toMemberId);
      netPaise[record.fromMemberId] =
          (netPaise[record.fromMemberId] ?? 0) + amountPaise;
      netPaise[record.toMemberId] =
          (netPaise[record.toMemberId] ?? 0) - amountPaise;
    }

    final balances = <MemberBalance>[
      for (final member in memberMap.values)
        MemberBalance(
          member: member,
          paidAmount: (paidPaise[member.memberId] ?? 0) / 100.0,
          shareAmount: (sharePaise[member.memberId] ?? 0) / 100.0,
          netBalance: (netPaise[member.memberId] ?? 0) / 100.0,
        ),
    ];

    final creditors = <_LedgerNode>[];
    final debtors = <_LedgerNode>[];

    for (final entry in netPaise.entries) {
      final value = entry.value;
      final member = memberMap[entry.key]!;
      if (value > 1) {
        creditors.add(_LedgerNode(member, value));
      } else if (value < -1) {
        debtors.add(_LedgerNode(member, -value));
      }
    }

    creditors.sort((a, b) {
      final byAmt = b.balancePaise.compareTo(a.balancePaise);
      return byAmt != 0
          ? byAmt
          : a.member.memberId.compareTo(b.member.memberId);
    });
    debtors.sort((a, b) {
      final byAmt = b.balancePaise.compareTo(a.balancePaise);
      return byAmt != 0
          ? byAmt
          : a.member.memberId.compareTo(b.member.memberId);
    });

    final transfers = <SettlementTransfer>[];
    var ci = 0;
    var di = 0;

    while (ci < creditors.length && di < debtors.length) {
      final creditor = creditors[ci];
      final debtor = debtors[di];
      final amount = creditor.balancePaise < debtor.balancePaise
          ? creditor.balancePaise
          : debtor.balancePaise;

      if (amount > 1) {
        transfers.add(
          SettlementTransfer(
            fromMember: debtor.member,
            toMember: creditor.member,
            amount: amount / 100.0,
          ),
        );
      }

      creditor.balancePaise -= amount;
      debtor.balancePaise -= amount;

      if (creditor.balancePaise <= 1) ci++;
      if (debtor.balancePaise <= 1) di++;
    }

    final activeMembersCount = members.where((m) => m.isActive).length;
    final denom = activeMembersCount > 0
        ? activeMembersCount
        : memberMap.length;
    final avgPaise = denom > 0 ? totalSpendPaise / denom : 0.0;

    return RoomSettlementSummary(
      totalSpend: totalSpendPaise / 100.0,
      perPersonAverage: avgPaise / 100.0,
      expenseCount: activeExpenseCount,
      memberBalances: balances,
      transfers: transfers,
    );
  }
}
