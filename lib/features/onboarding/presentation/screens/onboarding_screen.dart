import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/core/storage/app_storage.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/gradient_background.dart';
import 'package:velora_app/core/widgets/vel_button.dart';
import 'package:velora_app/core/widgets/vel_card.dart';
import 'package:velora_app/core/widgets/vel_logo.dart';
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const List<_Slide> _slides = <_Slide>[
    _Slide(
      eyebrow: 'THE FLEET',
      title: 'Find your ride',
      body: 'Explore city, mountain and electric bikes with live availability and transparent pricing.',
      asset: 'assets/images/bikes/city_sky_front.webp',
      icon: PhosphorIconsRegular.bicycle,
    ),
    _Slide(
      eyebrow: 'CHECKOUT',
      title: 'Book in seconds',
      body: 'Pick your hours, see the final estimate, and confirm. The server always confirms the price.',
      asset: 'assets/images/bikes/mountain_glacier_side.webp',
      icon: PhosphorIconsRegular.checkCircle,
    ),
    _Slide(
      eyebrow: 'THE EXPERIENCE',
      title: 'Ride electric',
      body: 'Unlock premium bikes, manage every rental, and cancel before your ride starts.',
      asset: 'assets/images/bikes/electric_onyx_front.webp',
      icon: PhosphorIconsRegular.lightning,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(appStorageProvider).write(AppStorage.onboardingKey, 'true');
    if (!mounted) return;
    final user = ref.read(authControllerProvider).user;
    context.go(user != null ? '/home' : '/login');
  }

  void _next() {
    unawaited(HapticFeedback.selectionClick());
    if (_page == _slides.length - 1) {
      unawaited(_finish());
      return;
    }
    final reduced = VelMotion.reduced(context);
    unawaited(
      _controller.nextPage(
        duration: VelMotion.duration(context, VelMotion.standard),
        curve: reduced ? Curves.linear : VelMotion.curve,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduced = VelMotion.reduced(context);
    final velora = Theme.of(context).velora;

    return Scaffold(
      body: AppCanvas(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Row(
                  children: <Widget>[
                    const VelLogo(size: 14, spacing: 7),
                    const Spacer(),
                    TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        foregroundColor: velora.textSecondary,
                        minimumSize: const Size(56, 40),
                      ),
                      child: const Text('Skip'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemCount: _slides.length,
                  itemBuilder: (context, index) => _OnboardingPage(
                    slide: _slides[index],
                    reduced: reduced,
                    controller: _controller,
                    index: index,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: VelMotion.duration(context, VelMotion.fast),
                      curve: VelMotion.curve,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? velora.accentStrong
                            : velora.borderColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  0,
                  20,
                  12 + MediaQuery.paddingOf(context).bottom,
                ),
                child: VelButton(
                  label: _page == _slides.length - 1
                      ? 'Get started'
                      : 'Continue',
                  icon: _page == _slides.length - 1
                      ? PhosphorIconsRegular.check
                      : PhosphorIconsRegular.arrowRight,
                  onPressed: _next,
                  semanticLabel: _page == _slides.length - 1
                      ? 'Get started'
                      : 'Continue to the next introduction slide',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slide {
  const _Slide({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.asset,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final String body;
  final String asset;
  final IconData icon;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.slide,
    required this.reduced,
    required this.controller,
    required this.index,
  });

  final _Slide slide;
  final bool reduced;
  final PageController controller;
  final int index;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final artHeight = constraints.maxHeight < 500 ? 168.0 : 218.0;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AnimatedBuilder(
                    animation: controller,
                    builder: (context, child) {
                      var delta = 0.0;
                      if (controller.hasClients &&
                          controller.position.haveDimensions) {
                        delta = (controller.page ?? index.toDouble()) - index;
                      }
                      delta = delta.clamp(-1.0, 1.0);
                      final offset = reduced ? 0.0 : delta * 34;
                      final scale = reduced ? 1.0 : 1 - delta.abs() * 0.06;
                      return ClipRect(
                        child: Transform.translate(
                          offset: Offset(offset, 0),
                          child: Transform.scale(scale: scale, child: child),
                        ),
                      );
                    },
                    child: RepaintBoundary(
                      child: VelCard(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          height: artHeight,
                          child: Stack(
                            fit: StackFit.expand,
                            children: <Widget>[
                              Positioned.fill(
                                child: Image.asset(
                                  slide.asset,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              Positioned(
                                left: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: velora.accentSoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        slide.icon,
                                        size: 14,
                                        color: velora.accentStrong,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        slide.eyebrow,
                                        style: textTheme.labelSmall?.copyWith(
                                          color: velora.accentStrong,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(
                    duration: reduced ? Duration.zero : VelMotion.standard,
                  )
                  .slideY(
                    begin: reduced ? 0 : 0.05,
                    end: 0,
                    duration: reduced ? Duration.zero : VelMotion.standard,
                    curve: VelMotion.curve,
                  ),
              SizedBox(height: constraints.maxHeight < 500 ? 22 : 30),
              Text(
                slide.title,
                textAlign: TextAlign.center,
                style: textTheme.displaySmall?.copyWith(height: 1.08),
              ).animate().fadeIn(
                duration: reduced ? Duration.zero : VelMotion.standard,
                delay: reduced ? Duration.zero : 100.ms,
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Text(
                  slide.body,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: velora.textSecondary,
                    height: 1.45,
                  ),
                ),
              ).animate().fadeIn(
                duration: reduced ? Duration.zero : VelMotion.standard,
                delay: reduced ? Duration.zero : 160.ms,
              ),
            ],
          ),
        );
      },
    );
  }
}
