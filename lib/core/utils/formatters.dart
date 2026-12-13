class AppFormatters {
  const AppFormatters._();

  static String formatNumber(double value, {bool decimalIfNeeded = true}) {
    final neg = value < 0;
    final abs = value.abs();
    final isWhole = (abs - abs.roundToDouble()).abs() < 0.005;
    final fixed = (isWhole || !decimalIfNeeded)
        ? abs.round().toString()
        : abs.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = _groupIndian(parts[0]);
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
    return '$sign\u20B9$formatted';
  }

  static String formatAsciiInr(double amount, {bool decimalIfNeeded = true}) {
    final neg = amount < -0.005;
    final formatted = formatNumber(
      amount.abs(),
      decimalIfNeeded: decimalIfNeeded,
    );
    return '${neg ? '-' : ''}Rs. $formatted';
  }

  static String formatHours(double hours) {
    if ((hours - hours.roundToDouble()).abs() < 0.01) {
      return '${hours.round()}h';
    }
    return '${hours.toStringAsFixed(1)}h';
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
