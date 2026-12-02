import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/core/storage/app_storage.dart';
import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/vel_logo.dart';
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  String _status = 'Restoring your session';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  void _setStatus(String value) {
    if (!mounted) return;
    setState(() => _status = value);
  }

  Future<void> _boot() async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
    await ref.read(themeModeProvider.notifier).load();
    _setStatus('Preparing your garage');
    await ref.read(authControllerProvider.notifier).initialize();
    if (!mounted) return;

    final seen = await ref
        .read(appStorageProvider)
        .read(AppStorage.onboardingKey);
    if (!mounted) return;
    if (seen != 'true') {
      _setStatus('Setting up your welcome');
      context.go('/onboarding');
      return;
    }
    final user = ref.read(authControllerProvider).user;
    _setStatus(user != null ? 'Opening your garage' : 'Ready when you are');
    context.go(user != null ? '/home' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    final reduced = VelMotion.reduced(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.ink,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[AppColors.ink, Color(0xFF0B1822)],
            ),
          ),
          child: SafeArea(
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.antiAlias,
              children: <Widget>[
                const Positioned(
                  top: -150,
                  right: -120,
                  child: _Glow(size: 380, alpha: 0.22),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 34,
                  child:
                      IgnorePointer(
                        child: Opacity(
                          opacity: 0.58,
                          child: Image.asset(
                            'assets/images/bike_turntable/hero.webp',
                            width: 320,
                            height: 200,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ).animate().slideY(
                        begin: reduced ? 0 : 0.08,
                        end: 0,
                        duration: reduced ? Duration.zero : VelMotion.slow,
                        curve: VelMotion.curve,
                      ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const VelMark(size: 92)
                          .animate()
                          .scale(
                            begin: const Offset(0.82, 0.82),
                            end: const Offset(1, 1),
                            duration: reduced
                                ? Duration.zero
                                : const Duration(milliseconds: 620),
                            curve: Curves.easeOutBack,
                          )
                          .fadeIn(
                            duration: reduced
                                ? Duration.zero
                                : VelMotion.standard,
                          ),
                      const SizedBox(height: 24),
                      const VelLogo(size: 26, showMark: false, onDark: true)
                          .animate()
                          .fadeIn(
                            duration: reduced
                                ? Duration.zero
                                : VelMotion.standard,
                            delay: reduced ? Duration.zero : 180.ms,
                          )
                          .slideY(
                            begin: reduced ? 0 : 0.2,
                            end: 0,
                            duration: reduced
                                ? Duration.zero
                                : VelMotion.standard,
                            delay: reduced ? Duration.zero : 180.ms,
                            curve: VelMotion.curve,
                          ),
                      const SizedBox(height: 14),
                      Container(
                        width: 96,
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: <Color>[AppColors.sky400, AppColors.sky600],
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ).animate().scaleX(
                        begin: 0,
                        end: 1,
                        alignment: Alignment.center,
                        duration: reduced ? Duration.zero : VelMotion.slow,
                        delay: reduced ? Duration.zero : 320.ms,
                        curve: VelMotion.curve,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'RIDE THE FUTURE',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.sky300,
                          letterSpacing: 3.2,
                        ),
                      ).animate().fadeIn(
                        duration: reduced ? Duration.zero : VelMotion.standard,
                        delay: reduced ? Duration.zero : 420.ms,
                      ),
                      const SizedBox(height: 30),
                      _SessionIndicator(label: _status, reduced: reduced)
                          .animate()
                          .fadeIn(
                            duration: reduced
                                ? Duration.zero
                                : VelMotion.standard,
                            delay: reduced ? Duration.zero : 560.ms,
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionIndicator extends StatelessWidget {
  const _SessionIndicator({required this.label, required this.reduced});

  final String label;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var index = 0; index < 3; index++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.sky300.withValues(alpha: 0.85),
                      ),
                    )
                    .animate(
                      onPlay: reduced
                          ? null
                          : (controller) => controller.repeat(reverse: true),
                    )
                    .fadeIn(
                      duration: reduced
                          ? Duration.zero
                          : const Duration(milliseconds: 620),
                      delay: reduced
                          ? Duration.zero
                          : Duration(milliseconds: 160 * index),
                    ),
              ),
          ],
        ),
        const SizedBox(height: 11),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.sky100.withValues(alpha: 0.55),
            fontSize: 10,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.sky500.withValues(alpha: alpha);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
