import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/ride/data/model/ride.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

Map<String, dynamic> rideJson() => {
  'id': 'ride_1',
  'status': 'driver_assigned',
  'category': 'go_ac',
  'pickup': {'id': 'p1', 'name': 'A', 'address': 'a', 'location': {'lat': 33.5, 'lng': 73.1}},
  'destination': {'id': 'p2', 'name': 'B', 'address': 'b', 'location': {'lat': 33.6, 'lng': 73.2}},
  'estimate': {
    'category': 'go_ac', 'fare': 500, 'base_fare': 150, 'distance_fare': 300,
    'time_fare': 50, 'distance_km': 5.2, 'trip_minutes': 16, 'driver_eta_minutes': 5,
  },
  'created_at': '2026-12-10T10:00:00.000Z',
  'driver': {
    'id': 'd1', 'name': 'Ali', 'rating': 4.8, 'car_model': 'Corolla',
    'car_color': 'White', 'plate': 'RIR-1', 'location': {'lat': 33.5, 'lng': 73.1},
  },
};

void main() {
  test('Ride.fromJson reads snake_case JSON with nested models', () {
    final ride = Ride.fromJson(rideJson());
    expect(ride.status, RideStatus.driverAssigned);
    expect(ride.category, RideCategory.goAc);
    expect(ride.driver!.carModel, 'Corolla');
    expect(ride.estimate.driverEtaMinutes, 5);
  });

  test('toJson then fromJson gives an equal ride', () {
    final ride = Ride.fromJson(rideJson());
    expect(Ride.fromJson(ride.toJson()), ride);
  });

  test('driver is optional (no driver while searching)', () {
    final json = rideJson()..remove('driver')..['status'] = 'searching';
    expect(Ride.fromJson(json).driver, isNull);
  });

  test('unknown status throws FormatException', () {
    final json = rideJson()..['status'] = 'flying';
    expect(() => Ride.fromJson(json), throwsFormatException);
  });

  test('missing id throws', () {
    final json = rideJson()..remove('id');
    expect(() => Ride.fromJson(json), throwsA(isA<TypeError>()));
  });
}
