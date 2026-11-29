import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/color_utils.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/price_utils.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';

class BikeCard extends StatelessWidget {
  const BikeCard({
    super.key,
    required this.bike,
    required this.onTap,
    this.heroTag,
    this.compact = false,
    this.index = 0,
  });

  final Bike bike;
  final VoidCallback onTap;
  final String? heroTag;
  final bool compact;
  final int index;

  @override
  Widget build(BuildContext context) {
    final accent = ColorUtils.fromHex(bike.palette.firstOrNull);
    final reduced = MotionUtils.reduced(context);
    final card = Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Hero(
              tag: heroTag ?? 'bike-${bike.id}',
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                child: SizedBox(
                  height: compact ? 128 : 170,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              accent.withValues(alpha: 0.25),
                              AppColors.surfaceRaised,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                      if (bike.imageUrl != null && bike.imageUrl!.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: bike.imageUrl!,
                          fit: BoxFit.contain,
                          placeholder: (_, _) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          errorWidget: (_, _, _) => const Icon(
                            Icons.pedal_bike,
                            size: 64,
                            color: AppColors.lime,
                          ),
                        )
                      else
                        Icon(Icons.pedal_bike, size: 72, color: accent),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.midnight.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            bike.bikeType.label,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    bike.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Text(
                        '${PriceUtils.format(bike.pricePerHour)}/h',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.lime,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.arrow_upward,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                      Text(
                        '${PriceUtils.format(bike.pricePerDay)}/day',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (reduced) return card;
    return card
        .animate()
        .fadeIn(duration: 420.ms, delay: (55 * index).ms)
        .slideY(begin: 0.06, end: 0, duration: 420.ms, delay: (55 * index).ms);
  }
}

extension _FirstOrNull on List<String> {
  String? get firstOrNull => isEmpty ? null : first;
}
