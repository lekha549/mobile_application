import 'package:intl/intl.dart';

/// Date formatting and calendar-day comparison helpers.
class StockaDateUtils {
  StockaDateUtils._();

  static final DateFormat _shortDate = DateFormat('MMM d, y');
  static final DateFormat _dateTime = DateFormat('MMM d, y • HH:mm');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');

  static String formatShortDate(DateTime date) => _shortDate.format(date);

  static String formatDateTime(DateTime date) => _dateTime.format(date);

  static String formatIsoDate(DateTime date) => _isoDate.format(date);

  /// Strips the time-of-day portion for day-level expiry comparisons.
  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  /// Returns whole calendar days from [from] (defaults to now) until [target].
  static int daysUntil(DateTime target, {DateTime? from}) {
    final start = dateOnly(from ?? DateTime.now());
    final end = dateOnly(target);
    return end.difference(start).inDays;
  }

  static String formatRelativeExpiry(DateTime target, {DateTime? from}) {
    final days = daysUntil(target, from: from);
    if (days < 0) {
      final overdue = days.abs();
      return overdue == 1 ? 'Expired 1 day ago' : 'Expired $overdue days ago';
    }
    if (days == 0) return 'Expires today';
    if (days == 1) return 'Expires tomorrow';
    if (days <= 30) return 'Expires in $days days';
    return 'Exp. ${formatShortDate(target)}';
  }
}
