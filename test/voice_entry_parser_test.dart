import 'package:flutter_test/flutter_test.dart';
import 'package:lebar_book/core/utils/voice_entry_parser.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';

void main() {
  void expectDraft(
    String text, {
    AttendanceStatus? status,
    double? ot,
    double? adv,
  }) {
    final d = VoiceEntryParser.parse(text);
    expect(d.status, status, reason: 'status for "$text"');
    expect(d.otHours, ot, reason: 'OT for "$text"');
    expect(d.advanceAmount, adv, reason: 'advance for "$text"');
  }

  group('VoiceEntryParser', () {
    test('Hindi with digits', () {
      expectDraft(
        'आज हाजिर 2 घंटे ओवरटाइम 500 खर्ची',
        status: AttendanceStatus.present,
        ot: 2,
        adv: 500,
      );
    });

    test('Hindi number words incl. सौ multiplier', () {
      expectDraft(
        'आज हाजिर, दो घंटे ओवरटाइम, पांच सौ रुपये खर्ची',
        status: AttendanceStatus.present,
        ot: 2,
        adv: 500,
      );
    });

    test('half day with डेढ़ hours', () {
      expectDraft(
        'आधा दिन ओटी डेढ़ घंटा',
        status: AttendanceStatus.halfDay,
        ot: 1.5,
      );
    });

    test('absent phrases', () {
      expectDraft('आज छुट्टी', status: AttendanceStatus.absent);
      expectDraft('हाजिर नहीं था', status: AttendanceStatus.absent);
    });

    test('Devanagari digits, साढ़े and comma amounts', () {
      expectDraft('४ घंटे ओटी', ot: 4);
      expectDraft('साढ़े तीन घंटे ओवरटाइम', ot: 3.5);
      expectDraft('एडवांस ₹1,500', adv: 1500);
    });

    test('English & Hinglish', () {
      expectDraft(
        'present 3 hours overtime 200 advance',
        status: AttendanceStatus.present,
        ot: 3,
        adv: 200,
      );
      expectDraft(
        'half day ot dedh ghante kharchi 300',
        status: AttendanceStatus.halfDay,
        ot: 1.5,
        adv: 300,
      );
    });

    test('does not read "got" as OT and ignores unrelated speech', () {
      expectDraft('got 500 advance', adv: 500);
      expect(VoiceEntryParser.parse('kal ka hisab').isEmpty, isTrue);
    });
  });
}
