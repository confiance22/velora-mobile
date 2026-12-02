import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';

/// One motion language for the whole app.
class VelMotion {
  const VelMotion._();

  static const Curve curve = Cubic(0.2, 0.8, 0.2, 1);
  static const Curve emphasised = Cubic(0.16, 1, 0.3, 1);
  static const Duration fast = Duration(milliseconds: 250);
  static const Duration standard = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration stagger = Duration(milliseconds: 40);
  static const Duration sheet = Duration(milliseconds: 420);

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration duration(BuildContext context, Duration duration) {
    return reduced(context) ? Duration.zero : duration;
  }

  static double scale(BuildContext context, double value) {
    return reduced(context) ? 1 : value;
  }
}

/// Kept for call sites that already depend on [MotionUtils].
class MotionUtils {
  const MotionUtils._();

  static bool reduced(BuildContext context) => VelMotion.reduced(context);

  static Duration duration(BuildContext context, Duration duration) =>
      VelMotion.duration(context, duration);

  static double scale(BuildContext context, double value) =>
      VelMotion.scale(context, value);
}

/// The sky palette used for confetti and tiny celebratory accents.
const List<Color> veloraConfetti = <Color>[
  AppColors.sky400,
  AppColors.sky500,
  AppColors.sky600,
  AppColors.sky100,
  AppColors.white,
];
