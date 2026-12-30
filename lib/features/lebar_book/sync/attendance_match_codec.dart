import 'dart:convert';
import 'dart:io';

import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';

/// One day as recorded in a shared month.
class SharedDay {
  const SharedDay({required this.status, this.otHours = 0, this.advance = 0});

  final AttendanceStatus status;
  final double otHours;
  final double advance;
}

/// A month of attendance shared by QR so the contractor and the worker can
/// compare their records ("हाजिरी मिलान").
class AttendanceMonthShare {
  const AttendanceMonthShare({
    required this.name,
    required this.year,
    required this.month,
    required this.days,
  });

  final String name;
  final int year;
  final int month;

  /// Day of month (1–31) → what was recorded.
  final Map<int, SharedDay> days;
}

class AttendanceDayDiff {
  const AttendanceDayDiff({required this.day, this.mine, this.theirs});

  final int day;
  final SharedDay? mine;
  final SharedDay? theirs;

  bool get statusDiffers => mine?.status != theirs?.status;
  bool get otDiffers =>
      ((mine?.otHours ?? 0) - (theirs?.otHours ?? 0)).abs() >= 0.01;
  bool get advanceDiffers =>
      ((mine?.advance ?? 0) - (theirs?.advance ?? 0)).abs() >= 0.5;
}

class AttendanceMatchResult {
  const AttendanceMatchResult({required this.matchedDays, required this.diffs});

  final int matchedDays;
  final List<AttendanceDayDiff> diffs;

  bool get allMatch => diffs.isEmpty;
}

class AttendanceMatchCodec {
  const AttendanceMatchCodec._();

  static const prefix = 'LBATT1:';

  static String _r2(double v) {
    final r = (v * 100).round() / 100.0;
    return r == r.roundToDouble() ? r.round().toString() : r.toString();
  }

  /// Builds the share from raw (not auto-filled) entries of one month.
  static AttendanceMonthShare fromEntries({
    required String name,
    required int year,
    required int month,
    required Iterable<AttendanceEntry> entries,
  }) {
    final key =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-';
    final days = <int, SharedDay>{};
    for (final e in entries) {
      if (!e.dateKey.startsWith(key)) continue;
      final day = int.tryParse(e.dateKey.substring(8));
      if (day == null) continue;
      days[day] = SharedDay(
        status: e.status,
        otHours: e.otHours,
        advance: e.advanceAmount,
      );
    }
    return AttendanceMonthShare(
      name: name,
      year: year,
      month: month,
      days: days,
    );
  }

  static String encode(AttendanceMonthShare share) {
    final sortedDays = share.days.keys.toList()..sort();
    final json = {
      'n': share.name,
      'm':
          '${share.year.toString().padLeft(4, '0')}-${share.month.toString().padLeft(2, '0')}',
      // "day:STATUS:ot:adv" keeps the QR small.
      'd': [
        for (final d in sortedDays)
          '$d:${share.days[d]!.status.shortCode}:${_r2(share.days[d]!.otHours)}:${_r2(share.days[d]!.advance)}',
      ],
    };
    final gz = gzip.encode(utf8.encode(jsonEncode(json)));
    return '$prefix${base64UrlEncode(gz)}';
  }

  static AttendanceMonthShare? decode(String raw) {
    final text = raw.trim();
    if (!text.startsWith(prefix)) return null;
    try {
      final bytes = gzip.decode(
        base64Url.decode(base64Url.normalize(text.substring(prefix.length))),
      );
      final json = jsonDecode(utf8.decode(bytes));
      if (json is! Map) return null;
      final m = (json['m'] ?? '').toString();
      final year = int.tryParse(m.length >= 4 ? m.substring(0, 4) : '');
      final month = int.tryParse(m.length >= 7 ? m.substring(5, 7) : '');
      if (year == null || month == null || month < 1 || month > 12) {
        return null;
      }
      final days = <int, SharedDay>{};
      final list = json['d'];
      if (list is List) {
        for (final item in list) {
          final parts = item.toString().split(':');
          if (parts.length < 2) continue;
          final day = int.tryParse(parts[0]);
          if (day == null || day < 1 || day > 31) continue;
          days[day] = SharedDay(
            status: AttendanceStatus.fromName(parts[1]),
            otHours: parts.length > 2 ? double.tryParse(parts[2]) ?? 0 : 0,
            advance: parts.length > 3 ? double.tryParse(parts[3]) ?? 0 : 0,
          );
        }
      }
      return AttendanceMonthShare(
        name: (json['n'] ?? '').toString(),
        year: year,
        month: month,
        days: days,
      );
    } catch (_) {
      return null;
    }
  }

  static AttendanceMatchResult compare({
    required AttendanceMonthShare mine,
    required AttendanceMonthShare theirs,
  }) {
    final allDays = {...mine.days.keys, ...theirs.days.keys}.toList()..sort();
    var matched = 0;
    final diffs = <AttendanceDayDiff>[];
    for (final d in allDays) {
      final diff = AttendanceDayDiff(
        day: d,
        mine: mine.days[d],
        theirs: theirs.days[d],
      );
      if (diff.statusDiffers || diff.otDiffers || diff.advanceDiffers) {
        diffs.add(diff);
      } else {
        matched++;
      }
    }
    return AttendanceMatchResult(matchedDays: matched, diffs: diffs);
  }
}
