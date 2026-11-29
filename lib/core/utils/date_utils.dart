import 'package:flutter/material.dart' show TimeOfDay;
import 'package:intl/intl.dart';

class DateUtilsX {
  const DateUtilsX._();

  static final DateFormat _apiFormat = DateFormat('yyyy-MM-dd\'T\'HH:mm:ss');
  static final DateFormat _dateFormat = DateFormat('EEE, MMM d');
  static final DateFormat _timeFormat = DateFormat('h:mm a');

  static String toApi(DateTime value) => _apiFormat.format(value);

  static DateTime combine(DateTime day, TimeOfDay time) {
    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  static String displayDay(DateTime value) => _dateFormat.format(value);

  static String displayTime(DateTime value) => _timeFormat.format(value);

  static String displayRange(DateTime start, DateTime end) {
    return '${displayDay(start)} · ${displayTime(start)} – ${displayTime(end)}';
  }

  static bool isValidRange(DateTime start, DateTime end) {
    final now = DateTime.now();
    return start.isAfter(now) && end.isAfter(start);
  }

  static String? rangeError(DateTime start, DateTime end) {
    if (!start.isAfter(DateTime.now())) {
      return 'Pick a start time in the future.';
    }
    if (!end.isAfter(start)) {
      return 'End time must be after the start time.';
    }
    return null;
  }
}
