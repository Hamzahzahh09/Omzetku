import '../models/revenue_transaction.dart';

/// Storage for revenue transactions.
abstract class TransactionRepository {
  /// Adds a transaction and returns its id.
  ///
  /// Throws [ArgumentError] when [amount] is outside
  /// [RevenueTransaction.minAmount] to [RevenueTransaction.maxAmount].
  Future<int> add({required DateTime date, required int amount, String? note});

  /// Replaces date, amount, and note of an existing transaction.
  ///
  /// Throws [ArgumentError] for an invalid amount and [StateError] when no
  /// transaction has the given id.
  Future<void> update(RevenueTransaction transaction);

  /// Permanently deletes a transaction. Does nothing for an unknown id.
  Future<void> delete(int id);

  Future<RevenueTransaction?> getById(int id);

  /// Transactions of one month, newest date first.
  Stream<List<RevenueTransaction>> watchByMonth(int year, int month);

  /// Total revenue per month (1 to 12) of [year], computed in SQL.
  /// Months without transactions are absent from the map.
  Future<Map<int, int>> monthlyTotals(int year);

  /// Same as [monthlyTotals], re-emitted whenever transactions change.
  Stream<Map<int, int>> watchMonthlyTotals(int year);
}
