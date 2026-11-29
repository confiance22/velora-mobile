import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';

/// The VELORA authentication frame.
///
/// Structure is borrowed from the reference login experience: a solid header,
/// a deep overlap, and one continuous sheet that reaches the bottom edge.
/// The visual language is deliberately VELORA — hard edges, one green signal,
/// and no gradients, blobs, blur or glow.
class VeloraAuthLayout extends StatelessWidget {
  const VeloraAuthLayout({
    super.key,
    required this.header,
    required this.sheet,
    this.headerHeight = 290,
    this.overlap = 28,
  });

  final Widget header;
  final Widget sheet;
  final double headerHeight;
  final double overlap;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).velora.surfaceColor;
    final top = headerHeight - overlap;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final minSheetHeight = constraints.maxHeight - top;
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Stack(
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    height: headerHeight,
                    child: header,
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: top),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: minSheetHeight > 0 ? minSheetHeight : 0,
                      ),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(30),
                          ),
                        ),
                        child: Stack(
                          children: <Widget>[
                            const Positioned(
                              top: 0,
                              left: 24,
                              child: SizedBox(
                                width: 34,
                                height: 3,
                                child: ColoredBox(color: AppColors.green),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                34,
                                24,
                                34,
                              ),
                              child: sheet,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class VeloraAuthHeader extends StatelessWidget {
  const VeloraAuthHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.step,
    this.onBack,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String step;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                if (onBack != null) ...<Widget>[
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded, size: 19),
                    tooltip: 'Back',
                    style: IconButton.styleFrom(
                      fixedSize: const Size(38, 38),
                      foregroundColor: AppColors.lightBlue,
                      side: BorderSide(
                        color: AppColors.lightBlue.withValues(alpha: 0.28),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                const VeloraAuthBrandMark(),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.lightBlue.withValues(alpha: 0.26),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    step,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.lightBlue,
                      fontSize: 9,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              eyebrow.toUpperCase(),
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.greenMint,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 2,
              style: textTheme.displaySmall?.copyWith(
                color: AppColors.white,
                fontSize: 32,
                height: 1.03,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              maxLines: 2,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.lightBlue.withValues(alpha: 0.76),
                fontSize: 13.5,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Container(width: 32, height: 3, color: AppColors.green),
                const SizedBox(width: 6),
                Container(
                  width: 10,
                  height: 3,
                  color: AppColors.lightBlue.withValues(alpha: 0.34),
                ),
                const Spacer(),
                Text(
                  'RIDE READY',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.lightBlue.withValues(alpha: 0.55),
                    fontSize: 9,
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class VeloraAuthBrandMark extends StatelessWidget {
  const VeloraAuthBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.green,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(
            Icons.pedal_bike_rounded,
            size: 20,
            color: AppColors.black,
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'VELORA',
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.4,
              ),
            ),
            Text(
              'URBAN RIDE SYSTEM',
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.lightBlue.withValues(alpha: 0.62),
                fontSize: 8,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class VeloraAuthSectionLabel extends StatelessWidget {
  const VeloraAuthSectionLabel({super.key, required this.label, this.trailing});

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Container(width: 6, height: 6, color: AppColors.green),
        const SizedBox(width: 9),
        Text(
          label.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
        const Spacer(),
        if (trailing != null)
          Text(trailing!, style: textTheme.bodySmall?.copyWith(fontSize: 11)),
      ],
    );
  }
}

class VeloraAuthErrorBanner extends StatelessWidget {
  const VeloraAuthErrorBanner({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.errorOnDark : AppColors.error;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withValues(alpha: 0.32)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.error_outline, size: 17, color: color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message!,
                      style: textTheme.bodySmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class VeloraAuthAccountLink extends StatelessWidget {
  const VeloraAuthAccountLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  final String prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final actionColor = isDark ? AppColors.greenMint : AppColors.greenDeep;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(prompt, style: textTheme.bodySmall?.copyWith(fontSize: 13)),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: actionColor,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            action,
            style: textTheme.bodySmall?.copyWith(
              color: actionColor,
              fontWeight: FontWeight.w800,
              fontSize: 13,
              decoration: TextDecoration.underline,
              decorationThickness: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
