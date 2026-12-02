import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/bike_art.dart';
import 'package:velora_app/core/widgets/vel_card.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';

/// A real bike render with a soft contact shadow and a faint sky glow.
///
/// Order of preference: an absolute backend `imageUrl`, then the bundled
/// render for this variant and colour, then the variant's lead render. It
/// never degrades to a flat glyph.
class BikeImage extends StatelessWidget {
  const BikeImage({
    super.key,
    required this.bike,
    this.colourHex,
    this.angle = 'hero',
    this.fit = BoxFit.contain,
    this.heroTag,
    this.glow = true,
    this.shadow = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.onTap,
  });

  final Bike bike;
  final String? colourHex;
  final String angle;
  final BoxFit fit;
  final String? heroTag;
  final bool glow;
  final bool shadow;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  String? get _remoteUrl {
    final value = bike.imageUrl?.trim();
    if (value == null || value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.isAbsolute) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final Widget raw = _remoteUrl != null
        ? CachedNetworkImage(
            imageUrl: _remoteUrl!,
            fit: fit,
            fadeInDuration: const Duration(milliseconds: 260),
            placeholder: (_, _) => const SizedBox.shrink(),
            errorWidget: (_, _, _) => _localImage(context),
          )
        : _localImage(context);

    final Widget image = HeroMode(
      enabled: heroTag != null,
      child: Hero(
        tag: heroTag ?? 'bike-${bike.id}-$angle',
        transitionOnUserGestures: true,
        child: raw,
      ),
    );

    final Widget content = Stack(
      alignment: Alignment.center,
      children: <Widget>[
        if (glow)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.72,
                    colors: <Color>[
                      AppColors.sky400.withValues(alpha: 0.22),
                      AppColors.sky400.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (shadow)
          Positioned(
            left: 0,
            right: 0,
            bottom: 6,
            child: IgnorePointer(
              child: Center(
                child: Container(
                  height: 18,
                  margin: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 18,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Padding(padding: padding, child: image),
      ],
    );

    if (onTap == null) return content;
    return VelPressable(onTap: onTap!, radius: 24, child: content);
  }

  Widget _localImage(BuildContext context) {
    return Image.asset(
      BikeArt.assetFor(bike, colourHex: colourHex, angle: angle),
      fit: fit,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, _, _) => Image.asset(
        BikeArt.assetFor(bike, angle: angle),
        fit: fit,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
