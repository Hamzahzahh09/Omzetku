/// Tax figures for one monthly tax period. All amounts are integer rupiah.
class MonthlyTaxResult {
  const MonthlyTaxResult({
    required this.year,
    required this.month,
    required this.grossRevenue,
    required this.cumulativeRevenue,
    required this.taxableBase,
    required this.taxDue,
    required this.dueDate,
  });

  /// Tax year.
  final int year;

  /// Tax period month, 1 (January) to 12 (December).
  final int month;

  /// Gross revenue recorded in this month.
  final int grossRevenue;

  /// Gross revenue from January up to and including this month.
  final int cumulativeRevenue;

  /// Part of this month's revenue that is taxed.
  final int taxableBase;

  /// Final income tax owed for this month.
  final int taxDue;

  /// Last day to pay, as a date without time of day.
  final DateTime dueDate;

  @override
  bool operator ==(Object other) =>
      other is MonthlyTaxResult &&
      other.year == year &&
      other.month == month &&
      other.grossRevenue == grossRevenue &&
      other.cumulativeRevenue == cumulativeRevenue &&
      other.taxableBase == taxableBase &&
      other.taxDue == taxDue &&
      other.dueDate == dueDate;

  @override
  int get hashCode => Object.hash(
    year,
    month,
    grossRevenue,
    cumulativeRevenue,
    taxableBase,
    taxDue,
    dueDate,
  );

  @override
  String toString() =>
      'MonthlyTaxResult($year-$month, gross: $grossRevenue, '
      'cumulative: $cumulativeRevenue, base: $taxableBase, tax: $taxDue, '
      'due: $dueDate)';
}
