import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:omzetku/data/database/app_database.dart';

/// Fresh in-memory database for one test, as described in
/// https://drift.simonbinder.eu/testing/.
AppDatabase createTestDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);
