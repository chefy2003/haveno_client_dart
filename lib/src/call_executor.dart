import 'dart:async';
import 'dart:math' as math;

import 'package:grpc/grpc.dart';

import 'config.dart';
import 'exceptions.dart';

/// Executes gRPC unary and streaming calls with disposed guards, timeouts,
/// optional retries for idempotent operations, and typed error mapping.
class HavenoCallExecutor {
  final HavenoClientConfig config;
  final bool Function() _isDisposed;

  const HavenoCallExecutor(this.config, this._isDisposed);

  /// Merges per-call [options] with the client's default timeout.
  CallOptions resolveOptions(CallOptions? options) {
    final base = CallOptions(timeout: config.defaultTimeout);
    return options == null ? base : base.mergedWith(options);
  }

  /// Runs a unary gRPC call with optional exponential-backoff retries.
  ///
  /// Only idempotent read operations should set [retryable] to `true`.
  Future<T> runUnary<T>(
    String operation,
    Future<T> Function(CallOptions options) call, {
    CallOptions? options,
    bool retryable = false,
  }) async {
    _ensureNotDisposed(operation);
    final effectiveOptions = resolveOptions(options);
    final attempts = retryable ? config.maxRetries + 1 : 1;

    for (var attempt = 1; attempt <= attempts; attempt++) {
      try {
        return await call(effectiveOptions);
      } catch (e, st) {
        final mapped = HavenoException.fromError(operation, e, st);
        final canRetry = retryable && mapped.isTransient && attempt < attempts;
        if (!canRetry) throw mapped;
        final factor = math.pow(2, attempt - 1).toInt();
        final computed = config.retryBaseDelay * factor;
        final delay = computed > config.maxRetryDelay
            ? config.maxRetryDelay
            : computed;
        await Future<void>.delayed(delay);
        _ensureNotDisposed(operation);
      }
    }

    throw HavenoException(operation, 'Exhausted retry attempts.');
  }

  /// Runs a server-streaming gRPC call and maps stream errors to
  /// [HavenoException]. Streaming calls do not enforce the unary timeout by
  /// default unless specified in [options].
  Stream<T> runStream<T>(
    String operation,
    Stream<T> Function(CallOptions options) call, {
    CallOptions? options,
  }) {
    _ensureNotDisposed(operation);
    final effectiveOptions = options ?? CallOptions();
    try {
      return call(effectiveOptions).handleError((Object e, StackTrace st) {
        throw HavenoException.fromError(operation, e, st);
      });
    } catch (e, st) {
      throw HavenoException.fromError(operation, e, st);
    }
  }

  void _ensureNotDisposed(String operation) {
    if (_isDisposed()) {
      throw HavenoDisposedException(operation);
    }
  }
}
