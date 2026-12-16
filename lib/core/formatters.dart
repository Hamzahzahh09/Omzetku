import 'package:intl/intl.dart';

import 'constants.dart';

/// Date formatting needs locale data, so call `initializeDateFormatting`
/// for [appLocale] before the first call to [formatDate]. `main()` does this.
final NumberFormat _groupedDigits = NumberFormat('#,##0', appLocale);
final DateFormat _shortDate = DateFormat('d MMM y', appLocale);

/// Formats an integer rupiah amount, for example `1234567` -> `Rp1.234.567`.
String formatRupiah(int amount) {
  final digits = _groupedDigits.format(amount.abs());
  return amount < 0 ? '-Rp$digits' : 'Rp$digits';
}

/// Formats a date as day, short month, and year, for example `15 Des 2026`.
String formatDate(DateTime date) => _shortDate.format(date);

final NumberFormat _percent = NumberFormat('#,##0.##', appLocale);

/// Formats a percentage with up to two decimals, for example `0,5%`.
/// For display only; never use it for money.
String formatPercent(num value) => '${_percent.format(value)}%';
