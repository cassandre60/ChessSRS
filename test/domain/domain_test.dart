import 'package:chess_srs/src/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('utcDayKey', () {
    test('formats a UTC instant as yyyyMMdd', () {
      expect(utcDayKey(DateTime.utc(2027, 1, 1, 12, 34, 56)), 20270101);
    });

    test('is day-granular: same UTC day yields the same key', () {
      final a = utcDayKey(DateTime.utc(2027, 1, 1));
      final b = utcDayKey(DateTime.utc(2027, 1, 1, 23, 59, 59));
      expect(a, b);
    });

    test('differs across UTC days', () {
      final jan1 = utcDayKey(DateTime.utc(2027, 1, 1));
      final jan2 = utcDayKey(DateTime.utc(2027, 1, 2));
      final feb1 = utcDayKey(DateTime.utc(2027, 2, 1));
      expect(jan1, isNot(jan2));
      expect(jan2, isNot(feb1));
    });
  });

  test('newId generates RFC 4122 version 4 UUIDs', () {
    const pattern = r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$';
    expect(newId(), matches(RegExp(pattern)));
  });
}
