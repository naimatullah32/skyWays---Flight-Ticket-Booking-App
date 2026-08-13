import 'package:intl/intl.dart';

extension DateX on DateTime {
  String get dayMonth => DateFormat('dd MMM').format(this);
  String get fullDate => DateFormat('EEE, dd MMM yyyy').format(this);
  String get shortDate => DateFormat('dd MMM yyyy').format(this);
  String get time => DateFormat('HH:mm').format(this);

  String get weekdayName => DateFormat('EEEE').format(this);
  String get weekdayShort => DateFormat('EEE').format(this);

  String get apiDate => DateFormat('yyyy-MM-dd').format(this);

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  String get timeAgo {
    final diff = DateTime.now().difference(this);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return DateFormat('dd MMM yyyy').format(this);
  }
}

extension DurationX on int {
  String get toFlightDuration {
    final h = this ~/ 60;
    final m = this % 60;
    if (h == 0) return '${m}m';
    if (m == 0) return '${h}h';
    return '${h}h ${m}m';
  }
}