import 'package:velora_app/features/booking/domain/models/booking.dart';

abstract class BookingRepository {
  Future<List<Booking>> myBookings();

  Future<Booking> create({
    required int bikeId,
    required DateTime start,
    required DateTime end,
  });

  Future<Booking> cancel(int bookingId);
}
