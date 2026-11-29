import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/widgets/glass_card.dart';
import 'package:velora_app/core/widgets/gradient_background.dart';
import 'package:velora_app/core/widgets/v_button.dart';

class AppErrorScreen extends StatelessWidget {
  const AppErrorScreen({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppCanvas(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SurfaceCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 54,
                      color: AppColors.warning,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Unexpected detour',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    VButton(
                      label: 'Try again',
                      onPressed: onRetry ?? () => context.go('/'),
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
