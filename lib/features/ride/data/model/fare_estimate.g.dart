// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fare_estimate.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FareEstimate _$FareEstimateFromJson(Map<String, dynamic> json) =>
    _FareEstimate(
      category: const RideCategoryConverter().fromJson(
        json['category'] as String,
      ),
      fare: (json['fare'] as num).toInt(),
      baseFare: (json['base_fare'] as num).toInt(),
      distanceFare: (json['distance_fare'] as num).toInt(),
      timeFare: (json['time_fare'] as num).toInt(),
      distanceKm: (json['distance_km'] as num).toDouble(),
      tripMinutes: (json['trip_minutes'] as num).toInt(),
      driverEtaMinutes: (json['driver_eta_minutes'] as num).toInt(),
      surge: (json['surge'] as num?)?.toDouble() ?? 1.0,
    );

Map<String, dynamic> _$FareEstimateToJson(_FareEstimate instance) =>
    <String, dynamic>{
      'category': const RideCategoryConverter().toJson(instance.category),
      'fare': instance.fare,
      'base_fare': instance.baseFare,
      'distance_fare': instance.distanceFare,
      'time_fare': instance.timeFare,
      'distance_km': instance.distanceKm,
      'trip_minutes': instance.tripMinutes,
      'driver_eta_minutes': instance.driverEtaMinutes,
      'surge': instance.surge,
    };
