import 'package:lebar_book/core/utils/app_currency.dart';

class AppFormatters {
  const AppFormatters._();

  /// Active currency; set by SettingsController when settings load/change.
  static AppCurrency currency = AppCurrencies.inr;

  /// Prefix used in UI text (e.g. `₹`, `AED `).
  static String get currencySymbol => currency.symbol;

  /// Prefix for amount input fields, always followed by a space (`₹ `).
  static String get currencyPrefix =>
      currency.symbol.endsWith(' ') ? currency.symbol : '${currency.symbol} ';

  /// Replaces the ₹ placeholder used in translated text with the active
  /// currency symbol (no-op for INR).
  static String localizeCurrency(String text) {
    if (currency.code == 'INR' || !text.contains('₹')) return text;
    final spaced = currency.symbol.endsWith(' ')
        ? currency.symbol
        : (currency.symbol.length > 1 ? '${currency.symbol} ' : currency.symbol);
    return text
        .replaceAllMapped(_rupeeBeforeAmount, (_) => spaced)
        .replaceAll('₹', currency.shortSymbol);
  }

  /// "₹500" or "₹ 500" -> symbol directly before a number.
  static final _rupeeBeforeAmount = RegExp(r'₹ ?(?=[0-9])|₹ ');

  static String formatNumber(double value, {bool decimalIfNeeded = true}) {
    final neg = value < 0;
    final abs = value.abs();
    final isWhole = (abs - abs.roundToDouble()).abs() < 0.005;
    final fixed = (isWhole || !decimalIfNeeded)
        ? abs.round().toString()
        : abs.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = currency.indianGrouping
        ? _groupIndian(parts[0])
        : _groupWestern(parts[0]);
    final frac = parts.length > 1 ? '.${parts[1]}' : '';
    return '${neg ? '-' : ''}$intPart$frac';
  }

  static String formatInr(
    double amount, {
    bool showPlus = false,
    bool decimalIfNeeded = true,
  }) {
    final neg = amount < -0.005;
    final pos = amount > 0.005;
    final formatted = formatNumber(
      amount.abs(),
      decimalIfNeeded: decimalIfNeeded,
    );
    final sign = neg ? '-' : (showPlus && pos ? '+' : '');
    return '$sign${currency.symbol}$formatted';
  }

  static String formatAsciiInr(double amount, {bool decimalIfNeeded = true}) {
    final neg = amount < -0.005;
    final formatted = formatNumber(
      amount.abs(),
      decimalIfNeeded: decimalIfNeeded,
    );
    return '${neg ? '-' : ''}${currency.asciiSymbol} $formatted';
  }

  static String formatHours(double hours) {
    if (hours <= 0) return '0h';
    final scaled = (hours * 100).round();
    if (scaled % 100 == 0) {
      return '${scaled ~/ 100}h';
    }
    if (scaled % 10 == 0) {
      return '${(scaled / 100.0).toStringAsFixed(1)}h';
    }
    return '${(scaled / 100.0).toStringAsFixed(2)}h';
  }

  static String formatHoursVerbose(double hours, {bool hindi = false}) {
    if (hours <= 0) return hindi ? '0 मिनट' : '0m';
    final totalMins = (hours * 60).round();
    final h = totalMins ~/ 60;
    final m = totalMins % 60;
    if (h == 0) return hindi ? '$m मि' : '${m}m';
    if (m == 0) return hindi ? '$h घं' : '${h}h';
    return hindi ? '$h घं $m मि' : '${h}h ${m}m';
  }

  static String _groupWestern(String digits) {
    if (digits.length <= 3) return digits;
    final buf = StringBuffer();
    final first = digits.length % 3;
    if (first > 0) buf.write(digits.substring(0, first));
    for (var i = first; i < digits.length; i += 3) {
      if (buf.isNotEmpty) buf.write(',');
      buf.write(digits.substring(i, i + 3));
    }
    return buf.toString();
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final chunks = <String>[];
    while (rest.length > 2) {
      chunks.add(rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) chunks.add(rest);
    return '${chunks.reversed.join(',')},$last3';
  }
}
