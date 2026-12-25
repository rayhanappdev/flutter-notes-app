import 'package:intl/intl.dart';

/// Date/number formatting helpers.
class Formatters {
  Formatters._();

  static String date(DateTime value) => DateFormat('d MMM yyyy').format(value);
  static String dateTime(DateTime value) =>
      DateFormat('d MMM yyyy, h:mm a').format(value);
  static String time(DateTime value) => DateFormat('h:mm a').format(value);

  /// "Just now", "5 min ago", "Yesterday", or a short date.
  static String relative(DateTime value, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(value);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24 && value.day == current.day) {
      return '${diff.inHours} h ago';
    }
    final yesterday = current.subtract(const Duration(days: 1));
    if (value.year == yesterday.year &&
        value.month == yesterday.month &&
        value.day == yesterday.day) {
      return 'Yesterday';
    }
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return date(value);
  }

  static String compactNumber(int value) =>
      NumberFormat.compact().format(value);
}
