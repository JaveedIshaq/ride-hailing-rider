import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/config/env.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/core/network/retry_interceptor.dart';
import 'package:rider_app/core/storage/secure_storage.dart';

/// Builds the one Dio the app uses (see the API section of the README).
///
/// - Every request sends and asks for JSON.
/// - An interceptor adds `Authorization: Bearer <token>` when a token is saved.
/// - [onUnauthorized] runs when a request that sent a token gets 401:
///   the token no longer works, so the session has ended.
/// - A RetryInterceptor retries safe requests on network errors and 5xx.
/// - [adapter]: the MockRideServer in fake mode; null = the real network.
Dio createHttpClient({
  required String baseUrl,
  required SecureStorage storage,
  void Function()? onUnauthorized,
  HttpClientAdapter? adapter,
  Future<void> Function(Duration)? retrySleep,
}) {
  final dio = Dio(
    BaseOptions(
      // Paths are relative ('rides'), so the base must end with '/':
      // '.../api' + 'rides' would otherwise resolve to '.../rides'.
      baseUrl: baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: {Headers.acceptHeader: Headers.jsonContentType},
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;
  // Order matters: auth adds the token, then retry may resend the request.
  dio.interceptors
    ..add(_AuthInterceptor(storage, onUnauthorized))
    ..add(RetryInterceptor(dio, sleep: retrySleep));
  return dio;
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._storage, this._onUnauthorized);

  final SecureStorage _storage;
  final void Function()? _onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.readToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // A wrong password on login is also 401, but login sends no token.
    final sentToken = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && sentToken) _onUnauthorized?.call();
    handler.next(err);
  }
}

/// Emits when a request with a token gets 401: the session has ended.
/// RestAuthApi listens to it.
final unauthorizedEventsProvider = Provider<StreamController<void>>((ref) {
  final events = StreamController<void>.broadcast();
  ref.onDispose(events.close);
  return events;
});

/// The app's Dio. In fake mode its adapter is the in-app MockRideServer,
/// so every interceptor still runs.
final httpClientProvider = Provider<Dio>((ref) {
  final events = ref.watch(unauthorizedEventsProvider);
  return createHttpClient(
    baseUrl: Env.apiBaseUrl,
    storage: ref.watch(secureStorageProvider),
    onUnauthorized: () => events.add(null),
    adapter: Env.backend == Backend.fake ? ref.watch(mockRideServerProvider) : null,
  );
});
