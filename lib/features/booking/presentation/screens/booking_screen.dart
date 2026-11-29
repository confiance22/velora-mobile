import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/date_utils.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/price_utils.dart';
import 'package:velora_app/core/widgets/glass_card.dart';
import 'package:velora_app/core/widgets/gradient_background.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/core/widgets/toast.dart';
import 'package:velora_app/core/widgets/v_button.dart';
import 'package:velora_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:velora_app/features/booking/domain/models/booking.dart';
import 'package:velora_app/features/booking/presentation/providers/booking_providers.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';
import 'package:velora_app/features/fleet/presentation/providers/fleet_providers.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.bikeId});

  final int bikeId;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  int _step = 0;
  DateTime _day = DateTime.now().add(const Duration(days: 1));
  DateTime _focusedDay = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 12, minute: 0);
  Booking? _created;
  late final ConfettiController _confetti;

  static const List<String> _stepTitles = <String>[
    'Schedule',
    'Review',
    'Confirm',
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 4));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  DateTime get _startAt => DateUtilsX.combine(_day, _start);

  DateTime get _endAt {
    final sameDay = DateUtilsX.combine(_day, _end);
    return sameDay.isAfter(_startAt)
        ? sameDay
        : sameDay.add(const Duration(days: 1));
  }

  String? get _rangeError => DateUtilsX.rangeError(_startAt, _endAt);

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: AppColors.accent,
              surface: AppColors.lightBlue,
              onSurface: AppColors.white,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null || !mounted) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      if (isStart) {
        _start = picked;
        if (_end.hour * 60 + _end.minute <= picked.hour * 60 + picked.minute) {
          _end = TimeOfDay(hour: (picked.hour + 2) % 24, minute: picked.minute);
        }
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _submit() async {
    final error = _rangeError;
    if (error != null) {
      showVeloraToast(context, error, error: true);
      return;
    }
    if (ref.read(authControllerProvider).user == null) {
      context.go('/login');
      return;
    }
    final availability = ref.read(
      availabilityProvider(
        AvailabilityArgs(bikeId: widget.bikeId, from: _startAt, to: _endAt),
      ),
    );
    if (!availability.hasValue || availability.value?.available != true) {
      showVeloraToast(
        context,
        'That bike is not available for the selected window.',
        error: true,
      );
      return;
    }
    final booking = await ref
        .read(bookingControllerProvider.notifier)
        .create(bikeId: widget.bikeId, start: _startAt, end: _endAt);
    if (!mounted) return;
    if (booking == null) {
      final state = ref.read(bookingControllerProvider);
      final message =
          state.error?.toString() ?? 'Could not create the booking.';
      showVeloraToast(context, message, error: true);
      return;
    }
    setState(() {
      _created = booking;
      _step = 2;
    });
    _confetti.play();
  }

  @override
  Widget build(BuildContext context) {
    final bike = ref.watch(bikeDetailProvider(widget.bikeId));
    final bookingState = ref.watch(bookingControllerProvider);
    final reduced = MotionUtils.reduced(context);

    return Scaffold(
      body: AppCanvas(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => context.go('/bike/${widget.bikeId}'),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Book your ride',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Text(
                      '${_step + 1}/3',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: <Widget>[
                    for (var i = 0; i < _stepTitles.length; i++)
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(right: i == 2 ? 0 : 6),
                          height: 4,
                          decoration: BoxDecoration(
                            color: i <= _step
                                ? AppColors.accent
                                : const Color(0x2AFFFFFF),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: <Widget>[
                    for (var i = 0; i < _stepTitles.length; i++)
                      Expanded(
                        child: Text(
                          _stepTitles[i],
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: i <= _step
                                    ? AppColors.accent
                                    : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                fontSize: 10,
                              ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: bike.when(
                  data: (selectedBike) {
                    if (_step == 2 && _created != null) {
                      return _SuccessStep(
                        booking: _created!,
                        bikeName: selectedBike.name,
                        controller: _confetti,
                        reduced: reduced,
                      );
                    }
                    if (_step == 1) {
                      return _ReviewStep(
                        bike: selectedBike,
                        start: _startAt,
                        end: _endAt,
                        loading: bookingState.isLoading,
                        onBack: () => setState(() => _step = 0),
                        onSubmit: _submit,
                      );
                    }
                    return _ScheduleStep(
                      focusedDay: _focusedDay,
                      selectedDay: _day,
                      start: _start,
                      end: _end,
                      error: _rangeError,
                      onDaySelected: (day, focused) {
                        unawaited(HapticFeedback.selectionClick());
                        setState(() {
                          _day = DateTime(day.year, day.month, day.day);
                          _focusedDay = focused;
                        });
                      },
                      onPageChanged: (focused) =>
                          setState(() => _focusedDay = focused),
                      onPickStart: () => _pickTime(isStart: true),
                      onPickEnd: () => _pickTime(isStart: false),
                      onContinue: () {
                        if (_rangeError != null) {
                          showVeloraToast(context, _rangeError!, error: true);
                          return;
                        }
                        setState(() => _step = 1);
                      },
                    );
                  },
                  loading: () => const Padding(
                    padding: EdgeInsets.all(22),
                    child: ShimmerBox(width: double.infinity, height: 420),
                  ),
                  error: (error, _) => Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(error.toString(), textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        VButton(
                          label: 'Retry',
                          onPressed: () =>
                              ref.invalidate(bikeDetailProvider(widget.bikeId)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleStep extends StatelessWidget {
  const _ScheduleStep({
    required this.focusedDay,
    required this.selectedDay,
    required this.start,
    required this.end,
    required this.error,
    required this.onDaySelected,
    required this.onPageChanged,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onContinue,
  });

  final DateTime focusedDay;
  final DateTime selectedDay;
  final TimeOfDay start;
  final TimeOfDay end;
  final String? error;
  final void Function(DateTime selected, DateTime focused) onDaySelected;
  final ValueChanged<DateTime> onPageChanged;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      children: <Widget>[
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: TableCalendar<void>(
            firstDay: DateTime.now(),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: focusedDay,
            selectedDayPredicate: (day) => isSameDay(day, selectedDay),
            calendarFormat: CalendarFormat.month,
            availableCalendarFormats: const <CalendarFormat, String>{
              CalendarFormat.month: 'Month',
            },
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle:
                  Theme.of(context).textTheme.titleMedium ?? const TextStyle(),
              leftChevronIcon: const Icon(
                Icons.chevron_left,
                color: AppColors.accent,
              ),
              rightChevronIcon: const Icon(
                Icons.chevron_right,
                color: AppColors.accent,
              ),
            ),
            calendarStyle: CalendarStyle(
              selectedDecoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: AppColors.accentDeep.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
              defaultTextStyle:
                  Theme.of(context).textTheme.bodyMedium ?? const TextStyle(),
              weekendTextStyle:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ) ??
                  const TextStyle(),
              outsideTextStyle: const TextStyle(color: Color(0x44FFFFFF)),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle:
                  Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ) ??
                  const TextStyle(),
              weekendStyle:
                  Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ) ??
                  const TextStyle(),
            ),
            onDaySelected: onDaySelected,
            onPageChanged: onPageChanged,
          ),
        ),
        const SizedBox(height: 20),
        Text('Pick your time', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _TimeTile(label: 'Start', time: start, onTap: onPickStart),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TimeTile(label: 'End', time: end, onTap: onPickEnd),
            ),
          ],
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              const Icon(
                Icons.info_outline,
                size: 16,
                color: AppColors.warning,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  error!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.warning),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 26),
        VButton(
          label: 'Continue to review',
          icon: Icons.arrow_forward_rounded,
          onPressed: onContinue,
        ),
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.label,
    required this.time,
    required this.onTap,
  });

  final String label;
  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              const Icon(Icons.access_time, size: 18, color: AppColors.accent),
              const SizedBox(width: 8),
              Text(
                MaterialLocalizations.of(context).formatTimeOfDay(time),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewStep extends ConsumerWidget {
  const _ReviewStep({
    required this.bike,
    required this.start,
    required this.end,
    required this.loading,
    required this.onBack,
    required this.onSubmit,
  });

  final Bike bike;
  final DateTime start;
  final DateTime end;
  final bool loading;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estimate = PriceUtils.estimateFor(bike, start, end);
    final availability = ref.watch(
      availabilityProvider(
        AvailabilityArgs(bikeId: bike.id, from: start, to: end),
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      children: <Widget>[
        Text(
          'Review your ride',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        SurfaceCard(
          child: Column(
            children: <Widget>[
              _ReviewRow(label: 'Bike', value: bike.name),
              const SizedBox(height: 14),
              _ReviewRow(
                label: 'When',
                value: DateUtilsX.displayRange(start, end),
              ),
              const SizedBox(height: 14),
              _ReviewRow(
                label: 'Duration',
                value: PriceUtils.duration(start, end),
              ),
              const SizedBox(height: 14),
              _ReviewRow(
                label: 'Rate',
                value: '${PriceUtils.format(bike.pricePerHour)}/h',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        availability.when(
          data: (value) {
            if (!value.available) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.38),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.event_busy, color: AppColors.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This bike is booked for part of that window. Choose another time or bike.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              );
            }
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.36),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Available for your selected window.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () =>
              const ShimmerBox(width: double.infinity, height: 60, radius: 18),
          error: (error, _) => Text(
            'Availability check failed: $error',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.warning),
          ),
        ),
        const SizedBox(height: 20),
        SurfaceCard(
          accentColor: AppColors.accent.withValues(alpha: 0.35),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Estimated total',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      PriceUtils.format(estimate),
                      style: Theme.of(context).textTheme.displaySmall
                          ?.copyWith(color: AppColors.accent),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.accent,
                size: 30,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'The server recalculates the final price using the cheaper of exact hourly and started daily rates.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Expanded(
              child: VButton(label: 'Back', primary: false, onPressed: onBack),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: VButton(
                label: 'Confirm booking',
                icon: Icons.check_rounded,
                loading: loading,
                onPressed: availability.maybeWhen(
                  data: (value) => value.available ? onSubmit : null,
                  orElse: () => null,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 72,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _SuccessStep extends StatelessWidget {
  const _SuccessStep({
    required this.booking,
    required this.bikeName,
    required this.controller,
    required this.reduced,
  });

  final Booking booking;
  final String bikeName;
  final ConfettiController controller;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        if (!reduced)
          ConfettiWidget(
            confettiController: controller,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const <Color>[
              AppColors.accent,
              AppColors.blue,
              AppColors.accentDeep,
              AppColors.accentOnDark,
              AppColors.accentOnDark,
            ],
            numberOfParticles: 26,
            gravity: 0.24,
          ),
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
          child: Column(
            children: <Widget>[
              const SizedBox(height: 18),
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.14),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.5),
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 58,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'You’re booked!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Your ${booking.bookingStatus.label.toLowerCase()} reservation for $bikeName is ready.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 26),
              SurfaceCard(
                child: Column(
                  children: <Widget>[
                    _ReviewRow(
                      label: 'When',
                      value: DateUtilsX.displayRange(
                        booking.startTime,
                        booking.endTime,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _ReviewRow(
                      label: 'Total',
                      value: PriceUtils.format(booking.totalPrice),
                    ),
                    const SizedBox(height: 14),
                    _ReviewRow(label: 'Reference', value: '#${booking.id}'),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              VButton(
                label: 'View my rentals',
                icon: Icons.calendar_month_outlined,
                onPressed: () => context.go('/rentals'),
              ),
              const SizedBox(height: 12),
              VButton(
                label: 'Back to fleet',
                primary: false,
                onPressed: () => context.go('/fleet'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
