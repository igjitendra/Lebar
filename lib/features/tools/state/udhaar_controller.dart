import 'package:flutter/foundation.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/features/tools/data/udhaar_entry.dart';
import 'package:lebar_book/services/app_share_service.dart';
import 'package:uuid/uuid.dart';

class UdhaarPersonSummary {
  const UdhaarPersonSummary({
    required this.personKey,
    required this.displayName,
    required this.phone,
    required this.givenTotal,
    required this.receivedTotal,
    required this.netBalance,
    required this.lastActivityMs,
    required this.entries,
  });

  final String personKey;
  final String displayName;
  final String phone;
  final double givenTotal;
  final double receivedTotal;
  final double netBalance; // >0 = Will Get (Dena baaki), <0 = Will Give
  final int lastActivityMs;
  final List<UdhaarEntry> entries;
}

class UdhaarOverview {
  const UdhaarOverview({
    required this.totalToReceive,
    required this.totalToGive,
    required this.people,
  });

  final double totalToReceive;
  final double totalToGive;
  final List<UdhaarPersonSummary> people;

  double get netPosition =>
      ((totalToReceive - totalToGive) * 100).round() / 100.0;
}

class UdhaarController extends ChangeNotifier {
  UdhaarController() {
    load();
  }

  static const _uuid = Uuid();

  List<UdhaarEntry> _entries = [];

  List<UdhaarEntry> get allEntries => List.unmodifiable(_entries);

  static String normalizeName(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  void load() {
    _entries = LocalStore.readUdhaarEntries();
    notifyListeners();
  }

  void _sortEntries() {
    _entries.sort((a, b) {
      final byDate = b.dateKey.compareTo(a.dateKey);
      return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
    });
  }

  UdhaarOverview computeOverview() {
    final grouped = <String, List<UdhaarEntry>>{};
    for (final entry in _entries) {
      final key = normalizeName(entry.personName);
      if (key.isEmpty) continue;
      grouped.putIfAbsent(key, () => []).add(entry);
    }

    var totalGet = 0.0;
    var totalGive = 0.0;
    final people = <UdhaarPersonSummary>[];

    for (final pair in grouped.entries) {
      final list = List<UdhaarEntry>.from(pair.value)
        ..sort((a, b) {
          final byDate = b.dateKey.compareTo(a.dateKey);
          return byDate != 0 ? byDate : b.createdAtMs.compareTo(a.createdAtMs);
        });

      var displayName = list.first.personName.trim();
      var phone = '';
      var given = 0.0;
      var received = 0.0;
      var lastMs = 0;

      for (final e in list) {
        if (phone.isEmpty && e.personPhone.trim().isNotEmpty) {
          phone = e.personPhone.trim();
        }
        if (e.createdAtMs > lastMs) {
          lastMs = e.createdAtMs;
          if (e.personName.trim().isNotEmpty) {
            displayName = e.personName.trim();
          }
        }
        if (e.type == UdhaarType.given) {
          given += e.amount;
        } else {
          received += e.amount;
        }
      }

      given = (given * 100).round() / 100.0;
      received = (received * 100).round() / 100.0;
      final net = ((given - received) * 100).round() / 100.0;

      if (net > 0.005) {
        totalGet += net;
      } else if (net < -0.005) {
        totalGive += -net;
      }

      people.add(
        UdhaarPersonSummary(
          personKey: pair.key,
          displayName: displayName,
          phone: phone,
          givenTotal: given,
          receivedTotal: received,
          netBalance: net,
          lastActivityMs: lastMs,
          entries: list,
        ),
      );
    }

    people.sort((a, b) {
      final aSettled = a.netBalance.abs() <= 0.005;
      final bSettled = b.netBalance.abs() <= 0.005;
      if (aSettled != bSettled) return aSettled ? 1 : -1;
      return b.lastActivityMs.compareTo(a.lastActivityMs);
    });

    return UdhaarOverview(
      totalToReceive: (totalGet * 100).round() / 100.0,
      totalToGive: (totalGive * 100).round() / 100.0,
      people: people,
    );
  }

  Future<void> saveEntry({
    String? existingId,
    required String personName,
    String personPhone = '',
    required double amount,
    required UdhaarType type,
    required DateTime date,
    String note = '',
  }) async {
    final cleanName = personName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanName.isEmpty || amount <= 0) return;

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final id = existingId ?? _uuid.v4();
    final idx = _entries.indexWhere((e) => e.entryId == id);
    final entry = UdhaarEntry(
      entryId: id,
      personName: cleanName,
      personPhone: personPhone.trim(),
      amount: (amount * 100).round() / 100.0,
      type: type,
      dateKey: AppDateUtils.dayKey(date),
      note: note.trim(),
      createdAtMs: idx >= 0 ? _entries[idx].createdAtMs : nowMs,
    );

    if (idx >= 0) {
      _entries[idx] = entry;
    } else {
      _entries.insert(0, entry);
    }
    _sortEntries();
    notifyListeners();
    await LocalStore.writeUdhaarEntry(entry);
  }

