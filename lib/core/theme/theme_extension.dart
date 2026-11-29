import 'package:flutter/material.dart';

@immutable
class VeloraThemeExtension extends ThemeExtension<VeloraThemeExtension> {
  const VeloraThemeExtension({
    required this.brandGradient,
    required this.sunsetGradient,
    required this.glassColor,
    required this.glassBorder,
    required this.glow,
    required this.limeGlow,
    required this.heroGradient,
    required this.cardRadius,
    required this.pillRadius,
  });

  final List<Color> brandGradient;
  final List<Color> sunsetGradient;
  final Color glassColor;
  final Color glassBorder;
  final Color glow;
  final Color limeGlow;
  final LinearGradient heroGradient;
  final double cardRadius;
  final double pillRadius;

  @override
  VeloraThemeExtension copyWith({
    List<Color>? brandGradient,
    List<Color>? sunsetGradient,
    Color? glassColor,
    Color? glassBorder,
    Color? glow,
    Color? limeGlow,
    LinearGradient? heroGradient,
    double? cardRadius,
    double? pillRadius,
  }) {
    return VeloraThemeExtension(
      brandGradient: brandGradient ?? this.brandGradient,
      sunsetGradient: sunsetGradient ?? this.sunsetGradient,
      glassColor: glassColor ?? this.glassColor,
      glassBorder: glassBorder ?? this.glassBorder,
      glow: glow ?? this.glow,
      limeGlow: limeGlow ?? this.limeGlow,
      heroGradient: heroGradient ?? this.heroGradient,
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
      brandGradient: _lerpColors(brandGradient, other.brandGradient, t),
      sunsetGradient: _lerpColors(sunsetGradient, other.sunsetGradient, t),
      glassColor: Color.lerp(glassColor, other.glassColor, t) ?? glassColor,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t) ?? glassBorder,
      glow: Color.lerp(glow, other.glow, t) ?? glow,
      limeGlow: Color.lerp(limeGlow, other.limeGlow, t) ?? limeGlow,
      heroGradient:
          LinearGradient.lerp(heroGradient, other.heroGradient, t) ??
          heroGradient,
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      pillRadius: pillRadius + (other.pillRadius - pillRadius) * t,
    );
  }

  static List<Color> _lerpColors(List<Color> a, List<Color> b, double t) {
    final length = a.length < b.length ? a.length : b.length;
    return List<Color>.generate(
      length,
      (index) => Color.lerp(a[index], b[index], t) ?? a[index],
      growable: false,
    );
  }
}

extension VeloraThemeX on ThemeData {
  VeloraThemeExtension get velora => extension<VeloraThemeExtension>()!;
}
