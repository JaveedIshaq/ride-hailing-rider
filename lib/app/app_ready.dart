import 'package:flutter_riverpod/flutter_riverpod.dart';

/// False until the splash screen has finished its start-up work.
class AppReady extends Notifier<bool> {
  @override
  bool build() => false;

  void ready() => state = true;
}

final appReadyProvider = NotifierProvider<AppReady, bool>(AppReady.new);
