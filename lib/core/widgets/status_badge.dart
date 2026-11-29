import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/features/booking/domain/models/booking.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = switch (status) {
      BookingStatus.pending => (AppColors.warning, Icons.schedule),
      BookingStatus.confirmed => (AppColors.aqua, Icons.check_circle_outline),
      BookingStatus.active => (AppColors.lime, Icons.flash_on),
      BookingStatus.completed => (AppColors.success, Icons.task_alt),
      BookingStatus.cancelled => (AppColors.error, Icons.cancel_outlined),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.$1.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.$1.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(colors.$2, size: 13, color: colors.$1),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.$1, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
