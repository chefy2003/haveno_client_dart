import 'package:grpc/grpc.dart';

/// Configuration options for [HavenoClient].
class HavenoClientConfig {
  /// Hostname or IP address of the Haveno gRPC daemon.
  final String host;

  /// Port of the Haveno gRPC daemon.
  final int port;

  /// Optional API password sent in gRPC request metadata under `password`.
  final String? apiPassword;

  /// Transport credentials. Defaults to insecure (plain TCP) when [useTls] is
  /// false, or standard system-CA TLS when [useTls] is true.
  final ChannelCredentials? credentials;

  /// Convenience toggle to use standard TLS when [credentials] is omitted.
  final bool useTls;

  /// Optional authority override for TLS hostname verification.
  final String? authority;

  /// Default timeout applied to unary gRPC calls.
  final Duration defaultTimeout;

  /// Maximum number of retries for idempotent calls that fail with transient
  /// errors (such as `UNAVAILABLE` or `DEADLINE_EXCEEDED`).
  final int maxRetries;

  /// Base delay for exponential backoff between retries.
  final Duration retryBaseDelay;

  /// Optional channel connection timeout.
  final Duration? connectionTimeout;

  /// Optional channel idle timeout.
  final Duration? idleTimeout;

  /// Optional extra gRPC client interceptors appended after password auth.
  final List<ClientInterceptor> interceptors;

  const HavenoClientConfig({
    this.host = 'localhost',
    this.port = 9092,
    this.apiPassword,
    this.credentials,
    this.useTls = false,
    this.authority,
    this.defaultTimeout = const Duration(seconds: 30),
    this.maxRetries = 2,
    this.retryBaseDelay = const Duration(milliseconds: 200),
    this.connectionTimeout,
    this.idleTimeout,
    this.interceptors = const [],
  }) : assert(port > 0 && port <= 65535, 'port must be between 1 and 65535'),
       assert(maxRetries >= 0, 'maxRetries must be non-negative');

  /// Resolves the effective [ChannelCredentials].
  ChannelCredentials get effectiveCredentials =>
      credentials ??
      (useTls
          ? ChannelCredentials.secure(authority: authority)
          : const ChannelCredentials.insecure());

  /// Builds gRPC [ChannelOptions] from this configuration.
  ChannelOptions toChannelOptions() => ChannelOptions(
    credentials: effectiveCredentials,
    connectionTimeout: connectionTimeout ?? defaultTimeout,
    idleTimeout: idleTimeout ?? const Duration(minutes: 5),
  );
}
