import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';

/// Sends a failed request again, but only when that is safe and useful.
///
/// Retry when:   timeout, no connection, or 5xx (the problem may pass).
/// Never when:   4xx (the request itself is wrong; same answer every time)
///               or the server's JSON was bad.
/// Only for:     GET (it only reads), or POST with an Idempotency-Key
///               (the server returns the first result, so no duplicate ride).
///
/// Waits longer each time (exponential backoff) with a little random jitter,
/// so many phones coming back online don't hit the server at the same moment.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this._dio, {
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 500),
    Future<void> Function(Duration)? sleep,
    math.Random? random,
  }) : _sleep = sleep ?? Future<void>.delayed,
       _random = random ?? math.Random();

  final Dio _dio;
  final int maxRetries;
  final Duration baseDelay;
  final Future<void> Function(Duration) _sleep;
  final math.Random _random;

  static const _attemptKey = 'retry_attempt';

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    if (attempt >= maxRetries || !shouldRetry(err)) return handler.next(err);

    await _sleep(delayFor(attempt));
    options.extra[_attemptKey] = attempt + 1;
    try {
      // Same options, so the same headers: the same Idempotency-Key goes again.
      handler.resolve(await _dio.fetch<Object?>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// 0.5 s, 1 s, 2 s, … plus up to 20% jitter.
  Duration delayFor(int attempt) {
    final ms = baseDelay.inMilliseconds * math.pow(2, attempt);
    final jitter = ms * 0.2 * _random.nextDouble();
    return Duration(milliseconds: (ms + jitter).round());
  }

  static bool shouldRetry(DioException err) {
    if (!isSafeToRepeat(err.requestOptions)) return false;
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => (err.response?.statusCode ?? 0) >= 500,
      DioExceptionType.unknown => err.error is SocketException,
      _ => false,
    };
  }

  static bool isSafeToRepeat(RequestOptions options) {
    final method = options.method.toUpperCase();
    if (method == 'GET') return true;
    if (method != 'POST') return false;
    return options.headers.keys.any((k) => k.toLowerCase() == 'idempotency-key');
  }
}
