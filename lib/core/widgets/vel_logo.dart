import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';

/// The VELORA mark: a sky aperture and the wordmark.
class VelLogo extends StatelessWidget {
  const VelLogo({
    super.key,
    this.size = 28,
    this.showMark = true,
    this.onDark = false,
    this.spacing = 10,
  });

  final double size;
  final bool showMark;
  final bool onDark;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final colour = onDark || velora.isDark ? AppColors.white : AppColors.ink;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showMark) ...<Widget>[
          VelMark(size: size * 1.24),
          SizedBox(width: spacing),
        ],
        Text(
          'VELORA',
          style: TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: size,
            fontWeight: FontWeight.w700,
            letterSpacing: size * 0.18,
            height: 1,
            color: colour,
          ),
        ),
      ],
    );
  }
}

/// A ring with a bike-wheel cut, used on splash and auth headers.
class VelMark extends StatelessWidget {
  const VelMark({super.key, this.size = 36, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.sky400;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: <Color>[accent, AppColors.sky600, accent],
                stops: const <double>[0, 0.55, 1],
              ),
            ),
          ),
          Container(
            width: size * 0.62,
            height: size * 0.62,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkCanvas
                  : AppColors.ink,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: size * 0.18,
            height: size * 0.18,
            decoration: const BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
