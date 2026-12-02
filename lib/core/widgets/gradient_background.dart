import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';

/// The VELORA canvas: an ice gradient in light mode and a deep ink field with
/// two faint sky glows in dark mode.
class AppCanvas extends StatelessWidget {
  const AppCanvas({super.key, required this.child, this.showMarks = true});

  final Widget child;

  /// Retained for source compatibility; the corner marks are gone.
  final bool showMarks;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final dark = velora.isDark;

    return DecoratedBox(
      decoration: BoxDecoration(gradient: velora.canvasGradient),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: -150,
            right: -110,
            child: _Glow(
              size: 380,
              color: (dark ? AppColors.sky400 : AppColors.sky400).withValues(
                alpha: dark ? 0.14 : 0.35,
              ),
            ),
          ),
          Positioned(
            bottom: -170,
            left: -140,
            child: _Glow(
              size: 420,
              color: (dark ? AppColors.sky600 : AppColors.white).withValues(
                alpha: dark ? 0.1 : 0.7,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
