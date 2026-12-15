import 'package:drift/drift.dart';

import '../../domain/models/revenue_transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../database/app_database.dart';
import '../database/sql_formats.dart';

class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  $TransactionsTable get _table => _db.transactions;

  @override
  Future<int> add({
    required DateTime date,
    required int amount,
    String? note,
  }) async {
    _checkAmount(amount);
    final now = toSqlTimestamp(_now());
    return _db
        .into(_table)
        .insert(
          TransactionsCompanion.insert(
            date: toSqlDate(date),
            amount: amount,
            note: Value(_cleanNote(note)),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  @override
  Future<void> update(RevenueTransaction transaction) async {
    _checkAmount(transaction.amount);
    final updated =
        await (_db.update(
          _table,
        )..where((t) => t.id.equals(transaction.id))).write(
          TransactionsCompanion(
            date: Value(toSqlDate(transaction.date)),
            amount: Value(transaction.amount),
            note: Value(_cleanNote(transaction.note)),
            updatedAt: Value(toSqlTimestamp(_now())),
          ),
        );
    if (updated == 0) {
      throw StateError('No transaction with id ${transaction.id}');
    }
  }

  @override
  Future<void> delete(int id) async {
    await (_db.delete(_table)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<RevenueTransaction?> getById(int id) async {
    final row = await (_db.select(
      _table,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Stream<List<RevenueTransaction>> watchByMonth(int year, int month) {
    RangeError.checkValueInInterval(month, 1, 12, 'month');
    final query = _db.select(_table)
      ..where(
        (t) =>
            t.date.isBiggerOrEqualValue(toSqlDate(DateTime(year, month))) &
            t.date.isSmallerThanValue(toSqlDate(DateTime(year, month + 1))),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.date),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<Map<int, int>> monthlyTotals(int year) =>
      _monthlyTotalsQuery(year).get().then(_readTotals);

  @override
  Stream<Map<int, int>> watchMonthlyTotals(int year) =>
      _monthlyTotalsQuery(year).watch().map(_readTotals);

  // SELECT CAST(substr(date, 6, 2) AS INTEGER), SUM(amount) FROM transactions
  // WHERE date >= '{year}-01-01' AND date < '{year + 1}-01-01'
  // GROUP BY 1
  late final Expression<int> _monthExpr = _table.date.substr(6, 2).cast<int>();
  late final Expression<int> _sumExpr = _table.amount.sum();

  Selectable<TypedResult> _monthlyTotalsQuery(int year) {
    return _db.selectOnly(_table)
      ..addColumns([_monthExpr, _sumExpr])
      ..where(
        _table.date.isBiggerOrEqualValue(toSqlDate(DateTime(year))) &
            _table.date.isSmallerThanValue(toSqlDate(DateTime(year + 1))),
      )
      ..groupBy([_monthExpr]);
  }

  Map<int, int> _readTotals(List<TypedResult> rows) => {
    for (final row in rows) row.read(_monthExpr)!: row.read(_sumExpr)!,
  };

  RevenueTransaction _toDomain(TransactionRow row) => RevenueTransaction(
    id: row.id,
    date: fromSqlDate(row.date),
    amount: row.amount,
    note: row.note,
  );

  static void _checkAmount(int amount) {
    if (!RevenueTransaction.isValidAmount(amount)) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Must be between ${RevenueTransaction.minAmount} and '
            '${RevenueTransaction.maxAmount}',
      );
    }
  }

  static String? _cleanNote(String? note) {
    final trimmed = note?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
