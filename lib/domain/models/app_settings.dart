/// Time of day for a reminder, in the device's local time zone.
class ReminderTime {
  ReminderTime(this.hour, this.minute) {
    RangeError.checkValueInInterval(hour, 0, 23, 'hour');
    RangeError.checkValueInInterval(minute, 0, 59, 'minute');
  }

  const ReminderTime._(this.hour, this.minute);

  /// Parses `HH:mm`. Returns null when the text is not a valid time.
  static ReminderTime? tryParse(String text) {
    final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(text);
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return ReminderTime._(hour, minute);
  }

  final int hour;
  final int minute;

  /// Formats as `HH:mm`, for example `20:00`.
  String format() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is ReminderTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => 'ReminderTime(${format()})';
}

/// User settings for reminders. H-5 and H-1 due-date reminders are fixed
/// (decision 9 of stage 0), so only on/off switches and the daily time exist.
class AppSettings {
  const AppSettings({
    required this.reminderEnabled,
    required this.dailyReminderEnabled,
    required this.dailyReminderTime,
  });

  /// Defaults from decision 9 of stage 0.
  static const AppSettings defaults = AppSettings(
    reminderEnabled: true,
    dailyReminderEnabled: false,
    dailyReminderTime: ReminderTime._(20, 0),
  );

  /// Due-date reminders (H-5 and H-1 before the 15th).
  final bool reminderEnabled;

  /// Daily reminder to record revenue.
  final bool dailyReminderEnabled;

  final ReminderTime dailyReminderTime;

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.reminderEnabled == reminderEnabled &&
      other.dailyReminderEnabled == dailyReminderEnabled &&
      other.dailyReminderTime == dailyReminderTime;

  @override
  int get hashCode =>
      Object.hash(reminderEnabled, dailyReminderEnabled, dailyReminderTime);

  @override
  String toString() =>
      'AppSettings(reminder: $reminderEnabled, daily: $dailyReminderEnabled '
      'at ${dailyReminderTime.format()})';
}
