import 'models/monthly_tax_result.dart';
import 'models/taxpayer_type.dart';
import 'tax_rules.dart';

/// Converts a taxable base into tax owed.
///
/// Uses integer division (rounds down). The official rounding rule is not
/// verified yet, so this is the single place to change it.
int roundTax(int taxableBase) =>
    taxableBase * taxRateNumerator ~/ taxRateDenominator;

/// Payment due date for a tax period: day [paymentDueDay] of the next month.
/// December rolls over to January of the next year.
DateTime dueDateFor(int year, int month) {
  _checkMonth(month);
  return month == 12
      ? DateTime(year + 1, 1, paymentDueDay)
      : DateTime(year, month + 1, paymentDueDay);
}

/// Pure calculations for the final MSME income tax. Holds no state.
class TaxCalculator {
  const TaxCalculator();

  /// Calculates the 12 monthly results of one tax year.
  ///
  /// [monthlyRevenue] maps month (1 to 12) to gross revenue in rupiah.
  /// Months without an entry count as zero revenue.
  List<MonthlyTaxResult> calculateYear({
    required TaxpayerType taxpayerType,
    required int year,
    required Map<int, int> monthlyRevenue,
  }) {
    for (final entry in monthlyRevenue.entries) {
      _checkMonth(entry.key);
      if (entry.value < 0) {
        throw ArgumentError.value(
          entry.value,
          'monthlyRevenue[${entry.key}]',
          'Revenue must not be negative',
        );
      }
    }

    final results = <MonthlyTaxResult>[];
    var previousCumulative = 0;
    for (var month = 1; month <= 12; month++) {
      final gross = monthlyRevenue[month] ?? 0;
      final cumulative = previousCumulative + gross;
      final base = _taxableBase(
        taxpayerType: taxpayerType,
        grossRevenue: gross,
        cumulativeRevenue: cumulative,
        previousCumulativeRevenue: previousCumulative,
      );
      results.add(
        MonthlyTaxResult(
          year: year,
          month: month,
          grossRevenue: gross,
          cumulativeRevenue: cumulative,
          taxableBase: base,
          taxDue: roundTax(base),
          dueDate: dueDateFor(year, month),
        ),
      );
      previousCumulative = cumulative;
    }
    return results;
  }

  /// Share of the annual revenue threshold used so far, in percent.
  /// For display only; values above 100 mean the threshold was exceeded.
  double thresholdUsagePercent(int cumulativeRevenue) =>
      cumulativeRevenue * 100 / annualRevenueThreshold;

  /// Whether cumulative revenue is above the annual threshold. Reaching the
  /// threshold exactly does not count as exceeding it.
  bool hasExceededThreshold(int cumulativeRevenue) =>
      cumulativeRevenue > annualRevenueThreshold;

  /// Revenue left before the tax-free allowance is used up.
  /// Returns null for taxpayer types without the allowance.
  int? remainingTaxFreeRevenue({
    required TaxpayerType taxpayerType,
    required int cumulativeRevenue,
  }) {
    if (taxpayerType != TaxpayerType.individual) return null;
    final remaining = individualTaxFreeRevenue - cumulativeRevenue;
    return remaining > 0 ? remaining : 0;
  }

  int _taxableBase({
    required TaxpayerType taxpayerType,
    required int grossRevenue,
    required int cumulativeRevenue,
    required int previousCumulativeRevenue,
  }) {
    switch (taxpayerType) {
      case TaxpayerType.individual:
        return _amountAboveTaxFree(cumulativeRevenue) -
            _amountAboveTaxFree(previousCumulativeRevenue);
      case TaxpayerType.soleProprietorCompany:
      case TaxpayerType.cooperative:
      case TaxpayerType.other:
        return grossRevenue;
    }
  }

  int _amountAboveTaxFree(int cumulativeRevenue) {
    final above = cumulativeRevenue - individualTaxFreeRevenue;
    return above > 0 ? above : 0;
  }
}

void _checkMonth(int month) {
  if (month < 1 || month > 12) {
    throw RangeError.range(month, 1, 12, 'month');
  }
}
