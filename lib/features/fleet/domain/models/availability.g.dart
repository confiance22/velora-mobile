// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'availability.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BusyInterval _$BusyIntervalFromJson(Map<String, dynamic> json) =>
    _BusyInterval(
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      status: json['status'] as String,
    );

Map<String, dynamic> _$BusyIntervalToJson(_BusyInterval instance) =>
    <String, dynamic>{
      'start': instance.start.toIso8601String(),
      'end': instance.end.toIso8601String(),
      'status': instance.status,
    };

_Availability _$AvailabilityFromJson(Map<String, dynamic> json) =>
    _Availability(
      bikeId: (json['bikeId'] as num).toInt(),
      from: DateTime.parse(json['from'] as String),
      to: DateTime.parse(json['to'] as String),
      available: json['available'] as bool? ?? false,
      conflicts:
          (json['conflicts'] as List<dynamic>?)
              ?.map((e) => BusyInterval.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BusyInterval>[],
    );

Map<String, dynamic> _$AvailabilityToJson(_Availability instance) =>
    <String, dynamic>{
      'bikeId': instance.bikeId,
      'from': instance.from.toIso8601String(),
      'to': instance.to.toIso8601String(),
      'available': instance.available,
      'conflicts': instance.conflicts,
    };
