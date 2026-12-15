import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Local SQLite database of the app.
@DriftDatabase(
  tables: [BusinessProfiles, Transactions, TaxPayments, SettingEntries],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the on-device database, or uses [executor] (for example an
  /// in-memory database in tests).
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  // Setup follows https://drift.simonbinder.eu/setup/ (drift_flutter).
  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'omzetku',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}
