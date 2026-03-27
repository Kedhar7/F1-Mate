class DurationFormatter {
  DurationFormatter._();

  /// Formats a lap time from milliseconds into "M:SS.mmm" format.
  /// Example: 83456 -> "1:23.456"
  static String formatLapTime(int milliseconds) {
    if (milliseconds <= 0) return '--:--.---';

    final minutes = milliseconds ~/ 60000;
    final seconds = (milliseconds % 60000) ~/ 1000;
    final millis = milliseconds % 1000;

    return '$minutes:${seconds.toString().padLeft(2, '0')}.${millis.toString().padLeft(3, '0')}';
  }

  /// Formats a lap time from a duration string like "1:23.456" — returns as-is
  /// if already in the correct format, or parses and reformats if needed.
  static String formatLapTimeString(String timeStr) {
    final trimmed = timeStr.trim();
    if (trimmed.isEmpty) return '--:--.---';
    // Already formatted (contains : and .)
    if (trimmed.contains(':') && trimmed.contains('.')) {
      return trimmed;
    }
    // Might be seconds-only, e.g. "83.456"
    final parsed = double.tryParse(trimmed);
    if (parsed == null) return trimmed;
    return formatLapTime((parsed * 1000).round());
  }

  /// Formats a gap to the leader or car ahead.
  /// Examples: "+1.234s", "+1 LAP", "+2 LAPS", "LEADER"
  static String formatGap(String? gap) {
    if (gap == null || gap.isEmpty) return '';

    final trimmed = gap.trim();

    // Check for laps down
    final lapMatch = RegExp(r'^(\d+)\s*LAP', caseSensitive: false).firstMatch(trimmed);
    if (lapMatch != null) {
      final laps = int.parse(lapMatch.group(1)!);
      return '+$laps LAP${laps == 1 ? '' : 'S'}';
    }

    // Numeric gap in seconds
    final numeric = double.tryParse(trimmed.replaceAll('+', '').replaceAll('s', ''));
    if (numeric != null) {
      return '+${numeric.toStringAsFixed(3)}s';
    }

    return trimmed;
  }

  /// Formats a pit stop duration in seconds (e.g. 23.456 -> "23.456s").
  static String formatPitStopDuration(double seconds) {
    return '${seconds.toStringAsFixed(3)}s';
  }

  /// Converts a "M:SS.mmm" lap time string to total milliseconds.
  /// Returns null if parsing fails.
  static int? lapTimeToMillis(String lapTime) {
    try {
      final parts = lapTime.split(':');
      if (parts.length != 2) return null;

      final minutes = int.parse(parts[0]);
      final secParts = parts[1].split('.');
      if (secParts.length != 2) return null;

      final seconds = int.parse(secParts[0]);
      final millis = int.parse(secParts[1].padRight(3, '0').substring(0, 3));

      return (minutes * 60000) + (seconds * 1000) + millis;
    } catch (_) {
      return null;
    }
  }
}
