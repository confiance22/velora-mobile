import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Theme-aware design tokens shared by every screen.
@immutable
class VeloraThemeExtension extends ThemeExtension<VeloraThemeExtension> {
  const VeloraThemeExtension({
    required this.brightness,
    required this.canvasTop,
    required this.canvasBottom,
    required this.surfaceColor,
    required this.raisedColor,
    required this.inkColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderColor,
    required this.accentColor,
    required this.accentStrong,
    required this.accentSoft,
    required this.mutedColor,
    required this.shadowColor,
    required this.glassColor,
  });

  final Brightness brightness;
  final Color canvasTop;
  final Color canvasBottom;
  final Color surfaceColor;
  final Color raisedColor;
  final Color inkColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderColor;
  final Color accentColor;
  final Color accentStrong;
  final Color accentSoft;
  final Color mutedColor;
  final Color shadowColor;
  final Color glassColor;

  bool get isDark => brightness == Brightness.dark;

  /// Backwards-compatible canvas token.
  Color get canvasColor => canvasTop;

  double get cardRadius => 28;
  double get pillRadius => 999;
  double get inputRadius => 18;
  double get sheetRadius => 32;
  double get screenPadding => 20;
  double get navClearance => 108;

  Gradient get canvasGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[canvasTop, canvasBottom],
  );

  @override
  VeloraThemeExtension copyWith({
    Brightness? brightness,
    Color? canvasTop,
    Color? canvasBottom,
    Color? surfaceColor,
    Color? raisedColor,
    Color? inkColor,
    Color? textPrimary,
    Color? textSecondary,
    Color? borderColor,
    Color? accentColor,
    Color? accentStrong,
    Color? accentSoft,
    Color? mutedColor,
    Color? shadowColor,
    Color? glassColor,
  }) {
    return VeloraThemeExtension(
      brightness: brightness ?? this.brightness,
      canvasTop: canvasTop ?? this.canvasTop,
      canvasBottom: canvasBottom ?? this.canvasBottom,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      raisedColor: raisedColor ?? this.raisedColor,
      inkColor: inkColor ?? this.inkColor,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      borderColor: borderColor ?? this.borderColor,
      accentColor: accentColor ?? this.accentColor,
      accentStrong: accentStrong ?? this.accentStrong,
      accentSoft: accentSoft ?? this.accentSoft,
      mutedColor: mutedColor ?? this.mutedColor,
      shadowColor: shadowColor ?? this.shadowColor,
      glassColor: glassColor ?? this.glassColor,
    );
  }

  @override
  VeloraThemeExtension lerp(
    covariant ThemeExtension<VeloraThemeExtension>? other,
    double t,
  ) {
    if (other is! VeloraThemeExtension) return this;
    return VeloraThemeExtension(
      brightness: t < 0.5 ? brightness : other.brightness,
      canvasTop: Color.lerp(canvasTop, other.canvasTop, t) ?? canvasTop,
      canvasBottom:
          Color.lerp(canvasBottom, other.canvasBottom, t) ?? canvasBottom,
      surfaceColor:
          Color.lerp(surfaceColor, other.surfaceColor, t) ?? surfaceColor,
      raisedColor: Color.lerp(raisedColor, other.raisedColor, t) ?? raisedColor,
      inkColor: Color.lerp(inkColor, other.inkColor, t) ?? inkColor,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      borderColor: Color.lerp(borderColor, other.borderColor, t) ?? borderColor,
      accentColor: Color.lerp(accentColor, other.accentColor, t) ?? accentColor,
      accentStrong:
          Color.lerp(accentStrong, other.accentStrong, t) ?? accentStrong,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      mutedColor: Color.lerp(mutedColor, other.mutedColor, t) ?? mutedColor,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t) ?? shadowColor,
      glassColor: Color.lerp(glassColor, other.glassColor, t) ?? glassColor,
    );
  }
}

extension VeloraThemeX on ThemeData {
  VeloraThemeExtension get velora {
    final ext = extension<VeloraThemeExtension>();
    if (ext != null) return ext;
    final isDark = brightness == Brightness.dark;
    return VeloraThemeExtension(
      brightness: brightness,
      canvasTop: isDark ? AppColors.darkCanvas : AppColors.iceTop,
      canvasBottom: isDark ? AppColors.darkCanvas : AppColors.iceBottom,
      surfaceColor: isDark ? AppColors.darkSurface : AppColors.white,
      raisedColor: isDark ? AppColors.darkRaised : AppColors.white,
      inkColor: AppColors.ink,
      textPrimary: isDark ? AppColors.textDark : AppColors.textLight,
      textSecondary: isDark
          ? AppColors.textSecondaryDark
          : AppColors.textSecondaryLight,
      borderColor: isDark ? AppColors.hairlineDark : AppColors.hairlineLight,
      accentColor: isDark ? AppColors.sky400 : AppColors.sky500,
      accentStrong: isDark ? AppColors.sky400 : AppColors.sky600,
      accentSoft: isDark ? const Color(0xFF10222E) : AppColors.sky100,
      mutedColor: isDark
          ? AppColors.textSecondaryDark
          : AppColors.textSecondaryLight,
      shadowColor: isDark ? Colors.black : AppColors.sky600,
      glassColor: isDark ? const Color(0xCC0E141A) : const Color(0xE6FFFFFF),
    );
  }
}
