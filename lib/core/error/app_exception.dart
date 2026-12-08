/// Every error the UI can show. Each backend turns its own errors into these.
/// To add one: add a class here and a line in [errorText].
sealed class AppException implements Exception {
  const AppException();
}

/// No internet, or the server did not answer in time.
class NetworkException extends AppException {
  const NetworkException();
}

/// The user is not signed in, or the session has expired.
class UnauthorizedException extends AppException {
  const UnauthorizedException();
}

/// The server says a field is missing or wrong.
class ValidationFailedException extends AppException {
  const ValidationFailedException();
}

/// Too many tries in a short time. The user must wait.
class TooManyRequestsException extends AppException {
  const TooManyRequestsException();
}

/// No driver of the chosen category is near the pickup.
class NoDriversException extends AppException {
  const NoDriversException();
}

/// The ride can no longer be cancelled (it is completed or already cancelled).
class RideNotCancellableException extends AppException {
  const RideNotCancellableException();
}

/// The ride was not found on the server.
class RideNotFoundException extends AppException {
  const RideNotFoundException();
}

/// The server answered, but not in the shape we expect.
class InvalidResponseException extends AppException {
  const InvalidResponseException([this.cause]);

  final Object? cause;
}

/// The server had a problem (5xx).
class ServerException extends AppException {
  const ServerException();
}

/// Any other error. [cause] keeps the original error for debugging.
class UnknownAppException extends AppException {
  const UnknownAppException([this.cause]);

  final Object? cause;
}

/// The text for an error. AppException is sealed, so a new error without
/// text will not compile.
String errorText(AppException e) => switch (e) {
  NetworkException() => 'No connection. Check your internet and try again.',
  UnauthorizedException() => 'Your session has ended. Please sign in again.',
  ValidationFailedException() => 'Some details are missing or wrong.',
  TooManyRequestsException() => 'Too many tries. Please wait a moment.',
  NoDriversException() => 'No drivers nearby right now. Try another ride type.',
  RideNotCancellableException() =>
    'This ride is already finished and can’t be cancelled.',
  RideNotFoundException() => 'We couldn’t find this ride.',
  InvalidResponseException() => 'We got an unexpected answer. Please try again.',
  ServerException() => 'Something went wrong on our side. Please try again.',
  UnknownAppException() => 'Something went wrong. Please try again.',
};

/// Makes sure an error is an [AppException]. Any other error becomes unknown.
AppException toAppException(Object error) =>
    error is AppException ? error : UnknownAppException(error);
