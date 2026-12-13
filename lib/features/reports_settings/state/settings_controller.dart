import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';

class SettingsController extends ChangeNotifier {
  SettingsController() {
    load();
  }

  String _userName = '';
  WageType _wageType = WageType.daily;
  double _baseRate = 600;
  double _otRatePerHour = 100;
  MonthlyBasis _monthlyBasis = MonthlyBasis.calendarDays;
  String _languageCode = 'hi';
  int _themeModeIndex = 0; // 0 = system, 1 = light, 2 = dark
  int _accentColorValue = 0xFF16A34A;
  bool _appLockEnabled = false;
  String _pinHash = '';
  bool _onboardingDone = false;
  int _weekStart = DateTime.monday;

  String get userName => _userName;
  WageType get wageType => _wageType;
  double get baseRate => _baseRate;
  double get otRatePerHour => _otRatePerHour;
  MonthlyBasis get monthlyBasis => _monthlyBasis;
  String get languageCode => _languageCode;
  bool get isHindi => _languageCode == 'hi';
  AppStrings get strings => AppStrings.fromCode(_languageCode);
  int get themeModeIndex => _themeModeIndex;
  ThemeMode get themeMode => switch (_themeModeIndex) {
    1 => ThemeMode.light,
    2 => ThemeMode.dark,
    _ => ThemeMode.system,
  };
  Color get accentColor => Color(_accentColorValue);
  bool get appLockEnabled => _appLockEnabled;
  bool get hasPin => _pinHash.isNotEmpty;
  bool get onboardingDone => _onboardingDone;
  int get weekStart => _weekStart;

  void load() {
    _userName = LocalStore.setting('userName', '');
    _wageType = WageType.fromName(LocalStore.setting('wageType', 'daily'));
    _baseRate = LocalStore.setting('baseRate', 600.0);
    _otRatePerHour = LocalStore.setting('otRatePerHour', 100.0);
    _monthlyBasis = MonthlyBasis.fromName(
      LocalStore.setting('monthlyBasis', 'calendarDays'),
    );
    _languageCode = LocalStore.setting('languageCode', 'hi');
    _themeModeIndex = LocalStore.setting('themeModeIndex', 0);
    _accentColorValue = LocalStore.setting('accentColorValue', 0xFF16A34A);
    _appLockEnabled = LocalStore.setting('appLockEnabled', false);
    _pinHash = LocalStore.setting('pinHash', '');
    _onboardingDone = LocalStore.setting('onboardingDone', false);
    _weekStart = LocalStore.setting('weekStart', DateTime.monday);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _languageCode = code;
    await LocalStore.writeSetting('languageCode', code);
    notifyListeners();
  }

  Future<void> setThemeModeIndex(int idx) async {
    _themeModeIndex = idx.clamp(0, 2);
    await LocalStore.writeSetting('themeModeIndex', _themeModeIndex);
    notifyListeners();
  }

  Future<void> setAccentColor(Color color) async {
    _accentColorValue = color.toARGB32();
    await LocalStore.writeSetting('accentColorValue', _accentColorValue);
    notifyListeners();
  }

  Future<void> updateSalaryProfile({
    required String userName,
    required WageType wageType,
    required double baseRate,
    required double otRatePerHour,
    required MonthlyBasis monthlyBasis,
  }) async {
    _userName = userName.trim();
    _wageType = wageType;
    _baseRate = baseRate;
    _otRatePerHour = otRatePerHour;
    _monthlyBasis = monthlyBasis;
    await LocalStore.writeSetting('userName', _userName);
    await LocalStore.writeSetting('wageType', _wageType.name);
    await LocalStore.writeSetting('baseRate', _baseRate);
    await LocalStore.writeSetting('otRatePerHour', _otRatePerHour);
    await LocalStore.writeSetting('monthlyBasis', _monthlyBasis.name);
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String languageCode,
    required String userName,
    required WageType wageType,
    required double baseRate,
    required double otRatePerHour,
    MonthlyBasis monthlyBasis = MonthlyBasis.calendarDays,
  }) async {
    _languageCode = languageCode;
    _userName = userName.trim();
    _wageType = wageType;
    _baseRate = baseRate;
    _otRatePerHour = otRatePerHour;
    _monthlyBasis = monthlyBasis;
    _onboardingDone = true;
    notifyListeners();

    await Future.wait([
      LocalStore.writeSetting('languageCode', _languageCode),
      LocalStore.writeSetting('userName', _userName),
      LocalStore.writeSetting('wageType', _wageType.name),
      LocalStore.writeSetting('baseRate', _baseRate),
      LocalStore.writeSetting('otRatePerHour', _otRatePerHour),
      LocalStore.writeSetting('monthlyBasis', _monthlyBasis.name),
      LocalStore.writeSetting('onboardingDone', true),
    ]);
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    _appLockEnabled = enabled;
    await LocalStore.writeSetting('appLockEnabled', enabled);
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    _pinHash = pin.isEmpty ? '' : _hashPin(pin);
    await LocalStore.writeSetting('pinHash', _pinHash);
    notifyListeners();
  }

  bool verifyPin(String pin) =>
      _pinHash.isNotEmpty && _hashPin(pin) == _pinHash;

  static String _hashPin(String pin) =>
      sha256.convert(utf8.encode('lebar_pin::$pin')).toString();
}
