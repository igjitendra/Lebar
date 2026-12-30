import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';

/// What the worker said, turned into attendance fields. `null` = not spoken.
class VoiceEntryDraft {
  const VoiceEntryDraft({
    this.status,
    this.otHours,
    this.advanceAmount,
    required this.heardText,
  });

  final AttendanceStatus? status;
  final double? otHours;
  final double? advanceAmount;
  final String heardText;

  bool get isEmpty =>
      status == null && otHours == null && advanceAmount == null;
}

/// Understands short Hindi / Hinglish / English phrases such as
/// "आज हाजिर, 2 घंटे ओवरटाइम, 500 खर्ची" or "half day ot dedh ghanta".
class VoiceEntryParser {
  const VoiceEntryParser._();

  static const _units = <String, double>{
    // Hindi (Devanagari)
    'शून्य': 0, 'एक': 1, 'दो': 2, 'तीन': 3, 'चार': 4, 'पांच': 5, 'पाँच': 5,
    'छह': 6, 'छः': 6, 'छे': 6, 'सात': 7, 'आठ': 8, 'नौ': 9, 'दस': 10,
    'ग्यारह': 11, 'बारह': 12, 'पंद्रह': 15, 'बीस': 20, 'पच्चीस': 25,
    'तीस': 30, 'चालीस': 40, 'पचास': 50,
    'आधा': 0.5, 'डेढ़': 1.5, 'डेढ': 1.5, 'ढाई': 2.5, 'साढ़े': -1,
    // Hinglish (Roman)
    'ek': 1, 'do': 2, 'teen': 3, 'char': 4, 'paanch': 5, 'panch': 5,
    'chhe': 6, 'saat': 7, 'aath': 8, 'nau': 9, 'das': 10,
    'adha': 0.5, 'aadha': 0.5, 'dedh': 1.5, 'dhai': 2.5, 'sadhe': -1,
    // English
    'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'six': 6,
    'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10, 'half': 0.5,
  };

  static const _multipliers = <String, double>{
    'सौ': 100,
    'हजार': 1000,
    'हज़ार': 1000,
    'sau': 100,
    'hazaar': 1000,
    'hazar': 1000,
    'hundred': 100,
    'thousand': 1000,
  };

  static const _hourWords =
      r'(?<![a-z\u0900-\u097f])(?:घंटे|घंटा|घण्टे|घण्टा|घंटों|ghante|ghanta|hours?|hrs?|h)(?![a-z])';
  static const _otWords =
      r'(?<![a-z\u0900-\u097f])(?:ओवरटाइम|ओवर टाइम|ओटी|ओ टी|overtime|over time|ot)(?![a-z])';
  static const _advWords =
      r'(?<![a-z\u0900-\u097f])(?:खर्ची|खर्चा|एडवांस|एडवान्स|अडवांस|advance|kharchi|kharcha)(?![a-z])';
  static const _rupeeWords = r'(?:रुपये|रुपए|रूपये|रुपया|rupees?|rs\.?|₹)';
  static const _num = r'(\d+(?:\.\d+)?)';

  static VoiceEntryDraft parse(String raw) {
    final text = _normalize(raw);
    // Status words like "आधा दिन" / "half day" are matched before number
    // words are turned into digits.
    final plain = raw.toLowerCase();

    AttendanceStatus? status;
    if (RegExp(
      r'(आधा दिन|आधे दिन|हाफ डे|हाफ़ डे|half day|halfday|hafday|aadha din|adha din)',
    ).hasMatch(plain)) {
      status = AttendanceStatus.halfDay;
    } else if (RegExp(
      r'(हाजिर नहीं|हाज़िर नहीं|छुट्टी|गैरहाजिर|गैर हाजिर|ग़ैरहाज़िर|absent|ऐब्सेंट|नहीं गया|नहीं आया|नहीं गई|chutti|leave)',
    ).hasMatch(plain)) {
      status = AttendanceStatus.absent;
    } else if (RegExp(
      r'(हाजिर|हाज़िर|हाजिरी|हाज़िरी|प्रेजेंट|प्रेसेंट|present|haazir|hazir|हाजरी|काम किया|ड्यूटी की|duty)',
    ).hasMatch(plain)) {
      status = AttendanceStatus.present;
    }

    double? ot;
    final otPatterns = [
      RegExp('$_num\\s*$_hourWords\\s*(?:का\\s*|ka\\s*|of\\s*)?$_otWords'),
      RegExp('$_otWords\\s*(?:के\\s*|ke\\s*)?$_num\\s*$_hourWords?'),
      RegExp('$_num\\s*$_otWords'),
    ];
    for (final re in otPatterns) {
      final m = re.firstMatch(text);
      if (m != null) {
        ot = double.tryParse(m.group(1)!);
        if (ot != null) break;
      }
    }

    double? adv;
    final advPatterns = [
      RegExp(
        '$_rupeeWords?\\s*$_num\\s*$_rupeeWords?\\s*(?:की\\s*|ki\\s*)?$_advWords',
      ),
      RegExp('$_advWords\\s*(?:में\\s*|मे\\s*|of\\s*)?$_rupeeWords?\\s*$_num'),
    ];
    for (final re in advPatterns) {
      final m = re.firstMatch(text);
      if (m != null) {
        adv = double.tryParse(m.group(1)!);
        if (adv != null) break;
      }
    }

    return VoiceEntryDraft(
      status: status,
      otHours: ot == null ? null : ot.clamp(0.0, 24.0).toDouble(),
      advanceAmount: adv == null || adv <= 0 ? null : adv,
      heardText: raw.trim(),
    );
  }

  /// Lower-cases, converts Devanagari digits and number words to ASCII
  /// digits ("पांच सौ" → "500", "साढ़े तीन" → "3.5", "1,500" → "1500").
  static String _normalize(String raw) {
    var s = raw.toLowerCase();
    const deva = '०१२३४५६७८९';
    for (var i = 0; i < deva.length; i++) {
      s = s.replaceAll(deva[i], '$i');
    }
    s = s.replaceAllMapped(RegExp(r'(\d),(\d)'), (m) => '${m[1]}${m[2]}');
    s = s.replaceAll(RegExp(r'[।,!?]'), ' ');

    final words = s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final out = <String>[];
    double? pending; // number being built
    var sadhe = false;

    void flush() {
      if (pending != null) {
        final v = pending!;
        out.add(v == v.roundToDouble() ? v.round().toString() : '$v');
        pending = null;
      }
    }

    for (final w in words) {
      final digit = double.tryParse(w);
      final unit = _units[w];
      final mult = _multipliers[w];
      if (unit == -1) {
        flush();
        sadhe = true;
        continue;
      }
      if (digit != null || unit != null) {
        flush();
        var v = digit ?? unit!;
        if (sadhe) {
          v += 0.5;
          sadhe = false;
        }
        pending = v;
        continue;
      }
      if (mult != null && pending != null) {
        pending = pending! * mult;
        continue;
      }
      flush();
      sadhe = false;
      out.add(w);
    }
    flush();
    return out.join(' ');
  }
}
