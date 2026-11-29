// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paged_bikes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PagedBikes _$PagedBikesFromJson(Map<String, dynamic> json) => _PagedBikes(
  content:
      (json['content'] as List<dynamic>?)
          ?.map((e) => Bike.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Bike>[],
  number: (json['number'] as num?)?.toInt() ?? 0,
  size: (json['size'] as num?)?.toInt() ?? 0,
  totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
  totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
  numberOfElements: (json['numberOfElements'] as num?)?.toInt() ?? 0,
  first: json['first'] as bool? ?? false,
  last: json['last'] as bool? ?? false,
  empty: json['empty'] as bool? ?? false,
);

Map<String, dynamic> _$PagedBikesToJson(_PagedBikes instance) =>
    <String, dynamic>{
      'content': instance.content,
      'number': instance.number,
      'size': instance.size,
      'totalElements': instance.totalElements,
      'totalPages': instance.totalPages,
      'numberOfElements': instance.numberOfElements,
      'first': instance.first,
      'last': instance.last,
      'empty': instance.empty,
    };
