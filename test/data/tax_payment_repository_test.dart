import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/data/database/app_database.dart';
import 'package:omzetku/data/repositories/drift_tax_payment_repository.dart';
import 'package:omzetku/domain/models/tax_payment.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late DriftTaxPaymentRepository repo;

  setUp(() {
    db = createTestDatabase();
    repo = DriftTaxPaymentRepository(db);
  });
  tearDown(() => db.close());

  test('markPaid then getForYear returns the period', () async {
    await repo.markPaid(2026, 7, DateTime(2026, 8, 10, 14, 30));

    expect(await repo.getForYear(2026), [
      TaxPayment(year: 2026, month: 7, paidAt: DateTime(2026, 8, 10)),
    ]);
  });

  test('getForYear only returns that year, ordered by month', () async {
    await repo.markPaid(2026, 12, DateTime(2027, 1, 14));
    await repo.markPaid(2026, 3, DateTime(2026, 4, 10));
    await repo.markPaid(2027, 1, DateTime(2027, 2, 12));

    expect((await repo.getForYear(2026)).map((p) => p.month), [3, 12]);
    expect((await repo.getForYear(2027)).map((p) => p.month), [1]);
    expect(await repo.getForYear(2025), isEmpty);
  });

  test('marking the same period twice keeps one row (unique pair)', () async {
    await repo.markPaid(2026, 7, DateTime(2026, 8, 10));
    await repo.markPaid(2026, 7, DateTime(2026, 8, 14));

    final rows = await db.select(db.taxPayments).get();
    expect(rows, hasLength(1));
    expect(await repo.getForYear(2026), [
      TaxPayment(year: 2026, month: 7, paidAt: DateTime(2026, 8, 14)),
    ]);
  });

  test('unmark removes only that period', () async {
    await repo.markPaid(2026, 7, DateTime(2026, 8, 10));
    await repo.markPaid(2026, 8, DateTime(2026, 9, 10));
    await repo.markPaid(2027, 7, DateTime(2027, 8, 10));

    await repo.unmark(2026, 7);
    await repo.unmark(2026, 1); // not marked: no-op

    expect((await repo.getForYear(2026)).map((p) => p.month), [8]);
    expect((await repo.getForYear(2027)).map((p) => p.month), [7]);
  });

  test('rejects months outside 1 to 12', () async {
    await expectLater(
      repo.markPaid(2026, 0, DateTime(2026, 1, 1)),
      throwsRangeError,
    );
    await expectLater(
      repo.markPaid(2026, 13, DateTime(2026, 1, 1)),
      throwsRangeError,
    );
  });

  test('watchForYear re-emits after mark and unmark', () async {
    final updates = <List<int>>[];
    final subscription = repo
        .watchForYear(2026)
        .listen((list) => updates.add(list.map((p) => p.month).toList()));
    await pumpEventQueue();

    await repo.markPaid(2026, 5, DateTime(2026, 6, 10));
    await pumpEventQueue();
    await repo.unmark(2026, 5);
    await pumpEventQueue();
    await subscription.cancel();

    expect(updates, [
      <int>[],
      [5],
      <int>[],
    ]);
  });
}
