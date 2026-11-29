import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/widgets/glass_card.dart';
import 'package:velora_app/core/widgets/gradient_background.dart';
import 'package:velora_app/core/widgets/v_button.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GlassCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.violet.withValues(alpha: 0.16),
                      ),
                      child: const Icon(
                        Icons.explore_off,
                        size: 46,
                        color: AppColors.violet,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Lost the trail?',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This route does not exist in VELORA.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                    if (path != null && path!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(
                        path!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.aqua),
                      ),
                    ],
                    const SizedBox(height: 24),
                    VButton(
                      label: 'Back to home',
                      icon: Icons.home_outlined,
                      onPressed: () => context.go('/home'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
