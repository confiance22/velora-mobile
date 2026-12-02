import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'theme_extension.dart';

class AppTheme {
  const AppTheme._();

  static const String displayFamily = 'SpaceGrotesk';
  static const String bodyFamily = 'Inter';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static SystemUiOverlayStyle overlay(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: isDark ? AppColors.darkCanvas : AppColors.white,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.textDark : AppColors.textLight;
    final textSecondary = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final surface = isDark ? AppColors.darkSurface : AppColors.white;
    final raised = isDark ? AppColors.darkRaised : AppColors.white;
    final border = isDark ? AppColors.hairlineDark : AppColors.hairlineLight;
    final accent = isDark ? AppColors.sky400 : AppColors.sky500;
    final accentStrong = isDark ? AppColors.sky400 : AppColors.sky600;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: isDark ? AppColors.ink : AppColors.white,
      primaryContainer: isDark ? const Color(0xFF10222E) : AppColors.sky100,
      onPrimaryContainer: isDark ? AppColors.sky400 : AppColors.ink,
      secondary: accentStrong,
      onSecondary: isDark ? AppColors.ink : AppColors.white,
      secondaryContainer: isDark ? const Color(0xFF122430) : AppColors.sky100,
      onSecondaryContainer: isDark ? AppColors.textDark : AppColors.ink,
      tertiary: AppColors.sky400,
      onTertiary: AppColors.ink,
      error: AppColors.danger,
      onError: AppColors.white,
      errorContainer: isDark
          ? const Color(0xFF2A1110)
          : const Color(0xFFFFEDEB),
      onErrorContainer: isDark ? const Color(0xFFFFB4AB) : AppColors.danger,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      surfaceContainerHighest: isDark ? AppColors.darkRaised : AppColors.iceTop,
      surfaceContainerHigh: isDark ? AppColors.darkSurface : AppColors.white,
      surfaceContainer: surface,
      outline: border,
      outlineVariant: border,
      inverseSurface: isDark ? AppColors.white : AppColors.ink,
      onInverseSurface: isDark ? AppColors.ink : AppColors.white,
      inversePrimary: isDark ? AppColors.ink : AppColors.sky400,
      shadow: AppColors.ink,
      scrim: const Color(0xB305080B),
      surfaceTint: Colors.transparent,
    );

    TextStyle display(
      double size,
      FontWeight weight, {
      double tracking = -0.8,
      double height = 1.06,
      Color? color,
    }) {
      return TextStyle(
        fontFamily: displayFamily,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: tracking,
        height: height,
        color: color ?? textPrimary,
      );
    }

    TextStyle body(
      double size, {
      FontWeight weight = FontWeight.w400,
      double height = 1.5,
      double tracking = 0,
      Color? color,
    }) {
      return TextStyle(
        fontFamily: bodyFamily,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: tracking,
        height: height,
        color: color ?? textPrimary,
      );
    }

    final textTheme = TextTheme(
      displayLarge: display(40, FontWeight.w700, tracking: -1.6),
      displayMedium: display(32, FontWeight.w700, tracking: -1.1),
      displaySmall: display(28, FontWeight.w700, tracking: -0.9),
      headlineLarge: display(26, FontWeight.w600, tracking: -0.7),
      headlineMedium: display(24, FontWeight.w600, tracking: -0.5),
      headlineSmall: display(20, FontWeight.w600, tracking: -0.2, height: 1.15),
      titleLarge: display(18, FontWeight.w600, tracking: -0.2, height: 1.2),
      titleMedium: display(16, FontWeight.w600, tracking: -0.1, height: 1.25),
      titleSmall: display(14, FontWeight.w600, height: 1.3),
      bodyLarge: body(16),
      bodyMedium: body(13, height: 1.45),
      bodySmall: body(11, weight: FontWeight.w600, tracking: 1.6, height: 1.3),
      labelLarge: body(15, weight: FontWeight.w600, height: 1.1),
      labelMedium: body(13, weight: FontWeight.w600, height: 1.1),
      labelSmall: body(11, weight: FontWeight.w600, tracking: 1.4, height: 1.2),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? AppColors.darkCanvas : AppColors.iceTop,
      canvasColor: isDark ? AppColors.darkCanvas : AppColors.iceTop,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: overlay(brightness),
        iconTheme: IconThemeData(color: textPrimary, size: 22),
        titleTextStyle: display(18, FontWeight.w600, tracking: -0.2),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkRaised : AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        hintStyle: body(15, color: textSecondary),
        labelStyle: body(14, color: textSecondary),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: accent, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
        errorStyle: body(12, color: AppColors.danger),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? AppColors.sky400 : AppColors.ink,
          foregroundColor: isDark ? AppColors.ink : AppColors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: body(15, weight: FontWeight.w600),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AppColors.sky400 : AppColors.ink,
          foregroundColor: isDark ? AppColors.ink : AppColors.white,
          elevation: 0,
          minimumSize: const Size(48, 52),
          shape: const StadiumBorder(),
          textStyle: body(15, weight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentStrong,
          minimumSize: const Size(48, 48),
          textStyle: body(14, weight: FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textPrimary,
          minimumSize: const Size(48, 48),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? AppColors.darkRaised : AppColors.white,
        selectedColor: isDark ? AppColors.sky400 : AppColors.ink,
        disabledColor: raised,
        checkmarkColor: isDark ? AppColors.ink : AppColors.white,
        side: BorderSide(color: border),
        labelStyle: body(13, weight: FontWeight.w600, color: textPrimary),
        secondaryLabelStyle: body(
          13,
          weight: FontWeight.w600,
          color: isDark ? AppColors.ink : AppColors.white,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        shape: const StadiumBorder(),
        showCheckmark: false,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: display(20, FontWeight.w600),
        contentTextStyle: body(15, color: textSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.darkRaised : AppColors.ink,
        contentTextStyle: body(
          14,
          color: isDark ? AppColors.textDark : AppColors.white,
        ),
        actionTextColor: AppColors.sky400,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? AppColors.ink : AppColors.white;
          }
          return isDark ? AppColors.textSecondaryDark : AppColors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? AppColors.sky400 : AppColors.ink;
          }
          return isDark ? AppColors.darkRaised : AppColors.iceBottom;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : border,
        ),
      ),
      dividerTheme: DividerThemeData(color: border, space: 1, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: isDark ? AppColors.darkRaised : AppColors.sky100,
        circularTrackColor: isDark ? AppColors.darkRaised : AppColors.sky100,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkRaised : AppColors.ink,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: body(
          12,
          color: isDark ? AppColors.textDark : AppColors.white,
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[
        VeloraThemeExtension(
          brightness: brightness,
          canvasTop: isDark ? AppColors.darkCanvas : AppColors.iceTop,
          canvasBottom: isDark ? AppColors.darkCanvas : AppColors.iceBottom,
          surfaceColor: surface,
          raisedColor: raised,
          inkColor: AppColors.ink,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          borderColor: border,
          accentColor: accent,
          accentStrong: accentStrong,
          accentSoft: isDark ? const Color(0xFF10222E) : AppColors.sky100,
          mutedColor: textSecondary,
          shadowColor: isDark ? Colors.black : AppColors.sky600,
          glassColor: isDark
              ? const Color(0xCC0E141A)
              : const Color(0xE6FFFFFF),
        ),
      ],
    );
  }
}
