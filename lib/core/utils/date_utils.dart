import 'package:intl/intl.dart';

/// Date / time formatting helpers used across screens.
class AppDateUtils {
  AppDateUtils._();

  /// "Dec 7" style short date.
  static String shortDate(DateTime d) => DateFormat('MMM d').format(d);

  /// "Dec 7, 2026".
  static String fullDate(DateTime d) => DateFormat('MMM d, yyyy').format(d);

  /// "Sat, Dec 7".
  static String weekdayDate(DateTime d) =>
      DateFormat('EEE, MMM d').format(d);

  /// "2026-12-07".
  static String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  /// "10:30 AM".
  static String time(DateTime d) => DateFormat('h:mm a').format(d);

  /// Compact relative label: "today", "tomorrow", "in 3d", "2d ago".
  static String relativeDays(int daysLeft) {
    if (daysLeft == 0) return 'today';
    if (daysLeft == 1) return 'tomorrow';
    if (daysLeft == -1) return 'yesterday';
    if (daysLeft > 0) return 'in ${daysLeft}d';
    return '${-daysLeft}d ago';
  }

  /// True if both dates fall on the same calendar day.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// A [DateTime] for the start of today (midnight).
  static DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Returns the Monday of the week containing [d].
  static DateTime startOfWeek(DateTime d) {
    final day = d.weekday; // Mon=1..Sun=7
    return startOfDay(d.subtract(Duration(days: day - 1)));
  }
}
