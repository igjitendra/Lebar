import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:lebar_book/core/calc/salary_calculator.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:lebar_book/core/i18n/app_languages.dart';
import 'package:lebar_book/core/i18n/app_strings.dart';
import 'package:lebar_book/core/utils/app_currency.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/features/lebar_book/data/attendance_entry.dart';
import 'package:lebar_book/services/reminder_service.dart';

class SettingsController extends ChangeNotifier {
  SettingsController() {
    load();
  }

  String _userName = '';
  WageType _wageType = WageType.daily;
  double _baseRate = 600;
  double _otRatePerHour = 100;
  MonthlyBasis _monthlyBasis = MonthlyBasis.calendarDays;
  OtRateMode _otRateMode = OtRateMode.fixedHourly;
  double _shiftHours = 8.0;
  bool _sundayPaidOff = false;
  String _languageCode = 'hi';
  String _currencyCode = 'INR';
  int _themeModeIndex = 0; // 0 = system, 1 = light, 2 = dark
  int _accentColorValue = 0xFF16A34A;
  bool _appLockEnabled = false;
  String _pinHash = '';
  bool _onboardingDone = false;
  int _weekStart = DateTime.monday;
  bool _reminderEnabled = false;
  int _reminderHour = 20;
  int _reminderMinute = 0;
  int _lastBackupAtMs = 0;
  int _backupSnoozeUntilMs = 0;
  String _backupPassword = '';

  String get userName => _userName;
  WageType get wageType => _wageType;
  double get baseRate => _baseRate;
  double get otRatePerHour => _otRatePerHour;
  MonthlyBasis get monthlyBasis => _monthlyBasis;
  OtRateMode get otRateMode => _otRateMode;
  double get shiftHours => _shiftHours;
  bool get sundayPaidOff => _sundayPaidOff;
  String get languageCode => _languageCode;
  bool get isHindi => _languageCode == 'hi';
  AppStrings get strings => AppStrings.fromCode(_languageCode);
  AppLanguage get language => AppLanguages.byCode(_languageCode);
  String get currencyCode => _currencyCode;
  AppCurrency get currency => AppCurrencies.byCode(_currencyCode);

  /// Pushes language/currency into the static helpers used for formatting.
  void _applyLocaleGlobals() {
    AppFormatters.currency = AppCurrencies.byCode(_currencyCode);
    AppDateUtils.lang = _languageCode;
    AppStrings.setCurrentLanguage(_languageCode);
  }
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
  bool get reminderEnabled => _reminderEnabled;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;
  int get lastBackupAtMs => _lastBackupAtMs;
  int get backupSnoozeUntilMs => _backupSnoozeUntilMs;
  String get backupPassword => _backupPassword;
  bool get hasBackupPassword => _backupPassword.isNotEmpty;

  double effectiveDailyRateFor(int year, int month) =>
      SalaryCalculator.effectiveDailyRate(
        wageType: _wageType,
        baseRate: _baseRate,
        monthlyBasis: _monthlyBasis,
        year: year,
        month: month,
      );

  double effectiveOtRateFor(int year, int month) =>
      SalaryCalculator.effectiveOtRate(
        wageType: _wageType,
        baseRate: _baseRate,
        monthlyBasis: _monthlyBasis,
        otRateMode: _otRateMode,
        customOtRate: _otRatePerHour,
        shiftHours: _shiftHours,
        year: year,
        month: month,
      );

  void load() {
    _userName = LocalStore.setting('userName', '');
    _wageType = WageType.fromName(LocalStore.setting('wageType', 'daily'));
    _baseRate = LocalStore.setting('baseRate', 600.0);
    _otRatePerHour = LocalStore.setting('otRatePerHour', 100.0);
    _monthlyBasis = MonthlyBasis.fromName(
      LocalStore.setting('monthlyBasis', 'calendarDays'),
    );
    _otRateMode = OtRateMode.fromName(
      LocalStore.setting('otRateMode', 'fixedHourly'),
    );
    _shiftHours = LocalStore.setting('shiftHours', 8.0);
    _sundayPaidOff = LocalStore.setting('sundayPaidOff', false);
    _languageCode = AppLanguages.normalize(
      LocalStore.setting('languageCode', 'hi'),
    );
    _currencyCode = AppCurrencies.byCode(
      LocalStore.setting('currencyCode', 'INR'),
    ).code;
    _themeModeIndex = LocalStore.setting('themeModeIndex', 0);
    _accentColorValue = LocalStore.setting('accentColorValue', 0xFF16A34A);
    _appLockEnabled = LocalStore.setting('appLockEnabled', false);
    _pinHash = LocalStore.setting('pinHash', '');
    _onboardingDone = LocalStore.setting('onboardingDone', false);
    _weekStart = LocalStore.setting('weekStart', DateTime.monday);
    _reminderEnabled = LocalStore.setting('reminderEnabled', false);
    _reminderHour = LocalStore.setting('reminderHour', 20);
    _reminderMinute = LocalStore.setting('reminderMinute', 0);
    _lastBackupAtMs = LocalStore.setting('lastBackupAtMs', 0);
    _backupSnoozeUntilMs = LocalStore.setting('backupSnoozeUntilMs', 0);
    _backupPassword = LocalStore.setting('backupPassword', '');
    _applyLocaleGlobals();
    notifyListeners();
  }

