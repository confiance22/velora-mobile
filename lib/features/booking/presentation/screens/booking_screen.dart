import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/date_utils.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/price_utils.dart';
import 'package:velora_app/core/widgets/bike_image.dart';
import 'package:velora_app/core/widgets/error_state.dart';
import 'package:velora_app/core/widgets/price_tag.dart';
import 'package:velora_app/core/widgets/section_header.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/core/widgets/vel_button.dart';
import 'package:velora_app/core/widgets/vel_chip.dart';
import 'package:velora_app/core/widgets/vel_card.dart';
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
  late DateTime _startDay;
  late DateTime _endDay;
  late DateTime _focusedDay;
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
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _startDay = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    _endDay = _startDay;
    _focusedDay = _startDay;
    _confetti = ConfettiController(duration: const Duration(seconds: 4));
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  DateTime get _startAt => DateUtilsX.combine(_startDay, _start);

  DateTime get _endAt => DateUtilsX.combine(_endDay, _end);

  String? get _rangeError => DateUtilsX.rangeError(_startAt, _endAt);

  void _notify(String message, {bool error = false}) {
    if (!mounted) return;
    final velora = Theme.of(context).velora;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: <Widget>[
              Icon(
                error
                    ? PhosphorIconsRegular.warningCircle
                    : PhosphorIconsRegular.checkCircle,
                size: 19,
                color: error ? AppColors.danger : AppColors.sky400,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: velora.inkColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      );
  }

  Future<void> _pickTime({required bool isStart}) async {
    final velora = Theme.of(context).velora;
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: velora.accentStrong,
              surface: velora.surfaceColor,
              onSurface: velora.textPrimary,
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
        if (isSameDay(_endDay, _startDay) &&
            _end.hour * 60 + _end.minute <=
                picked.hour * 60 + picked.minute) {
          final total = picked.hour * 60 + picked.minute + 120;
          _end = TimeOfDay(hour: (total ~/ 60) % 24, minute: total % 60);
          if (total >= 1440) {
            _endDay = _startDay.add(const Duration(days: 1));
          }
        }
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _submit() async {
    final error = _rangeError;
    if (error != null) {
      _notify(error, error: true);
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
      _notify(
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
      _notify(
        state.error?.toString() ?? 'Could not create the booking.',
        error: true,
      );
      return;
    }
    setState(() {
      _created = booking;
      _step = 2;
    });
    _confetti.play();
  }

  void _onRangeSelected(
    DateTime? start,
    DateTime? end,
    DateTime focused,
  ) {
    if (start == null) return;
    unawaited(HapticFeedback.selectionClick());
    final startDate = DateTime(start.year, start.month, start.day);
    final rawEnd = end ?? start;
    final endDate = DateTime(rawEnd.year, rawEnd.month, rawEnd.day);
    final ordered = endDate.isBefore(startDate) ? startDate : endDate;
    setState(() {
      _startDay = startDate;
      _endDay = ordered;
      _focusedDay = focused;
    });
  }

  @override
  Widget build(BuildContext context) {
    final asyncBike = ref.watch(bikeDetailProvider(widget.bikeId));
    final bookingState = ref.watch(bookingControllerProvider);
    final velora = Theme.of(context).velora;
    final reduced = VelMotion.reduced(context);

    return Scaffold(
      extendBody: true,
      backgroundColor: velora.canvasTop,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: velora.canvasGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 20, 0),
                child: Row(
                  children: <Widget>[
                    VelGlassIconButton(
                      icon: PhosphorIconsRegular.arrowLeft,
                      tooltip: 'Back',
                      onPressed: () => context.go('/bike/${widget.bikeId}'),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Overline('RESERVATION'),
                          const SizedBox(height: 3),
                          Text(
                            'Book your ride',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: '${_step + 1} / 3',
                      tone: StatusTone.info,
                      dense: true,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: _StepProgress(step: _step, reduced: reduced),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: reduced
                      ? Duration.zero
                      : VelMotion.duration(context, VelMotion.standard),
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: asyncBike.when(
                    data: (bike) {
                      if (_step == 2 && _created != null) {
                        return _SuccessStep(
                          key: const ValueKey<String>('success'),
                          booking: _created!,
                          bike: bike,
                          controller: _confetti,
                          reduced: reduced,
                        );
                      }
                      if (_step == 1) {
                        return _ReviewStep(
                          key: const ValueKey<String>('review'),
                          bike: bike,
                          start: _startAt,
                          end: _endAt,
                          loading: bookingState.isLoading,
                          onBack: () => setState(() => _step = 0),
                          onSubmit: _submit,
                        );
                      }
                      return _ScheduleStep(
                        key: const ValueKey<String>('schedule'),
                        bike: bike,
                        focusedDay: _focusedDay,
                        startDay: _startDay,
                        endDay: _endDay,
                        start: _start,
                        end: _end,
                        startAt: _startAt,
                        endAt: _endAt,
                        error: _rangeError,
                        onRangeSelected: _onRangeSelected,
                        onPageChanged: (focused) =>
                            setState(() => _focusedDay = focused),
                        onPickStart: () => _pickTime(isStart: true),
                        onPickEnd: () => _pickTime(isStart: false),
                        onContinue: () {
                          if (_rangeError != null) {
                            _notify(_rangeError!, error: true);
                            return;
                          }
                          setState(() => _step = 1);
                        },
                      );
                    },
                    loading: () => const Padding(
                      key: ValueKey<String>('loading'),
                      padding: EdgeInsets.all(20),
                      child: ShimmerBox(
                        width: double.infinity,
                        height: 420,
                        radius: 28,
                      ),
                    ),
                    error: (error, _) => Padding(
                      key: const ValueKey<String>('error'),
                      padding: const EdgeInsets.all(20),
                      child: ErrorState(
                        message: error.toString(),
                        onRetry: () =>
                            ref.invalidate(bikeDetailProvider(widget.bikeId)),
                      ),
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

/// Three numbered nodes joined by a progress rail.
class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.step, required this.reduced});

  final int step;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);
    final dark = velora.isDark;
    final activeFill = dark ? AppColors.sky400 : AppColors.ink;
    final activeText = dark ? AppColors.ink : AppColors.white;

    return Semantics(
      label:
          'Step ${step + 1} of 3, ${_BookingScreenState._stepTitles[step]}',
      container: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (
            var index = 0;
            index < _BookingScreenState._stepTitles.length;
            index++
          ) ...<Widget>[
            Expanded(
              child: Column(
                children: <Widget>[
                  AnimatedContainer(
                    duration: reduced ? Duration.zero : VelMotion.fast,
                    curve: VelMotion.curve,
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index <= step
                          ? (index < step
                                ? velora.accentSoft
                                : activeFill)
                          : Colors.transparent,
                      border: Border.all(
                        color: index <= step
                            ? (index < step
                                  ? velora.accentColor
                                  : activeFill)
                            : velora.borderColor,
                        width: 1.4,
                      ),
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: reduced
                            ? Duration.zero
                            : VelMotion.duration(context, VelMotion.fast),
                        child: index < step
                            ? Icon(
                                PhosphorIconsRegular.check,
                                key: const ValueKey<String>('done'),
                                size: 16,
                                color: velora.accentStrong,
                              )
                            : Text(
                                '${index + 1}',
                                key: ValueKey<String>('step-$index'),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: index == step
                                      ? activeText
                                      : velora.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _BookingScreenState._stepTitles[index],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      letterSpacing: 0.2,
                      color: index <= step
                          ? velora.textPrimary
                          : velora.textSecondary,
                      fontWeight: index == step
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (index < _BookingScreenState._stepTitles.length - 1)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: AnimatedContainer(
                    duration: reduced ? Duration.zero : VelMotion.fast,
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: index < step
                          ? velora.accentColor
                          : velora.borderColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ScheduleStep extends StatelessWidget {
  const _ScheduleStep({
    super.key,
    required this.bike,
    required this.focusedDay,
    required this.startDay,
    required this.endDay,
    required this.start,
    required this.end,
    required this.startAt,
    required this.endAt,
    required this.error,
    required this.onRangeSelected,
    required this.onPageChanged,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onContinue,
  });

  final Bike bike;
  final DateTime focusedDay;
  final DateTime startDay;
  final DateTime endDay;
  final TimeOfDay start;
  final TimeOfDay end;
  final DateTime startAt;
  final DateTime endAt;
  final String? error;
  final void Function(DateTime?, DateTime?, DateTime) onRangeSelected;
  final ValueChanged<DateTime> onPageChanged;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final textTheme = Theme.of(context).textTheme;
    final estimate = PriceUtils.estimateFor(bike, startAt, endAt);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: <Widget>[
        VelCard(
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
          child: TableCalendar<void>(
            firstDay: DateTime.now(),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: focusedDay,
            rangeStartDay: startDay,
            rangeEndDay: endDay,
            rangeSelectionMode: RangeSelectionMode.toggledOn,
            calendarFormat: CalendarFormat.month,
            availableCalendarFormats: const <CalendarFormat, String>{
              CalendarFormat.month: 'Month',
            },
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: textTheme.titleMedium ?? const TextStyle(),
              leftChevronIcon: Icon(
                PhosphorIconsRegular.caretLeft,
                size: 18,
                color: velora.accentStrong,
              ),
              rightChevronIcon: Icon(
                PhosphorIconsRegular.caretRight,
                size: 18,
                color: velora.accentStrong,
              ),
            ),
            calendarStyle: CalendarStyle(
              rangeStartDecoration: BoxDecoration(
                color: velora.accentStrong,
                shape: BoxShape.circle,
              ),
              rangeEndDecoration: BoxDecoration(
                color: velora.accentStrong,
                shape: BoxShape.circle,
              ),
              rangeStartTextStyle:
                  textTheme.bodyMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ) ??
                  const TextStyle(),
              rangeEndTextStyle:
                  textTheme.bodyMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ) ??
                  const TextStyle(),
              rangeHighlightColor: velora.accentSoft,
              withinRangeTextStyle:
                  textTheme.bodyMedium?.copyWith(
                    color: velora.accentStrong,
                  ) ??
                  const TextStyle(),
              todayDecoration: BoxDecoration(
                color: velora.accentSoft,
                shape: BoxShape.circle,
              ),
              todayTextStyle:
                  textTheme.titleSmall?.copyWith(
                    color: velora.accentStrong,
                  ) ??
                  const TextStyle(),
              defaultTextStyle: textTheme.bodyMedium ?? const TextStyle(),
              weekendTextStyle:
                  textTheme.bodyMedium?.copyWith(color: velora.textSecondary) ??
                  const TextStyle(),
              outsideTextStyle: TextStyle(
                color: velora.textSecondary.withValues(alpha: 0.4),
              ),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle:
                  textTheme.labelSmall?.copyWith(color: velora.textSecondary) ??
                  const TextStyle(),
              weekendStyle:
                  textTheme.labelSmall?.copyWith(color: velora.textSecondary) ??
                  const TextStyle(),
            ),
            onRangeSelected: onRangeSelected,
            onPageChanged: onPageChanged,
          ),
        ),
        const SizedBox(height: 24),
        const Overline('YOUR WINDOW'),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: _WindowTile(
                label: 'Pick up',
                day: startDay,
                time: start,
                onTap: onPickStart,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    PhosphorIconsRegular.arrowRight,
                    size: 17,
                    color: velora.accentStrong,
                  ),
                ],
              ),
            ),
            Expanded(
              child: _WindowTile(
                label: 'Return',
                day: endDay,
                time: end,
                onTap: onPickEnd,
              ),
            ),
          ],
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  PhosphorIconsRegular.warningCircle,
                  size: 17,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    error!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.warning,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        _ScheduleTicket(
          startAt: startAt,
          endAt: endAt,
          estimate: estimate,
        ),
        const SizedBox(height: 26),
        VelButton(
          label: 'Continue to review',
          icon: PhosphorIconsRegular.arrowRight,
          onPressed: onContinue,
        ),
        const SizedBox(height: 10),
        Text(
          'Tap a day, then tap a second day to extend the ride. Tap a time tile to change the hour.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(
            color: velora.textSecondary,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _WindowTile extends StatelessWidget {
  const _WindowTile({
    required this.label,
    required this.day,
    required this.time,
    required this.onTap,
  });

  final String label;
  final DateTime day;
  final TimeOfDay time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);

    return VelCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: velora.textSecondary,
              fontSize: 9,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            DateUtilsX.displayDay(day),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: velora.textSecondary,
              fontSize: 11,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: <Widget>[
              Icon(
                PhosphorIconsRegular.clock,
                size: 16,
                color: velora.accentStrong,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  MaterialLocalizations.of(context).formatTimeOfDay(time),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A compact estimate shown before the review step.
class _ScheduleTicket extends StatelessWidget {
  const _ScheduleTicket({
    required this.startAt,
    required this.endAt,
    required this.estimate,
  });

  final DateTime startAt;
  final DateTime endAt;
  final double estimate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valid = endAt.isAfter(startAt);

    return VelCard(
      ink: true,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              PhosphorIconsRegular.receipt,
              size: 19,
              color: AppColors.sky400,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  valid
                      ? PriceUtils.duration(startAt, endAt)
                      : 'Choose a valid window',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  valid
                      ? '${DateUtilsX.displayDay(startAt)} → ${DateUtilsX.displayDay(endAt)}'
                      : 'The return must come after pickup',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.55),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'FROM',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.5),
                  fontSize: 8,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              PriceTag(amount: estimate, onDark: true, size: 18),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewStep extends ConsumerWidget {
  const _ReviewStep({
    super.key,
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
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);
    final estimate = PriceUtils.estimateFor(bike, start, end);
    final availability = ref.watch(
      availabilityProvider(
        AvailabilityArgs(bikeId: bike.id, from: start, to: end),
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: <Widget>[
        Text('Review your ride', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Check the window, then confirm to lock it in.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: velora.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        _RideTicket(
          header: _BikeHeader(bike: bike),
          body: Column(
            children: <Widget>[
              _ReviewRow(
                label: 'When',
                value: _windowLabel(start, end),
              ),
              const SizedBox(height: 14),
              _ReviewRow(
                label: 'Duration',
                value: PriceUtils.duration(start, end),
              ),
              const SizedBox(height: 14),
              _ReviewRow(
                label: 'Rate',
                value:
                    '${PriceUtils.format(bike.pricePerHour)}/h · '
                    '${PriceUtils.format(bike.pricePerDay)}/day',
              ),
              const SizedBox(height: 18),
              _TotalRow(estimate: estimate),
            ],
          ),
        ),
        const SizedBox(height: 18),
        availability.when(
          data: (value) => _AvailabilityCard(available: value.available),
          loading: () =>
              const ShimmerBox(width: double.infinity, height: 62, radius: 18),
          error: (error, _) => _AvailabilityCard(
            available: false,
            message: 'Availability check failed: $error',
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'The server recalculates the final price using the cheaper of exact '
          'hourly and started daily rates.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: velora.textSecondary,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Expanded(
              child: VelButton(
                label: 'Back',
                style: VelButtonStyle.secondary,
                onPressed: onBack,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: VelButton(
                label: 'Confirm',
                icon: PhosphorIconsRegular.check,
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

class _BikeHeader extends StatelessWidget {
  const _BikeHeader({required this.bike});

  final Bike bike;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 158,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const ColoredBox(
            color: AppColors.ink,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.1),
                  radius: 0.9,
                  colors: <Color>[Color(0xFF123245), Color(0xFF05080B)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: BikeImage(
              bike: bike,
              angle: 'hero',
              padding: EdgeInsets.zero,
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    bike.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppColors.white,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Text(
                    bike.bikeType.label.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.sky200,
                      fontSize: 8.5,
                      letterSpacing: 1,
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

/// Card with a torn-ticket seam between header and body.
class _RideTicket extends StatelessWidget {
  const _RideTicket({required this.header, required this.body});

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return VelCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          header,
          _TicketSeam(),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: body,
          ),
        ],
      ),
    );
  }
}

class _TicketSeam extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return SizedBox(
      height: 22,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: CustomPaint(painter: _DashPainter(color: velora.borderColor)),
            ),
          ),
          Positioned(left: -9, child: _Notch(color: velora.canvasTop)),
          Positioned(right: -9, child: _Notch(color: velora.canvasTop)),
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
    var x = 0.0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.estimate});

  final double estimate;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: velora.isDark ? velora.raisedColor : AppColors.iceTop,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: velora.borderColor),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'ESTIMATED TOTAL',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: velora.textSecondary,
                    fontSize: 9,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Final price confirmed by the server',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: velora.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          PriceTag(amount: estimate, size: 26),
        ],
      ),
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({required this.available, this.message});

  final bool available;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final color = available ? AppColors.success : AppColors.danger;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            available
                ? PhosphorIconsRegular.checkCircle
                : PhosphorIconsRegular.warningCircle,
            color: color,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message ??
                  (available
                      ? 'Available for your selected window.'
                      : 'This bike is booked for part of that window. Choose another time or bike.'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 72,
          child: Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: velora.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _SuccessStep extends StatelessWidget {
  const _SuccessStep({
    super.key,
    required this.booking,
    required this.bike,
    required this.controller,
    required this.reduced,
  });

  final Booking booking;
  final Bike bike;
  final ConfettiController controller;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);
    Widget bikeStage = Container(
      width: 190,
      height: 130,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[
            velora.accentSoft,
            velora.accentSoft.withValues(alpha: 0),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: BikeImage(
          bike: bike,
          angle: 'hero',
          glow: false,
          padding: EdgeInsets.zero,
        ),
      ),
    );
    if (!reduced) {
      bikeStage = bikeStage
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .moveY(begin: 2, end: -4, duration: 2200.ms, curve: Curves.easeInOut);
    }

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        if (!reduced)
          ConfettiWidget(
            confettiController: controller,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const <Color>[
              AppColors.sky400,
              AppColors.sky500,
              AppColors.sky600,
              AppColors.white,
            ],
            numberOfParticles: 26,
            gravity: 0.24,
          ),
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: velora.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: velora.borderColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          PhosphorIconsRegular.checkCircle,
                          size: 13,
                          color: velora.accentStrong,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'RESERVATION CONFIRMED',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: velora.accentStrong,
                            fontSize: 9,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              bikeStage,
              Text(
                'You’re booked!',
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Your ${booking.bookingStatus.label.toLowerCase()} reservation '
                'for ${bike.name} is ready.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: velora.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              _RideTicket(
                header: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: velora.accentSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          PhosphorIconsRegular.bicycle,
                          size: 20,
                          color: velora.accentStrong,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Booking reference',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: velora.textSecondary,
                                fontSize: 9,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '#${booking.id.toString().padLeft(6, '0')}',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontSize: 18,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusPill(
                        label: booking.bookingStatus.label.toUpperCase(),
                        tone: StatusTone.success,
                        dense: true,
                      ),
                    ],
                  ),
                ),
                body: Column(
                  children: <Widget>[
                    _ReviewRow(
                      label: 'When',
                      value: _windowLabel(
                        booking.startTime,
                        booking.endTime,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _ReviewRow(
                      label: 'Duration',
                      value: PriceUtils.duration(
                        booking.startTime,
                        booking.endTime,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _TotalRow(estimate: booking.totalPrice),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              VelButton(
                label: 'View my rentals',
                icon: PhosphorIconsRegular.calendarBlank,
                onPressed: () => context.go('/rentals'),
              ),
              const SizedBox(height: 12),
              VelButton(
                label: 'Back to fleet',
                style: VelButtonStyle.secondary,
                onPressed: () => context.go('/fleet'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shows both dates only when the ride crosses midnight.
String _windowLabel(DateTime start, DateTime end) {
  if (isSameDay(start, end)) {
    return '${DateUtilsX.displayDay(start)} · '
        '${DateUtilsX.displayTime(start)} – ${DateUtilsX.displayTime(end)}';
  }
  return '${DateUtilsX.displayDay(start)} ${DateUtilsX.displayTime(start)} → '
      '${DateUtilsX.displayDay(end)} ${DateUtilsX.displayTime(end)}';
}
