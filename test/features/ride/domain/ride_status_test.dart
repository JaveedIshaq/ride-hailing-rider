import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

void main() {
  group('RideStatus transitions', () {
    test('happy path is allowed step by step', () {
      const path = [
        RideStatus.requested,
        RideStatus.searching,
        RideStatus.driverAssigned,
        RideStatus.driverArriving,
        RideStatus.started,
        RideStatus.completed,
      ];
      for (var i = 0; i < path.length - 1; i++) {
        expect(path[i].canMoveTo(path[i + 1]), isTrue, reason: '${path[i]} → ${path[i + 1]}');
      }
    });

    test('a repeated status is allowed (duplicate events are harmless)', () {
      for (final s in RideStatus.values) {
        expect(s.canMoveTo(s), isTrue);
      }
    });

    test('driver cancel after accepting goes back to searching', () {
      expect(RideStatus.driverAssigned.canMoveTo(RideStatus.searching), isTrue);
      expect(RideStatus.driverArriving.canMoveTo(RideStatus.searching), isTrue);
    });

    test('a finished ride never changes again', () {
      for (final next in RideStatus.values) {
        if (next == RideStatus.completed) continue;
        expect(RideStatus.completed.canMoveTo(next), isFalse, reason: 'completed → $next');
      }
      for (final next in RideStatus.values) {
        if (next == RideStatus.cancelled) continue;
        expect(RideStatus.cancelled.canMoveTo(next), isFalse, reason: 'cancelled → $next');
      }
    });

    test('a late event cannot move the ride backwards', () {
      expect(RideStatus.started.canMoveTo(RideStatus.driverArriving), isFalse);
      expect(RideStatus.started.canMoveTo(RideStatus.searching), isFalse);
      expect(RideStatus.driverArriving.canMoveTo(RideStatus.driverAssigned), isFalse);
    });

    test('statuses cannot be skipped from searching to started', () {
      expect(RideStatus.searching.canMoveTo(RideStatus.started), isFalse);
      expect(RideStatus.searching.canMoveTo(RideStatus.completed), isFalse);
    });
  });

  group('RideStatus.canCancel', () {
    test('only before the trip starts', () {
      expect(RideStatus.requested.canCancel, isTrue);
      expect(RideStatus.searching.canCancel, isTrue);
      expect(RideStatus.driverAssigned.canCancel, isTrue);
      expect(RideStatus.driverArriving.canCancel, isTrue);
      expect(RideStatus.started.canCancel, isFalse);
      expect(RideStatus.completed.canCancel, isFalse);
      expect(RideStatus.cancelled.canCancel, isFalse);
    });
  });

  group('RideStatus wire names', () {
    test('round-trip every status', () {
      for (final s in RideStatus.values) {
        expect(RideStatus.fromWire(s.wire), s);
      }
    });

    test('an unknown name is a FormatException, not a crash later', () {
      expect(() => RideStatus.fromWire('teleported'), throwsFormatException);
    });
  });
}
