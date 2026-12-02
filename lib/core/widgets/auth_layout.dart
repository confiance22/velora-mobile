import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/turntable_hero.dart';
import 'package:velora_app/core/widgets/vel_logo.dart';

/// The VELORA authentication frame.
///
/// A black hero takes 45% of the viewport and a 32-radius sheet overlaps it.
/// The hero collapses when the keyboard opens so the form keeps its space.
class VeloraAuthLayout extends StatelessWidget {
  const VeloraAuthLayout({
    super.key,
    required this.header,
    required this.sheet,
  });

  final Widget header;
  final Widget sheet;

  static const double overlap = 32;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: velora.isDark
            ? AppColors.darkCanvas
            : AppColors.white,
        systemNavigationBarIconBrightness: velora.isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.ink,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final heroHeight =
                (constraints.maxHeight * (keyboardOpen ? 0.24 : 0.45))
                    .clamp(184.0, 420.0)
                    .toDouble();

            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: heroHeight,
                  child: AnimatedContainer(
                    duration: VelMotion.duration(context, VelMotion.standard),
                    curve: VelMotion.curve,
                    child: header,
                  ),
                ),
                Positioned(
                  top: heroHeight - overlap,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: velora.surfaceColor,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                      border: Border(
                        top: BorderSide(color: velora.borderColor),
                        left: BorderSide(color: velora.borderColor),
                        right: BorderSide(color: velora.borderColor),
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.ink.withValues(
                            alpha: velora.isDark ? 0.5 : 0.16,
                          ),
                          blurRadius: 34,
                          offset: const Offset(0, -8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => FocusScope.of(context).unfocus(),
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.fromLTRB(
                            20,
                            20 + overlap,
                            20,
                            26 + MediaQuery.paddingOf(context).bottom,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              const _SheetHandle(),
                              const SizedBox(height: 18),
                              sheet,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).velora.textSecondary.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

/// The black auth hero with the bundled turntable bike and VELORA mark.
class VeloraAuthHeader extends StatelessWidget {
  const VeloraAuthHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.step,
    this.onBack,
    this.showStep = true,
    this.animatedHero = true,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String step;
  final VoidCallback? onBack;
  final bool showStep;
  final bool animatedHero;

  @override
  Widget build(BuildContext context) {
    final reduced = VelMotion.reduced(context);
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.ink, Color(0xFF0B1822)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bikeWidth = constraints.maxWidth * 0.65;
          final imageSize = bikeWidth / 0.651;

          return Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.antiAlias,
            children: <Widget>[
              const Positioned(
                right: -110,
                top: -130,
                child: _HeroGlow(
                  size: 330,
                  color: AppColors.sky500,
                  alpha: 0.20,
                ),
              ),
              Positioned(
                right: -constraints.maxWidth * 0.075,
                bottom: VeloraAuthLayout.overlap - 2,
                width: bikeWidth,
                height: bikeWidth / 1.741,
                child: _HeroBikeArt(
                  reduced: reduced,
                  imageSize: imageSize,
                  animated: animatedHero,
                ),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          if (onBack != null) ...<Widget>[
                            _HeroBackButton(onPressed: onBack!),
                            const SizedBox(width: 10),
                          ],
                          const VelLogo(size: 16, showMark: true, onDark: true),
                          const Spacer(),
                          if (showStep)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.sky400.withValues(
                                    alpha: 0.28,
                                  ),
                                ),
                              ),
                              child: Text(
                                step,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.sky300,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 250),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              eyebrow.toUpperCase(),
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.sky400,
                                fontSize: 10.5,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              title,
                              maxLines: 2,
                              style: textTheme.displayMedium?.copyWith(
                                color: AppColors.white,
                                fontSize: 32,
                                height: 1.06,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              maxLines: 2,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.sky100.withValues(alpha: 0.76),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Crops the square turntable to the bike's measured alpha bounds so the
/// tyres sit on the sheet edge, and adds a soft contact shadow underneath.
class _HeroBikeArt extends StatelessWidget {
  const _HeroBikeArt({
    required this.reduced,
    required this.imageSize,
    required this.animated,
  });

  final bool reduced;
  final double imageSize;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    final Widget art = animated
        ? VeloraTurntableHero(
            reduced: reduced,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.fill,
          )
        : Image.asset(
            'assets/images/bike_turntable/hero.webp',
            width: imageSize,
            height: imageSize,
            fit: BoxFit.fill,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
          );

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.antiAlias,
      children: <Widget>[
        Positioned(
          left: 12,
          right: -8,
          bottom: 2,
          height: 14,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.55),
                  blurRadius: 18,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),
        ),
        Transform.translate(
          offset: Offset(-0.303 * imageSize, -0.287 * imageSize),
          child: art,
        ),
      ],
    );
  }
}

class _HeroGlow extends StatelessWidget {
  const _HeroGlow({
    required this.size,
    required this.color,
    required this.alpha,
  });

  final double size;
  final Color color;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    final tinted = color.withValues(alpha: alpha);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[tinted, tinted.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

class _HeroBackButton extends StatelessWidget {
  const _HeroBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.06),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.sky400.withValues(alpha: 0.24)),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onPressed,
            tooltip: 'Back',
            icon: const Icon(
              PhosphorIconsRegular.caretLeft,
              size: 18,
              color: AppColors.sky300,
            ),
          ),
        ),
      ),
    );
  }
}

