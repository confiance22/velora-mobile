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
    final canvas = isDark ? AppColors.black : AppColors.lightBlue;
    final surface = isDark ? const Color(0xFF10181D) : AppColors.white;
    final onSurface = isDark ? AppColors.white : AppColors.black;
    final muted = isDark ? AppColors.mutedOnDark : AppColors.muted;
    final border = isDark ? const Color(0x2FE3F4FF) : const Color(0x26080B0D);

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.black,
          brightness: brightness,
          primary: isDark ? AppColors.accentOnDark : AppColors.black,
          onPrimary: isDark ? AppColors.black : AppColors.white,
          secondary: isDark ? AppColors.lightBlue : AppColors.accentDeep,
          onSecondary: isDark ? AppColors.black : AppColors.white,
          error: isDark ? AppColors.errorOnDark : AppColors.error,
          surface: surface,
          onSurface: onSurface,
          surfaceTint: Colors.transparent,
        ).copyWith(
          primaryContainer: isDark
              ? const Color(0xFF162128)
              : AppColors.lightBlue,
          onPrimaryContainer: isDark ? AppColors.accentOnDark : AppColors.black,
          secondaryContainer: AppColors.lightBlue,
          onSecondaryContainer: AppColors.black,
          tertiary: isDark ? AppColors.accentOnDark : AppColors.accentDeep,
          onTertiary: isDark ? AppColors.black : AppColors.white,
          surfaceContainerHighest: isDark ? const Color(0xFF162128) : surface,
          onSurfaceVariant: muted,
          outline: border,
          outlineVariant: isDark
              ? const Color(0x1FE3F4FF)
              : const Color(0x14080B0D),
          inverseSurface: isDark ? AppColors.white : AppColors.black,
          onInverseSurface: isDark ? AppColors.black : AppColors.white,
          inversePrimary: isDark ? AppColors.black : AppColors.accentOnDark,
          shadow: AppColors.black,
          scrim: AppColors.black,
        );

    const headingFont = GoogleFonts.spaceGrotesk;
    const bodyFont = GoogleFonts.inter;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: canvas,
      canvasColor: canvas,
      textTheme: TextTheme(
        displayLarge: headingFont(
          fontSize: 46,
          fontWeight: FontWeight.w700,
          letterSpacing: -2.4,
          height: 1.02,
          color: onSurface,
        ),
        displayMedium: headingFont(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.8,
          height: 1.04,
          color: onSurface,
        ),
        displaySmall: headingFont(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.2,
          height: 1.08,
          color: onSurface,
        ),
        headlineMedium: headingFont(
          fontSize: 23,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          color: onSurface,
        ),
        headlineSmall: headingFont(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: onSurface,
        ),
        titleLarge: headingFont(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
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
        labelSmall: bodyFont(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.6,
          color: isDark ? AppColors.accentOnDark : AppColors.accentDeep,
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
          letterSpacing: -0.2,
          color: onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF10181D) : AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        labelStyle: bodyFont(fontSize: 13, color: muted),
        hintStyle: bodyFont(fontSize: 14, color: muted),
        prefixIconColor: isDark ? AppColors.blue : AppColors.blueDeep,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.errorOnDark : AppColors.error,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.errorOnDark : AppColors.error,
            width: 2,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? AppColors.accentOnDark : AppColors.black,
          foregroundColor: isDark ? AppColors.black : AppColors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: bodyFont(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AppColors.accentOnDark : AppColors.black,
          foregroundColor: isDark ? AppColors.black : AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: bodyFont(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.black,
        contentTextStyle: bodyFont(fontSize: 13, color: AppColors.lightBlue),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? const Color(0xFF10181D) : AppColors.white,
        selectedColor: isDark ? AppColors.accentDeep : AppColors.accentSoft,
        checkmarkColor: isDark ? AppColors.white : AppColors.accentDeep,
        side: BorderSide(color: border),
        labelStyle: bodyFont(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        secondaryLabelStyle: bodyFont(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.white : AppColors.accentDeep,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (isDark ? AppColors.accentOnDark : AppColors.black)
              : (isDark ? AppColors.mutedOnDark : AppColors.white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (isDark
                    ? AppColors.accentOnDark.withValues(alpha: 0.42)
                    : AppColors.blue)
              : (isDark ? const Color(0xFF26343C) : AppColors.lightBlue),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, space: 1, thickness: 1),
      extensions: <ThemeExtension<dynamic>>[
        VeloraThemeExtension(
          canvasColor: canvas,
          surfaceColor: surface,
          borderColor: border,
          accentSoft: isDark ? AppColors.accentDeep : AppColors.accentSoft,
          mutedColor: muted,
          cardRadius: 20,
          pillRadius: 999,
        ),
      ],
    );
  }
}
