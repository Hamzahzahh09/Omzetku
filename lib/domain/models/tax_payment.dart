/// A tax period the user marked as paid.
class TaxPayment {
  const TaxPayment({
    required this.year,
    required this.month,
    required this.paidAt,
  });

  final int year;

  /// Tax period month, 1 to 12.
  final int month;

  /// Payment date, without time of day.
  final DateTime paidAt;

  @override
  bool operator ==(Object other) =>
      other is TaxPayment &&
      other.year == year &&
      other.month == month &&
      other.paidAt == paidAt;

  @override
  int get hashCode => Object.hash(year, month, paidAt);

  @override
  String toString() => 'TaxPayment($year-$month, paid: $paidAt)';
}
