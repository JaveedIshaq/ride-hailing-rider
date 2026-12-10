import 'package:rider_app/features/ride/logic/ride_controller.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';

/// A RideController that only returns a fixed state and counts calls,
/// so widget tests check what the UI draws for that state.
class FixedController extends RideController {
  FixedController(this.initial);

  final RideFlowState initial;
  int bookCalls = 0;
  int cancelCalls = 0;

  @override
  RideFlowState build() => initial;

  @override
  Future<void> book() async => bookCalls++;

  @override
  Future<void> cancel() async => cancelCalls++;
}
