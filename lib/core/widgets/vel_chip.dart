import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';

enum StatusTone { neutral, info, success, warning, danger }

/// A filter or selection pill.
class VelChip extends StatelessWidget {
  const VelChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final dark = velora.isDark;
    final background = selected
        ? (dark ? AppColors.sky400 : AppColors.ink)
        : velora.surfaceColor;
    final foreground = selected
        ? (dark ? AppColors.ink : AppColors.white)
        : velora.textPrimary;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap == null
            ? null
            : () {
                unawaited(HapticFeedback.selectionClick());
                onTap!();
              },
        child: AnimatedContainer(
          duration: VelMotion.duration(context, VelMotion.fast),
          curve: VelMotion.curve,
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? Colors.transparent : velora.borderColor,
            ),
            boxShadow: selected ? null : VelSoftShadow.card(context),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
              ),
              if (count != null) ...<Widget>[
                const SizedBox(width: 7),
                Text(
                  '$count',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foreground.withValues(alpha: 0.7),
                    letterSpacing: 0,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A dot + label status pill using semantic colours only.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.dense = false,
  });

  final String label;
  final StatusTone tone;
  final bool dense;

  static StatusTone toneFor(String status) {
    return switch (status.toUpperCase()) {
      'AVAILABLE' ||
      'CONFIRMED' ||
      'COMPLETED' ||
      'ACTIVE' => StatusTone.success,
      'PENDING' => StatusTone.warning,
      'CANCELLED' || 'UNAVAILABLE' || 'MAINTENANCE' => StatusTone.danger,
      _ => StatusTone.neutral,
    };
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final colour = switch (tone) {
      StatusTone.success => AppColors.success,
      StatusTone.warning => AppColors.warning,
      StatusTone.danger => AppColors.danger,
      StatusTone.info => dark ? AppColors.sky400 : AppColors.sky600,
      StatusTone.neutral =>
        dark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
    };

    return Container(
      height: dense ? 26 : 32,
      padding: EdgeInsets.symmetric(horizontal: dense ? 10 : 12),
      decoration: BoxDecoration(
        color: colour.withValues(alpha: dark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: dense ? 6 : 7,
            height: dense ? 6 : 7,
            decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
          ),
          SizedBox(width: dense ? 6 : 7),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colour,
              letterSpacing: 0.6,
              fontSize: dense ? 9.5 : 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small shadow helper so chips do not import the full elevation file.
class VelSoftShadow {
  const VelSoftShadow._();

  static List<BoxShadow> card(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return <BoxShadow>[
      BoxShadow(
        color: dark
            ? Colors.black.withValues(alpha: 0.4)
            : AppColors.sky600.withValues(alpha: 0.1),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ];
  }
}
