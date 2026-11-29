import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/core/storage/app_storage.dart';
import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/gradient_background.dart';
import 'package:velora_app/core/widgets/v_button.dart';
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
      title: 'Find your ride',
      body: 'Explore city, mountain and electric bikes with live availability and transparent pricing.',
      icon: Icons.pedal_bike_rounded,
      color: AppColors.accent,
    ),
    _Slide(
      title: 'Book in seconds',
      body: 'Pick your hours, see the final estimate, and confirm. The server always confirms the price.',
      icon: Icons.bolt_rounded,
      color: AppColors.blue,
    ),
    _Slide(
      title: 'Ride electric',
      body: 'Unlock premium bikes, manage every rental, and cancel before your ride starts.',
      icon: Icons.flash_on_rounded,
      color: AppColors.accentDeep,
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

  @override
  Widget build(BuildContext context) {
    final reduced = MotionUtils.reduced(context);
    return Scaffold(
      body: AppCanvas(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _finish,
                  child: const Text('Skip'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemCount: _slides.length,
                  itemBuilder: (context, index) =>
                      _OnboardingPage(slide: _slides[index], reduced: reduced),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: reduced
                          ? Duration.zero
                          : const Duration(milliseconds: 260),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? AppColors.accent
                            : Theme.of(context).colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: VButton(
                  label: _page == _slides.length - 1
                      ? 'Get started'
                      : 'Continue',
                  icon: _page == _slides.length - 1
                      ? Icons.arrow_forward
                      : null,
                  onPressed: () {
                    if (_page == _slides.length - 1) {
                      unawaited(_finish());
                      return;
                    }
                    unawaited(
                      _controller.nextPage(
                        duration: reduced
                            ? Duration.zero
                            : const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                      ),
                    );
                  },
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
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
  });

  final String title;
  final String body;
  final IconData icon;
  final Color color;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.slide, required this.reduced});

  final _Slide slide;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          RepaintBoundary(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: slide.color.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: slide.color.withValues(alpha: 0.42),
                      width: 1.5,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      const Positioned(
                        top: 18,
                        left: 18,
                        child: SizedBox(
                          width: 22,
                          height: 3,
                          child: ColoredBox(color: AppColors.accent),
                        ),
                      ),
                      Icon(slide.icon, size: 116, color: slide.color),
                    ],
                  ),
                ),
              )
              .animate(
                onPlay: reduced
                    ? null
                    : (controller) => controller.repeat(reverse: true),
              )
              .moveY(
                begin: 0,
                end: -12,
                duration: reduced ? Duration.zero : 1800.ms,
              ),
          const SizedBox(height: 38),
          Text(
                slide.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              )
              .animate()
              .fadeIn(duration: reduced ? Duration.zero : 400.ms)
              .slideY(begin: 0.16, end: 0),
          const SizedBox(height: 14),
          Text(
            slide.body,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ).animate().fadeIn(
            duration: reduced ? Duration.zero : 500.ms,
            delay: 120.ms,
          ),
        ],
      ),
    );
  }
}
