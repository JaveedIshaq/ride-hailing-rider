import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rider_app/features/ride/data/model/converters.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';

part 'nearby_driver.freezed.dart';
part 'nearby_driver.g.dart';

/// A free driver shown on the home map (GET /drivers/nearby).
@freezed
abstract class NearbyDriver with _$NearbyDriver {
  const factory NearbyDriver({
    required String id,
    @RideCategoryConverter() required RideCategory category,
    required LatLng location,
  }) = _NearbyDriver;

  factory NearbyDriver.fromJson(Map<String, dynamic> json) =>
      _$NearbyDriverFromJson(json);
}
