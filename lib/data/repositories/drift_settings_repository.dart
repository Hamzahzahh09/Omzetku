import '../../domain/models/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../database/app_database.dart';

/// Keys stored in app_settings (docs/PRD.md "Model data").
abstract final class SettingKeys {
  static const String reminderEnabled = 'reminder_enabled';
  static const String dailyReminderEnabled = 'daily_reminder_enabled';
  static const String dailyReminderTime = 'daily_reminder_time';
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<AppSettings> get() =>
      _db.select(_db.settingEntries).get().then(_toSettings);

  @override
  Stream<AppSettings> watch() =>
      _db.select(_db.settingEntries).watch().map(_toSettings);

  @override
  Future<void> setReminderEnabled(bool enabled) =>
      _write(SettingKeys.reminderEnabled, enabled.toString());

  @override
  Future<void> setDailyReminderEnabled(bool enabled) =>
      _write(SettingKeys.dailyReminderEnabled, enabled.toString());

  @override
  Future<void> setDailyReminderTime(ReminderTime time) =>
      _write(SettingKeys.dailyReminderTime, time.format());

  Future<void> _write(String key, String value) async {
    await _db
        .into(_db.settingEntries)
        .insertOnConflictUpdate(
          SettingEntriesCompanion.insert(key: key, value: value),
        );
  }

  static AppSettings _toSettings(List<SettingEntryRow> rows) {
    final values = {for (final row in rows) row.key: row.value};
    const defaults = AppSettings.defaults;
    return AppSettings(
      reminderEnabled:
          _parseBool(values[SettingKeys.reminderEnabled]) ??
          defaults.reminderEnabled,
      dailyReminderEnabled:
          _parseBool(values[SettingKeys.dailyReminderEnabled]) ??
          defaults.dailyReminderEnabled,
      dailyReminderTime: switch (values[SettingKeys.dailyReminderTime]) {
        final String text =>
          ReminderTime.tryParse(text) ?? defaults.dailyReminderTime,
        null => defaults.dailyReminderTime,
      },
    );
  }

  static bool? _parseBool(String? value) => switch (value) {
    'true' => true,
    'false' => false,
    _ => null,
  };
}
