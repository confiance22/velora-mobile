import 'package:flutter/material.dart';

class MotionUtils {
  const MotionUtils._();

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration duration(BuildContext context, Duration duration) {
    return reduced(context) ? Duration.zero : duration;
  }

  static double scale(BuildContext context, double value) {
    return reduced(context) ? 1 : value;
  }
}
