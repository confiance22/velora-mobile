import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/motion.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MotionUtils.reduced(context);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                AppColors.midnight,
                Color(0xFF101020),
                AppColors.midnight,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          top: -120,
          left: -80,
          child: _Blob(
            color: AppColors.violet,
            size: 280,
            reduced: reduced,
            delay: 0,
            dx: 34,
            dy: 18,
          ),
        ),
        Positioned(
          top: 180,
          right: -110,
          child: _Blob(
            color: AppColors.aqua,
            size: 240,
            reduced: reduced,
            delay: 400,
            dx: -28,
            dy: 40,
          ),
        ),
        Positioned(
          bottom: -130,
          left: 80,
          child: _Blob(
            color: AppColors.lime,
            size: 220,
            reduced: reduced,
            delay: 800,
            dx: 26,
            dy: -34,
          ),
        ),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({
    required this.color,
    required this.size,
    required this.reduced,
    required this.delay,
    required this.dx,
    required this.dy,
  });

  final Color color;
  final double size;
  final bool reduced;
  final int delay;
  final double dx;
  final double dy;

  @override
  Widget build(BuildContext context) {
    final blob = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[
            color.withValues(alpha: 0.26),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
    if (reduced) return blob;
    return blob
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .move(
          duration: 6500.ms,
          delay: delay.ms,
          begin: Offset.zero,
          end: Offset(dx, dy),
          curve: Curves.easeInOutSine,
        );
  }
}
