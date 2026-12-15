/// Conversions between Dart values and the text formats stored in SQLite.
library;

/// Formats a calendar date as `yyyy-MM-dd`, ignoring the time of day.
String toSqlDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// Parses `yyyy-MM-dd` into a local date at midnight.
DateTime fromSqlDate(String text) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
  if (match == null) {
    throw FormatException('Expected yyyy-MM-dd', text);
  }
  return DateTime(
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
    int.parse(match.group(3)!),
  );
}

/// Formats a moment as ISO 8601 in UTC, for created_at and updated_at.
String toSqlTimestamp(DateTime moment) => moment.toUtc().toIso8601String();
