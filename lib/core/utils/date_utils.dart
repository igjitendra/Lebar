class AppDateUtils {
  const AppDateUtils._();

  static const _enMonthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _enMonthsFull = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _hiMonthsFull = [
    'जनवरी',
    'फ़रवरी',
    'मार्च',
    'अप्रैल',
    'मई',
    'जून',
    'जुलाई',
    'अगस्त',
    'सितंबर',
    'अक्टूबर',
    'नवंबर',
    'दिसंबर',
  ];

  static const _hiMonthsShort = [
    'जन',
    'फ़र',
    'मार्च',
    'अप्रै',
    'मई',
    'जून',
    'जुल',
    'अग',
    'सित',
    'अक्टू',
    'नव',
    'दिस',
  ];

  static const _enWeekdaysShort = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const _hiWeekdaysShort = [
    'सोम',
    'मंगल',
    'बुध',
    'गुरु',
    'शुक्र',
    'शनि',
    'रवि',
  ];

  static String dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String monthKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}';

  static DateTime? tryParseDayKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    return DateTime(y, m, d);
  }

  static DateTime parseDayKey(String key) =>
      tryParseDayKey(key) ?? DateTime.now();

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;

  static String formatMonthYear(int year, int month, {bool hindi = false}) {
    final idx = (month - 1).clamp(0, 11);
    final name = hindi ? _hiMonthsFull[idx] : _enMonthsFull[idx];
    return '$name $year';
  }

  static String formatMonthShort(int month, {bool hindi = false}) {
    final idx = (month - 1).clamp(0, 11);
    return hindi ? _hiMonthsShort[idx] : _enMonthsShort[idx];
  }

  static String formatShortDate(DateTime date, {bool hindi = false}) {
    final idx = (date.month - 1).clamp(0, 11);
    final m = hindi ? _hiMonthsShort[idx] : _enMonthsShort[idx];
    return '${date.day.toString().padLeft(2, '0')} $m ${date.year}';
  }

  static String formatDayMonth(DateTime date, {bool hindi = false}) {
    final idx = (date.month - 1).clamp(0, 11);
    final m = hindi ? _hiMonthsShort[idx] : _enMonthsShort[idx];
    return '${date.day} $m';
  }

  static String formatTimestampBanner(DateTime dt) {
    final idx = (dt.month - 1).clamp(0, 11);
    final m = _enMonthsShort[idx];
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.day.toString().padLeft(2, '0')} $m ${dt.year} - '
        '${hour12.toString().padLeft(2, '0')}:$min $amPm';
  }

  static List<String> weekdayLabels({
    required bool hindi,
    int weekStart = DateTime.monday,
  }) {
    final src = hindi ? _hiWeekdaysShort : _enWeekdaysShort;
    return [for (var i = 0; i < 7; i++) src[(weekStart - 1 + i) % 7]];
  }

  static String weekdayShort(DateTime date, {bool hindi = false}) {
    final src = hindi ? _hiWeekdaysShort : _enWeekdaysShort;
    return src[(date.weekday - 1).clamp(0, 6)];
  }
}