/// Small overline used inside the auth sheet.
class VeloraAuthSectionLabel extends StatelessWidget {
  const VeloraAuthSectionLabel({super.key, required this.label, this.trailing});

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: velora.accentStrong,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            label.toUpperCase(),
            style: textTheme.labelSmall?.copyWith(color: velora.textSecondary),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: textTheme.labelSmall?.copyWith(
              color: velora.textSecondary.withValues(alpha: 0.7),
              fontSize: 9,
            ),
          ),
      ],
    );
  }
}

/// Inline auth error. A fresh message shakes once, then settles.
class VeloraAuthErrorBanner extends StatefulWidget {
  const VeloraAuthErrorBanner({super.key, required this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  @override
  State<VeloraAuthErrorBanner> createState() => _VeloraAuthErrorBannerState();
}

class _VeloraAuthErrorBannerState extends State<VeloraAuthErrorBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: VelMotion.slow,
  );

  @override
  void initState() {
    super.initState();
    if (widget.message != null) _shake.forward();
  }

  @override
  void didUpdateWidget(covariant VeloraAuthErrorBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.message != null && widget.message != oldWidget.message) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final velora = Theme.of(context).velora;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedSize(
      duration: VelMotion.duration(context, VelMotion.fast),
      curve: VelMotion.curve,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : AnimatedBuilder(
              animation: _shake,
              builder: (context, child) {
                final decay = 1 - _shake.value;
                final offset = math.sin(_shake.value * math.pi * 6) * 8 * decay;
                return Transform.translate(
                  offset: Offset(offset, 0),
                  child: child,
                );
              },
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.26),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        PhosphorIconsRegular.warningCircle,
                        size: 18,
                        color: AppColors.danger,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        message,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.danger,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ),
                    if (widget.onRetry != null) ...<Widget>[
                      const SizedBox(width: 4),
                      TextButton(
                        onPressed: widget.onRetry,
                        style: TextButton.styleFrom(
                          foregroundColor: velora.accentStrong,
                          minimumSize: const Size(44, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

/// Sign-in / sign-up switch at the bottom of the sheet.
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
    final velora = Theme.of(context).velora;
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 0,
      children: <Widget>[
        Text(
          prompt,
          style: textTheme.bodyMedium?.copyWith(color: velora.textSecondary),
        ),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: velora.accentStrong,
            minimumSize: const Size(48, 40),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          child: Text(
            action,
            style: textTheme.labelLarge?.copyWith(color: velora.accentStrong),
          ),
        ),
      ],
    );
  }
}

/// Retained for source compatibility with older auth call sites.
class VeloraAuthBrandMark extends StatelessWidget {
  const VeloraAuthBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return const VelLogo(size: 18, onDark: true);
  }
}
