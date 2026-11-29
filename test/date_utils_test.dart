// Uses flutter_test, available through the existing flutter_test dev dependency.
// No mockito/mocktail dev dependency is required: TimeOfDay is a plain value class.
// Run with `flutter test` so the Flutter libraries used by DateUtilsX are available.

import 'package:flutter/material.dart' show TimeOfDay;
import 'package:intl/intl.dart' show Intl;
import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/utils/date_utils.dart';

void main() {
  setUp(() => Intl.defaultLocale = 'en_US');

  group('DateUtilsX.combine', () {
    test('combines a day and a TimeOfDay into a local DateTime', () {
      final DateTime combined = DateUtilsX.combine(
        DateTime(2026, 3, 8),
        const TimeOfDay(hour: 14, minute: 30),
      );

      expect(combined, DateTime(2026, 3, 8, 14, 30));
    });

    test('drops any time component already present on the day', () {
      final DateTime combined = DateUtilsX.combine(
        DateTime(2026, 3, 8, 23, 59, 58),
        const TimeOfDay(hour: 9, minute: 5),
      );

      expect(combined, DateTime(2026, 3, 8, 9, 5));
    });
  });

  group('DateUtilsX.toApi', () {
    test('formats local date and time with seconds', () {
      expect(
        DateUtilsX.toApi(DateTime(2026, 3, 8, 9, 7, 5)),
        '2026-03-08T09:07:05',
      );
    });
  });

  group('DateUtilsX.displayRange', () {
    test('renders day, start time and end time in one string', () {
      final DateTime start = DateTime(2026, 1, 2, 14, 5);
      final DateTime end = DateTime(2026, 1, 2, 15, 30);

      expect(
        DateUtilsX.displayRange(start, end),
        'Fri, Jan 2 · 2:05 PM – 3:30 PM',
      );
    });

    test('uses a 12-hour clock for morning times', () {
      final DateTime start = DateTime(2026, 1, 2, 9, 7);
      final DateTime end = DateTime(2026, 1, 2, 10, 0);

      expect(
        DateUtilsX.displayRange(start, end),
        'Fri, Jan 2 · 9:07 AM – 10:00 AM',
      );
    });
  });

  group('DateUtilsX.rangeError', () {
    test('rejects a start time in the past', () {
      final DateTime now = DateTime.now();
      final String? error = DateUtilsX.rangeError(
        now.subtract(const Duration(hours: 1)),
        now.add(const Duration(hours: 2)),
      );

      expect(error, 'Pick a start time in the future.');
    });

    test('rejects an end time equal to the start time', () {
      final DateTime start = DateTime.now().add(const Duration(days: 1));

      expect(
        DateUtilsX.rangeError(start, start),
        'End time must be after the start time.',
      );
    });

    test('rejects an end time before the start time', () {
      final DateTime start = DateTime.now().add(const Duration(days: 1));

      expect(
        DateUtilsX.rangeError(
          start,
          start.subtract(const Duration(minutes: 1)),
        ),
        'End time must be after the start time.',
      );
    });

    test('accepts a valid future range', () {
      final DateTime start = DateTime.now().add(const Duration(days: 1));

      expect(
        DateUtilsX.rangeError(start, start.add(const Duration(hours: 2))),
        isNull,
      );
    });
  });
}
