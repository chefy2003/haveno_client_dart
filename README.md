# haveno_client_dart

Production-hardened Dart gRPC SDK for the **Haveno** P2P Monero exchange daemon.

## Features

- **Full API coverage:** all **15 gRPC services (81 RPCs)** wired over a single shared `ClientChannel`:
  - `systemApi` (`GetVersion`, `Help`, `GetTradeStatistics`, `ShutdownServer`)
  - `accountApi` (10 RPCs, incl. `backupAccount` stream)
  - `walletsApi` (15 RPCs)
  - `offersApi` (9 RPCs)
  - `tradesApi` (9 RPCs)
  - `paymentAccountsApi` (9 RPCs)
  - `priceApi` (3 RPCs)
  - `disputesApi` (5 RPCs)
  - `disputeAgentsApi` (2 RPCs)
  - `notificationsApi` (2 RPCs, incl. `registerNotificationListener` stream)
  - `xmrConnectionsApi` (9 RPCs)
  - `xmrNodeApi` (4 RPCs)
- **Built-in auth:** automatic `password` gRPC metadata via `PasswordAuthInterceptor` on both unary and streaming calls.
- **Transport security:** optional TLS / custom `ChannelCredentials`.
- **Resilience:** default per-call timeouts, safe exponential-backoff retries on transient errors (`UNAVAILABLE`, `DEADLINE_EXCEEDED`, `RESOURCE_EXHAUSTED`) for idempotent read calls only, and idempotent `disconnect()` / `terminate()`.
- **Typed errors:** `HavenoException` hierarchy mapped cleanly from `GrpcError` status codes (`HavenoAuthException`, `HavenoNotFoundException`, `HavenoUnavailableException`, `HavenoTimeoutException`, `HavenoDisposedException`, etc.).
- **Clean exports:** protobuf requests, replies, and enums are re-exported directly from `package:haveno_client_dart/haveno_client_dart.dart`.
- **Backward compatible:** all raw generated gRPC stubs (`version`, `wallets`, `offers`, `trades`, `account`, `price`, `disputes`, `paymentAccounts`, plus the previously missing 7 stubs) remain accessible with auth attached.

## Quick Start

```dart
import 'package:haveno_client_dart/haveno_client_dart.dart';

Future<void> main() async {
  final client = HavenoClient(
    host: '127.0.0.1',
    port: 9998,
    apiPassword: 'your-api-password',
    useTls: false,
    defaultTimeout: const Duration(seconds: 15),
    maxRetries: 2,
  );

  try {
    final version = await client.getVersion();
    print('Haveno daemon version: ${version.version}');

    final balances = await client.getBalances();
    print('Balance info: $balances');

    final methods = await client.paymentAccountsApi.getPaymentMethods();
    print('Payment methods: ${methods.paymentMethods.map((m) => m.id).toList()}');
  } on HavenoAuthException catch (e) {
    print('Authentication failed: $e');
  } on HavenoUnavailableException catch (e) {
    print('Daemon unreachable: $e');
  } on HavenoException catch (e) {
    print('Haveno error: $e');
  } finally {
    await client.disconnect();
  }
}
```

## Streaming Notifications

```dart
final stream = client.notificationsApi.registerNotificationListener(
  RegisterNotificationListenerRequest(),
);

await for (final event in stream) {
  print('Notification: $event');
}
```

## Development & Tests

```bash
dart pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze --fatal-infos
dart test test/haveno_client_dart_test.dart
```

Integration tests against a live Haveno daemon live in `test/integration_test.dart`.
