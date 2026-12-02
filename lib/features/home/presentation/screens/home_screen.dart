import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/app_shadows.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/bike_art.dart';
import 'package:velora_app/core/utils/date_utils.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/app_shell.dart';
import 'package:velora_app/core/widgets/bike_card.dart';
import 'package:velora_app/core/widgets/error_state.dart';
import 'package:velora_app/core/widgets/floating_nav_bar.dart';
import 'package:velora_app/core/widgets/section_header.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/core/widgets/status_badge.dart';
import 'package:velora_app/core/widgets/vel_button.dart';
import 'package:velora_app/core/widgets/vel_card.dart';
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:velora_app/features/booking/domain/models/booking.dart';
import 'package:velora_app/features/booking/presentation/providers/booking_providers.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';
import 'package:velora_app/features/fleet/domain/models/bike_filters.dart';
import 'package:velora_app/features/fleet/domain/models/bike_type.dart';
import 'package:velora_app/features/fleet/presentation/providers/fleet_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _navigate(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/fleet');
      case 2:
        context.go('/rentals');
      case 3:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final bikes = ref.watch(bikesProvider(const BikeFilters(size: 8)));
    final bookings = ref.watch(myBookingsProvider);
    final velora = Theme.of(context).velora;
    final firstName = user?.fullName.trim().split(' ').first;
    final greeting = firstName == null || firstName.isEmpty
        ? 'Welcome back'
        : '$firstName,';
    final featured = bikes.asData?.value.content ?? const <Bike>[];
    final heroAsset = featured.isEmpty
        ? 'assets/images/bikes/electric_sky_front.webp'
        : BikeArt.assetFor(featured.first);
    final fromPrice = featured.isEmpty
        ? null
        : featured
              .map((bike) => bike.pricePerHour)
              .reduce((a, b) => a < b ? a : b);

    void explore(BikeType? type) {
      ref.read(bikeFiltersProvider.notifier).state = BikeFilters(type: type);
      context.go('/fleet');
    }

    return AppShell(
      navIndex: 0,
      onNavTap: (index) => _navigate(index, context),
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(bikesProvider);
            ref.invalidate(myBookingsProvider);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Overline(_greeting()),
                            const SizedBox(height: 8),
                            Text(
                              greeting,
                              style: Theme.of(context).textTheme.displayLarge
                                  ?.copyWith(height: 1.05),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ready to ride?',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(color: velora.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      VelGlassIconButton(
                        icon: PhosphorIconsRegular.bell,
                        tooltip: 'Your rentals',
                        onPressed: () => context.go('/rentals'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: _HomeHero(
                    asset: heroAsset,
                    onExplore: () => explore(null),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: bookings.when(
                  data: (list) {
                    final active = list.where((booking) {
                      final status = booking.bookingStatus;
                      return status == BookingStatus.active ||
                          status == BookingStatus.confirmed ||
                          status == BookingStatus.pending;
                    }).toList();
                    if (active.isEmpty) return const SizedBox.shrink();
                    active.sort((a, b) => a.startTime.compareTo(b.startTime));
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
                      child: ActiveRentalCard(booking: active.first),
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.fromLTRB(20, 26, 20, 0),
                    child: ShimmerBox(width: double.infinity, height: 104),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: _StatsStrip(fromPrice: fromPrice),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
                  child: SectionHeader(
                    title: 'Featured rides',
                    subtitle: 'Handpicked for your next adventure',
                    action: 'See all',
                    onAction: () => context.go('/fleet'),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 326,
                  child: bikes.when(
                    data: (page) {
                      if (page.content.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return PageView.builder(
                        controller: PageController(viewportFraction: 0.88),
                        padEnds: false,
                        itemCount: page.content.length,
                        itemBuilder: (context, index) {
                          final bike = page.content[index];
                          return Padding(
                            padding: EdgeInsets.only(
                              left: index == 0 ? 20 : 8,
                              right: index == page.content.length - 1 ? 20 : 8,
                            ),
                            child: BikeHeroCard(
                              bike: bike,
                              onTap: () => context.go('/bike/${bike.id}'),
                            ),
                          );
                        },
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: ShimmerBox(
                        width: double.infinity,
                        height: 286,
                        radius: 32,
                      ),
                    ),
                    error: (error, _) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ErrorState(
                        message: error.toString(),
                        onRetry: () => ref.invalidate(bikesProvider),
                      ),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 30)),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: SectionHeader(
                    title: 'Browse by type',
                    subtitle: 'Three silhouettes, one ride philosophy',
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (final type in BikeType.values)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: type == BikeType.values.last ? 0 : 10,
                            ),
                            child: _CategoryTile(
                              type: type,
                              asset:
                                  'assets/images/bikes/${type.name}_sky_front.webp',
                              onTap: () => explore(type),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: SectionHeader(
                    title: 'Rent in 3 steps',
                    subtitle: 'From browse to unlocked, without paperwork',
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: _RentTimeline(),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(height: FloatingNavBar.clearance(context) + 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'GOOD MORNING';
    if (hour < 18) return 'GOOD AFTERNOON';
    return 'GOOD EVENING';
  }
}

/// The ink statement card that opens Home.
class _HomeHero extends StatelessWidget {
  const _HomeHero({required this.asset, required this.onExplore});

  final String asset;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF0C1218), Color(0xFF04070A)],
        ),
        boxShadow: VelShadows.ink,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      AppColors.sky400.withValues(alpha: 0.34),
                      AppColors.sky400.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 2,
              right: -18,
              width: 176,
              height: 128,
              child: IgnorePointer(
                child: Image.asset(
                  asset,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerRight,
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      stops: const <double>[0, 0.5, 1],
                      colors: <Color>[
                        AppColors.ink,
                        AppColors.ink.withValues(alpha: 0.72),
                        AppColors.ink.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.sky400,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'THE CITY SERIES',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.62),
                          letterSpacing: 1.8,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 250),
                    child: Text(
                      'Ride the future of the city',
                      style: theme.textTheme.displayMedium?.copyWith(
                        color: AppColors.white,
                        fontSize: 30,
                        height: 1.03,
                        letterSpacing: -1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 232),
                    child: Text(
                      'Electric, mountain and city bikes, booked in minutes.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.62),
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _HeroCta(label: 'Explore the fleet', onTap: onExplore),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCta extends StatelessWidget {
  const _HeroCta({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.ink,
                  letterSpacing: -0.1,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                PhosphorIconsRegular.arrowRight,
                size: 16,
                color: AppColors.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Three fixed facts: silhouettes, finishes and the entry hourly rate.
class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.fromPrice});

  final double? fromPrice;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return VelCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: IntrinsicHeight(
        child: Row(
          children: <Widget>[
            const Expanded(child: _Stat(value: '3', label: 'SILHOUETTES')),
            _StatDivider(color: velora.borderColor),
            const Expanded(child: _Stat(value: '3', label: 'FINISHES')),
            _StatDivider(color: velora.borderColor),
            Expanded(
              child: _Stat(
                value: fromPrice == null
                    ? '—'
                    : '\$${fromPrice!.toStringAsFixed(0)}',
                label: 'FROM / HOUR',
                accent: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.accent = false});

  final String value;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            color: accent ? velora.accentStrong : velora.textPrimary,
            fontSize: 24,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: velora.textSecondary,
            fontSize: 8.5,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: color,
    );
  }
}

/// An image-led category tile, replacing the old chip row.
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.type,
    required this.asset,
    required this.onTap,
  });

  final BikeType type;
  final String asset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return SizedBox(
      height: 152,
      child: VelPressable(
        onTap: onTap,
        radius: 24,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: velora.borderColor),
            boxShadow: VelShadows.card,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: velora.isDark
                  ? <Color>[velora.raisedColor, velora.surfaceColor]
                  : <Color>[AppColors.white, velora.accentSoft],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: Stack(
              children: <Widget>[
                Positioned(
                  left: -10,
                  right: -10,
                  bottom: -8,
                  height: 106,
                  child: Image.asset(asset, fit: BoxFit.contain),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 11, 10, 10),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          type.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: velora.isDark
                              ? AppColors.white.withValues(alpha: 0.08)
                              : AppColors.ink,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          PhosphorIconsRegular.arrowRight,
                          size: 12,
                          color: velora.isDark ? AppColors.sky400 : AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A single connected timeline that draws itself once on first paint.
class _RentTimeline extends StatefulWidget {
  const _RentTimeline();

  @override
  State<_RentTimeline> createState() => _RentTimelineState();
}

class _RentTimelineState extends State<_RentTimeline>
    with SingleTickerProviderStateMixin {
  static const List<(String, String, IconData)> _steps =
      <(String, String, IconData)>[
        (
          'Choose your ride',
          'City, mountain or electric — pick the silhouette that fits the day.',
          PhosphorIconsRegular.bicycle,
        ),
        (
          'Schedule it',
          'Pick a start and end time. Hourly pricing is capped by the day rate.',
          PhosphorIconsRegular.calendarBlank,
        ),
        (
          'Unlock and go',
          'Your ride is waiting at the station. Tap to start the timer.',
          PhosphorIconsRegular.lightning,
        ),
      ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (VelMotion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final velora = theme.velora;

    return VelCard(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 6),
      child: Column(
        children: <Widget>[
          for (var index = 0; index < _steps.length; index++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(
                    width: 42,
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _steps.length - 1
                                ? AppColors.ink
                                : velora.accentSoft,
                            border: Border.all(
                              color: index == _steps.length - 1
                                  ? AppColors.ink
                                  : velora.borderColor,
                            ),
                          ),
                          child: Text(
                            '0${index + 1}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: index == _steps.length - 1
                                  ? AppColors.white
                                  : velora.accentStrong,
                              letterSpacing: 0.4,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        if (index != _steps.length - 1)
                          Expanded(
                            child: AnimatedBuilder(
                              animation: _controller,
                              builder: (context, child) {
                                final start = index * 0.22;
                                final progress =
                                    ((_controller.value - start) / 0.34).clamp(
                                      0.0,
                                      1.0,
                                    );
                                return ClipRect(
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    heightFactor: progress,
                                    child: child,
                                  ),
                                );
                              },
                              child: Container(
                                width: 2,
                                color: velora.accentSoft,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: 4,
                        bottom: index == _steps.length - 1 ? 18 : 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  _steps[index].$1,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                _steps[index].$3,
                                size: 15,
                                color: velora.accentStrong,
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _steps[index].$2,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: velora.textSecondary,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ActiveRentalCard extends StatefulWidget {
  const ActiveRentalCard({super.key, required this.booking});

  final Booking booking;

  @override
  State<ActiveRentalCard> createState() => _ActiveRentalCardState();
}

class _ActiveRentalCardState extends State<ActiveRentalCard> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final now = DateTime.now();
    final target = widget.booking.bookingStatus == BookingStatus.active
        ? widget.booking.endTime
        : widget.booking.startTime;
    if (!mounted) return;
    setState(() => _remaining = target.difference(now));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final velora = Theme.of(context).velora;
    final active = booking.bookingStatus == BookingStatus.active;
    final totalSeconds = _remaining.isNegative ? 0 : _remaining.inSeconds;
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds ~/ 60) % 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    final countdown = '$hours:$minutes:$seconds';

    return VelCard(
      padding: const EdgeInsets.all(16),
      onTap: () => context.go('/rentals'),
      child: Row(
        children: <Widget>[
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: velora.accentSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              active
                  ? PhosphorIconsRegular.lightning
                  : PhosphorIconsRegular.clock,
              size: 21,
              color: velora.accentStrong,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        active ? 'Ride in progress' : 'Upcoming ride',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontSize: 15),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusBadge(status: booking.bookingStatus),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  DateUtilsX.displayRange(booking.startTime, booking.endTime),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: velora.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            countdown,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: velora.accentStrong,
              fontSize: 15,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: VelMotion.fast);
  }
}
