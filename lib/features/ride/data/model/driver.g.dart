// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Driver _$DriverFromJson(Map<String, dynamic> json) => _Driver(
  id: json['id'] as String,
  name: json['name'] as String,
  rating: (json['rating'] as num).toDouble(),
  carModel: json['car_model'] as String,
  carColor: json['car_color'] as String,
  plate: json['plate'] as String,
  location: LatLng.fromJson(json['location'] as Map<String, dynamic>),
);

Map<String, dynamic> _$DriverToJson(_Driver instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'rating': instance.rating,
  'car_model': instance.carModel,
  'car_color': instance.carColor,
  'plate': instance.plate,
  'location': instance.location.toJson(),
};
