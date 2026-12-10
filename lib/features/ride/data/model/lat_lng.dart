import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart' as geo;

part 'lat_lng.freezed.dart';
part 'lat_lng.g.dart';

/// A point on the map.
@freezed
abstract class LatLng with _$LatLng {
  const LatLng._();

  const factory LatLng({required double lat, required double lng}) = _LatLng;

  factory LatLng.fromJson(Map<String, dynamic> json) => _$LatLngFromJson(json);

  /// Straight-line distance to [other] in km.
  double distanceTo(LatLng other) => geo.distanceKm(lat, lng, other.lat, other.lng);
}
