import 'package:grpc/grpc.dart';

/// Base exception thrown by [HavenoClient] for all SDK and gRPC errors.
class HavenoException implements Exception {
  /// The logical operation or RPC name where the failure occurred.
  final String operation;

  /// Human-readable error message.
  final String message;

  /// Optional gRPC status code when the error originated from a [GrpcError].
  final int? statusCode;

  /// Underlying error object, if any.
  final Object? cause;

  /// Underlying stack trace, if any.
  final StackTrace? stackTrace;

  const HavenoException(
    this.operation,
    this.message, {
    this.statusCode,
    this.cause,
    this.stackTrace,
  });

  /// Maps any caught error into a specific [HavenoException] subtype.
  factory HavenoException.fromError(
    String operation,
    Object error, [
    StackTrace? stackTrace,
  ]) {
    if (error is HavenoException) return error;

    if (error is GrpcError) {
      final msg = error.message?.isNotEmpty == true
          ? error.message!
          : error.codeName;
      return switch (error.code) {
        StatusCode.unauthenticated => HavenoAuthException(
          operation,
          msg,
          statusCode: error.code,
          cause: error,
          stackTrace: stackTrace,
        ),
        StatusCode.permissionDenied => HavenoPermissionException(
          operation,
          msg,
          statusCode: error.code,
          cause: error,
          stackTrace: stackTrace,
        ),
        StatusCode.notFound => HavenoNotFoundException(
          operation,
          msg,
          statusCode: error.code,
          cause: error,
          stackTrace: stackTrace,
        ),
        StatusCode.invalidArgument ||
        StatusCode.failedPrecondition ||
        StatusCode.outOfRange => HavenoInvalidArgumentException(
          operation,
          msg,
          statusCode: error.code,
          cause: error,
          stackTrace: stackTrace,
        ),
        StatusCode.deadlineExceeded => HavenoTimeoutException(
          operation,
          msg,
          statusCode: error.code,
          cause: error,
          stackTrace: stackTrace,
        ),
        StatusCode.unavailable => HavenoUnavailableException(
          operation,
          msg,
          statusCode: error.code,
          cause: error,
          stackTrace: stackTrace,
        ),
        StatusCode.alreadyExists => HavenoAlreadyExistsException(
          operation,
          msg,
          statusCode: error.code,
          cause: error,
          stackTrace: stackTrace,
        ),
        StatusCode.cancelled => HavenoCancelledException(
          operation,
          msg,
          statusCode: error.code,
          cause: error,
          stackTrace: stackTrace,
        ),
        _ => HavenoException(
          operation,
          msg,
          statusCode: error.code,
          cause: error,
          stackTrace: stackTrace,
        ),
      };
    }

    return HavenoException(
      operation,
      error.toString(),
      cause: error,
      stackTrace: stackTrace,
    );
  }

  /// Whether this error is generally safe to retry for idempotent RPCs.
  bool get isTransient =>
      statusCode == StatusCode.unavailable ||
      statusCode == StatusCode.deadlineExceeded ||
      statusCode == StatusCode.resourceExhausted;

  @override
  String toString() {
    final codePart = statusCode != null ? ' (gRPC code $statusCode)' : '';
    return '$runtimeType [$operation]$codePart: $message';
  }
}

/// Thrown when the daemon rejects authentication (`UNAUTHENTICATED`).
class HavenoAuthException extends HavenoException {
  const HavenoAuthException(
    super.operation,
    super.message, {
    super.statusCode,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when the caller lacks permission (`PERMISSION_DENIED`).
class HavenoPermissionException extends HavenoException {
  const HavenoPermissionException(
    super.operation,
    super.message, {
    super.statusCode,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when the requested resource does not exist (`NOT_FOUND`).
class HavenoNotFoundException extends HavenoException {
  const HavenoNotFoundException(
    super.operation,
    super.message, {
    super.statusCode,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown on invalid inputs or preconditions.
class HavenoInvalidArgumentException extends HavenoException {
  const HavenoInvalidArgumentException(
    super.operation,
    super.message, {
    super.statusCode,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when the resource already exists (`ALREADY_EXISTS`).
class HavenoAlreadyExistsException extends HavenoException {
  const HavenoAlreadyExistsException(
    super.operation,
    super.message, {
    super.statusCode,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when a request exceeds its timeout (`DEADLINE_EXCEEDED`).
class HavenoTimeoutException extends HavenoException {
  const HavenoTimeoutException(
    super.operation,
    super.message, {
    super.statusCode,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when the Haveno daemon is unreachable (`UNAVAILABLE`).
class HavenoUnavailableException extends HavenoException {
  const HavenoUnavailableException(
    super.operation,
    super.message, {
    super.statusCode,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when a request is cancelled (`CANCELLED`).
class HavenoCancelledException extends HavenoException {
  const HavenoCancelledException(
    super.operation,
    super.message, {
    super.statusCode,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when a method is called after [HavenoClient.disconnect].
class HavenoDisposedException extends HavenoException {
  const HavenoDisposedException(String operation)
    : super(operation, 'HavenoClient has already been disconnected.');
}
