import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  /// Formats a race date string (e.g. "2025-03-16") into a readable form.
  /// Example output: "Sun, 16 Mar 2025"
  static String formatRaceDate(String dateStr) {
    final date = DateTime.parse(dateStr);
    return DateFormat('EEE, d MMM yyyy').format(date);
  }

  /// Formats a session time from date + time strings into local time.
  /// Example output: "14:00" or "2:00 PM" depending on locale.
  static String formatSessionTime(String dateStr, String timeStr) {
    final dateTime = parseUtcDateTime(dateStr, timeStr);
    return DateFormat('HH:mm').format(dateTime.toLocal());
  }

  /// Returns a human-readable countdown string relative to now.
  /// Examples: "In 3 days", "In 2 hours", "In 45 min", "Live now", "Finished"
  static String getCountdownText(DateTime targetUtc) {
    final now = DateTime.now().toUtc();
    final diff = targetUtc.difference(now);

    if (diff.isNegative) {
      // If the event started less than 3 hours ago, it might still be live.
      if (diff.inHours > -3) {
        return 'Live now';
      }
      return 'Finished';
    }

    if (diff.inDays > 0) {
      return 'In ${diff.inDays} day${diff.inDays == 1 ? '' : 's'}';
    }
    if (diff.inHours > 0) {
      return 'In ${diff.inHours} hour${diff.inHours == 1 ? '' : 's'}';
    }
    if (diff.inMinutes > 0) {
      return 'In ${diff.inMinutes} min';
    }

    return 'Starting now';
  }

  /// Parses separate date ("2025-03-16") and time ("14:00:00Z") strings
  /// into a single UTC [DateTime].
  static DateTime parseUtcDateTime(String dateStr, String timeStr) {
    // Strip trailing 'Z' if present to avoid double-parsing issues.
    final cleanTime = timeStr.replaceAll('Z', '');
    return DateTime.parse('${dateStr}T${cleanTime}Z');
  }
}
