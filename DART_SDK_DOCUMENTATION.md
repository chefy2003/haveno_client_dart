# Haveno Dart SDK Notes

Architecture and API overview for `haveno_client_dart`, a Dart port of `haveno-ts` for the Haveno gRPC API.

## Layout

- `HavenoClient` (`lib/src/client.dart`) owns the shared `ClientChannel`, attaches `PasswordAuthInterceptor`, and exposes typed wrappers for all 15 gRPC services (81 RPCs) alongside the raw generated stubs.
- `HavenoClientConfig` (`lib/src/config.dart`) handles host/port validation, TLS defaults (fail-closed for non-loopback hosts), timeouts, and retry limits.
- `HavenoCallExecutor` (`lib/src/call_executor.dart`) applies per-call deadlines, retries idempotent read calls with capped exponential backoff, and maps `GrpcError` into `HavenoException` subclasses.
- `PasswordAuthInterceptor` (`lib/src/interceptors.dart`) injects the `password` metadata header on unary and streaming calls without overwriting a caller-supplied header (case-insensitive).
- `HavenoUtils` (`lib/src/utils/haveno_utils.dart`) ports exact `BigInt` XMR <-> atomic conversions, math helpers, and payment form helpers from `haveno-ts`.
- `TaskLooper` (`lib/src/utils/task_looper.dart`) ports the polling loop utility from `haveno-ts`.
- `lib/src/generated/` contains the protobuf and gRPC code generated from Haveno's `.proto` files.

## Main service wrappers

- `systemApi` — version, help text, trade stats, shutdown
- `accountApi` — init, open/close, password, account backup stream
- `walletsApi` — balances, addresses, subaddresses, send/sweep, seed (non-retryable)
- `offersApi` — browse, inspect, create, edit, take, cancel offers
- `tradesApi` — trade details, confirmations, trade chat
- `paymentAccountsApi` — payment methods (including dynamic forms for PR #2030 methods like PIX, Bizum, Western Union), account CRUD
- `priceApi` — market prices
- `disputesApi` / `disputeAgentsApi` — disputes, dispute chat, agent registration
- `notificationsApi` — notification stream listener
- `xmrConnectionsApi` / `xmrNodeApi` — Monero node connections, auto-switch, local `monerod` control

## Minimal example

```dart
import 'package:haveno_client_dart/haveno_client_dart.dart';

Future<void> main() async {
  final client = HavenoClient(
    host: '127.0.0.1',
    port: 9998,
    apiPassword: 'your_api_password',
  );

  try {
    final version = await client.systemApi.getVersion();
    print('Connected to Haveno v${version.version}');

    final methods = await client.paymentAccountsApi.getPaymentMethods();
    print('Supported methods: ${methods.paymentMethods.length}');
  } finally {
    await client.disconnect();
  }
}
```

## Verification status

- Unit tests (`test/haveno_client_dart_test.dart`, `test/utils_test.dart`): `17/17` passed.
- Integration tests against real `haveno-daemon v1.14.0` on live `XMR_STAGENET` over Tor: `4/4` passed (`test/integration_test.dart`) and `18/18` checks passed (`example/live_daemon_probe.dart`).
- Details are in [LIVE_INTEGRATION_REPORT.md](LIVE_INTEGRATION_REPORT.md) and [SECURITY_AUDIT.md](SECURITY_AUDIT.md).
