/// Currency used for all money shown in the app.
class AppCurrency {
  const AppCurrency({
    required this.code,
    required this.symbol,
    required this.asciiSymbol,
    required this.name,
    this.indianGrouping = false,
    this.symbolAfter = false,
  });

  /// ISO 4217 code, stored in settings (e.g. `AED`).
  final String code;

  /// Prefix shown before amounts in the UI (e.g. `₹`, `AED `, `৳`).
  final String symbol;

  /// Plain ASCII prefix for PDFs/plain text where special glyphs may not
  /// render (e.g. `Rs.`, `AED`, `SAR`).
  final String asciiSymbol;
  final String name;

  /// 1,00,000 style grouping (India, Pakistan, Bangladesh, Nepal).
  final bool indianGrouping;

  /// Some currencies are commonly written after the number (not used yet).
  final bool symbolAfter;

  /// Symbol without trailing space, for labels like "Rate (AED)".
  String get shortSymbol => symbol.trim();
}

class AppCurrencies {
  const AppCurrencies._();

  static const inr = AppCurrency(
    code: 'INR',
    symbol: '₹',
    asciiSymbol: 'Rs.',
    name: 'Indian Rupee',
    indianGrouping: true,
  );

  /// Ordered roughly by how many Indian-subcontinent workers live there.
  static const all = <AppCurrency>[
    inr,
    AppCurrency(code: 'AED', symbol: 'AED ', asciiSymbol: 'AED', name: 'UAE Dirham'),
    AppCurrency(code: 'SAR', symbol: 'SAR ', asciiSymbol: 'SAR', name: 'Saudi Riyal'),
    AppCurrency(code: 'QAR', symbol: 'QAR ', asciiSymbol: 'QAR', name: 'Qatari Riyal'),
    AppCurrency(code: 'KWD', symbol: 'KWD ', asciiSymbol: 'KWD', name: 'Kuwaiti Dinar'),
    AppCurrency(code: 'OMR', symbol: 'OMR ', asciiSymbol: 'OMR', name: 'Omani Rial'),
    AppCurrency(code: 'BHD', symbol: 'BHD ', asciiSymbol: 'BHD', name: 'Bahraini Dinar'),
    AppCurrency(
      code: 'NPR',
      symbol: 'रु ',
      asciiSymbol: 'NPR',
      name: 'Nepalese Rupee',
      indianGrouping: true,
    ),
    AppCurrency(
      code: 'BDT',
      symbol: '৳',
      asciiSymbol: 'BDT',
      name: 'Bangladeshi Taka',
      indianGrouping: true,
    ),
    AppCurrency(
      code: 'PKR',
      symbol: 'Rs ',
      asciiSymbol: 'PKR',
      name: 'Pakistani Rupee',
      indianGrouping: true,
    ),
    AppCurrency(code: 'LKR', symbol: 'Rs ', asciiSymbol: 'LKR', name: 'Sri Lankan Rupee'),
    AppCurrency(code: 'MYR', symbol: 'RM ', asciiSymbol: 'MYR', name: 'Malaysian Ringgit'),
    AppCurrency(code: 'SGD', symbol: 'S\$', asciiSymbol: 'SGD', name: 'Singapore Dollar'),
    AppCurrency(code: 'USD', symbol: '\$', asciiSymbol: 'USD', name: 'US Dollar'),
    AppCurrency(code: 'EUR', symbol: '€', asciiSymbol: 'EUR', name: 'Euro'),
    AppCurrency(code: 'GBP', symbol: '£', asciiSymbol: 'GBP', name: 'British Pound'),
  ];

  static AppCurrency byCode(String? code) {
    final c = (code ?? '').toUpperCase();
    for (final cur in all) {
      if (cur.code == c) return cur;
    }
    return inr;
  }
}
