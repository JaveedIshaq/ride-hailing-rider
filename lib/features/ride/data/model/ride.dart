import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rider_app/features/ride/data/model/converters.dart';
import 'package:rider_app/features/ride/data/model/driver.dart';
import 'package:rider_app/features/ride/data/model/fare_estimate.dart';
import 'package:rider_app/features/ride/data/model/place.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

part 'ride.freezed.dart';
part 'ride.g.dart';

/// One booking. Only the server creates rides, so [id] is never null.
/// [driver] is null until a driver accepts, and again if that driver cancels.
@freezed
abstract class Ride with _$Ride {
  const factory Ride({
    required String id,
    @RideStatusConverter() required RideStatus status,
    @RideCategoryConverter() required RideCategory category,
    required Place pickup,
    required Place destination,
    /// The price shown when booking.
    required FareEstimate estimate,
    required DateTime createdAt,
    Driver? driver,
    /// Minutes until the driver reaches the pickup (while arriving).
    int? driverEtaMinutes,
    /// Set when the ride is completed.
    int? finalFare,
  }) = _Ride;

  factory Ride.fromJson(Map<String, dynamic> json) => _$RideFromJson(json);
}
