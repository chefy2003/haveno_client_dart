# Live Integration Test Report

Tested on 2026-12-22 against a real `haveno-dex/haveno` v1.14.0 daemon compiled from source (`./gradlew :daemon:installDist -x test`, Temurin JDK `21.0.13.1`, Gradle `8.14.2`).

Client: `haveno_client_dart` on branch `feat/bulletproof-sdk`, Dart SDK `3.14.5` (`linux_x64`).

Screenshot from the live daemon run: [docs/screenshots/live_daemon_test.png](docs/screenshots/live_daemon_test.png).

## Setup (live `XMR_STAGENET` over Tor)

Upstream `haveno-dex/haveno` ships `xmr_mainnet.seednodes` with only a placeholder entry, so live network testing was done on `XMR_STAGENET`, which includes two real `.onion` seed nodes.

```bash
/mnt/vault_storage/haveno-test/haveno/haveno-daemon \
  --baseCurrencyNetwork=XMR_STAGENET \
  --appName=haveno-stagenet-live \
  --apiPassword=test \
  --apiPort=9998 \
  --nodePort=4444 \
  --passwordRequired=false \
  --xmrNode=https://xmr.nodely.dev:38089 \
  --useTorForXmr=OFF \
  --useNativeXmrWallet=false
```

`--useTorForXmr=OFF` only disables Tor for the Monero RPC connection to `xmr.nodely.dev:38089` (verified live at stagenet height `2277625`). Haveno still launched its own embedded Tor process for P2P `.onion` traffic and started `monero-wallet-rpc` against the remote stagenet node.

## Integration suite (`test/integration_test.dart`)

```text
dart test -r expanded test/integration_test.dart
00:00 +0: loading test/integration_test.dart
00:00 +0: Haveno Integration Tests Should connect and retrieve version
   Connected to Haveno version: 1.14.0
00:00 +1: Haveno Integration Tests Should check if account is initialized
00:00 +2: Haveno Integration Tests Should list payment methods and verify PR #2030
00:00 +3: Haveno Integration Tests Should retrieve PIX payment account form
00:00 +4: All tests passed!
```

## Live probe (`example/live_daemon_probe.dart`)

Ran against both an isolated `XMR_LOCAL` daemon (no `monerod`, no seed nodes) and the live `XMR_STAGENET` daemon over Tor. Both passed `18/18`.

Live `XMR_STAGENET` output:

| Check | Result | Status |
|---|---|---|
| `systemApi.getVersion` | `version=1.14.0` | PASS |
| `accountApi.isAppInitialized` | `isAppInitialized=true` | PASS |
| `accountApi.accountExists` | `accountExists=true` | PASS |
| `accountApi.isAccountOpen` | `isAccountOpen=true` | PASS |
| `systemApi.getMethodHelp` | `len=240 chars` | PASS |
| `paymentAccountsApi.getPaymentMethods` | `count=80, PIX/BIZUM/WU=true` | PASS |
| `paymentAccountsApi.getPaymentAccountForm(PIX)` | `id=PIX, fields=5, nonEmpty=true` | PASS |
| `paymentAccountsApi.getCryptoCurrencyPaymentMethods` | `count=1` | PASS |
| `xmrNodeApi.isXmrNodeOnline` | `online=false` (remote node used instead of local `monerod`) | PASS |
| `xmrNodeApi.getXmrNodeSettings` | `hasSettings=true` | PASS |
| `xmrConnectionsApi.getConnections` | `count=1` | PASS |
| `xmrConnectionsApi.getAutoSwitch` | `autoSwitch=true` | PASS |
| `priceApi.getMarketPrices` | `pairs=95` (93 in offline `XMR_LOCAL`) | PASS |
| `systemApi.getTradeStatistics` | `stats=237` (0 in offline `XMR_LOCAL`) | PASS |
| `offersApi.getOffers(USD)` | `offers=4` (0 in offline `XMR_LOCAL`) | PASS |
| Wrong password rejection | `caught HavenoAuthException (gRPC 16)` | PASS |
| `disconnect()` guard | `caught HavenoDisposedException` | PASS |
| `notificationsApi.registerNotificationListener` | `stream opened & cancelled cleanly` | PASS |

Summary: `18 passed, 0 failed`.

## Notes

- The jump from `0` to `4` USD offers, `0` to `237` trade stats, and `93` to `95` price pairs confirms the daemon synced live data over Tor from the Haveno stagenet P2P network.
- `isXmrNodeOnline` returns `false` because that RPC reports the managed local `monerod` process; here we pointed `monero-wallet-rpc` at a remote stagenet node (`xmr.nodely.dev:38089`).
- All protobuf messages in `lib/src/generated/` matched Haveno v1.14.0 on the wire with no schema mismatches.
- Funds-moving RPCs (`createXmrTx`, `relayXmrTxs`, taking/completing a funded trade) were not run in this pass since no funded stagenet wallet was loaded.
