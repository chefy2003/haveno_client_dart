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
    if (options.metadata.containsKey('password')) return options;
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
}
