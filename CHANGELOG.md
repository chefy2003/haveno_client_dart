## 1.1.0

- Wrapped all 15 Haveno gRPC services (81 RPCs) on `HavenoClient` over a shared `ClientChannel`.
- Added `PasswordAuthInterceptor` for automatic `password` metadata on unary and streaming calls.
- Added `HavenoCallExecutor` with per-call timeouts, bounded retries for idempotent read calls, and typed `HavenoException` error mapping.
- Hardened `HavenoClientConfig` to fail closed on plaintext non-loopback connections, validate inputs at runtime, cap retry backoff (`10s`), and redact secrets in `toString()`.
- Marked `getXmrSeed` as non-retryable.
- Ported `HavenoUtils` (exact `BigInt` XMR <-> atomic conversions and helpers) and `TaskLooper` from `haveno-ts`.
- Verified against real `haveno-daemon v1.14.0` on both `XMR_LOCAL` and live `XMR_STAGENET` over Tor (see `LIVE_INTEGRATION_REPORT.md` and `SECURITY_AUDIT.md`).

## 1.0.0

- Initial version.
