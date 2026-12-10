import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';

part 'driver.freezed.dart';
part 'driver.g.dart';

/// The driver assigned to a ride.
@freezed
abstract class Driver with _$Driver {
  const factory Driver({
    required String id,
    required String name,
    required double rating,
    required String carModel,
    required String carColor,
    required String plate,
    required LatLng location,
  }) = _Driver;

  factory Driver.fromJson(Map<String, dynamic> json) => _$DriverFromJson(json);
}
