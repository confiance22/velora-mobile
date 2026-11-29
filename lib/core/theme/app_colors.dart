import 'package:flutter/material.dart';

/// VELORA's visual system.
///
/// The palette is intentionally narrow: black structure, white space,
/// light-blue surfaces and one green signal color. Semantic colors are kept
/// separate so warnings and errors never compete with the brand accent.
class AppColors {
  const AppColors._();

  static const Color black = Color(0xFF080B0D);
  static const Color white = Color(0xFFFFFFFF);

  static const Color lightBlue = Color(0xFFE3F4FF);
  static const Color blue = Color(0xFF8ED8FF);
  static const Color blueDeep = Color(0xFF2FA8E0);

  static const Color green = Color(0xFF00C46A);
  static const Color greenDeep = Color(0xFF007A46);
  static const Color greenMint = Color(0xFF5CE29A);
  static const Color greenSoft = Color(0xFFE0FFEF);

  static const Color muted = Color(0xFF5C7180);
  static const Color mutedOnDark = Color(0xFFA9C3D2);

  static const Color success = Color(0xFF008A5B);
  static const Color successOnDark = Color(0xFF5CE29A);
  static const Color warning = Color(0xFFB26A00);
  static const Color warningOnDark = Color(0xFFFFCF70);
  static const Color error = Color(0xFFC9372C);
  static const Color errorOnDark = Color(0xFFFF8A80);
}
