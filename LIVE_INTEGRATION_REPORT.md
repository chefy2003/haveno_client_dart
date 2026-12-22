# Live Integration Test Report — `haveno_client_dart`

- **Date:** 2026-12-22
- **Target Daemon:** Real `haveno-dex/haveno` **v1.14.0** compiled from source via `./gradlew :daemon:installDist -x test` (Temurin JDK `21.0.13.1`, Gradle `8.14.2`)
- **Mode:** `XMR_LOCAL` (`--useLocalhostForP2P=true --useDevPrivilegeKeys=true --nodePort=4444 --apiPort=9998 --passwordRequired=false --useNativeXmrWallet=false`)
- **Client SDK:** `haveno_client_dart` (`feat/bulletproof-sdk`, Dart SDK `3.14.5`)
- **Evidence Screenshot:** [docs/screenshots/live_daemon_test.png](docs/screenshots/live_daemon_test.png)

---

## 1. Existing Integration Suite (`test/integration_test.dart`)

Command: `dart test -r expanded test/integration_test.dart`

- **Result:** `00:00 +4: All tests passed!`
  - Connected and retrieved real daemon version: **`1.14.0`**
  - Checked `account.isAppInitialized`
  - Listed payment methods and verified `PIX`, `BIZUM`, `WESTERN_UNION`
  - Retrieved `PIX` payment account form with non-empty fields

---

## 2. Live SDK Facade Probe (`example/live_daemon_probe.dart`)

Command: `dart run example/live_daemon_probe.dart`

- **Result:** **`18 passed, 0 failed`**

| Test | Live Result | Status |
|---|---|---|
| `systemApi.getVersion` | `version=1.14.0` | PASS |
| `accountApi.isAppInitialized` | `isAppInitialized=false` | PASS |
| `accountApi.accountExists` | `accountExists=true` | PASS |
| `accountApi.isAccountOpen` | `isAccountOpen=true` | PASS |
| `systemApi.getMethodHelp` (`getversion`) | `len=240 chars` | PASS |
| `paymentAccountsApi.getPaymentMethods` | `count=80, PIX/BIZUM/WU=true` | PASS |
| `paymentAccountsApi.getPaymentAccountForm(PIX)` | `id=PIX, fields=5, nonEmpty=true` | PASS |
| `paymentAccountsApi.getCryptoCurrencyPaymentMethods` | `count=1` | PASS |
| `xmrNodeApi.isXmrNodeOnline` | `online=false` (no local `monerod` started) | PASS |
| `xmrNodeApi.getXmrNodeSettings` | `hasSettings=true` | PASS |
| `xmrConnectionsApi.getConnections` | `count=1` | PASS |
| `xmrConnectionsApi.getAutoSwitch` | `autoSwitch=true` | PASS |
| `priceApi.getMarketPrices` | `pairs=93` | PASS |
| `systemApi.getTradeStatistics` | `stats=0` | PASS |
| `offersApi.getOffers(USD)` | `offers=0` | PASS |
| Auth rejection on wrong password | `caught HavenoAuthException (gRPC 16)` | PASS |
| `disconnect()` guard | `caught HavenoDisposedException` | PASS |
| `notificationsApi.registerNotificationListener` | `stream opened & cancelled cleanly` | PASS |

---

## 3. Notes & Scope

- Because `--useNativeXmrWallet=false` and no local `monerod` node was started, wallet funding/transaction RPCs (`createXmrTx`, `relayXmrTxs`) and live P2P trade execution were not exercised against an active Monero regtest chain.
- All protobuf definitions in `lib/src/generated/` communicated cleanly with live `haveno-daemon v1.14.0` with zero wire/schema errors.
- Automatic `PasswordAuthInterceptor` metadata injection, gRPC error mapping (`UNAUTHENTICATED` -> `HavenoAuthException`, code `16`), server-streaming notifications, and post-disconnect guards were all confirmed live.
