import '../models/app_settings.dart';

/// Typed access to app settings. Missing or unreadable values fall back to
/// [AppSettings.defaults].
abstract class SettingsRepository {
  Future<AppSettings> get();

  /// Same as [get], re-emitted whenever a setting changes.
  Stream<AppSettings> watch();

  Future<void> setReminderEnabled(bool enabled);

  Future<void> setDailyReminderEnabled(bool enabled);

  Future<void> setDailyReminderTime(ReminderTime time);
}
