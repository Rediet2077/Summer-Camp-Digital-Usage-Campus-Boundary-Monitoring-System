import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

class Formatters {
  /// 155 minutes -> "2h 35m", 52 minutes -> "52m".
  static String duration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h == 0) return '${m}m';
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  /// "Just now", "5 minutes ago", "2 hours ago", "1 day ago".
  static String timeAgo(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return _plural(diff.inMinutes, 'minute');
    if (diff.inHours < 24) return _plural(diff.inHours, 'hour');
    if (diff.inDays < 7) return _plural(diff.inDays, 'day');
    return DateFormat(AppConstants.dateFormat).format(time);
  }

  /// "Today, 06:30 AM", "Yesterday, 09:10 PM" or "Mar 02, 2026, 08:00 AM".
  static String dayAndTime(DateTime time, {DateTime? now}) {
    final today = _dateOnly(now ?? DateTime.now());
    final day = _dateOnly(time);
    final clock = DateFormat('hh:mm a').format(time);
    if (day == today) return 'Today, $clock';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday, $clock';
    return '${DateFormat(AppConstants.dateFormat).format(time)}, $clock';
  }

  static String date(DateTime time) => DateFormat(AppConstants.dateFormat).format(time);

  /// 0.2 -> "+20%", -0.75 -> "-75%".
  static String percentChange(double fraction) {
    final p = (fraction * 100).round();
    return p > 0 ? '+$p%' : '$p%';
  }

  static String percent(double fraction) => '${(fraction * 100).round()}%';

  static String _plural(int n, String unit) => '$n $unit${n == 1 ? '' : 's'} ago';

  static DateTime _dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);
}
