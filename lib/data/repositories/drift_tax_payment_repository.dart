import 'package:drift/drift.dart';

import '../../domain/models/tax_payment.dart';
import '../../domain/repositories/tax_payment_repository.dart';
import '../database/app_database.dart';
import '../database/sql_formats.dart';

class DriftTaxPaymentRepository implements TaxPaymentRepository {
  DriftTaxPaymentRepository(this._db);

  final AppDatabase _db;

  $TaxPaymentsTable get _table => _db.taxPayments;

  @override
  Future<void> markPaid(int year, int month, DateTime paidAt) async {
    RangeError.checkValueInInterval(month, 1, 12, 'month');
    final paidAtText = toSqlDate(paidAt);
    await _db
        .into(_table)
        .insert(
          TaxPaymentsCompanion.insert(
            taxYear: year,
            taxMonth: month,
            paidAt: paidAtText,
          ),
          onConflict: DoUpdate(
            (_) => TaxPaymentsCompanion(paidAt: Value(paidAtText)),
            target: [_table.taxYear, _table.taxMonth],
          ),
        );
  }

  @override
  Future<void> unmark(int year, int month) async {
    await (_db.delete(
      _table,
    )..where((p) => p.taxYear.equals(year) & p.taxMonth.equals(month))).go();
  }

  @override
  Future<List<TaxPayment>> getForYear(int year) =>
      _yearQuery(year).get().then(_toDomainList);

  @override
  Stream<List<TaxPayment>> watchForYear(int year) =>
      _yearQuery(year).watch().map(_toDomainList);

  SimpleSelectStatement<$TaxPaymentsTable, TaxPaymentRow> _yearQuery(int year) {
    return _db.select(_table)
      ..where((p) => p.taxYear.equals(year))
      ..orderBy([(p) => OrderingTerm.asc(p.taxMonth)]);
  }

  List<TaxPayment> _toDomainList(List<TaxPaymentRow> rows) => [
    for (final row in rows)
      TaxPayment(
        year: row.taxYear,
        month: row.taxMonth,
        paidAt: fromSqlDate(row.paidAt),
      ),
  ];
}
