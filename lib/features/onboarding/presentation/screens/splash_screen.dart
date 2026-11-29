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
    return const Scaffold(
      body: ColoredBox(
        color: AppColors.black,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _SplashMark(),
              SizedBox(height: 24),
              _SplashWordmark(),
              SizedBox(height: 10),
              _SplashRule(),
              SizedBox(height: 18),
              Text(
                'RIDE THE FUTURE',
                style: TextStyle(
                  color: AppColors.lightBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashMark extends StatelessWidget {
  const _SplashMark();

  @override
  Widget build(BuildContext context) {
    final reduced = MotionUtils.reduced(context);
    return Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.accent, width: 1.5),
          ),
          child: const Icon(
            Icons.pedal_bike_rounded,
            size: 58,
            color: AppColors.accent,
          ),
        )
        .animate()
        .scale(
          begin: const Offset(0.86, 0.86),
          end: const Offset(1, 1),
          duration: reduced ? Duration.zero : 620.ms,
          curve: Curves.easeOutBack,
        )
        .fadeIn(duration: reduced ? Duration.zero : 320.ms);
  }
}

class _SplashWordmark extends StatelessWidget {
  const _SplashWordmark();

  @override
  Widget build(BuildContext context) {
    final reduced = MotionUtils.reduced(context);
    return Text(
          'VELORA',
          style: Theme.of(context).textTheme.displaySmall
              ?.copyWith(letterSpacing: 8, color: AppColors.white),
        )
        .animate()
        .fadeIn(duration: reduced ? Duration.zero : 420.ms, delay: 180.ms)
        .slideY(
          begin: reduced ? 0 : 0.16,
          end: 0,
          duration: reduced ? Duration.zero : 420.ms,
          delay: 180.ms,
        );
  }
}

class _SplashRule extends StatelessWidget {
  const _SplashRule();

  @override
  Widget build(BuildContext context) {
    final reduced = MotionUtils.reduced(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(width: 72, height: 2, color: AppColors.accent),
        const SizedBox(width: 8),
        Container(
          width: 30,
          height: 2,
          color: AppColors.blue.withValues(alpha: 0.8),
        ),
      ],
    ).animate().scaleX(
      begin: 0,
      end: 1,
      duration: reduced ? Duration.zero : 620.ms,
      delay: 320.ms,
      alignment: Alignment.center,
    );
  }
}
