import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static final _points = NumberFormat.decimalPattern();

  static String points(int p) => _points.format(p);
  static String kg(double v) =>
      '${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 1)} kg';
  static String date(DateTime d) => DateFormat('d MMM yyyy').format(d);
  static String shortDate(DateTime d) => DateFormat('d MMM').format(d);
  static String dayDate(DateTime d) => DateFormat('EEE, d MMM yyyy').format(d);
  static String dateTime(DateTime d) =>
      DateFormat('d MMM yyyy, h:mm a').format(d);

  static String relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 7) return '${diff.inDays} d ago';
    return shortDate(d);
  }

  static String greeting([DateTime? at]) {
    final h = (at ?? DateTime.now()).hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
