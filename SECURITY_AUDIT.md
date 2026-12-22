# Security Audit

Reviewed on 2026-12-22 against branch `feat/bulletproof-sdk` (baseline `1e648f9`, fixes in `286b73d`, helper parity in `d42f775`). Environment: Dart `3.14.5 (stable)` on `linux_x64`.

## Findings

| Severity | Issue | Where | Fix | Status |
|---|---|---|---|---|
| HIGH | Plaintext gRPC (`ChannelCredentials.insecure()`) was allowed for non-loopback hosts by default, which could expose `apiPassword`, wallet credentials, and XMR seed in cleartext. | `lib/src/config.dart` | Reject insecure non-loopback connections with `ArgumentError` unless `useTls: true`, custom `ChannelCredentials`, or `allowInsecureRemote: true` is passed explicitly. | Fixed (`286b73d`) |
| MEDIUM | `getXmrSeed` had `retryable: true`, so transient errors would silently retry a mnemonic seed request. | `lib/src/services/account_and_wallet_services.dart` | Set `retryable: false` and added a unit test confirming `UNAVAILABLE` is not retried. | Fixed (`286b73d`) |
| MEDIUM | Config validation used `assert(...)`, which Dart strips in release/AOT builds. | `lib/src/config.dart` | Replaced with runtime `ArgumentError` / `RangeError` checks (`host`, `port` 1–65535, `maxRetries` 0–10, `defaultTimeout > 0`, non-negative retry delays). | Fixed (`286b73d`) |
| MEDIUM | Exponential retry backoff had no upper cap. | `lib/src/call_executor.dart` | Added `maxRetryDelay` cap (default `10s`). | Fixed (`286b73d`) |
| LOW | `PasswordAuthInterceptor` checked `metadata.containsKey('password')` case-sensitively. | `lib/src/interceptors.dart` | Switched to a case-insensitive check and redacted secrets in `toString()` on both `PasswordAuthInterceptor` and `HavenoClientConfig`. | Fixed (`286b73d`) |
| LOW | `.gitignore` did not ignore common key/env patterns. | `.gitignore` | Added `.env`, `.env.*`, `*.key`, `*.pem`, `*.p12`, `*.jks`. | Fixed (`286b73d`) |

## Checks run

- `dart pub outdated` — no outdated packages.
- Secret scan across `lib/`, `test/`, `example/`, `.github/`, and git history — no real tokens, keys, or seeds; only test placeholders (`'test'`, `'12345'`, `'secret-test-password'`).
- `dart format --output=none --set-exit-if-changed lib test` — 0 files changed.
- `dart analyze --fatal-infos` — no issues found.
- Unit tests (`test/haveno_client_dart_test.dart`, `test/utils_test.dart`) — `17/17` passed against an in-process mock gRPC server.
- Live daemon tests — `4/4` integration tests and `18/18` probe checks passed against real `haveno-daemon v1.14.0` on `XMR_STAGENET` over Tor (see [LIVE_INTEGRATION_REPORT.md](LIVE_INTEGRATION_REPORT.md)).

## Practical reminders

- Use `useTls: true` (or a private tunnel like WireGuard/Tailscale) whenever the daemon is not on `127.0.0.1` / `localhost`.
- Keep `apiPassword` out of source control; load it from environment variables or OS secure storage.
- Funded wallet transactions (`createXmrTx`, `relayXmrTxs`) haven't been exercised in this test run yet, so test them on stagenet before using real funds.
