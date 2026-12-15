import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/data/database/app_database.dart';
import 'package:omzetku/data/providers.dart';
import 'package:omzetku/data/repositories/drift_transaction_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  Future<List<String>> namesOf(String type) async {
    final rows = await db
        .customSelect(
          'SELECT name FROM sqlite_master WHERE type = ? '
          "AND name NOT LIKE 'sqlite_%' ORDER BY name",
          variables: [Variable.withString(type)],
        )
        .get();
    return rows.map((r) => r.read<String>('name')).toList();
  }

  group('schema version 1', () {
    test('sets user_version to schemaVersion 1', () async {
      expect(db.schemaVersion, 1);
      final row = await db.customSelect('PRAGMA user_version').getSingle();
      expect(row.read<int>('user_version'), 1);
    });

    test('creates the four PRD tables', () async {
      expect(await namesOf('table'), [
        'app_settings',
        'business_profile',
        'tax_payments',
        'transactions',
      ]);
    });

    test('indexes transactions.date', () async {
      expect(await namesOf('index'), contains('transactions_date'));
      final columns = await db
          .customSelect("PRAGMA index_info('transactions_date')")
          .get();
      expect(columns.map((c) => c.read<String>('name')), ['date']);
    });

    test('uses snake_case column names from the PRD', () async {
      Future<List<String>> columnsOf(String table) async {
        final rows = await db.customSelect("PRAGMA table_info('$table')").get();
        return rows.map((r) => r.read<String>('name')).toList();
      }

      expect(await columnsOf('business_profile'), [
        'id',
        'business_name',
        'taxpayer_type',
        'is_free_profession',
        'cooperative_registered_year',
        'created_at',
        'updated_at',
      ]);
      expect(await columnsOf('transactions'), [
        'id',
        'date',
        'amount',
        'note',
        'created_at',
        'updated_at',
      ]);
      expect(await columnsOf('tax_payments'), [
        'id',
        'tax_year',
        'tax_month',
        'paid_at',
      ]);
      expect(await columnsOf('app_settings'), ['key', 'value']);
    });
  });

  group('constraints enforced by SQLite', () {
    Future<void> insertTransaction(int amount) => db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            date: '2026-01-01',
            amount: amount,
            createdAt: 'x',
            updatedAt: 'x',
          ),
        );

    test('amount must be greater than 0', () async {
      await expectLater(insertTransaction(0), throwsA(isA<SqliteException>()));
      await expectLater(insertTransaction(-1), throwsA(isA<SqliteException>()));
      await insertTransaction(1);
    });

    test('(tax_year, tax_month) must be unique', () async {
      Future<void> insertPayment(int year, int month) => db
          .into(db.taxPayments)
          .insert(
            TaxPaymentsCompanion.insert(
              taxYear: year,
              taxMonth: month,
              paidAt: '2026-02-10',
            ),
          );

      await insertPayment(2026, 1);
      await insertPayment(2026, 2);
      await insertPayment(2027, 1);
      await expectLater(
        insertPayment(2026, 1),
        throwsA(isA<SqliteException>()),
      );
    });

    test('tax_month must be between 1 and 12', () async {
      for (final month in [0, 13]) {
        await expectLater(
          db
              .into(db.taxPayments)
              .insert(
                TaxPaymentsCompanion.insert(
                  taxYear: 2026,
                  taxMonth: month,
                  paidAt: '2026-02-10',
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
      }
    });

    test('business_profile only accepts id 1', () async {
      BusinessProfilesCompanion profile(int id) =>
          BusinessProfilesCompanion.insert(
            id: Value(id),
            businessName: 'Warung',
            taxpayerType: 'individual',
            createdAt: 'x',
            updatedAt: 'x',
          );

      await expectLater(
        db.into(db.businessProfiles).insert(profile(2)),
        throwsA(isA<SqliteException>()),
      );
      await db.into(db.businessProfiles).insert(profile(1));
    });

    test('taxpayer_type only accepts the PRD values', () async {
      await expectLater(
        db
            .into(db.businessProfiles)
            .insert(
              BusinessProfilesCompanion.insert(
                id: const Value(1),
                businessName: 'Warung',
                taxpayerType: 'cv',
                createdAt: 'x',
                updatedAt: 'x',
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  test('repository providers use the overridden database', () {
    final container = ProviderContainer.test(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );

    expect(
      container.read(transactionRepositoryProvider),
      isA<DriftTransactionRepository>(),
    );
    expect(container.read(appDatabaseProvider), same(db));
  });
}