  Future<void> markBackupDone() async {
    _lastBackupAtMs = DateTime.now().millisecondsSinceEpoch;
    _backupSnoozeUntilMs = 0;
    await Future.wait([
      LocalStore.writeSetting('lastBackupAtMs', _lastBackupAtMs),
      LocalStore.writeSetting('backupSnoozeUntilMs', 0),
    ]);
    notifyListeners();
  }

  /// Empty string removes the password (backups become plain .zip again).
  Future<void> setBackupPassword(String password) async {
    _backupPassword = password.trim();
    await LocalStore.writeSetting('backupPassword', _backupPassword);
    notifyListeners();
  }

  Future<void> snoozeBackupReminder({int days = 3}) async {
    _backupSnoozeUntilMs = DateTime.now()
        .add(Duration(days: days))
        .millisecondsSinceEpoch;
    await LocalStore.writeSetting('backupSnoozeUntilMs', _backupSnoozeUntilMs);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _languageCode = AppLanguages.normalize(code);
    _applyLocaleGlobals();
    notifyListeners();
    await LocalStore.writeSetting('languageCode', _languageCode);
  }

  Future<void> setCurrency(String code) async {
    _currencyCode = AppCurrencies.byCode(code).code;
    _applyLocaleGlobals();
    notifyListeners();
    await LocalStore.writeSetting('currencyCode', _currencyCode);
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
    OtRateMode? otRateMode,
    double? shiftHours,
    bool? sundayPaidOff,
  }) async {
    _userName = userName.trim();
    _wageType = wageType;
    _baseRate = baseRate;
    _otRatePerHour = otRatePerHour;
    _monthlyBasis = monthlyBasis;
    if (otRateMode != null) _otRateMode = otRateMode;
    if (shiftHours != null && shiftHours > 0) _shiftHours = shiftHours;
    if (sundayPaidOff != null) _sundayPaidOff = sundayPaidOff;

    await Future.wait([
      LocalStore.writeSetting('userName', _userName),
      LocalStore.writeSetting('wageType', _wageType.name),
      LocalStore.writeSetting('baseRate', _baseRate),
      LocalStore.writeSetting('otRatePerHour', _otRatePerHour),
      LocalStore.writeSetting('monthlyBasis', _monthlyBasis.name),
      LocalStore.writeSetting('otRateMode', _otRateMode.name),
      LocalStore.writeSetting('shiftHours', _shiftHours),
      LocalStore.writeSetting('sundayPaidOff', _sundayPaidOff),
    ]);
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String languageCode,
    required String userName,
    required WageType wageType,
    required double baseRate,
    required double otRatePerHour,
    MonthlyBasis monthlyBasis = MonthlyBasis.calendarDays,
    OtRateMode otRateMode = OtRateMode.fixedHourly,
    double shiftHours = 8.0,
    bool sundayPaidOff = false,
  }) async {
    _languageCode = AppLanguages.normalize(languageCode);
    _applyLocaleGlobals();
    _userName = userName.trim();
    _wageType = wageType;
    _baseRate = baseRate;
    _otRatePerHour = otRatePerHour;
    _monthlyBasis = monthlyBasis;
    _otRateMode = otRateMode;
    _shiftHours = shiftHours > 0 ? shiftHours : 8.0;
    _sundayPaidOff = sundayPaidOff;
    _onboardingDone = true;
    notifyListeners();

    await Future.wait([
      LocalStore.writeSetting('languageCode', _languageCode),
      LocalStore.writeSetting('userName', _userName),
      LocalStore.writeSetting('wageType', _wageType.name),
      LocalStore.writeSetting('baseRate', _baseRate),
      LocalStore.writeSetting('otRatePerHour', _otRatePerHour),
      LocalStore.writeSetting('monthlyBasis', _monthlyBasis.name),
      LocalStore.writeSetting('otRateMode', _otRateMode.name),
      LocalStore.writeSetting('shiftHours', _shiftHours),
      LocalStore.writeSetting('sundayPaidOff', _sundayPaidOff),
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

  Future<void> setReminder({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    _reminderEnabled = enabled;
    if (hour != null) _reminderHour = hour.clamp(0, 23);
    if (minute != null) _reminderMinute = minute.clamp(0, 59);
    await Future.wait([
      LocalStore.writeSetting('reminderEnabled', _reminderEnabled),
      LocalStore.writeSetting('reminderHour', _reminderHour),
      LocalStore.writeSetting('reminderMinute', _reminderMinute),
    ]);
    final s = strings;
    if (_reminderEnabled) {
      await ReminderService.scheduleDaily(
        hour: _reminderHour,
        minute: _reminderMinute,
        title: s.reminderNotifTitle,
        body: s.reminderNotifBody,
      );
    } else {
      await ReminderService.cancelDaily();
    }
    notifyListeners();
  }

  Future<void> sendTestReminder() => ReminderService.showTest(
    title: strings.reminderNotifTitle,
    body: strings.reminderNotifBody,
  );

  bool verifyPin(String pin) =>
      _pinHash.isNotEmpty && _hashPin(pin) == _pinHash;

  static String _hashPin(String pin) =>
      sha256.convert(utf8.encode('lebar_pin::$pin')).toString();
}
