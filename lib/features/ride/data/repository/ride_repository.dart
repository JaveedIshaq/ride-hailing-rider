import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/core/network/api_errors.dart';
import 'package:rider_app/core/network/http_client.dart';
import 'package:rider_app/features/ride/data/api/ride_api.dart';
import 'package:rider_app/features/ride/data/model/fare_estimate.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';
import 'package:rider_app/features/ride/data/model/nearby_driver.dart';
import 'package:rider_app/features/ride/data/model/place.dart';
import 'package:rider_app/features/ride/data/model/ride.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';

/// The boundary between the network and the app. Same calls as [RideApi],
/// but anything that goes wrong comes out as an [AppException]:
/// DioException -> by status/code, bad JSON (FormatException, TypeError)
/// -> InvalidResponseException. The controller and UI never see Dio.
class RideRepository {
  const RideRepository(this._api);

  final RideApi _api;

  Future<List<FareEstimate>> estimate({
    required LatLng pickup,
    required LatLng destination,
  }) => _guard(() => _api.estimate(pickup: pickup, destination: destination));

  Future<Ride> createRide({
    required Place pickup,
    required Place destination,
    required RideCategory category,
    required String idempotencyKey,
  }) => _guard(
    () => _api.createRide(
      pickup: pickup,
      destination: destination,
      category: category,
      idempotencyKey: idempotencyKey,
    ),
  );

  Future<Ride> getRide(String id) => _guard(() => _api.getRide(id));

  Future<Ride> cancelRide(String id) => _guard(() => _api.cancelRide(id));

  Future<List<NearbyDriver>> nearbyDrivers(LatLng around) =>
      _guard(() => _api.nearbyDrivers(around));

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (e) {
      throw mapDioError(e);
    }
  }
}

final rideApiProvider = Provider<RideApi>((ref) => RideApi(ref.watch(httpClientProvider)));

final rideRepositoryProvider = Provider<RideRepository>(
  (ref) => RideRepository(ref.watch(rideApiProvider)),
);
