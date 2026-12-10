import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rider_app/features/ride/data/model/converters.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';

part 'fare_estimate.freezed.dart';
part 'fare_estimate.g.dart';

/// Price and time for one ride category, from POST /rides/estimate.
/// Money is in whole rupees (PKR).
@freezed
abstract class FareEstimate with _$FareEstimate {
  const factory FareEstimate({
    @RideCategoryConverter() required RideCategory category,
    required int fare,
    required int baseFare,
    required int distanceFare,
    required int timeFare,
    required double distanceKm,
    required int tripMinutes,
    /// Minutes until the nearest driver of this category reaches the pickup.
    required int driverEtaMinutes,
    @Default(1.0) double surge,
  }) = _FareEstimate;

  factory FareEstimate.fromJson(Map<String, dynamic> json) =>
      _$FareEstimateFromJson(json);
}
