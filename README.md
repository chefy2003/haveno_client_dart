# haveno_client_dart

Dart gRPC client for the Haveno daemon, ported from [haveno-ts](https://github.com/haveno-dex/haveno-ts).

It wraps all 15 gRPC services (81 RPCs) behind a single shared `ClientChannel` and adds password metadata auth, per-call timeouts, bounded retries for idempotent reads, typed exceptions, and the `HavenoUtils` / `TaskLooper` helpers from `haveno-ts`.

## What's included

Services exposed on `HavenoClient`:

- `systemApi` — `getVersion`, `getMethodHelp`, `getTradeStatistics`, `stop`
- `accountApi` — account init, open/close, backup stream (10 RPCs)
- `walletsApi` — balance, addresses, send/sweep, seed (15 RPCs)
- `offersApi` — list, inspect, create, edit, take, cancel offers (9 RPCs)
- `tradesApi` — trade state, confirm sent/received, chat (9 RPCs)
- `paymentAccountsApi` — payment methods, forms, account CRUD (9 RPCs)
- `priceApi` — market prices (3 RPCs)
- `disputesApi` — disputes and dispute chat (5 RPCs)
- `disputeAgentsApi` — dispute agent registration (2 RPCs)
- `notificationsApi` — notification stream listener (2 RPCs)
- `xmrConnectionsApi` — Monero node connections and auto-switch (9 RPCs)
- `xmrNodeApi` — local `monerod` status and settings (4 RPCs)

The raw generated gRPC stubs (`version`, `wallets`, `offers`, `trades`, `account`, `price`, `disputes`, `paymentAccounts`, and the other 7) are also exposed directly with the same auth interceptor attached.

Other details:

- Auth is handled automatically via `PasswordAuthInterceptor` (adds the `password` metadata header to both unary and streaming calls).
- Non-loopback plaintext connections fail closed with `ArgumentError` unless you pass `useTls: true`, custom `ChannelCredentials`, or `allowInsecureRemote: true`.
- Retries only run on transient gRPC errors (`UNAVAILABLE`, `DEADLINE_EXCEEDED`, `RESOURCE_EXHAUSTED`) and only for idempotent read calls, with a capped backoff (`maxRetryDelay`, default `10s`).
- `GrpcError` codes are mapped to typed subclasses of `HavenoException` (`HavenoAuthException`, `HavenoNotFoundException`, `HavenoUnavailableException`, `HavenoTimeoutException`, `HavenoDisposedException`, etc.).
- Protobuf requests, replies, and enums are re-exported from the top-level library, so you don't need extra internal imports.

## Install

Add the repo as a git dependency in `pubspec.yaml`:

```yaml
dependencies:
  haveno_client_dart:
    git:
      url: https://github.com/chefy2003/haveno_client_dart.git
      ref: main
```

Then run `dart pub get`.

## Usage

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
    print('Haveno version: ${version.version}');

    final balances = await client.getBalances();
    print('Balances: $balances');

    final methods = await client.paymentAccountsApi.getPaymentMethods();
    print('Payment methods: ${methods.paymentMethods.map((m) => m.id).toList()}');
  } on HavenoAuthException catch (e) {
    print('Auth failed: $e');
  } on HavenoUnavailableException catch (e) {
    print('Daemon unreachable: $e');
  } on HavenoException catch (e) {
    print('Haveno error: $e');
  } finally {
    await client.disconnect();
  }
}
```

Listening to daemon notifications:

```dart
final stream = client.notificationsApi.registerNotificationListener(
  RegisterNotificationListenerRequest(),
);

await for (final event in stream) {
  print('Notification: $event');
}
```

## Running tests

```bash
dart pub get
dart format --output=none --set-exit-if-changed lib test
dart analyze --fatal-infos
dart test test/haveno_client_dart_test.dart test/utils_test.dart
```

For testing against a running daemon, use:

```bash
dart test -r expanded test/integration_test.dart
dart run example/live_daemon_probe.dart
```

## Verification docs

- [LIVE_INTEGRATION_REPORT.md](LIVE_INTEGRATION_REPORT.md) — results against a real Haveno v1.14.0 daemon on both `XMR_LOCAL` and live `XMR_STAGENET` over Tor
- [SECURITY_AUDIT.md](SECURITY_AUDIT.md) — findings from the security review and the fixes in `286b73d`
- [DART_SDK_DOCUMENTATION.md](DART_SDK_DOCUMENTATION.md) — architecture and API notes
