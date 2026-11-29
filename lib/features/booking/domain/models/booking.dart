import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:velora_app/features/auth/domain/models/user.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

enum BookingStatus {
  pending,
  confirmed,
  active,
  completed,
  cancelled;

  String get wire => name.toUpperCase();

  String get label => switch (this) {
    BookingStatus.pending => 'Pending',
    BookingStatus.confirmed => 'Confirmed',
    BookingStatus.active => 'Active',
    BookingStatus.completed => 'Completed',
    BookingStatus.cancelled => 'Cancelled',
  };

  static BookingStatus fromWire(String? value) {
    return switch (value?.toUpperCase()) {
      'CONFIRMED' => BookingStatus.confirmed,
      'ACTIVE' => BookingStatus.active,
      'COMPLETED' => BookingStatus.completed,
      'CANCELLED' => BookingStatus.cancelled,
      _ => BookingStatus.pending,
    };
  }
}

@freezed
abstract class Booking with _$Booking {
  const factory Booking({
    required int id,
    @JsonKey(name: 'bikeId') required int bikeId,
    Bike? bike,
    User? user,
    @JsonKey(name: 'startTime') required DateTime startTime,
    @JsonKey(name: 'endTime') required DateTime endTime,
    @JsonKey(name: 'totalPrice') required double totalPrice,
    @JsonKey(defaultValue: 'PENDING') @Default('PENDING') String status,
    @JsonKey(name: 'createdAt') DateTime? createdAt,
  }) = _Booking;

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);
}

extension BookingX on Booking {
  BookingStatus get bookingStatus => BookingStatus.fromWire(status);

  bool get canCancel {
    final state = bookingStatus;
    return (state == BookingStatus.pending ||
            state == BookingStatus.confirmed) &&
        startTime.isAfter(DateTime.now());
  }
}
