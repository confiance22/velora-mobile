// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bike.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Bike _$BikeFromJson(Map<String, dynamic> json) => _Bike(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  type: json['type'] as String,
  description: json['description'] as String?,
  pricePerHour: (json['pricePerHour'] as num).toDouble(),
  pricePerDay: (json['pricePerDay'] as num).toDouble(),
  colorOptions:
      (json['colorOptions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  modelUrl: json['modelUrl'] as String?,
  imageUrl: json['imageUrl'] as String?,
  status: json['status'] as String? ?? 'AVAILABLE',
  specs:
      (json['specs'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
);

Map<String, dynamic> _$BikeToJson(_Bike instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': instance.type,
  'description': instance.description,
  'pricePerHour': instance.pricePerHour,
  'pricePerDay': instance.pricePerDay,
  'colorOptions': instance.colorOptions,
  'modelUrl': instance.modelUrl,
  'imageUrl': instance.imageUrl,
  'status': instance.status,
  'specs': instance.specs,
};
