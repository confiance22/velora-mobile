import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'theme_extension.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData dark() => _build(Brightness.dark);
  static ThemeData light() => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark ? AppColors.midnight : const Color(0xFFF4F6FA);
    final surface = isDark ? AppColors.surface : Colors.white;
    final onSurface = isDark ? AppColors.textPrimary : const Color(0xFF10121A);
    final muted = isDark ? AppColors.textMuted : const Color(0xFF616577);

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.lime,
          brightness: brightness,
          primary: AppColors.lime,
          onPrimary: AppColors.midnight,
          secondary: AppColors.aqua,
          onSecondary: AppColors.midnight,
          error: AppColors.error,
          surface: surface,
          onSurface: onSurface,
        ).copyWith(
          surfaceContainerHighest: isDark
              ? AppColors.surfaceRaised
              : const Color(0xFFE9EDF5),
          outline: isDark ? const Color(0x33FFFFFF) : const Color(0x3310121A),
        );

    const headingFont = GoogleFonts.spaceGrotesk;
    const bodyFont = GoogleFonts.inter;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: TextTheme(
        displayLarge: headingFont(
          fontSize: 48,
          fontWeight: FontWeight.w700,
          letterSpacing: -2,
          color: onSurface,
        ),
        displayMedium: headingFont(
          fontSize: 38,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.6,
          color: onSurface,
        ),
        displaySmall: headingFont(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.2,
          color: onSurface,
        ),
        headlineMedium: headingFont(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          color: onSurface,
        ),
        headlineSmall: headingFont(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: onSurface,
        ),
        titleLarge: headingFont(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        titleMedium: headingFont(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        bodyLarge: bodyFont(fontSize: 16, height: 1.45, color: onSurface),
        bodyMedium: bodyFont(fontSize: 14, height: 1.45, color: onSurface),
        bodySmall: bodyFont(fontSize: 12, height: 1.4, color: muted),
        labelLarge: bodyFont(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: onSurface),
        titleTextStyle: headingFont(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0x14141FEE) : const Color(0xFFF8FAFD),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: bodyFont(fontSize: 14, color: muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: isDark ? const Color(0x33FFFFFF) : const Color(0x3310121A),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: isDark ? const Color(0x2AFFFFFF) : const Color(0x2210121A),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.lime, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.error, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lime,
          foregroundColor: AppColors.midnight,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: bodyFont(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.surfaceRaised : Colors.white,
        contentTextStyle: bodyFont(fontSize: 14, color: onSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark
            ? const Color(0x1AFFFFFF)
            : const Color(0xFFE9EDF5),
        selectedColor: AppColors.lime.withValues(alpha: 0.22),
        side: BorderSide(
          color: isDark ? const Color(0x22FFFFFF) : const Color(0x2210121A),
        ),
        labelStyle: bodyFont(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      extensions: <ThemeExtension<dynamic>>[
        VeloraThemeExtension(
          brandGradient: AppColors.brandGradient,
          sunsetGradient: AppColors.sunsetGradient,
          glassColor: isDark
              ? const Color(0x14141FCC)
              : const Color(0xCCFFFFFF),
          glassBorder: isDark
              ? const Color(0x33FFFFFF)
              : const Color(0x2210121A),
          glow: isDark
              ? AppColors.violet.withValues(alpha: 0.28)
              : AppColors.violet.withValues(alpha: 0.12),
          limeGlow: AppColors.lime.withValues(alpha: 0.28),
          heroGradient: LinearGradient(
            colors: isDark
                ? <Color>[AppColors.lime, AppColors.aqua, AppColors.violet]
                : <Color>[
                    AppColors.orange,
                    AppColors.magenta,
                    AppColors.violet,
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          cardRadius: 28,
          pillRadius: 999,
        ),
      ],
    );
  }
}
