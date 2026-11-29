import 'package:flutter/material.dart';

/// VELORA's visual system.
///
/// The palette is intentionally narrow: black structure, white space and
/// light-blue surfaces. Blue is used only as a functional accent for focus,
/// selection and links. Semantic colors are kept separate so errors never
/// compete with the brand surfaces.
class AppColors {
  const AppColors._();

  static const Color black = Color(0xFF080B0D);
  static const Color white = Color(0xFFFFFFFF);

  static const Color lightBlue = Color(0xFFE3F4FF);
  static const Color blue = Color(0xFF8ED8FF);
  static const Color blueDeep = Color(0xFF2FA8E0);

  /// Functional accent. Strong enough for text and focus states on white.
  static const Color accent = Color(0xFF2FA8E0);
  static const Color accentDeep = Color(0xFF0D7EAE);
  static const Color accentOnDark = Color(0xFF8ED8FF);
  static const Color accentSoft = Color(0xFFE3F4FF);

  static const Color muted = Color(0xFF5C7180);
  static const Color mutedOnDark = Color(0xFFA9C3D2);

  static const Color success = Color(0xFF2FA8E0);
  static const Color successOnDark = Color(0xFF8ED8FF);
  static const Color warning = Color(0xFF2FA8E0);
  static const Color warningOnDark = Color(0xFF8ED8FF);
  static const Color error = Color(0xFFC9372C);
  static const Color errorOnDark = Color(0xFFFF8A80);
}
