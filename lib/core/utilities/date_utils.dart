import 'package:intl/intl.dart';

class AppDateUtils {
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDate = DateFormat('dd MMM yyyy');
  static final DateFormat _displayShortDate = DateFormat('dd MMM');
  static final DateFormat _displayDayDate = DateFormat('EEE, dd MMM yyyy');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');
  static final DateFormat _dateTimeDisplay = DateFormat('dd MMM yyyy, hh:mm a');

  static String toIsoDate(DateTime dt) {
    return _isoDate.format(DateTime(dt.year, dt.month, dt.day));
  }

  static DateTime fromIsoDate(String iso) {
    final parts = iso.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String formatDisplayDate(DateTime dt) => _displayDate.format(dt);

  static String formatShortDate(DateTime dt) => _displayShortDate.format(dt);

  static String formatDayDate(DateTime dt) => _displayDayDate.format(dt);

  static String formatMonthYear(DateTime dt) => _monthYear.format(dt);

  static String formatDateTime(DateTime dt) => _dateTimeDisplay.format(dt);

  static String weekdayShort(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(weekday - 1).clamp(0, 6)];
  }

  static String weekdayFull(int weekday) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[(weekday - 1).clamp(0, 6)];
  }

  static int parseTimeToMinutes(String hhMm) {
    final clean = hhMm.trim();
    final parts = clean.split(':');
    if (parts.length != 2) return 0;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return h * 60 + m;
  }

  static String formatHourMinute12h(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mStr = minute.toString().padLeft(2, '0');
    return '$h12:$mStr $period';
  }

  static String formatTime12h(String hhMm) {
    final clean = hhMm.trim();
    final parts = clean.split(':');
    if (parts.length != 2) return clean;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return clean;
    return formatHourMinute12h(h, m);
  }

  static String formatTimeRange12h(String startHhMm, String endHhMm) {
    return '${formatTime12h(startHhMm)} – ${formatTime12h(endHhMm)}';
  }
}
