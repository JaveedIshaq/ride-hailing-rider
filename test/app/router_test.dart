import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/app/router.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';

import '../features/ride/ui/ride_screens_test.dart' show ride;
import 'package:rider_app/features/ride/domain/ride_status.dart';

void main() {
  const idle = RideFlowState.idle();

  test('not ready -> always splash', () {
    expect(redirectFor(location: '/home', ready: false, flow: idle), '/');
    expect(redirectFor(location: '/', ready: false, flow: idle), isNull);
  });

  test('ready and idle: splash and /ride go home; booking screens stay', () {
    expect(redirectFor(location: '/', ready: true, flow: idle), '/home');
    expect(redirectFor(location: '/ride', ready: true, flow: idle), '/home');
    expect(redirectFor(location: '/home/confirm', ready: true, flow: idle), isNull);
  });

  test('active ride -> always /ride (no second booking)', () {
    final active = RideFlowState.active(ride: ride(RideStatus.searching));
    expect(redirectFor(location: '/home', ready: true, flow: active), '/ride');
    expect(redirectFor(location: '/ride', ready: true, flow: active), isNull);
  });

  test('completed -> summary', () {
    final done = RideFlowState.completed(ride: ride(RideStatus.completed));
    expect(redirectFor(location: '/ride', ready: true, flow: done), '/ride/summary');
  });
}
