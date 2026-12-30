import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/features/lebar_book/sync/attendance_match_codec.dart';

void main() {
  final entries = [
    for (var d = 1; d <= 31; d++)
      AttendanceEntry(
        dateKey: '2026-12-${d.toString().padLeft(2, '0')}',
        status: d % 7 == 0 ? AttendanceStatus.absent : AttendanceStatus.present,
        otHours: d % 3 == 0 ? 2.5 : 0,
        advanceAmount: d % 5 == 0 ? 500 : 0,
      ),
    // Other month must be ignored.
    const AttendanceEntry(
      dateKey: '2026-11-30',
      status: AttendanceStatus.present,
    ),
  ];

  test('encode → decode keeps every day and stays QR-sized', () {
    final share = AttendanceMatchCodec.fromEntries(
      name: 'रामू मिस्त्री',
      year: 2026,
      month: 12,
      entries: entries,
    );
    final code = AttendanceMatchCodec.encode(share);
    expect(code.startsWith(AttendanceMatchCodec.prefix), isTrue);
    expect(code.length, lessThan(600));

    final back = AttendanceMatchCodec.decode(code)!;
    expect(back.name, 'रामू मिस्त्री');
    expect(back.year, 2026);
    expect(back.month, 12);
    expect(back.days.length, 31);
    expect(back.days[3]!.otHours, 2.5);
    expect(back.days[5]!.advance, 500);
    expect(back.days[7]!.status, AttendanceStatus.absent);
  });

  test('compare lists only the days that differ', () {
    final mine = AttendanceMatchCodec.fromEntries(
      name: 'A',
      year: 2026,
      month: 12,
      entries: entries,
    );
    final theirsDays = Map<int, SharedDay>.of(mine.days)
      ..[10] = const SharedDay(status: AttendanceStatus.halfDay)
      ..[12] = const SharedDay(status: AttendanceStatus.present, otHours: 4)
      ..remove(20);
    final result = AttendanceMatchCodec.compare(
      mine: mine,
      theirs: AttendanceMonthShare(
        name: 'B',
        year: 2026,
        month: 12,
        days: theirsDays,
      ),
    );
    expect(result.matchedDays, 28);
    expect(result.diffs.map((d) => d.day), [10, 12, 20]);
    expect(result.diffs.first.statusDiffers, isTrue);
    expect(result.diffs[1].otDiffers, isTrue);
    expect(result.diffs[2].theirs, isNull);
  });

  test('rejects foreign or broken codes', () {
    expect(AttendanceMatchCodec.decode('hello'), isNull);
    expect(AttendanceMatchCodec.decode('LBATT1:@@@'), isNull);
  });
}
