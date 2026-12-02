import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/app_shadows.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/widgets/vel_button.dart';

/// An empty or error surface with a soft sky illustration.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.tone = EmptyTone.neutral,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EmptyTone tone;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final accent = tone == EmptyTone.error
        ? AppColors.danger
        : velora.accentColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: velora.surfaceColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: velora.borderColor),
        boxShadow: VelShadows.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[
                  accent.withValues(alpha: 0.22),
                  accent.withValues(alpha: 0.04),
                ],
              ),
            ),
            child: Icon(icon, size: 30, color: accent),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: velora.textSecondary, height: 1.5),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 22),
            VelButton(
              label: actionLabel!,
              onPressed: onAction,
              expanded: false,
              height: 48,
              style: VelButtonStyle.secondary,
              icon: PhosphorIconsRegular.arrowClockwise,
            ),
          ],
        ],
      ),
    );
  }
}

enum EmptyTone { neutral, error }
