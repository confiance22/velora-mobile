import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/date_utils.dart';
import 'package:velora_app/core/utils/price_utils.dart';
import 'package:velora_app/core/widgets/app_shell.dart';
import 'package:velora_app/core/widgets/empty_state.dart';
import 'package:velora_app/core/widgets/error_state.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/core/widgets/status_badge.dart';
import 'package:velora_app/core/widgets/toast.dart';
import 'package:velora_app/core/widgets/v_button.dart';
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
        return bookings.where((b) {
          final status = b.bookingStatus;
          return status == BookingStatus.pending ||
              status == BookingStatus.confirmed;
        }).toList();
      case 2:
        return bookings
            .where((b) => b.bookingStatus == BookingStatus.active)
            .toList();
      case 3:
        return bookings
            .where((b) => b.bookingStatus == BookingStatus.completed)
            .toList();
      case 4:
        return bookings
            .where((b) => b.bookingStatus == BookingStatus.cancelled)
            .toList();
      default:
        return bookings;
    }
  }

  Future<void> _confirmCancel(Booking booking) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      builder: (_) => _CancelSheet(booking: booking),
    );
    if (confirmed != true || !mounted) return;
    final ok = await ref
        .read(bookingControllerProvider.notifier)
        .cancel(booking.id);
    if (!mounted) return;
    if (ok) {
      showVeloraToast(context, 'Booking #${booking.id} cancelled.');
    } else {
      final state = ref.read(bookingControllerProvider);
      showVeloraToast(
        context,
        state.error?.toString() ?? 'Could not cancel this booking.',
        error: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(myBookingsProvider);

    return AppShell(
      navIndex: 2,
      onNavTap: (index) => _navigate(index, context),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'My rentals',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Every ride, past and upcoming.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 46,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabs.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(_tabs[index]),
                      selected: _tab == index,
                      showCheckmark: false,
                      selectedColor: AppColors.accent.withValues(alpha: 0.2),
                      onSelected: (_) {
                        unawaited(HapticFeedback.selectionClick());
                        setState(() => _tab = index);
                      },
                    ),
                  ),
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
                      padding: const EdgeInsets.fromLTRB(20, 30, 20, 120),
                      child: EmptyState(
                        icon: Icons.calendar_month_outlined,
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
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _RentalCard(
                          booking: visible[index],
                          onCancel: visible[index].canCancel
                              ? () => _confirmCancel(visible[index])
                              : null,
                        ),
                      ),
                      childCount: visible.length,
                    ),
                  ),
                );
              },
              loading: () => SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, index) => const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: ShimmerBox(width: double.infinity, height: 136),
                    ),
                    childCount: 5,
                  ),
                ),
              ),
              error: (error, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 30, 20, 120),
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

class _RentalCard extends StatelessWidget {
  const _RentalCard({required this.booking, required this.onCancel});

  final Booking booking;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final bikeName = booking.bike?.name ?? 'Bike #${booking.bikeId}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0x14141FCC),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x2AFFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.pedal_bike, color: AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      bikeName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Booking #${booking.id}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              StatusBadge(status: booking.bookingStatus),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Icon(
                Icons.schedule,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  DateUtilsX.displayRange(booking.startTime, booking.endTime),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Text(
                PriceUtils.format(booking.totalPrice),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: AppColors.accent),
              ),
              const Spacer(),
              if (onCancel != null)
                TextButton.icon(
                  onPressed: onCancel,
                  icon: const Icon(Icons.cancel_outlined, size: 16),
                  label: const Text('Cancel'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CancelSheet extends StatelessWidget {
  const _CancelSheet({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              width: 46,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0x44FFFFFF),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Cancel this ride?',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Booking #${booking.id} will be cancelled. This cannot be undone from the app.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: <Widget>[
                Expanded(
                  child: VButton(
                    label: 'Keep ride',
                    primary: false,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: VButton(
                    label: 'Cancel ride',
                    color: AppColors.error,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
