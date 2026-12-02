import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/price_utils.dart';

/// Tabular, accent-coloured price. The unit is deliberately quieter than the
/// amount so a list of prices scans cleanly.
class PriceTag extends StatelessWidget {
  const PriceTag({
    super.key,
    required this.amount,
    this.unit,
    this.size = 18,
    this.accent = true,
    this.onDark = false,
    this.strike = false,
  });

  final double amount;

  /// e.g. `/hour`, `/day` or `total`.
  final String? unit;
  final double size;
  final bool accent;
  final bool onDark;
  final bool strike;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final value = PriceUtils.format(amount);
    final colour = onDark
        ? AppColors.white
        : accent
        ? AppColors.sky600
        : velora.textPrimary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(
          value,
          style: TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: size,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            height: 1,
            color: colour,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            decoration: strike ? TextDecoration.lineThrough : null,
            decorationColor: colour,
          ),
        ),
        if (unit != null) ...<Widget>[
          const SizedBox(width: 3),
          Text(
            unit!,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: size * 0.62,
              fontWeight: FontWeight.w500,
              height: 1,
              color: onDark
                  ? AppColors.white.withValues(alpha: 0.62)
                  : velora.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
