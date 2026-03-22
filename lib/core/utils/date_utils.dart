// lib/core/utils/date_utils.dart
import 'package:intl/intl.dart';

class AppDateUtils {
  static String todayKey() => keyFromDate(DateTime.now());

  static String yesterday() =>
      keyFromDate(DateTime.now().subtract(const Duration(days: 1)));

  static String keyFromDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static DateTime dateFromKey(String key) {
    return DateFormat('yyyy-MM-dd').parse(key);
  }

  static String formatDayLabel(String dayKey) {
    final today = todayKey();
    final yesterday = AppDateUtils.yesterday();

    if (dayKey == today) return 'Today';
    if (dayKey == yesterday) return 'Yesterday';

    final date = dateFromKey(dayKey);
    final now = DateTime.now();
    final diff = now.difference(date).inDays;

    if (diff < 7) return DateFormat('EEEE').format(date); // e.g. "Monday"
    return DateFormat('MMM d, yyyy').format(date);         // e.g. "Jan 5, 2025"
  }

  static String formatShortDate(String dayKey) {
    final date = dateFromKey(dayKey);
    return DateFormat('EEE, MMM d').format(date);
  }

  static Duration untilMidnight() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    return midnight.difference(now);
  }

  static String formatUntilMidnight() {
    final duration = untilMidnight();
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours == 0) return '${minutes}m left today';
    return '${hours}h ${minutes}m left today';
  }
}
