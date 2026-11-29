import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/features/booking/data/repositories/booking_repository_impl.dart';
import 'package:velora_app/features/booking/domain/models/booking.dart';
import 'package:velora_app/features/booking/domain/repositories/booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepositoryImpl(ref.read(apiClientProvider));
});

final myBookingsProvider = FutureProvider<List<Booking>>((ref) {
  return ref.read(bookingRepositoryProvider).myBookings();
});

final bookingControllerProvider =
    StateNotifierProvider<BookingController, AsyncValue<Booking?>>((ref) {
      return BookingController(ref.read(bookingRepositoryProvider), ref);
    });

class BookingController extends StateNotifier<AsyncValue<Booking?>> {
  BookingController(this._repository, this._ref) : super(const AsyncData(null));

  final BookingRepository _repository;
  final Ref _ref;

  Future<Booking?> create({
    required int bikeId,
    required DateTime start,
    required DateTime end,
  }) async {
    state = const AsyncLoading<Booking?>();
    final result = await AsyncValue.guard(
      () => _repository.create(bikeId: bikeId, start: start, end: end),
    );
    state = result;
    if (result.hasValue) _ref.invalidate(myBookingsProvider);
    return result.value;
  }

  Future<bool> cancel(int bookingId) async {
    state = const AsyncLoading<Booking?>();
    final result = await AsyncValue.guard(() => _repository.cancel(bookingId));
    state = result;
    if (result.hasValue) _ref.invalidate(myBookingsProvider);
    return result.hasValue;
  }

  void reset() => state = const AsyncData(null);
}
