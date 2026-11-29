import 'package:velora_app/core/network/api_client.dart';
import 'package:velora_app/core/utils/date_utils.dart';
import 'package:velora_app/features/booking/domain/models/booking.dart';
import 'package:velora_app/features/booking/domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Booking>> myBookings() async {
    final response = await _api.get<List<dynamic>>('/bookings/my');
    return response
        .map(
          (item) => Booking.fromJson(
            Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<Booking> create({
    required int bikeId,
    required DateTime start,
    required DateTime end,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      '/bookings',
      data: <String, dynamic>{
        'bikeId': bikeId,
        'startTime': DateUtilsX.toApi(start),
        'endTime': DateUtilsX.toApi(end),
      },
    );
    return Booking.fromJson(response);
  }

  @override
  Future<Booking> cancel(int bookingId) async {
    final response = await _api.patch<Map<String, dynamic>>(
      '/bookings/$bookingId/cancel',
    );
    return Booking.fromJson(response);
  }
}
