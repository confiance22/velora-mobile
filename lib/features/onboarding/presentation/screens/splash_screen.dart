import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/core/storage/app_storage.dart';
import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
    await ref.read(themeModeProvider.notifier).load();
    await ref.read(authControllerProvider.notifier).initialize();
    if (!mounted) return;

    final seen = await ref
        .read(appStorageProvider)
        .read(AppStorage.onboardingKey);
    if (!mounted) return;
    if (seen != 'true') {
      context.go('/onboarding');
      return;
    }
    final user = ref.read(authControllerProvider).user;
    context.go(user != null ? '/home' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MotionUtils.reduced(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              AppColors.midnight,
              Color(0xFF111124),
              AppColors.midnight,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Container(
                    width: 128,
                    height: 128,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: <Color>[
                          AppColors.lime.withValues(alpha: 0.28),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ).animate().scale(
                    begin: const Offset(0.4, 0.4),
                    end: const Offset(1, 1),
                    duration: reduced ? Duration.zero : 700.ms,
                    curve: Curves.easeOutBack,
                  ),
                  const Icon(
                        Icons.pedal_bike_rounded,
                        size: 72,
                        color: AppColors.lime,
                      )
                      .animate(
                        onPlay: reduced
                            ? null
                            : (controller) => controller.repeat(reverse: true),
                      )
                      .rotate(
                        begin: -0.08,
                        end: 0.08,
                        duration: reduced ? Duration.zero : 1200.ms,
                      ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                    'VELORA',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      letterSpacing: 8,
                      color: AppColors.textPrimary,
                    ),
                  )
                  .animate()
                  .fadeIn(
                    duration: reduced ? Duration.zero : 500.ms,
                    delay: 250.ms,
                  )
                  .slideY(begin: 0.18, end: 0),
              const SizedBox(height: 8),
              Container(
                width: 180,
                height: 2,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      Colors.transparent,
                      AppColors.lime,
                      AppColors.aqua,
                      Colors.transparent,
                    ],
                  ),
                ),
              ).animate().scaleX(
                begin: 0,
                end: 1,
                duration: reduced ? Duration.zero : 800.ms,
                delay: 450.ms,
                alignment: Alignment.center,
              ),
              const SizedBox(height: 18),
              Text(
                'Ride the future',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(letterSpacing: 3, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
