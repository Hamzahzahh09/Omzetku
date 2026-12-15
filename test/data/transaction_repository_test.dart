import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/data/database/app_database.dart';
import 'package:omzetku/data/repositories/drift_transaction_repository.dart';
import 'package:omzetku/domain/models/revenue_transaction.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftTransactionRepository repo;

  setUp(() {
    db = createTestDatabase();
    now = DateTime.utc(2026, 12, 15, 8);
    repo = DriftTransactionRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  group('CRUD', () {
    test('add then getById returns the stored transaction', () async {
      final id = await repo.add(
        date: DateTime(2026, 3, 9, 17, 45),
        amount: 1250000,
        note: '  Katering arisan  ',
      );

      expect(
        await repo.getById(id),
        RevenueTransaction(
          id: id,
          date: DateTime(2026, 3, 9),
          amount: 1250000,
          note: 'Katering arisan',
        ),
      );
    });

    test('an empty note is stored as null', () async {
      final id = await repo.add(
        date: DateTime(2026, 3, 9),
        amount: 1,
        note: '   ',
      );
      expect((await repo.getById(id))!.note, isNull);
    });

    test('update changes date, amount, note, and updated_at only', () async {
      final id = await repo.add(date: DateTime(2026, 3, 9), amount: 100);
      final original = await repo.getById(id);

      now = DateTime.utc(2026, 12, 16, 9);
      await repo.update(
        original!.copyWith(
          date: DateTime(2026, 4, 1),
          amount: 200,
          note: () => 'Revisi',
        ),
      );

      expect(
        await repo.getById(id),
        RevenueTransaction(
          id: id,
          date: DateTime(2026, 4, 1),
          amount: 200,
          note: 'Revisi',
        ),
      );
      final row = await (db.select(
        db.transactions,
      )..where((t) => t.id.equals(id))).getSingle();
      expect(row.createdAt, '2026-12-15T08:00:00.000Z');
      expect(row.updatedAt, '2026-12-16T09:00:00.000Z');
    });

    test('update of an unknown id throws StateError', () async {
      await expectLater(
        repo.update(
          RevenueTransaction(id: 99, date: DateTime(2026, 1, 1), amount: 1),
        ),
        throwsStateError,
      );
    });

    test('delete removes the transaction permanently', () async {
      final id = await repo.add(date: DateTime(2026, 3, 9), amount: 100);
      await repo.delete(id);
      expect(await repo.getById(id), isNull);
      await repo.delete(id); // deleting again is a no-op
    });

    test('getById of an unknown id returns null', () async {
      expect(await repo.getById(12345), isNull);
    });
  });

  group('amount validation', () {
    test('add rejects amounts of 0 or less', () async {
      for (final amount in [0, -1, -1000000]) {
        await expectLater(
          repo.add(date: DateTime(2026, 1, 1), amount: amount),
          throwsArgumentError,
          reason: '$amount',
        );
      }
      expect(await repo.monthlyTotals(2026), isEmpty);
    });

    test('add rejects amounts above Rp999.999.999.999', () async {
      await expectLater(
        repo.add(date: DateTime(2026, 1, 1), amount: 1000000000000),
        throwsArgumentError,
      );
      final id = await repo.add(
        date: DateTime(2026, 1, 1),
        amount: 999999999999,
      );
      expect((await repo.getById(id))!.amount, 999999999999);
    });

    test(
      'update rejects amounts of 0 or less and keeps the old value',
      () async {
        final id = await repo.add(date: DateTime(2026, 1, 1), amount: 500);
        final stored = (await repo.getById(id))!;

        await expectLater(
          repo.update(stored.copyWith(amount: 0)),
          throwsArgumentError,
        );
        expect((await repo.getById(id))!.amount, 500);
      },
    );
  });

  group('monthlyTotals', () {
    setUp(() async {
      // Boundaries: last day of a month, first day of a month, year change.
      await repo.add(date: DateTime(2025, 12, 31), amount: 100);
      await repo.add(date: DateTime(2026, 1, 1), amount: 200);
      await repo.add(date: DateTime(2026, 1, 31), amount: 300);
      await repo.add(date: DateTime(2026, 2, 1), amount: 400);
      await repo.add(date: DateTime(2026, 2, 28), amount: 450);
      await repo.add(date: DateTime(2026, 12, 31), amount: 500);
      await repo.add(date: DateTime(2026, 12, 31), amount: 50);
      await repo.add(date: DateTime(2027, 1, 1), amount: 600);
    });

    test('sums per month within the requested year only', () async {
      expect(await repo.monthlyTotals(2026), {1: 500, 2: 850, 12: 550});
    });

    test('transactions on 31 December stay in the old year', () async {
      expect(await repo.monthlyTotals(2025), {12: 100});
      expect(await repo.monthlyTotals(2027), {1: 600});
    });

    test('a year without transactions gives an empty map', () async {
      expect(await repo.monthlyTotals(2024), isEmpty);
    });

    test('sums large amounts without overflow', () async {
      for (var i = 0; i < 12; i++) {
        await repo.add(date: DateTime(2030, 6, 1), amount: 999999999999);
      }
      expect(await repo.monthlyTotals(2030), {6: 11999999999988});
    });

    test('watchMonthlyTotals re-emits after changes', () async {
      final expectation = expectLater(
        repo.watchMonthlyTotals(2026),
        emitsInOrder([
          {1: 500, 2: 850, 12: 550},
          {1: 500, 2: 850, 3: 700, 12: 550},
        ]),
      );
      await pumpEventQueue();
      await repo.add(date: DateTime(2026, 3, 15), amount: 700);
      await expectation;
    });
  });

  group('watchByMonth', () {
    test('returns only that month, newest date first', () async {
      await repo.add(date: DateTime(2026, 2, 28), amount: 1);
      final earlyMarch = await repo.add(date: DateTime(2026, 3, 1), amount: 2);
      final lateMarch = await repo.add(date: DateTime(2026, 3, 31), amount: 3);
      await repo.add(date: DateTime(2026, 4, 1), amount: 4);
      await repo.add(date: DateTime(2025, 3, 15), amount: 5);

      final march = await repo.watchByMonth(2026, 3).first;
      expect(march.map((t) => t.id), [lateMarch, earlyMarch]);
    });

    test('December covers up to the 31st', () async {
      final id = await repo.add(date: DateTime(2026, 12, 31), amount: 1);
      await repo.add(date: DateTime(2027, 1, 1), amount: 2);

      final december = await repo.watchByMonth(2026, 12).first;
      expect(december.map((t) => t.id), [id]);
    });

    test('emits again after add, update, and delete', () async {
      final updates = <List<int>>[];
      final subscription = repo
          .watchByMonth(2026, 5)
          .listen((list) => updates.add(list.map((t) => t.amount).toList()));
      await pumpEventQueue();

      final id = await repo.add(date: DateTime(2026, 5, 2), amount: 10);
      await pumpEventQueue();
      await repo.update(
        RevenueTransaction(id: id, date: DateTime(2026, 5, 2), amount: 20),
      );
      await pumpEventQueue();
      await repo.delete(id);
      await pumpEventQueue();
      await subscription.cancel();

      expect(updates, [
        <int>[],
        [10],
        [20],
        <int>[],
      ]);
    });

    test('rejects months outside 1 to 12', () {
      expect(() => repo.watchByMonth(2026, 13), throwsRangeError);
    });
  });
}
