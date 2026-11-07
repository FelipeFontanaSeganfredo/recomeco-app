import 'package:flutter_test/flutter_test.dart';
import 'package:recomeco/features/consumption/domain/daily_log.dart';

void main() {
  group('DailyLog.dateKeyFor', () {
    test('pads month and day with zeros', () {
      expect(DailyLog.dateKeyFor(DateTime(2026, 3, 5)), '2026-03-05');
    });

    test('keeps two-digit months and days unchanged', () {
      expect(DailyLog.dateKeyFor(DateTime(2026, 12, 31)), '2026-12-31');
    });
  });

  group('DailyLog.dateFromKey', () {
    test('parses a key into a local date', () {
      expect(DailyLog.dateFromKey('2026-03-05'), DateTime(2026, 3, 5));
    });

    test('round-trips dateKeyFor', () {
      final date = DateTime(2026, 12, 31);
      expect(DailyLog.dateFromKey(DailyLog.dateKeyFor(date)), date);
    });
  });
}
