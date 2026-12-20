import 'dart:convert';
import 'dart:io';

import 'package:lebar_book/features/room_book/data/room_expense.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/data/room_member.dart';
import 'package:lebar_book/features/room_book/data/room_settlement_record.dart';

class RoomSyncBundle {
  const RoomSyncBundle({
    required this.room,
    required this.members,
    required this.expenses,
    required this.settlements,
  });

  final RoomGroup room;
  final List<RoomMember> members;
  final List<RoomExpense> expenses;
  final List<RoomSettlementRecord> settlements;

  Map<String, dynamic> toCompactMap({int? maxExpenses}) {
    final sortedExpenses = List<RoomExpense>.from(expenses)
      ..sort((a, b) {
        final byDate = b.dateKey.compareTo(a.dateKey);
        return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
      });
    final chosenExpenses =
        maxExpenses != null && maxExpenses < sortedExpenses.length
        ? sortedExpenses.take(maxExpenses).toList()
        : sortedExpenses;

    return <String, dynamic>{
      'v': 1,
      'r': [
        room.roomId,
        room.roomName,
        room.roomCode,
        room.createdAtMs,
        room.isArchived ? 1 : 0,
        room.archivedAtMs,
        room.cycleLabel,
        room.deletedExpenseIds,
        room.deletedSettlementIds,
        room.deletedMemberIds,
      ],
      'm': [
        for (final m in members)
          [m.memberId, m.name, m.phone, m.isActive ? 1 : 0],
      ],
      'e': [
        for (final e in chosenExpenses)
          [
            e.expenseId,
            e.dateKey,
            e.itemName,
            e.category.index,
            e.amount,
            e.paidById,
            e.splitMemberIds,
            e.isSettled ? 1 : 0,
            e.createdAtMs,
            e.effectiveUpdatedAtMs,
          ],
      ],
      's': [
        for (final s in settlements)
          [
            s.settlementId,
            s.fromMemberId,
            s.toMemberId,
            s.amount,
            s.dateKey,
            s.note,
            s.createdAtMs,
          ],
      ],
    };
  }

  static RoomSyncBundle? fromCompactMap(Map<String, dynamic> map) {
    if (map['v'] != 1) return null;
    final rRaw = map['r'];
    if (rRaw is! List || rRaw.length < 4) return null;
    final roomId = rRaw[0].toString();
    final roomName = rRaw[1].toString();
    if (roomId.isEmpty || roomName.isEmpty) return null;

    final deletedExp = rRaw.length > 7 && rRaw[7] is List
        ? (rRaw[7] as List)
              .map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList()
        : const <String>[];
    final deletedSet = rRaw.length > 8 && rRaw[8] is List
        ? (rRaw[8] as List)
              .map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList()
        : const <String>[];
    final deletedMembers = rRaw.length > 9 && rRaw[9] is List
        ? (rRaw[9] as List)
              .map((e) => e.toString())
              .where((e) => e.isNotEmpty)
              .toList()
        : const <String>[];

    final room = RoomGroup(
      roomId: roomId,
      roomName: roomName,
      roomCode: rRaw[2].toString(),
      createdAtMs: (rRaw[3] as num?)?.toInt() ?? 0,
      isArchived: rRaw.length > 4 && rRaw[4] == 1,
      archivedAtMs: rRaw.length > 5 ? ((rRaw[5] as num?)?.toInt() ?? 0) : 0,
      cycleLabel: rRaw.length > 6 ? rRaw[6].toString() : '',
      deletedExpenseIds: deletedExp,
      deletedSettlementIds: deletedSet,
      deletedMemberIds: deletedMembers,
    );

    final members = <RoomMember>[];
    final mRaw = map['m'];
    if (mRaw is List) {
      for (final item in mRaw) {
        if (item is! List || item.length < 2) continue;
        final memberId = item[0].toString();
        final name = item[1].toString();
        if (memberId.isEmpty || name.isEmpty) continue;
        members.add(
          RoomMember(
            memberId: memberId,
            roomId: roomId,
            name: name,
            phone: item.length > 2 ? item[2].toString() : '',
            isActive: item.length > 3 ? item[3] == 1 : true,
          ),
        );
      }
    }

    final expenses = <RoomExpense>[];
    final eRaw = map['e'];
    if (eRaw is List) {
      for (final item in eRaw) {
        if (item is! List || item.length < 7) continue;
        final expId = item[0].toString();
        if (expId.isEmpty) continue;
        final catIdx = ((item[3] as num?)?.toInt() ?? 0).clamp(
          0,
          ExpenseCategory.values.length - 1,
        );
        final createdAt = item.length > 8
            ? ((item[8] as num?)?.toInt() ?? 0)
            : 0;
        final updatedAt = item.length > 9
            ? ((item[9] as num?)?.toInt() ?? createdAt)
            : createdAt;
        expenses.add(
          RoomExpense(
            expenseId: expId,
            roomId: roomId,
            dateKey: item[1].toString(),
            itemName: item[2].toString(),
            category: ExpenseCategory.values[catIdx],
            amount: (item[4] as num?)?.toDouble() ?? 0.0,
            paidById: item[5].toString(),
            splitMemberIds: item[6] is List
                ? (item[6] as List)
                      .map((e) => e.toString())
                      .where((e) => e.isNotEmpty)
                      .toList()
                : const [],
            isSettled: item.length > 7 && item[7] == 1,
            createdAtMs: createdAt,
            updatedAtMs: updatedAt,
          ),
        );
      }
    }

    final settlements = <RoomSettlementRecord>[];
    final sRaw = map['s'];
    if (sRaw is List) {
      for (final item in sRaw) {
        if (item is! List || item.length < 5) continue;
        final sid = item[0].toString();
        if (sid.isEmpty) continue;
        settlements.add(
          RoomSettlementRecord(
            settlementId: sid,
            roomId: roomId,
            fromMemberId: item[1].toString(),
            toMemberId: item[2].toString(),
            amount: (item[3] as num?)?.toDouble() ?? 0.0,
            dateKey: item[4].toString(),
            note: item.length > 5 ? item[5].toString() : '',
            createdAtMs: item.length > 6
                ? ((item[6] as num?)?.toInt() ?? 0)
                : 0,
          ),
        );
      }
    }

    return RoomSyncBundle(
      room: room,
      members: members,
      expenses: expenses,
      settlements: settlements,
    );
  }
}

