import '../models/tax_payment.dart';

/// Storage for tax periods the user marked as paid.
abstract class TaxPaymentRepository {
  /// Marks a tax period as paid. Marking it again updates the payment date.
  Future<void> markPaid(int year, int month, DateTime paidAt);

  /// Removes the paid mark of a tax period. Does nothing if it is not marked.
  Future<void> unmark(int year, int month);

  /// Paid periods of [year], ordered by month.
  Future<List<TaxPayment>> getForYear(int year);

  /// Same as [getForYear], re-emitted whenever payments change.
  Stream<List<TaxPayment>> watchForYear(int year);
}
