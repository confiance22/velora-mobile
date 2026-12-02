import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/app_shadows.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/date_utils.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/app_shell.dart';
import 'package:velora_app/core/widgets/bike_image.dart';
import 'package:velora_app/core/widgets/empty_state.dart';
import 'package:velora_app/core/widgets/error_state.dart';
import 'package:velora_app/core/widgets/floating_nav_bar.dart';
import 'package:velora_app/core/widgets/price_tag.dart';
import 'package:velora_app/core/widgets/section_header.dart';
import 'package:velora_app/core/widgets/segmented_control.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/core/widgets/status_badge.dart';
import 'package:velora_app/core/widgets/vel_button.dart';
import 'package:velora_app/core/widgets/vel_sheet.dart';
import 'package:velora_app/features/booking/domain/models/booking.dart';
import 'package:velora_app/features/booking/presentation/providers/booking_providers.dart';

class RentalsScreen extends ConsumerStatefulWidget {
  const RentalsScreen({super.key});

  @override
  ConsumerState<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends ConsumerState<RentalsScreen> {
  int _tab = 0;

  static const List<String> _tabs = <String>[
    'All',
    'Upcoming',
    'Active',
    'Completed',
    'Cancelled',
  ];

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

  List<Booking> _filter(List<Booking> bookings) {
    switch (_tab) {
      case 1:
        return bookings.where((booking) {
          final status = booking.bookingStatus;
          return status == BookingStatus.pending ||
              status == BookingStatus.confirmed;
        }).toList();
      case 2:
        return bookings
            .where((booking) => booking.bookingStatus == BookingStatus.active)
            .toList();
      case 3:
        return bookings
            .where(
              (booking) => booking.bookingStatus == BookingStatus.completed,
            )
            .toList();
      case 4:
        return bookings
            .where(
              (booking) => booking.bookingStatus == BookingStatus.cancelled,
            )
            .toList();
      default:
        return bookings;
    }
  }

  Future<void> _confirmCancel(Booking booking) async {
    final confirmed = await showVelSheet<bool>(
      context: context,
      builder: (_) => _CancelSheet(booking: booking),
    );
    if (confirmed != true || !mounted) return;
    final ok = await ref
        .read(bookingControllerProvider.notifier)
        .cancel(booking.id);
    if (!mounted) return;
    if (ok) {
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(myBookingsProvider);
    final velora = Theme.of(context).velora;
    final reduced = VelMotion.reduced(context);

    return AppShell(
      navIndex: 2,
      onNavTap: (index) => _navigate(index, context),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Overline('YOUR JOURNEYS'),
                    const SizedBox(height: 8),
                    Text(
                      'My rentals',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Every ride, past and upcoming.',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: velora.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: bookings.when(
                  data: (list) => _RentalsStats(bookings: list),
                  loading: () => const ShimmerBox(
                    width: double.infinity,
                    height: 96,
                    radius: 24,
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: VelSegmentedControl(
                  semanticLabel: 'Filter rentals by status',
                  labels: _tabs,
                  selectedIndex: _tab,
                  onChanged: (index) {
                    unawaited(HapticFeedback.selectionClick());
                    setState(() => _tab = index);
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: Row(
                  children: <Widget>[
                    Text(
                      _tabs[_tab],
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    bookings.when(
                      data: (list) {
                        final count = _filter(list).length;
                        return Text(
                          '$count ${count == 1 ? 'ride' : 'rides'}',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: velora.textSecondary),
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
            bookings.when(
              data: (list) {
                final visible = _filter(list);
                if (visible.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        20,
                        20,
                        FloatingNavBar.clearance(context) + 16,
                      ),
                      child: EmptyState(
                        icon: PhosphorIconsRegular.calendarBlank,
                        title: 'No rides here yet',
                        message: _tab == 0
                            ? 'Your bookings will appear here after you reserve a bike.'
                            : 'There are no ${_tabs[_tab].toLowerCase()} rentals right now.',
                        actionLabel: 'Explore bikes',
                        onAction: () => context.go('/fleet'),
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    14,
                    20,
                    FloatingNavBar.clearance(context) + 16,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _RentalCard(
                        booking: visible[index],
                        index: index,
                        reduced: reduced,
                        onCancel: visible[index].canCancel
                            ? () => _confirmCancel(visible[index])
                            : null,
                      ),
                      childCount: visible.length,
                    ),
                  ),
                );
              },
              loading: () => SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, index) => const Padding(
                      padding: EdgeInsets.only(bottom: 14),
                      child: ShimmerBox(width: double.infinity, height: 186),
                    ),
                    childCount: 4,
                  ),
                ),
              ),
              error: (error, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                  child: ErrorState(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(myBookingsProvider),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three derived facts about the rider's rental history.
class _RentalsStats extends StatelessWidget {
  const _RentalsStats({required this.bookings});

  final List<Booking> bookings;

  @override
  Widget build(BuildContext context) {
    final counted = bookings
        .where((b) => b.bookingStatus != BookingStatus.cancelled)
        .toList();
    final minutes = counted.fold<int>(
      0,
      (sum, b) => sum + b.endTime.difference(b.startTime).inMinutes,
    );
    final hours = (minutes / 60).round();
    final spent = counted.fold<double>(0, (sum, b) => sum + b.totalPrice);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(24),
        boxShadow: VelShadows.ink,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _Stat(value: '${bookings.length}', label: 'RIDES'),
          ),
          _StatDivider(),
          Expanded(child: _Stat(value: '${hours}h', label: 'RIDE TIME')),
          _StatDivider(),
          Expanded(
            child: _Stat(
              value: '\$${spent.toStringAsFixed(0)}',
              label: 'TOTAL SPENT',
              accent: true,
            ),
          ),
        ],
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
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.displaySmall?.copyWith(
            color: accent ? AppColors.sky400 : AppColors.white,
            fontSize: 22,
            height: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.white.withValues(alpha: 0.55),
            fontSize: 8.5,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: AppColors.white.withValues(alpha: 0.12),
    );
  }
}

class _RentalCard extends StatelessWidget {
  const _RentalCard({
    required this.booking,
    required this.index,
    required this.reduced,
    required this.onCancel,
  });

  final Booking booking;
  final int index;
  final bool reduced;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);
    final bike = booking.bike;
    final bikeName = bike?.name ?? 'Bike #${booking.bikeId}';
    final minutes = booking.endTime.difference(booking.startTime).inMinutes;
    final hours = minutes / 60;

    final Widget card = Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: velora.surfaceColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: velora.borderColor),
        boxShadow: VelShadows.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 84,
                    height: 72,
                    decoration: BoxDecoration(
                      color: velora.accentSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: bike == null
                        ? Icon(
                            PhosphorIconsRegular.bicycle,
                            color: velora.accentStrong,
                          )
                        : BikeImage(
                            bike: bike,
                            angle: 'front',
                            padding: const EdgeInsets.all(4),
                            glow: false,
                            shadow: false,
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          bikeName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 16,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Booking #${booking.id}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: velora.textSecondary,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: booking.bookingStatus),
                ],
              ),
            ),
            _Perforation(
              line: velora.borderColor,
              notch: velora.canvasTop,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        PhosphorIconsRegular.clock,
                        size: 15,
                        color: velora.accentStrong,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          DateUtilsX.displayRange(
                            booking.startTime,
                            booking.endTime,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'TOTAL',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: velora.textSecondary,
                              fontSize: 8.5,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          PriceTag(amount: booking.totalPrice, size: 20),
                        ],
                      ),
                      const Spacer(),
                      if (onCancel != null)
                        _CancelAction(onTap: onCancel!)
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: velora.isDark
                                ? AppColors.white.withValues(alpha: 0.06)
                                : velora.accentSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            hours >= 1
                                ? '${hours.toStringAsFixed(hours >= 10 ? 0 : 1)} h ride'
                                : '$minutes min ride',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: velora.textSecondary,
                              fontSize: 9.5,
                              letterSpacing: 0,
                            ),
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
    return card
        .animate()
        .fadeIn(duration: VelMotion.fast, delay: Duration(milliseconds: 40 * index))
        .slideY(
          begin: 0.03,
          end: 0,
          duration: VelMotion.standard,
          delay: Duration(milliseconds: 40 * index),
          curve: VelMotion.curve,
        );
  }
}

class _CancelAction extends StatelessWidget {
  const _CancelAction({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.danger.withValues(alpha: 0.28),
            ),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                PhosphorIconsRegular.xCircle,
                size: 14,
                color: AppColors.danger,
              ),
              const SizedBox(width: 6),
              Text(
                'Cancel',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.danger,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A dashed divider with two side bites that read as a torn ticket edge.
class _Perforation extends StatelessWidget {
  const _Perforation({required this.line, required this.notch});

  final Color line;
  final Color notch;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(painter: _DashPainter(color: line)),
          ),
          Positioned(left: -8, child: _Notch(color: notch)),
          Positioned(right: -8, child: _Notch(color: notch)),
        ],
      ),
    );
  }
}

class _Notch extends StatelessWidget {
  const _Notch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 5.0;
    const gap = 4.0;
    var x = 18.0;
    final y = size.height / 2;
    while (x < size.width - 18) {
      canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _CancelSheet extends StatelessWidget {
  const _CancelSheet({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            PhosphorIconsRegular.warningCircle,
            color: AppColors.danger,
            size: 26,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Cancel this ride?',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Booking #${booking.id} will be cancelled. This cannot be undone from the app.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: velora.textSecondary, height: 1.5),
        ),
        const SizedBox(height: 26),
        Row(
          children: <Widget>[
            Expanded(
              child: VelButton(
                label: 'Keep ride',
                style: VelButtonStyle.secondary,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: VelButton(
                label: 'Cancel ride',
                style: VelButtonStyle.danger,
                onPressed: () => Navigator.pop(context, true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
