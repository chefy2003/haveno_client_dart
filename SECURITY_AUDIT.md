# Security Audit Report — `haveno_client_dart`

- **Date:** 2026-12-22
- **Branch:** `feat/bulletproof-sdk`
- **Audited baseline commit:** `1e648f9`
- **Remediation commits:** `286b73d` (security hardening), `d42f775` (`HavenoUtils` & `TaskLooper` parity)
- **Dart SDK:** `3.14.5 (stable)` on `linux_x64`

---

## Summary of Findings & Remediations

| Severity | Finding | Location | Remediation | Status |
|---|---|---|---|---|
| **HIGH** | Plaintext gRPC (`ChannelCredentials.insecure()`) was allowed by default for non-loopback hosts, risking cleartext exposure of `apiPassword`, wallet credentials, and XMR seed over untrusted networks. | `lib/src/config.dart` | Added fail-closed guard rejecting insecure plaintext connections to non-loopback hosts with `ArgumentError` unless `useTls: true`, custom `ChannelCredentials`, or explicit `allowInsecureRemote: true` is supplied. | Fixed (`286b73d`) |
| **MEDIUM** | `getXmrSeed` was marked `retryable: true`, causing automatic silent retries of a sensitive mnemonic seed RPC on transient errors. | `lib/src/services/account_and_wallet_services.dart` | Changed `getXmrSeed` to `retryable: false`. Verified with unit test that transient `UNAVAILABLE` is not retried. | Fixed (`286b73d`) |
| **MEDIUM** | Config validation relied on `assert(...)`, which Dart strips in release/AOT builds. | `lib/src/config.dart` | Replaced with runtime `ArgumentError` / `RangeError` checks (`host`, `port` 1–65535, `maxRetries` 0–10, `defaultTimeout > 0`, non-negative `retryBaseDelay` & `maxRetryDelay`). | Fixed (`286b73d`) |
| **MEDIUM** | Exponential retry backoff had no upper bound cap. | `lib/src/call_executor.dart` | Added `maxRetryDelay` cap (default `10s`). | Fixed (`286b73d`) |
| **LOW** | `PasswordAuthInterceptor` checked `metadata.containsKey('password')` case-sensitively, risking duplicate headers if callers passed `Password`. | `lib/src/interceptors.dart` | Switched to case-insensitive check and redacted secrets in `toString()` for both `PasswordAuthInterceptor` and `HavenoClientConfig`. | Fixed (`286b73d`) |
| **LOW** | `.gitignore` did not exclude common secret/certificate file patterns. | `.gitignore` | Added `.env`, `.env.*`, `*.key`, `*.pem`, `*.p12`, `*.jks`. | Fixed (`286b73d`) |

---

## Automated Verification Results

1. **Dependencies (`dart pub outdated`):**
   - Result: `Found no outdated packages`.
2. **Secret & credential scan (`lib/`, `test/`, `example/`, `.github/` and `git log`):**
   - No real API tokens, private keys, or mnemonic seeds found.
   - Only placeholder strings exist in examples/tests (`'test'`, `'12345'`, `'secret-test-password'`).
3. **Formatting (`dart format --output=none --set-exit-if-changed`):**
   - Result: `Formatted 13 files (0 changed)`.
4. **Static analysis (`dart analyze --fatal-infos`):**
   - Result: `No issues found!`.
5. **Unit tests (`dart test -r expanded test/haveno_client_dart_test.dart test/utils_test.dart`):**
   - Result: `00:00 +17: All tests passed!` (against in-process mock gRPC server).

---

## Residual Notes / Recommendations

- **Live daemon verification:** Unit tests run against an in-process mock gRPC server. Run `test/integration_test.dart` against a real Haveno daemon (testnet/regtest first) before production use.
- **Production deployment:** Always enable `useTls: true` (or mTLS / private WireGuard/Tailscale tunnel) when connecting to a non-loopback Haveno daemon.
- **Secrets management:** Store `apiPassword` in secure OS storage (e.g., keystore/environment variables), never hardcoded in source control.
