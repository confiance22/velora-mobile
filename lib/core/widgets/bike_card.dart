import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/app_shadows.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/bike_image.dart';
import 'package:velora_app/core/widgets/price_tag.dart';
import 'package:velora_app/core/widgets/vel_card.dart';
import 'package:velora_app/core/widgets/vel_chip.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';

/// The standard fleet card: a white surface with a real bike render.
class BikeCard extends StatelessWidget {
  const BikeCard({
    super.key,
    required this.bike,
    required this.onTap,
    this.heroTag,
    this.compact = false,
    this.index = 0,
    this.colourHex,
  });

  final Bike bike;
  final VoidCallback onTap;
  final String? heroTag;
  final bool compact;
  final int index;
  final String? colourHex;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final reduced = VelMotion.reduced(context);
    final imageHeight = compact ? 118.0 : 148.0;

    final card = VelPressable(
      onTap: onTap,
      radius: 28,
      child: Container(
        decoration: BoxDecoration(
          color: velora.surfaceColor,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: velora.borderColor),
          boxShadow: VelShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: Container(
                height: imageHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: velora.isDark
                        ? const <Color>[Color(0xFF101B24), Color(0xFF0B1218)]
                        : const <Color>[Color(0xFFEAF6FF), Color(0xFFD6ECFF)],
                  ),
                ),
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: BikeImage(
                        bike: bike,
                        colourHex: colourHex,
                        heroTag: heroTag,
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
                        glow: false,
                        shadow: false,
                      ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: _TypeTag(label: bike.bikeType.label),
                    ),
                    if (!bike.isAvailable)
                      const Positioned(
                        top: 10,
                        right: 10,
                        child: StatusPill(
                          label: 'RENTED',
                          tone: StatusTone.danger,
                          dense: true,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    height: 42,
                    child: Text(
                      bike.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(height: 1.25, fontSize: 15.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      PriceTag(amount: bike.pricePerHour, unit: '/h', size: 17),
                      const Spacer(),
                      Text(
                        '${bike.pricePerDay.toStringAsFixed(0)}\$ /day',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: velora.textSecondary,
                          letterSpacing: 0,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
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
    final delay = Duration(milliseconds: 40 * index);
    return card
        .animate()
        .fadeIn(duration: VelMotion.fast, delay: delay)
        .slideY(
          begin: 0.04,
          end: 0,
          duration: VelMotion.standard,
          delay: delay,
          curve: VelMotion.curve,
        );
  }
}

/// The large ink carousel card used on Home.
class BikeHeroCard extends StatelessWidget {
  const BikeHeroCard({
    super.key,
    required this.bike,
    required this.onTap,
    this.heroTag,
    this.colourHex,
  });

  final Bike bike;
  final VoidCallback onTap;
  final String? heroTag;
  final String? colourHex;

  @override
  Widget build(BuildContext context) {
    return VelPressable(
      onTap: onTap,
      radius: 32,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFF0B1116), Color(0xFF04070A)],
          ),
          boxShadow: VelShadows.ink,
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -60,
              right: -40,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      AppColors.sky400.withValues(alpha: 0.3),
                      AppColors.sky400.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      _TypeTag(label: bike.bikeType.label, onDark: true),
                      const Spacer(),
                      if (!bike.isAvailable)
                        const StatusPill(
                          label: 'RENTED',
                          tone: StatusTone.danger,
                          dense: true,
                        ),
                    ],
                  ),
                  Expanded(
                    child: BikeImage(
                      bike: bike,
                      colourHex: colourHex,
                      heroTag: heroTag,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              bike.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: AppColors.white,
                                    fontSize: 22,
                                    height: 1.15,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              bike.description == null
                                  ? '${bike.bikeType.label} series'
                                  : bike.bikeType.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.white.withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          PriceTag(
                            amount: bike.pricePerHour,
                            unit: '/h',
                            size: 22,
                            onDark: true,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'from ${bike.pricePerDay.toStringAsFixed(0)}\$ /day',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.white.withValues(
                                    alpha: 0.45,
                                  ),
                                  letterSpacing: 0,
                                  fontSize: 10,
                                ),
                          ),
                        ],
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
  }
}

class _TypeTag extends StatelessWidget {
  const _TypeTag({required this.label, this.onDark = false});

  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: onDark
            ? AppColors.white.withValues(alpha: 0.1)
            : velora.isDark
            ? AppColors.white.withValues(alpha: 0.08)
            : AppColors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: onDark
              ? AppColors.white.withValues(alpha: 0.14)
              : velora.borderColor,
        ),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: onDark ? AppColors.sky400 : velora.textSecondary,
          letterSpacing: 1.1,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
