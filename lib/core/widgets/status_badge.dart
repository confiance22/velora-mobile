import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/features/booking/domain/models/booking.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dotColor = switch (status) {
      BookingStatus.pending =>
        isDark ? AppColors.warningOnDark : AppColors.warning,
      BookingStatus.confirmed => isDark ? AppColors.blue : AppColors.blueDeep,
      BookingStatus.active =>
        isDark ? AppColors.accentOnDark : AppColors.accentDeep,
      BookingStatus.completed =>
        isDark ? AppColors.successOnDark : AppColors.success,
      BookingStatus.cancelled =>
        isDark ? AppColors.errorOnDark : AppColors.error,
    };
    final velora = Theme.of(context).velora;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: velora.canvasColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: velora.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(width: 7, height: 7, color: dotColor),
          const SizedBox(width: 7),
          Text(
            status.label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: velora.mutedColor,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
