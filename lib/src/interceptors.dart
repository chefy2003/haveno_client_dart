import 'package:grpc/grpc.dart';

/// gRPC [ClientInterceptor] that attaches the Haveno API `password` metadata
/// header to unary and streaming calls when not already provided.
class PasswordAuthInterceptor extends ClientInterceptor {
  /// Optional API password. When `null` or empty, calls pass through unchanged.
  final String? password;

  PasswordAuthInterceptor(this.password);

  CallOptions _withPassword(CallOptions options) {
    final pwd = password;
    if (pwd == null || pwd.isEmpty) return options;
    final alreadySet = options.metadata.keys.any(
      (k) => k.toLowerCase() == 'password',
    );
    if (alreadySet) return options;
    return options.mergedWith(CallOptions(metadata: {'password': pwd}));
  }

  @override
  ResponseFuture<R> interceptUnary<Q, R>(
    ClientMethod<Q, R> method,
    Q request,
    CallOptions options,
    ClientUnaryInvoker<Q, R> invoker,
  ) {
    return invoker(method, request, _withPassword(options));
  }

  @override
  ResponseStream<R> interceptStreaming<Q, R>(
    ClientMethod<Q, R> method,
    Stream<Q> requests,
    CallOptions options,
    ClientStreamingInvoker<Q, R> invoker,
  ) {
    return invoker(method, requests, _withPassword(options));
  }

  @override
  String toString() {
    final hasPassword = password != null && password!.isNotEmpty;
    return 'PasswordAuthInterceptor(hasPassword: $hasPassword)';
  }
}
