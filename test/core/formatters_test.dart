import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:omzetku/core/constants.dart';
import 'package:omzetku/core/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting(appLocale);
  });

  group('formatRupiah', () {
    test('groups thousands with dots and no space after Rp', () {
      expect(formatRupiah(1234567), 'Rp1.234.567');
    });

    test('formats zero and small amounts without separators', () {
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(999), 'Rp999');
      expect(formatRupiah(1000), 'Rp1.000');
    });

    test('formats the maximum transaction amount', () {
      expect(formatRupiah(999999999999), 'Rp999.999.999.999');
    });

    test('formats amounts above the 4.8 billion threshold', () {
      expect(formatRupiah(4800000000), 'Rp4.800.000.000');
    });

    test('puts the minus sign before Rp', () {
      expect(formatRupiah(-1500), '-Rp1.500');
    });
  });

  group('formatDate', () {
    test('uses Indonesian short month names', () {
      expect(formatDate(DateTime(2026, 12, 15)), '15 Des 2026');
      expect(formatDate(DateTime(2026, 5, 1)), '1 Mei 2026');
      expect(formatDate(DateTime(2026, 8, 17)), '17 Agu 2026');
    });

    test('ignores the time of day', () {
      expect(formatDate(DateTime(2026, 1, 31, 23, 59)), '31 Jan 2026');
    });
  });

  group('formatPercent', () {
    test('uses a decimal comma and at most two decimals', () {
      expect(formatPercent(0.5), '0,5%');
      expect(formatPercent(90), '90%');
      expect(formatPercent(12.3456), '12,35%');
    });
  });
}