class RoomLiveSyncEndpoint {
  const RoomLiveSyncEndpoint({
    required this.hosts,
    required this.port,
    required this.token,
    required this.roomId,
    required this.roomName,
  });

  final List<String> hosts;
  final int port;
  final String token;
  final String roomId;
  final String roomName;

  Map<String, dynamic> toMap() => {
    'h': hosts,
    'p': port,
    't': token,
    'r': roomId,
    'n': roomName,
  };

  static RoomLiveSyncEndpoint? fromMap(Map<String, dynamic> map) {
    final hosts = (map['h'] as List?)
        ?.map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final port = (map['p'] as num?)?.toInt() ?? 0;
    final token = (map['t'] as String?) ?? '';
    final roomId = (map['r'] as String?) ?? '';
    final roomName = (map['n'] as String?) ?? '';
    if (hosts == null ||
        hosts.isEmpty ||
        port <= 0 ||
        token.isEmpty ||
        roomId.isEmpty) {
      return null;
    }
    return RoomLiveSyncEndpoint(
      hosts: hosts,
      port: port,
      token: token,
      roomId: roomId,
      roomName: roomName,
    );
  }
}

sealed class RoomQrParsed {
  const RoomQrParsed();
}

class RoomQrParsedOffline extends RoomQrParsed {
  const RoomQrParsedOffline(this.bundle);

  final RoomSyncBundle bundle;
}

class RoomQrParsedLiveSync extends RoomQrParsed {
  const RoomQrParsedLiveSync(this.endpoint);

  final RoomLiveSyncEndpoint endpoint;
}

class RoomQrEncodeResult {
  const RoomQrEncodeResult({
    required this.payload,
    required this.isTruncated,
    required this.includedExpenses,
    required this.totalExpenses,
  });

  final String payload;
  final bool isTruncated;
  final int includedExpenses;
  final int totalExpenses;
}

class RoomSyncCodec {
  const RoomSyncCodec._();

  static const offlinePrefix = 'LBROOM1:';
  static const liveSyncPrefix = 'LBSYNC1:';
  static const int defaultMaxQrChars = 1900;

  static String _compressPayload(Map<String, dynamic> map) {
    final jsonBytes = utf8.encode(jsonEncode(map));
    final gzBytes = gzip.encode(jsonBytes);
    return '$offlinePrefix${base64UrlEncode(gzBytes)}';
  }

  static String encodeFullTransferText(RoomSyncBundle bundle) =>
      _compressPayload(bundle.toCompactMap());

  static RoomQrEncodeResult encodeOfflineQr(
    RoomSyncBundle bundle, {
    int maxQrChars = defaultMaxQrChars,
  }) {
    final total = bundle.expenses.length;
    final full = _compressPayload(bundle.toCompactMap());
    if (full.length <= maxQrChars) {
      return RoomQrEncodeResult(
        payload: full,
        isTruncated: false,
        includedExpenses: total,
        totalExpenses: total,
      );
    }

    var lo = 0;
    var hi = total;
    var bestCount = 0;
    var bestPayload = _compressPayload(bundle.toCompactMap(maxExpenses: 0));
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final candidate = _compressPayload(bundle.toCompactMap(maxExpenses: mid));
      if (candidate.length <= maxQrChars) {
        bestCount = mid;
        bestPayload = candidate;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }

    return RoomQrEncodeResult(
      payload: bestPayload,
      isTruncated: bestCount < total,
      includedExpenses: bestCount,
      totalExpenses: total,
    );
  }

  static String encodeLiveSyncQr(RoomLiveSyncEndpoint endpoint) {
    final raw = utf8.encode(jsonEncode(endpoint.toMap()));
    return '$liveSyncPrefix${base64UrlEncode(raw)}';
  }

  static RoomQrParsed? decodeQrPayload(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith(offlinePrefix)) {
      final encoded = trimmed.substring(offlinePrefix.length);
      try {
        final gzBytes = base64Url.decode(base64Url.normalize(encoded));
        final jsonBytes = gzip.decode(gzBytes);
        final decoded = jsonDecode(utf8.decode(jsonBytes));
        if (decoded is! Map) return null;
        final bundle = RoomSyncBundle.fromCompactMap(
          Map<String, dynamic>.from(decoded),
        );
        return bundle != null ? RoomQrParsedOffline(bundle) : null;
      } catch (_) {
        return null;
      }
    }

    if (trimmed.startsWith(liveSyncPrefix)) {
      final encoded = trimmed.substring(liveSyncPrefix.length);
      try {
        final rawJson = utf8.decode(
          base64Url.decode(base64Url.normalize(encoded)),
        );
        final decoded = jsonDecode(rawJson);
        if (decoded is! Map) return null;
        final endpoint = RoomLiveSyncEndpoint.fromMap(
          Map<String, dynamic>.from(decoded),
        );
        return endpoint != null ? RoomQrParsedLiveSync(endpoint) : null;
      } catch (_) {
        return null;
      }
    }

    return null;
  }
}
