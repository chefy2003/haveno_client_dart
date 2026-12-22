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
  /// false (only permitted for loopback hosts unless [allowInsecureRemote] is
  /// `true`), or standard system-CA TLS when [useTls] is true.
  final ChannelCredentials? credentials;

  /// Convenience toggle to use standard TLS when [credentials] is omitted.
  final bool useTls;

  /// Explicit opt-in required to use plaintext gRPC against a non-loopback
  /// [host]. Defaults to `false` to prevent accidental cleartext transmission
  /// of API passwords, wallet credentials, or Monero seeds.
  final bool allowInsecureRemote;

  /// Optional authority override for TLS hostname verification.
  final String? authority;

  /// Default timeout applied to unary gRPC calls.
  final Duration defaultTimeout;

  /// Maximum number of retries for idempotent calls that fail with transient
  /// errors (such as `UNAVAILABLE` or `DEADLINE_EXCEEDED`).
  final int maxRetries;

  /// Base delay for exponential backoff between retries.
  final Duration retryBaseDelay;

  /// Maximum backoff delay cap between retry attempts.
  final Duration maxRetryDelay;

  /// Optional channel connection timeout.
  final Duration? connectionTimeout;

  /// Optional channel idle timeout.
  final Duration? idleTimeout;

  /// Optional extra gRPC client interceptors appended after password auth.
  final List<ClientInterceptor> interceptors;

  HavenoClientConfig({
    this.host = 'localhost',
    this.port = 9092,
    this.apiPassword,
    this.credentials,
    this.useTls = false,
    this.allowInsecureRemote = false,
    this.authority,
    this.defaultTimeout = const Duration(seconds: 30),
    this.maxRetries = 2,
    this.retryBaseDelay = const Duration(milliseconds: 200),
    this.maxRetryDelay = const Duration(seconds: 10),
    this.connectionTimeout,
    this.idleTimeout,
    this.interceptors = const [],
  }) {
    if (host.trim().isEmpty) {
      throw ArgumentError.value(host, 'host', 'must not be empty');
    }
    if (port < 1 || port > 65535) {
      throw RangeError.range(port, 1, 65535, 'port');
    }
    if (maxRetries < 0 || maxRetries > 10) {
      throw RangeError.range(maxRetries, 0, 10, 'maxRetries');
    }
    if (defaultTimeout <= Duration.zero) {
      throw ArgumentError.value(
        defaultTimeout,
        'defaultTimeout',
        'must be positive',
      );
    }
    if (retryBaseDelay.isNegative) {
      throw ArgumentError.value(
        retryBaseDelay,
        'retryBaseDelay',
        'must not be negative',
      );
    }
    if (maxRetryDelay.isNegative) {
      throw ArgumentError.value(
        maxRetryDelay,
        'maxRetryDelay',
        'must not be negative',
      );
    }
    if (!effectiveCredentials.isSecure &&
        !isLoopbackHost(host) &&
        !allowInsecureRemote) {
      throw ArgumentError(
        'Refusing insecure plaintext gRPC connection to non-loopback host '
        '"$host". Enable useTls: true, supply custom ChannelCredentials, or '
        'explicitly set allowInsecureRemote: true (not recommended).',
      );
    }
  }

  /// Returns `true` when [host] refers to a local loopback interface.
  static bool isLoopbackHost(String host) {
    final normalized = host.trim().toLowerCase();
    return normalized == 'localhost' ||
        normalized == '::1' ||
        normalized == '[::1]' ||
        normalized == '127.0.0.1' ||
        normalized.startsWith('127.');
  }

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

  @override
  String toString() {
    final hasPassword = apiPassword != null && apiPassword!.isNotEmpty;
    return 'HavenoClientConfig(host: $host, port: $port, '
        'secure: ${effectiveCredentials.isSecure}, '
        'hasApiPassword: $hasPassword, '
        'timeout: $defaultTimeout, maxRetries: $maxRetries)';
  }
}
