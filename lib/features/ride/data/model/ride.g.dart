// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ride.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Ride _$RideFromJson(Map<String, dynamic> json) => _Ride(
  id: json['id'] as String,
  status: const RideStatusConverter().fromJson(json['status'] as String),
  category: const RideCategoryConverter().fromJson(json['category'] as String),
  pickup: Place.fromJson(json['pickup'] as Map<String, dynamic>),
  destination: Place.fromJson(json['destination'] as Map<String, dynamic>),
  estimate: FareEstimate.fromJson(json['estimate'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['created_at'] as String),
  driver: json['driver'] == null
      ? null
      : Driver.fromJson(json['driver'] as Map<String, dynamic>),
  driverEtaMinutes: (json['driver_eta_minutes'] as num?)?.toInt(),
  finalFare: (json['final_fare'] as num?)?.toInt(),
);

Map<String, dynamic> _$RideToJson(_Ride instance) => <String, dynamic>{
  'id': instance.id,
  'status': const RideStatusConverter().toJson(instance.status),
  'category': const RideCategoryConverter().toJson(instance.category),
  'pickup': instance.pickup.toJson(),
  'destination': instance.destination.toJson(),
  'estimate': instance.estimate.toJson(),
  'created_at': instance.createdAt.toIso8601String(),
  'driver': instance.driver?.toJson(),
  'driver_eta_minutes': instance.driverEtaMinutes,
  'final_fare': instance.finalFare,
};
