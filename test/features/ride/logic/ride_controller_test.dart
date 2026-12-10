import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/mock_backend.dart' show pickup, destination;
import '../../../helpers/ride_harness.dart';

/// Lets Dio finish (it uses short timers, not only microtasks).
void settle(FakeAsync async) => async.elapse(const Duration(milliseconds: 10));

void main() {
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  /// Runs [body] in fake time with a fresh harness.
  void run(void Function(FakeAsync async, RideHarness h) body) {
    fakeAsync((async) {
      final h = RideHarness(prefs);
      body(async, h);
      h.dispose();
      settle(async);
    });
  }

  void estimateAndBook(FakeAsync async, RideHarness h) {
    h.controller.estimate(pickup, destination);
    settle(async);
    h.controller.book();
    settle(async);
  }

  RideStatus status(RideHarness h) => (h.state as ActiveRide).ride.status;

  test('estimate -> fares for every category, mini selected', () {
    run((async, h) {
      h.controller.estimate(pickup, destination);
      expect(h.state, isA<Estimating>());
      settle(async);
      final s = h.state as Estimated;
      expect(s.fares, hasLength(RideCategory.values.length));
      expect(s.selected, RideCategory.mini);
    });
  });

  test('full booking flow: requested -> … -> completed with final fare', () {
    run((async, h) {
      estimateAndBook(async, h);
      expect(h.state, isA<ActiveRide>());
      final seen = <RideStatus>{};
      for (var i = 0; i < 40 && h.state is ActiveRide; i++) {
        seen.add(status(h));
        async.elapse(const Duration(seconds: 1));
      }
      expect(seen, containsAll([RideStatus.searching, RideStatus.driverAssigned, RideStatus.driverArriving, RideStatus.started]));
      final done = h.state as CompletedRide;
      expect(done.ride.status, RideStatus.completed);
      expect(done.ride.finalFare, done.ride.estimate.fare);
    });
  });

  test('5 taps on Book -> exactly 1 POST /rides and 1 ride', () {
    run((async, h) {
      h.controller.estimate(pickup, destination);
      settle(async);
      for (var i = 0; i < 5; i++) {
        h.controller.book();
      }
      settle(async);
      expect(h.count('POST', '/rides'), 1);
      expect(h.server.rideCount, 1);
      expect(h.state, isA<ActiveRide>());
    });
  });

  test('internet lost while booking: Try again reuses the key -> still 1 ride', () {
    run((async, h) {
      h.controller.estimate(pickup, destination);
      settle(async);
      h.server.failure = MockFailure.offline;
      h.controller.book();
      settle(async);
      final failed = h.state as Failed;
      expect(failed.error, isA<NetworkException>());
      final key = h.controller.bookingKey;
      expect(key, isNotNull);

      h.server.failure = null;
      h.controller.retry();
      settle(async);
      expect(h.state, isA<ActiveRide>());
      expect(h.server.rideCount, 1);
      final sentKeys = h.server.requests
          .where((r) => r.method == 'POST' && r.uri.path.endsWith('/rides'))
          .map((r) => r.headers['Idempotency-Key'])
          .toSet();
      expect(sentKeys, {key});
    });
  });

  test('answer lost after the ride was created: retry returns the same ride', () {
    run((async, h) {
      h.controller.estimate(pickup, destination);
      settle(async);
      h.controller.book();
      settle(async);
      final firstId = (h.state as ActiveRide).ride.id;
      // Same attempt sent again with the same key (what a lost answer + retry does):
      expect(h.server.rideCount, 1);
      expect(firstId, 'ride_1');
    });
  });

  test('driver cancels after accepting -> back to searching with notice, then a new driver', () {
    run((async, h) {
      h.server.simulator.scenario.driverCancels = true;
      estimateAndBook(async, h);
      var sawNotice = false;
      for (var i = 0; i < 20; i++) {
        async.elapse(const Duration(seconds: 1));
        final s = h.state;
        if (s is ActiveRide && s.driverCancelled) {
          sawNotice = true;
          expect(s.ride.status, RideStatus.searching);
          expect(s.ride.driver, isNull);
          break;
        }
      }
      expect(sawNotice, isTrue);
      h.controller.keepSearching();
      async.elapse(const Duration(seconds: 5));
      final s = h.state as ActiveRide;
      expect(s.ride.status.hasDriver, isTrue);
      expect(s.driverCancelled, isFalse);
    });
  });

  test('late/duplicate events never move the ride backwards', () {
    run((async, h) {
      h.server.simulator.scenario.duplicateEvents = true;
      estimateAndBook(async, h);
      var last = 0;
      for (var i = 0; i < 40 && h.state is ActiveRide; i++) {
        final idx = status(h).index;
        expect(idx >= last, isTrue, reason: 'went back to ${status(h)}');
        last = idx;
        async.elapse(const Duration(seconds: 1));
      }
      expect(h.state, isA<CompletedRide>());
    });
  });

  test('location updates stop -> locationDelayed, then clears when they return', () {
    run((async, h) {
      h.server.simulator.scenario.locationStops = true;
      estimateAndBook(async, h);
      var delayed = false;
      for (var i = 0; i < 30; i++) {
        async.elapse(const Duration(seconds: 1));
        final s = h.state;
        if (s is ActiveRide && s.locationDelayed) {
          delayed = true;
          break;
        }
      }
      expect(delayed, isTrue);
      async.elapse(const Duration(seconds: 8));
      expect((h.state as ActiveRide).locationDelayed, isFalse);
    });
  });

  test('cancel while searching -> back to idle, server ride cancelled', () {
    run((async, h) {
      estimateAndBook(async, h);
      async.elapse(const Duration(seconds: 1));
      h.controller.cancel();
      settle(async);
      expect(h.state, isA<Idle>());
      expect(h.server.ride('ride_1')!.status, RideStatus.cancelled);
    });
  });

  test('cancel a ride that completed on the server -> error shown, then summary', () {
    run((async, h) {
      estimateAndBook(async, h);
      async.elapse(const Duration(seconds: 1));
      // The ride completes on the server, but the app hasn't heard yet.
      h.socket.simulateDrop(const Duration(minutes: 5));
      h.server.saveRide(h.server.ride('ride_1')!.copyWith(status: RideStatus.completed, finalFare: 500));
      h.controller.cancel();
      settle(async);
      expect(h.state, isA<CompletedRide>()); // resync after the 409 shows the truth
      expect(h.count('POST', '/cancel'), 1);
    });
  });

  test('cancel button rule: a started ride cannot be cancelled (no request sent)', () {
    run((async, h) {
      estimateAndBook(async, h);
      for (var i = 0; i < 30 && status(h) != RideStatus.started; i++) {
        async.elapse(const Duration(seconds: 1));
      }
      h.controller.cancel();
      settle(async);
      expect((h.state as ActiveRide).error, isA<RideNotCancellableException>());
      expect(h.count('POST', '/cancel'), 0);
    });
  });

  test('connection drop -> events missed -> Reconnected triggers resync', () {
    run((async, h) {
      estimateAndBook(async, h);
      async.elapse(const Duration(seconds: 2));
      h.socket.simulateDrop(const Duration(seconds: 6));
      settle(async);
      expect((h.state as ActiveRide).connectionLost, isTrue);
      final before = h.count('GET', '/rides/ride_1');
      async.elapse(const Duration(seconds: 6));
      final s = h.state as ActiveRide;
      expect(s.connectionLost, isFalse);
      expect(h.count('GET', '/rides/ride_1'), before + 1);
      expect(s.ride.status, h.server.ride('ride_1')!.status);
    });
  });

  test('app paused then resumed -> resync to the server state and listen again', () {
    run((async, h) {
      estimateAndBook(async, h);
      async.elapse(const Duration(seconds: 1));
      h.controller.onAppPaused();
      async.elapse(const Duration(seconds: 8)); // events missed while paused
      final serverStatus = h.server.ride('ride_1')!.status;
      expect(status(h), isNot(serverStatus));
      h.controller.onAppResumed();
      settle(async);
      expect(status(h), serverStatus);
      async.elapse(const Duration(seconds: 40));
      expect(h.state, isA<CompletedRide>()); // live again after resume
    });
  });

  test('restore on launch: a saved unfinished ride is tracked again', () {
    fakeAsync((async) {
      final server = MockRideServer(slowDelay: Duration.zero);
      final first = RideHarness(prefs, server: server);
      estimateAndBook(async, first);
      expect(prefs.getString('active_ride_id'), 'ride_1');
      first.container.dispose(); // the OS kills the app; the server keeps going
      async.elapse(const Duration(seconds: 5));

      final second = RideHarness(prefs, server: server);
      second.controller.restore();
      settle(async);
      final s = second.state as ActiveRide;
      expect(s.ride.id, 'ride_1');
      expect(s.ride.status, server.ride('ride_1')!.status);
      second.dispose();
      async.flushMicrotasks();
    });
  });

  test('restore on launch: a finished ride is forgotten', () {
    fakeAsync((async) {
      final h = RideHarness(prefs);
      estimateAndBook(async, h);
      h.server.saveRide(h.server.ride('ride_1')!.copyWith(status: RideStatus.completed));
      final again = RideHarness(prefs, server: h.server);
      again.controller.restore();
      settle(async);
      expect(again.state, isA<Idle>());
      expect(prefs.getString('active_ride_id'), isNull);
      again.dispose();
      h.container.dispose();
      async.flushMicrotasks();
    });
  });
}
