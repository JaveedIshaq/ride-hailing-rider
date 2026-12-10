// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_driver.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NearbyDriver _$NearbyDriverFromJson(Map<String, dynamic> json) =>
    _NearbyDriver(
      id: json['id'] as String,
      category: const RideCategoryConverter().fromJson(
        json['category'] as String,
      ),
      location: LatLng.fromJson(json['location'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$NearbyDriverToJson(_NearbyDriver instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': const RideCategoryConverter().toJson(instance.category),
      'location': instance.location.toJson(),
    };
