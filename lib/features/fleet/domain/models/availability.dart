import 'package:freezed_annotation/freezed_annotation.dart';

part 'availability.freezed.dart';
part 'availability.g.dart';

@freezed
abstract class BusyInterval with _$BusyInterval {
  const factory BusyInterval({
    required DateTime start,
    required DateTime end,
    required String status,
  }) = _BusyInterval;

  factory BusyInterval.fromJson(Map<String, dynamic> json) =>
      _$BusyIntervalFromJson(json);
}

@freezed
abstract class Availability with _$Availability {
  const factory Availability({
    @JsonKey(name: 'bikeId') required int bikeId,
    required DateTime from,
    required DateTime to,
    @Default(false) bool available,
    @Default(<BusyInterval>[]) List<BusyInterval> conflicts,
  }) = _Availability;

  factory Availability.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityFromJson(json);
}
