import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';

void main() {
  const calc = FareCalculator();

  group('FareCalculator.fare', () {
    test('adds base, distance and time', () {
      // Mini: 120 + 7.4 × 40 (296) + 22 × 5 (110) = 526
      final fare = calc.fare(category: RideCategory.mini, distanceKm: 7.4, durationMinutes: 22);
      expect(fare.base, 120);
      expect(fare.distance, 296);
      expect(fare.time, 110);
      expect(fare.total, 526);
    });

    test('a very short trip costs the minimum fare', () {
      final fare = calc.fare(category: RideCategory.mini, distanceKm: 0.5, durationMinutes: 2);
      expect(fare.total, 250);
    });

    test('surge multiplies the total', () {
      final normal = calc.fare(category: RideCategory.mini, distanceKm: 10, durationMinutes: 30);
      final surged = calc.fare(category: RideCategory.mini, distanceKm: 10, durationMinutes: 30, surge: 1.5);
      expect(surged.total, (normal.total * 1.5).round());
    });

    test('categories are ordered by price for the same trip', () {
      int total(RideCategory c) => calc.fare(category: c, distanceKm: 7, durationMinutes: 20).total;
      expect(total(RideCategory.bike), lessThan(total(RideCategory.mini)));
      expect(total(RideCategory.mini), lessThan(total(RideCategory.goAc)));
      expect(total(RideCategory.goAc), lessThan(total(RideCategory.business)));
    });

    test('rejects negative distance or time', () {
      expect(() => calc.fare(category: RideCategory.mini, distanceKm: -1, durationMinutes: 5), throwsArgumentError);
      expect(() => calc.fare(category: RideCategory.mini, distanceKm: 1, durationMinutes: -5), throwsArgumentError);
    });

    test('rejects surge outside 1.0–3.0', () {
      expect(() => calc.fare(category: RideCategory.mini, distanceKm: 1, durationMinutes: 5, surge: 0.5), throwsArgumentError);
      expect(() => calc.fare(category: RideCategory.mini, distanceKm: 1, durationMinutes: 5, surge: 4), throwsArgumentError);
    });
  });

  group('trip time and distance', () {
    test('tripMinutes uses city speed and is at least 1', () {
      expect(calc.tripMinutes(10), 30); // 10 km at 20 km/h
      expect(calc.tripMinutes(0), 1);
    });

    test('distanceKm is about right for a known pair (Lahore: DHA → Johar Town)', () {
      final km = distanceKm(31.4697, 74.4093, 31.4676, 74.2665);
      expect(km, closeTo(13.5, 0.5));
    });

    test('distanceKm is zero for the same point', () {
      expect(distanceKm(31.5, 74.3, 31.5, 74.3), 0);
    });
  });
}
