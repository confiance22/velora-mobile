import 'package:flutter/material.dart';

class ColorUtils {
  const ColorUtils._();

  static Color fromHex(
    String? value, {
    Color fallback = const Color(0xFFC6FF00),
  }) {
    if (value == null) return fallback;
    var hex = value.trim().replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    if (hex.length != 8) return fallback;
    final parsed = int.tryParse(hex, radix: 16);
    if (parsed == null) return fallback;
    return Color(parsed);
  }
}
