// Uses flutter_test, available through the existing flutter_test dev dependency.
// No mockito/mocktail dev dependency is required: PriceUtils is pure Dart and
// needs no test doubles or generated mocks.

import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/utils/price_utils.dart';

void main() {
  group('PriceUtils.format', () {
    test('always renders two decimal places', () {
      expect(PriceUtils.format(12.5), r'$12.50');
      expect(PriceUtils.format(9), r'$9.00');
      expect(PriceUtils.format(9.999), r'$10.00');
      expect(PriceUtils.format(0), r'$0.00');
    });
  });

  group('PriceUtils.estimate', () {
    final DateTime start = DateTime(2026, 3, 8, 10);

    test('returns zero for zero or negative durations', () {
      expect(
        PriceUtils.estimate(
          pricePerHour: 20,
          pricePerDay: 80,
          start: start,
          end: start,
        ),
        0.0,
      );
      expect(
        PriceUtils.estimate(
          pricePerHour: 20,
          pricePerDay: 80,
          start: start,
          end: start.subtract(const Duration(minutes: 5)),
        ),
        0.0,
      );
    });

    test('uses the exact hourly price when it is cheaper', () {
      expect(
        PriceUtils.estimate(
          pricePerHour: 10,
          pricePerDay: 100,
          start: start,
          end: start.add(const Duration(hours: 2)),
        ),
        20.0,
      );
    });

    test('uses the ceil-days daily price when it is cheaper', () {
      expect(
        PriceUtils.estimate(
          pricePerHour: 100,
          pricePerDay: 20,
          start: start,
          end: start.add(const Duration(days: 3)),
        ),
        60.0,
      );
    });

    test('charges a full extra day when a rental spills into a new day', () {
      expect(
        PriceUtils.estimate(
          pricePerHour: 1,
          pricePerDay: 10,
          start: start,
          end: start.add(const Duration(days: 1, minutes: 1)),
        ),
        20.0,
      );
    });

    test('rounds the cheaper result to whole cents', () {
      expect(
        PriceUtils.estimate(
          pricePerHour: 0.333,
          pricePerDay: 100,
          start: start,
          end: start.add(const Duration(minutes: 1)),
        ),
        0.01,
      );
    });
  });

  group('PriceUtils.duration', () {
    final DateTime start = DateTime(2026, 3, 8, 10);

    test('formats sub-hour and whole-hour ranges', () {
      expect(
        PriceUtils.duration(start, start.add(const Duration(minutes: 45))),
        '45 min',
      );
      expect(
        PriceUtils.duration(start, start.add(const Duration(minutes: 60))),
        '1 h',
      );
      expect(
        PriceUtils.duration(start, start.add(const Duration(minutes: 120))),
        '2 h',
      );
    });

    test('formats mixed hours and minutes', () {
      expect(
        PriceUtils.duration(start, start.add(const Duration(minutes: 90))),
        '1h 30m',
      );
    });

    test('formats whole and fractional day ranges', () {
      expect(
        PriceUtils.duration(start, start.add(const Duration(days: 1))),
        '1 d',
      );
      expect(
        PriceUtils.duration(start, start.add(const Duration(days: 2))),
        '2 d',
      );
      expect(
        PriceUtils.duration(start, start.add(const Duration(hours: 36))),
        '1.5 d',
      );
    });
  });
}
