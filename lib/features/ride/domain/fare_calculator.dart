import 'dart:math' as math;

/// The ride types the rider can choose.
enum RideCategory {
  bike('bike', 'Bike', 1),
  mini('mini', 'Mini', 4),
  goAc('go_ac', 'Go AC', 4),
  business('business', 'Business', 4);

  const RideCategory(this.wire, this.label, this.seats);

  final String wire;
  final String label;
  final int seats;

  static RideCategory fromWire(String value) => RideCategory.values.firstWhere(
    (c) => c.wire == value,
    orElse: () => throw FormatException('Unknown ride category: $value'),
  );
}

/// Prices for one category, in whole rupees (PKR).
class FareRule {
  const FareRule({
    required this.baseFare,
    required this.perKm,
    required this.perMinute,
    required this.minimumFare,
  });

  final int baseFare;
  final double perKm;
  final double perMinute;
  final int minimumFare;
}

/// The parts of a fare, so the UI can show how the total was made.
class FareBreakdown {
  const FareBreakdown({
    required this.base,
    required this.distance,
    required this.time,
    required this.total,
  });

  final int base;
  final int distance;
  final int time;

  /// base + distance + time, raised to the minimum fare, times surge.
  final int total;
}

/// Pure fare and trip-time math. No Flutter, no network: easy to test, and
/// the mock server uses the same code, so estimates and final fares agree.
class FareCalculator {
  const FareCalculator({this.rules = defaultRules, this.citySpeedKmh = 20});

  final Map<RideCategory, FareRule> rules;

  /// Average city speed, used to turn distance into trip minutes.
  final double citySpeedKmh;

  static const defaultRules = <RideCategory, FareRule>{
    RideCategory.bike: FareRule(baseFare: 50, perKm: 16, perMinute: 2, minimumFare: 100),
    RideCategory.mini: FareRule(baseFare: 120, perKm: 40, perMinute: 5, minimumFare: 250),
    RideCategory.goAc: FareRule(baseFare: 150, perKm: 52, perMinute: 6, minimumFare: 320),
    RideCategory.business: FareRule(baseFare: 250, perKm: 85, perMinute: 10, minimumFare: 600),
  };

  /// The fare for a trip. [surge] is 1.0 normally, up to 3.0 at peak times.
  FareBreakdown fare({
    required RideCategory category,
    required double distanceKm,
    required int durationMinutes,
    double surge = 1.0,
  }) {
    if (distanceKm < 0 || durationMinutes < 0) {
      throw ArgumentError('Distance and duration must not be negative');
    }
    if (surge < 1.0 || surge > 3.0) {
      throw ArgumentError.value(surge, 'surge', 'must be between 1.0 and 3.0');
    }
    final rule = rules[category]!;
    final distance = (distanceKm * rule.perKm).round();
    final time = (durationMinutes * rule.perMinute).round();
    final subtotal = math.max(rule.baseFare + distance + time, rule.minimumFare);
    return FareBreakdown(
      base: rule.baseFare,
      distance: distance,
      time: time,
      total: (subtotal * surge).round(),
    );
  }

  /// Trip minutes for a distance at city speed. At least 1 minute.
  int tripMinutes(double distanceKm) =>
      math.max(1, (distanceKm / citySpeedKmh * 60).round());
}

/// Straight-line distance in km between two points (haversine).
/// Real routes are longer; a routing API would replace this in production.
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
  return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}
