import 'package:flutter/material.dart';

import 'package:velora_app/core/widgets/vel_chip.dart';
import 'package:velora_app/features/booking/domain/models/booking.dart';

/// Booking status pill. Kept as a thin adapter over [StatusPill].
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final BookingStatus status;

  static StatusTone _tone(BookingStatus status) {
    return switch (status) {
      BookingStatus.pending => StatusTone.warning,
      BookingStatus.confirmed => StatusTone.info,
      BookingStatus.active => StatusTone.success,
      BookingStatus.completed => StatusTone.neutral,
      BookingStatus.cancelled => StatusTone.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    return StatusPill(
      label: status.label.toUpperCase(),
      tone: _tone(status),
      dense: true,
    );
  }
}
