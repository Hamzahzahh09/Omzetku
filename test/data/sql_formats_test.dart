import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/data/database/sql_formats.dart';

void main() {
  test('toSqlDate writes yyyy-MM-dd and drops the time of day', () {
    expect(toSqlDate(DateTime(2026, 3, 9, 23, 59)), '2026-03-09');
    expect(toSqlDate(DateTime(2026, 12, 31)), '2026-12-31');
  });

  test('fromSqlDate reads yyyy-MM-dd as a local date', () {
    expect(fromSqlDate('2026-03-09'), DateTime(2026, 3, 9));
    expect(() => fromSqlDate('2026-3-9'), throwsFormatException);
    expect(() => fromSqlDate('09/03/2026'), throwsFormatException);
  });

  test('toSqlTimestamp writes ISO 8601 in UTC', () {
    expect(
      toSqlTimestamp(DateTime.utc(2026, 12, 15, 8, 30)),
      '2026-12-15T08:30:00.000Z',
    );
  });
}