  Future<void> deleteEntry(String entryId) async {
    _entries.removeWhere((e) => e.entryId == entryId);
    notifyListeners();
    await LocalStore.removeUdhaarEntry(entryId);
  }

  Future<void> settlePersonFull(
    UdhaarPersonSummary person, {
    String note = '',
  }) async {
    if (person.netBalance.abs() <= 0.005) return;
    final isToGet = person.netBalance > 0;
    await saveEntry(
      personName: person.displayName,
      personPhone: person.phone,
      amount: person.netBalance.abs(),
      type: isToGet ? UdhaarType.received : UdhaarType.given,
      date: AppDateUtils.dateOnly(DateTime.now()),
      note: note,
    );
  }

  String formatPersonWhatsAppText(
    UdhaarPersonSummary person, {
    required bool hindi,
  }) {
    final buf = StringBuffer();
    buf.writeln(
      AppStrings.current.t('📒 *उधार खाता विवरण: ${person.displayName}*', '📒 *Udhaar Ledger: ${person.displayName}*', '📒 *Udhaar Ledger: {0}*', [person.displayName]),
    );
    buf.writeln('');
    buf.writeln(
      AppStrings.current.t('• कुल दिया: ${AppFormatters.formatInr(person.givenTotal)}\n'
                '• कुल जमा/मिला: ${AppFormatters.formatInr(person.receivedTotal)}', '• Total Given: ${AppFormatters.formatInr(person.givenTotal)}\n'
                '• Total Received: ${AppFormatters.formatInr(person.receivedTotal)}', '• Total Given: {0}\n• Total Received: {1}', [AppFormatters.formatInr(person.givenTotal), AppFormatters.formatInr(person.receivedTotal)]),
    );
    if (person.netBalance > 0.005) {
      buf.writeln(
        AppStrings.current.t('✅ *बाकी लेना है: ${AppFormatters.formatInr(person.netBalance)}*', '✅ *Balance To Receive: ${AppFormatters.formatInr(person.netBalance)}*', '✅ *Balance To Receive: {0}*', [AppFormatters.formatInr(person.netBalance)]),
      );
    } else if (person.netBalance < -0.005) {
      buf.writeln(
        AppStrings.current.t('🔸 *बाकी देना है: ${AppFormatters.formatInr(-person.netBalance)}*', '🔸 *Balance To Give: ${AppFormatters.formatInr(-person.netBalance)}*', '🔸 *Balance To Give: {0}*', [AppFormatters.formatInr(-person.netBalance)]),
      );
    } else {
      buf.writeln(AppStrings.current.t('🎉 *हिसाब बराबर है*', '🎉 *All Settled Up*'));
    }
    if (person.entries.isNotEmpty) {
      buf.writeln('');
      buf.writeln(AppStrings.current.t('ताज़ा एंट्री:', 'Recent Entries:'));
      for (final e in person.entries.take(6)) {
        final d = AppDateUtils.formatShortDate(
          AppDateUtils.parseDayKey(e.dateKey),
          hindi: hindi,
        );
        final tag = e.type == UdhaarType.given
            ? (AppStrings.current.t('दिया', 'Gave'))
            : (AppStrings.current.t('मिला', 'Got'));
        final noteSuffix = e.note.isNotEmpty ? ' (${e.note})' : '';
        buf.writeln(
          '- $d: $tag ${AppFormatters.formatInr(e.amount)}$noteSuffix',
        );
      }
    }
    buf.writeln('');
    buf.write(AppShareService.textShareFooter(hindi: hindi));
    return buf.toString();
  }
}
