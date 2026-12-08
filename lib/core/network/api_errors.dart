import 'dart:io';

import 'package:dio/dio.dart';
import 'package:rider_app/core/error/app_exception.dart';

/// Turns any error from the REST backend into an AppException.
/// A pure function: same error in, same exception out. Easy to test.
///
/// The server sends `{ "code": "...", "message": "..." }` (see README, API).
/// We pick the error by `code` first, then fall back to the status.
AppException mapDioError(Object error) {
  if (error is AppException) return error;
  if (error is SocketException) return const NetworkException();
  if (error is FormatException || error is TypeError) {
    return InvalidResponseException(error);
  }
  if (error is! DioException) return UnknownAppException(error);

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.unknown when error.error is SocketException:
      return const NetworkException();
    case DioExceptionType.unknown when error.error is FormatException:
      return InvalidResponseException(error.error);
    case DioExceptionType.badResponse:
      break;
    default:
      return UnknownAppException(error);
  }

  final data = error.response?.data;
  final code = data is Map ? data['code'] : null;
  final status = error.response?.statusCode ?? 0;

  return switch (code) {
    'unauthorized' => const UnauthorizedException(),
    'validation_failed' => const ValidationFailedException(),
    'too_many_requests' => const TooManyRequestsException(),
    'no_drivers' => const NoDriversException(),
    'ride_not_cancellable' => const RideNotCancellableException(),
    'ride_not_found' => const RideNotFoundException(),
    // No code we know (or not our JSON at all): fall back to the status.
    _ when status == 401 => const UnauthorizedException(),
    _ when status == 404 => const RideNotFoundException(),
    _ when status == 409 => const RideNotCancellableException(),
    _ when status == 422 || status == 400 => const ValidationFailedException(),
    _ when status == 429 => const TooManyRequestsException(),
    _ when status >= 500 => const ServerException(),
    _ => UnknownAppException(error),
  };
}
