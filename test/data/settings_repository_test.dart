import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/data/database/app_database.dart';
import 'package:omzetku/data/repositories/drift_settings_repository.dart';
import 'package:omzetku/domain/models/app_settings.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsRepository repo;

  setUp(() {
    db = createTestDatabase();
    repo = DriftSettingsRepository(db);
  });
  tearDown(() => db.close());

  Future<Map<String, String>> storedValues() async {
    final rows = await db.select(db.settingEntries).get();
    return {for (final row in rows) row.key: row.value};
  }

  test('defaults: due-date reminder on, daily off at 20:00', () async {
    final settings = await repo.get();

    expect(settings, AppSettings.defaults);
    expect(settings.reminderEnabled, isTrue);
    expect(settings.dailyReminderEnabled, isFalse);
    expect(settings.dailyReminderTime, ReminderTime(20, 0));
  });

  test('writes each key with a typed value', () async {
    await repo.setReminderEnabled(false);
    await repo.setDailyReminderEnabled(true);
    await repo.setDailyReminderTime(ReminderTime(7, 5));

    expect(
      await repo.get(),
      AppSettings(
        reminderEnabled: false,
        dailyReminderEnabled: true,
        dailyReminderTime: ReminderTime(7, 5),
      ),
    );
    expect(await storedValues(), {
      'reminder_enabled': 'false',
      'daily_reminder_enabled': 'true',
      'daily_reminder_time': '07:05',
    });
  });

  test('writing a key again overwrites it', () async {
    await repo.setDailyReminderTime(ReminderTime(7, 5));
    await repo.setDailyReminderTime(ReminderTime(21, 30));

    expect((await repo.get()).dailyReminderTime, ReminderTime(21, 30));
    expect(await storedValues(), {'daily_reminder_time': '21:30'});
  });

  test('unreadable stored values fall back to the defaults', () async {
    for (final entry in {
      'reminder_enabled': 'yes',
      'daily_reminder_enabled': '1',
      'daily_reminder_time': '25:00',
    }.entries) {
      await db
          .into(db.settingEntries)
          .insert(
            SettingEntriesCompanion.insert(key: entry.key, value: entry.value),
          );
    }

    expect(await repo.get(), AppSettings.defaults);
  });

  test('watch re-emits after a change', () async {
    final expectation = expectLater(
      repo.watch().map((s) => s.dailyReminderEnabled),
      emitsInOrder([false, true]),
    );
    await pumpEventQueue();
    await repo.setDailyReminderEnabled(true);
    await expectation;
  });

  group('ReminderTime', () {
    test('parses and formats HH:mm', () {
      expect(ReminderTime.tryParse('20:00'), ReminderTime(20, 0));
      expect(ReminderTime.tryParse('00:59')!.format(), '00:59');
      expect(ReminderTime(9, 5).format(), '09:05');
    });

    test('rejects invalid text and values', () {
      for (final text in ['24:00', '12:60', '9:00', 'abc', '']) {
        expect(ReminderTime.tryParse(text), isNull, reason: text);
      }
      expect(() => ReminderTime(24, 0), throwsRangeError);
      expect(() => ReminderTime(0, -1), throwsRangeError);
    });
  });
}
