import 'package:json_annotation/json_annotation.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

/// JSON "driver_assigned" <-> RideStatus.driverAssigned.
/// An unknown value throws FormatException: the repository turns it into
/// InvalidResponseException (edge case 6).
class RideStatusConverter implements JsonConverter<RideStatus, String> {
  const RideStatusConverter();

  @override
  RideStatus fromJson(String json) => RideStatus.fromWire(json);

  @override
  String toJson(RideStatus object) => object.wire;
}

/// JSON "go_ac" <-> RideCategory.goAc. Unknown values throw FormatException.
class RideCategoryConverter implements JsonConverter<RideCategory, String> {
  const RideCategoryConverter();

  @override
  RideCategory fromJson(String json) => RideCategory.fromWire(json);

  @override
  String toJson(RideCategory object) => object.wire;
}
