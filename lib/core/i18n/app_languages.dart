import 'package:flutter/widgets.dart';

/// One supported app language.
class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
    this.rtl = false,
    this.speechLocale = 'en-IN',
    this.voiceHindi = false,
  });

  /// Language code used for [Locale] and translation tables (e.g. `bn`).
  final String code;

  /// Name shown in the picker, in its own script (e.g. `বাংলা`).
  final String nativeName;
  final String englishName;
  final bool rtl;

  /// Locale passed to the phone's speech recogniser for Voice Entry.
  final String speechLocale;

  /// Voice Entry understands Hindi/Hinglish phrases; languages whose spoken
  /// form is close to Hindustani (e.g. Urdu, Nepali) use the Hindi recogniser.
  final bool voiceHindi;

  Locale get locale => Locale(code);
}

class AppLanguages {
  const AppLanguages._();

  static const english = AppLanguage(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
  );

  static const hindi = AppLanguage(
    code: 'hi',
    nativeName: 'हिंदी',
    englishName: 'Hindi',
    speechLocale: 'hi-IN',
    voiceHindi: true,
  );

  /// Order shown in the language picker.
  static const all = <AppLanguage>[
    hindi,
    english,
    AppLanguage(code: 'bn', nativeName: 'বাংলা', englishName: 'Bengali'),
    AppLanguage(
      code: 'ne',
      nativeName: 'नेपाली',
      englishName: 'Nepali',
      speechLocale: 'hi-IN',
      voiceHindi: true,
    ),
    AppLanguage(
      code: 'ur',
      nativeName: 'اردو',
      englishName: 'Urdu',
      rtl: true,
      speechLocale: 'hi-IN',
      voiceHindi: true,
    ),
    AppLanguage(
      code: 'ar',
      nativeName: 'العربية',
      englishName: 'Arabic',
      rtl: true,
    ),
    AppLanguage(code: 'ml', nativeName: 'മലയാളം', englishName: 'Malayalam'),
    AppLanguage(code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil'),
  ];

  static List<Locale> get locales => [for (final l in all) l.locale];

  static AppLanguage byCode(String? code) {
    final c = normalize(code);
    for (final l in all) {
      if (l.code == c) return l;
    }
    return hindi;
  }

  /// Maps any stored/legacy value to a supported code (`hi` by default).
  static String normalize(String? code) {
    final c = (code ?? '').toLowerCase().split(RegExp('[-_]')).first;
    for (final l in all) {
      if (l.code == c) return c;
    }
    return 'hi';
  }
}
