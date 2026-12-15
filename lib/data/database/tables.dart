// Drift's check() syntax refers to the column inside its own getter, for
// example `integer().check(amount.isBiggerThanValue(0))()`. The generator
// reads this as source, so the getter never actually recurses.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

// Table and column names follow docs/PRD.md section "Model data". Drift turns
// camelCase getters into snake_case SQL column names. Dates are stored as
// text: `yyyy-MM-dd` for calendar dates and ISO 8601 UTC for timestamps.

/// Single-row business profile (id is always 1).
@DataClassName('BusinessProfileRow')
class BusinessProfiles extends Table {
  @override
  String get tableName => 'business_profile';

  IntColumn get id => integer().check(id.equals(1))();
  TextColumn get businessName => text()();
  TextColumn get taxpayerType => text().check(
    taxpayerType.isIn(const [
      'individual',
      'sole_proprietor_company',
      'cooperative',
      'other',
    ]),
  )();
  BoolColumn get isFreeProfession =>
      boolean().withDefault(const Constant(false))();
  IntColumn get cooperativeRegisteredYear => integer().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Revenue transactions.
@DataClassName('TransactionRow')
@TableIndex(name: 'transactions_date', columns: {#date})
class Transactions extends Table {
  @override
  String get tableName => 'transactions';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  IntColumn get amount => integer().check(amount.isBiggerThanValue(0))();
  TextColumn get note => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

/// Tax periods marked as paid. One row per (tax_year, tax_month).
@DataClassName('TaxPaymentRow')
class TaxPayments extends Table {
  @override
  String get tableName => 'tax_payments';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get taxYear => integer()();
  IntColumn get taxMonth => integer().check(taxMonth.isBetweenValues(1, 12))();
  TextColumn get paidAt => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {taxYear, taxMonth},
  ];
}

/// Key-value app settings.
@DataClassName('SettingEntryRow')
class SettingEntries extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
