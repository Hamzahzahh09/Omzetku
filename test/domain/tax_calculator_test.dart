import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/domain/models/monthly_tax_result.dart';
import 'package:omzetku/domain/models/taxpayer_type.dart';
import 'package:omzetku/domain/tax_calculator.dart';

const _calculator = TaxCalculator();
const _year = 2026;

Map<int, int> _everyMonth(int amount) => {
  for (var month = 1; month <= 12; month++) month: amount,
};

List<MonthlyTaxResult> _calculate(
  TaxpayerType type,
  Map<int, int> monthlyRevenue, {
  int year = _year,
}) => _calculator.calculateYear(
  taxpayerType: type,
  year: year,
  monthlyRevenue: monthlyRevenue,
);

List<int> _taxes(List<MonthlyTaxResult> results) =>
    results.map((r) => r.taxDue).toList();

int _totalTax(List<MonthlyTaxResult> results) =>
    results.fold(0, (sum, r) => sum + r.taxDue);

void main() {
  group('PRD test cases', () {
    test('case 1: individual, Rp80 million every month', () {
      final results = _calculate(
        TaxpayerType.individual,
        _everyMonth(80000000),
      );

      expect(_taxes(results), [
        0, 0, 0, 0, 0, 0, // months 1 to 6
        300000, // month 7
        400000, 400000, 400000, 400000, 400000, // months 8 to 12
      ]);
      expect(_totalTax(results), 2300000);
      expect(results[6].cumulativeRevenue, 560000000);
      expect(results[6].taxableBase, 60000000);
    });

    test('case 2: individual, Rp60 million every month', () {
      final results = _calculate(
        TaxpayerType.individual,
        _everyMonth(60000000),
      );

      expect(_taxes(results), [
        0, 0, 0, 0, 0, 0, 0, 0, // months 1 to 8
        200000, // month 9
        300000, 300000, 300000, // months 10 to 12
      ]);
      expect(_totalTax(results), 1100000);
    });

    test('case 3: PT Perorangan, Rp150 million in March only', () {
      final results = _calculate(TaxpayerType.soleProprietorCompany, {
        3: 150000000,
      });

      expect(results[2].taxableBase, 150000000);
      expect(results[2].taxDue, 750000);
      expect(_totalTax(results), 750000);
    });

    test('case 4: individual, Rp400 million in the whole year', () {
      final results = _calculate(TaxpayerType.individual, {
        1: 100000000,
        6: 150000000,
        12: 150000000,
      });

      expect(results.last.cumulativeRevenue, 400000000);
      expect(_taxes(results), everyElement(0));
    });

    test('case 5: cumulative exactly Rp500 million at the end of a month', () {
      final results = _calculate(TaxpayerType.individual, {
        1: 125000000,
        2: 125000000,
        3: 125000000,
        4: 125000000,
        5: 1000000,
      });

      final april = results[3];
      expect(april.cumulativeRevenue, 500000000);
      expect(april.taxableBase, 0);
      expect(april.taxDue, 0);

      final may = results[4];
      expect(may.taxableBase, 1000000);
      expect(may.taxDue, 5000);
    });

    test('case 5: the first rupiah above Rp500 million is taxable base', () {
      final results = _calculate(TaxpayerType.individual, {4: 500000000, 5: 1});

      expect(results[3].taxDue, 0);
      expect(results[4].taxableBase, 1);
    });

    test('case 6: calculation continues past Rp4.8 billion', () {
      final results = _calculate(
        TaxpayerType.individual,
        _everyMonth(500000000),
      );

      expect(results[0].taxDue, 0);
      for (final result in results.skip(1)) {
        expect(result.taxableBase, 500000000);
        expect(result.taxDue, 2500000);
      }

      expect(results[8].cumulativeRevenue, 4500000000);
      expect(
        _calculator.hasExceededThreshold(results[8].cumulativeRevenue),
        isFalse,
      );
      expect(results[9].cumulativeRevenue, 5000000000);
      expect(
        _calculator.hasExceededThreshold(results[9].cumulativeRevenue),
        isTrue,
      );
    });
  });

  group('calculateYear', () {
    test('returns 12 periods of the requested year in order', () {
      final results = _calculate(TaxpayerType.individual, {}, year: 2027);

      expect(results, hasLength(12));
      expect(results.map((r) => r.month), [for (var m = 1; m <= 12; m++) m]);
      expect(results.map((r) => r.year), everyElement(2027));
    });

    test('a year without transactions gives zero everywhere', () {
      final results = _calculate(TaxpayerType.cooperative, {});

      for (final result in results) {
        expect(result.grossRevenue, 0);
        expect(result.cumulativeRevenue, 0);
        expect(result.taxableBase, 0);
        expect(result.taxDue, 0);
      }
    });

    test('empty months keep the cumulative total and owe no tax', () {
      final results = _calculate(TaxpayerType.individual, {
        1: 600000000,
        4: 20000000,
      });

      expect(results[0].taxDue, 500000);
      for (final result in results.sublist(1, 3)) {
        expect(result.grossRevenue, 0);
        expect(result.cumulativeRevenue, 600000000);
        expect(result.taxDue, 0);
      }
      expect(results[3].taxDue, 100000);
      expect(results.last.cumulativeRevenue, 620000000);
    });

    test('only individuals get the Rp500 million allowance', () {
      for (final type in [
        TaxpayerType.soleProprietorCompany,
        TaxpayerType.cooperative,
        TaxpayerType.other,
      ]) {
        final results = _calculate(type, {1: 80000000});
        expect(results[0].taxableBase, 80000000, reason: type.name);
        expect(results[0].taxDue, 400000, reason: type.name);
      }
    });

    test('the allowance resets every tax year', () {
      final year2026 = _calculate(TaxpayerType.individual, {
        12: 600000000,
      }, year: 2026);
      final year2027 = _calculate(TaxpayerType.individual, {
        1: 80000000,
      }, year: 2027);

      expect(year2026.last.taxDue, 500000);
      expect(year2027.first.cumulativeRevenue, 80000000);
      expect(year2027.first.taxDue, 0);
    });

    test('handles the maximum amount every month without overflow', () {
      final results = _calculate(
        TaxpayerType.individual,
        _everyMonth(999999999999),
      );

      expect(results.first.taxableBase, 999499999999);
      expect(results.first.taxDue, 4997499999);
      expect(results[1].taxDue, 4999999999);
      expect(results.last.cumulativeRevenue, 11999999999988);
      expect(_totalTax(results), 59997499988);
    });

    test('rejects months outside 1 to 12', () {
      expect(
        () => _calculate(TaxpayerType.individual, {0: 1}),
        throwsRangeError,
      );
      expect(
        () => _calculate(TaxpayerType.individual, {13: 1}),
        throwsRangeError,
      );
    });

    test('rejects negative revenue', () {
      expect(
        () => _calculate(TaxpayerType.individual, {1: -1}),
        throwsArgumentError,
      );
    });
  });

  group('roundTax', () {
    test('is 5/1000 of the base, rounded down', () {
      expect(roundTax(0), 0);
      expect(roundTax(199), 0);
      expect(roundTax(200), 1);
      expect(roundTax(399), 1);
      expect(roundTax(60000000), 300000);
    });
  });

  group('dueDateFor', () {
    test('is the 15th of the next month', () {
      expect(dueDateFor(2026, 1), DateTime(2026, 2, 15));
      expect(dueDateFor(2026, 11), DateTime(2026, 12, 15));
    });

    test('December rolls over to 15 January of the next year', () {
      expect(dueDateFor(2026, 12), DateTime(2027, 1, 15));
    });

    test('calculateYear uses the same due dates', () {
      final results = _calculate(TaxpayerType.individual, {});
      for (final result in results) {
        expect(result.dueDate, dueDateFor(result.year, result.month));
      }
      expect(results.last.dueDate, DateTime(2027, 1, 15));
    });

    test('rejects months outside 1 to 12', () {
      expect(() => dueDateFor(2026, 0), throwsRangeError);
      expect(() => dueDateFor(2026, 13), throwsRangeError);
    });
  });

  group('threshold helpers', () {
    test('usage percent of the Rp4.8 billion threshold', () {
      expect(_calculator.thresholdUsagePercent(0), 0);
      expect(_calculator.thresholdUsagePercent(2400000000), 50);
      expect(_calculator.thresholdUsagePercent(4320000000), 90);
      expect(_calculator.thresholdUsagePercent(4800000000), 100);
      expect(_calculator.thresholdUsagePercent(6000000000), 125);
    });

    test('near Rp4.8 billion: exceeded only above the threshold', () {
      expect(_calculator.hasExceededThreshold(4799999999), isFalse);
      expect(_calculator.hasExceededThreshold(4800000000), isFalse);
      expect(_calculator.hasExceededThreshold(4800000001), isTrue);
      expect(_calculator.thresholdUsagePercent(4799999999), lessThan(100));
      expect(_calculator.thresholdUsagePercent(4800000001), greaterThan(100));
    });

    test('remaining tax-free revenue for individuals', () {
      int? remaining(int cumulative) => _calculator.remainingTaxFreeRevenue(
        taxpayerType: TaxpayerType.individual,
        cumulativeRevenue: cumulative,
      );

      expect(remaining(0), 500000000);
      expect(remaining(400000000), 100000000);
      expect(remaining(500000000), 0);
      expect(remaining(600000000), 0);
    });

    test('remaining tax-free revenue is null for other taxpayer types', () {
      for (final type in [
        TaxpayerType.soleProprietorCompany,
        TaxpayerType.cooperative,
        TaxpayerType.other,
      ]) {
        expect(
          _calculator.remainingTaxFreeRevenue(
            taxpayerType: type,
            cumulativeRevenue: 100000000,
          ),
          isNull,
          reason: type.name,
        );
      }
    });
  });
}
