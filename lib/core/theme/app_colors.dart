import 'package:flutter/material.dart';

/// VELORA's brand palette.
///
/// Ice, white and ink with a single sky accent. Semantic colours are reserved
/// for status only.
class AppColors {
  const AppColors._();

  // Core brand.
  static const Color ink = Color(0xFF05080B);
  static const Color white = Color(0xFFFFFFFF);

  // Light canvas.
  static const Color iceTop = Color(0xFFF3F9FF);
  static const Color iceBottom = Color(0xFFDCEEFF);

  // Sky accent ramp.
  static const Color sky100 = Color(0xFFDCF0FF);
  static const Color sky200 = Color(0xFFB9E4FF);
  static const Color sky300 = Color(0xFF8AD6FF);
  static const Color sky400 = Color(0xFF5CC8FF);
  static const Color sky500 = Color(0xFF2CA9F0);
  static const Color sky600 = Color(0xFF0C86CC);
  static const Color sky700 = Color(0xFF09699F);

  // Dark materials.
  static const Color darkCanvas = Color(0xFF05080B);
  static const Color darkSurface = Color(0xFF0E141A);
  static const Color darkRaised = Color(0xFF141C24);

  // Text.
  static const Color textLight = Color(0xFF05080B);
  static const Color textSecondaryLight = Color(0xFF4B5B6B);
  static const Color textDark = Color(0xFFF4F9FF);
  static const Color textSecondaryDark = Color(0xFF9BB0C2);

  // Semantic.
  static const Color success = Color(0xFF16C784);
  static const Color warning = Color(0xFFF5A524);
  static const Color danger = Color(0xFFF0443A);

  // Hairlines.
  static const Color hairlineLight = Color(0x1405080B);
  static const Color hairlineDark = Color(0x14F4F9FF);

  // ---------------------------------------------------------------------------
  // Compatibility aliases used by presentation code during the migration.
  // New code should use the tokens above.
  // ---------------------------------------------------------------------------

  static const Color black = ink;
  static const Color lightBlue = iceBottom;
  static const Color blue = sky300;
  static const Color blueDeep = sky600;
  static const Color accent = sky500;
  static const Color accentDeep = sky600;
  static const Color accentOnDark = sky400;
  static const Color accentSoft = sky100;
  static const Color muted = textSecondaryLight;
  static const Color mutedOnDark = textSecondaryDark;
  static const Color successOnDark = success;
  static const Color warningOnDark = warning;
  static const Color error = danger;
  static const Color errorOnDark = danger;
}
