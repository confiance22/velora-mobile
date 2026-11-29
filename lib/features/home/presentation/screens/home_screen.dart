import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/color_utils.dart';
import 'package:velora_app/core/utils/date_utils.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/price_utils.dart';
import 'package:velora_app/core/widgets/app_shell.dart';
import 'package:velora_app/core/widgets/error_state.dart';
import 'package:velora_app/core/widgets/glass_card.dart';
import 'package:velora_app/core/widgets/section_header.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/core/widgets/status_badge.dart';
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
    final reduced = MotionUtils.reduced(context);
    final firstName = user?.fullName.split(' ').first ?? 'Rider';

    return AppShell(
      navIndex: 0,
      onNavTap: (index) => _navigate(index, context),
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(bikesProvider);
          ref.invalidate(myBookingsProvider);
          await Future<void>.value();
        },
        child: CustomScrollView(
          slivers: <Widget>[
            SliverAppBar(
              expandedHeight: 190,
              floating: true,
              snap: true,
              flexibleSpace: FlexibleSpaceBar(
                background: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        AppColors.violet.withValues(alpha: 0.32),
                        Colors.transparent,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 54, 22, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _greeting(),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.lime,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$firstName,',
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        Text(
                          'ready to ride?',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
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
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                    child: ActiveRentalCard(booking: active.first),
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: ShimmerBox(width: double.infinity, height: 92),
                ),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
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
                height: 268,
                child: bikes.when(
                  data: (page) => PageView.builder(
                    controller: PageController(viewportFraction: 0.86),
                    itemCount: page.content.length,
                    itemBuilder: (context, index) => _FeaturedBikeCard(
                      bike: page.content[index],
                      index: index,
                      reduced: reduced,
                      onTap: () =>
                          context.go('/bike/${page.content[index].id}'),
                    ),
                  ),
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: ShimmerBox(
                      width: double.infinity,
                      height: 230,
                      radius: 28,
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
            const SliverToBoxAdapter(child: SizedBox(height: 22)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Quick filters',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Wrap(
                  spacing: 10,
                  children: <Widget>[
                    for (final type in BikeType.values)
                      _QuickFilterChip(
                        label: type.label,
                        icon: switch (type) {
                          BikeType.city => Icons.location_city_outlined,
                          BikeType.mountain => Icons.terrain_outlined,
                          BikeType.electric => Icons.bolt_outlined,
                        },
                        onTap: () {
                          ref.read(bikeFiltersProvider.notifier).state =
                              BikeFilters(type: type);
                          context.go('/fleet');
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 10)),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: SectionHeader(title: 'Rent in 3 steps'),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Row(
                  children: <Widget>[
                    for (final step in const <(String, String, IconData)>[
                      ('01', 'Choose', Icons.pedal_bike_outlined),
                      ('02', 'Schedule', Icons.calendar_month_outlined),
                      ('03', 'Ride', Icons.flash_on_rounded),
                    ])
                      Expanded(
                        child: GlassCard(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: <Widget>[
                              Icon(step.$3, color: AppColors.lime, size: 22),
                              const SizedBox(height: 8),
                              Text(
                                step.$1,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                step.$2,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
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

class _FeaturedBikeCard extends StatelessWidget {
  const _FeaturedBikeCard({
    required this.bike,
    required this.index,
    required this.reduced,
    required this.onTap,
  });

  final Bike bike;
  final int index;
  final bool reduced;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = ColorUtils.fromHex(bike.palette.firstOrNull);
    final card = Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: GlassCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        glowColor: accent.withValues(alpha: 0.4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (bike.imageUrl != null && bike.imageUrl!.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: bike.imageUrl!,
                      fit: BoxFit.contain,
                      errorWidget: (_, _, _) =>
                          Icon(Icons.pedal_bike, size: 110, color: accent),
                    )
                  else
                    Icon(Icons.pedal_bike, size: 110, color: accent),
                  Positioned(
                    left: 14,
                    top: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lime,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'FEATURED',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.midnight,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          bike.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${PriceUtils.format(bike.pricePerHour)} / hour',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.lime,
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
        .fadeIn(delay: (80 * index).ms, duration: 420.ms)
        .slideX(begin: 0.06, end: 0, delay: (80 * index).ms);
  }
}

class _QuickFilterChip extends StatelessWidget {
  const _QuickFilterChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 17, color: AppColors.lime),
      label: Text(label),
      onPressed: onTap,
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
    final active = booking.bookingStatus == BookingStatus.active;
    final totalSeconds = _remaining.isNegative ? 0 : _remaining.inSeconds;
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds ~/ 60) % 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    final countdown = '$hours:$minutes:$seconds';

    return GlassCard(
      padding: const EdgeInsets.all(18),
      glowColor: AppColors.lime.withValues(alpha: 0.3),
      onTap: () => context.go('/rentals'),
      child: Row(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.lime.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              active ? Icons.flash_on : Icons.schedule,
              color: AppColors.lime,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      active ? 'Ride in progress' : 'Upcoming ride',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(status: booking.bookingStatus),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  DateUtilsX.displayRange(booking.startTime, booking.endTime),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            countdown,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.lime,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

extension _FirstOrNullHome on List<String> {
  String? get firstOrNull => isEmpty ? null : first;
}
