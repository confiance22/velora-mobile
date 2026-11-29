import 'package:flutter/material.dart';

import 'app_colors.dart';

@immutable
class VeloraThemeExtension extends ThemeExtension<VeloraThemeExtension> {
  const VeloraThemeExtension({
    required this.canvasColor,
    required this.surfaceColor,
    required this.borderColor,
    required this.accentSoft,
    required this.mutedColor,
    required this.cardRadius,
    required this.pillRadius,
  });

  final Color canvasColor;
  final Color surfaceColor;
  final Color borderColor;
  final Color accentSoft;
  final Color mutedColor;
  final double cardRadius;
  final double pillRadius;

  @override
  VeloraThemeExtension copyWith({
    Color? canvasColor,
    Color? surfaceColor,
    Color? borderColor,
    Color? accentSoft,
    Color? mutedColor,
    double? cardRadius,
    double? pillRadius,
  }) {
    return VeloraThemeExtension(
      canvasColor: canvasColor ?? this.canvasColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      borderColor: borderColor ?? this.borderColor,
      accentSoft: accentSoft ?? this.accentSoft,
      mutedColor: mutedColor ?? this.mutedColor,
      cardRadius: cardRadius ?? this.cardRadius,
      pillRadius: pillRadius ?? this.pillRadius,
    );
  }

  @override
  VeloraThemeExtension lerp(
    ThemeExtension<VeloraThemeExtension>? other,
    double t,
  ) {
    if (other is! VeloraThemeExtension) return this;
    return VeloraThemeExtension(
      canvasColor: Color.lerp(canvasColor, other.canvasColor, t) ?? canvasColor,
      surfaceColor:
          Color.lerp(surfaceColor, other.surfaceColor, t) ?? surfaceColor,
      borderColor: Color.lerp(borderColor, other.borderColor, t) ?? borderColor,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      mutedColor: Color.lerp(mutedColor, other.mutedColor, t) ?? mutedColor,
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      pillRadius: pillRadius + (other.pillRadius - pillRadius) * t,
    );
  }
}

extension VeloraThemeX on ThemeData {
  VeloraThemeExtension get velora =>
      extension<VeloraThemeExtension>() ??
      const VeloraThemeExtension(
        canvasColor: AppColors.lightBlue,
        surfaceColor: AppColors.white,
        borderColor: Color(0x1F080B0D),
        accentSoft: AppColors.accentSoft,
        mutedColor: AppColors.muted,
        cardRadius: 20,
        pillRadius: 999,
      );
}
