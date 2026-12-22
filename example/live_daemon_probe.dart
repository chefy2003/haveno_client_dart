import 'dart:async';
import 'dart:io';

import 'package:haveno_client_dart/haveno_client_dart.dart';

Future<void> main() async {
  const host = '127.0.0.1';
  const port = 9998;
  final password = Platform.environment['HAVENO_API_PASSWORD'] ?? 'test';

  final client = HavenoClient(
    host: host,
    port: port,
    apiPassword: password,
    defaultTimeout: const Duration(seconds: 10),
    maxRetries: 2,
  );

  var passed = 0;
  var failed = 0;

  Future<void> check(String name, Future<String> Function() fn) async {
    try {
      final detail = await fn();
      passed++;
      print('[PASS] $name -> $detail');
    } catch (e) {
      failed++;
      print('[FAIL] $name -> $e');
    }
  }

  print('=== Live Haveno gRPC Integration Probe ($host:$port) ===');

  try {
    await check('systemApi.getVersion', () async {
      final r = await client.getVersion();
      return 'version=${r.version}';
    });

    await check('accountApi.isAppInitialized', () async {
      final r = await client.isAppInitialized();
      return 'isAppInitialized=${r.isAppInitialized}';
    });

    await check('accountApi.accountExists', () async {
      final r = await client.accountApi.accountExists();
      return 'accountExists=${r.accountExists}';
    });

    await check('accountApi.isAccountOpen', () async {
      final r = await client.accountApi.isAccountOpen();
      return 'isAccountOpen=${r.isAccountOpen}';
    });

    await check('systemApi.getMethodHelp', () async {
      final r = await client.systemApi.getMethodHelp(
        GetMethodHelpRequest(methodName: 'getversion'),
      );
      return 'len=${r.methodHelp.length} chars';
    });

    await check('paymentAccountsApi.getPaymentMethods', () async {
      final r = await client.paymentAccountsApi.getPaymentMethods();
      final ids = r.paymentMethods.map((m) => m.id).toList();
      final hasPr = ['PIX', 'BIZUM', 'WESTERN_UNION'].every(ids.contains);
      return 'count=${ids.length}, PIX/BIZUM/WU=$hasPr';
    });

    await check('paymentAccountsApi.getPaymentAccountForm(PIX)', () async {
      final r = await client.paymentAccountsApi.getPaymentAccountForm(
        GetPaymentAccountFormRequest(paymentMethodId: 'PIX'),
      );
      final form = r.paymentAccountForm;
      final hasFields = form.fields.isNotEmpty;
      return 'id=${form.id.name}, fields=${form.fields.length}, nonEmpty=$hasFields';
    });

    await check('paymentAccountsApi.getCryptoCurrencyPaymentMethods', () async {
      final r = await client.paymentAccountsApi
          .getCryptoCurrencyPaymentMethods();
      return 'count=${r.paymentMethods.length}';
    });

    await check('xmrNodeApi.isXmrNodeOnline', () async {
      final r = await client.xmrNodeApi.isXmrNodeOnline();
      return 'online=${r.isRunning}';
    });

    await check('xmrNodeApi.getXmrNodeSettings', () async {
      final r = await client.xmrNodeApi.getXmrNodeSettings();
      return 'hasSettings=${r.hasSettings()}';
    });

    await check('xmrConnectionsApi.getConnections', () async {
      final r = await client.xmrConnectionsApi.getConnections(
        GetConnectionsRequest(),
      );
      return 'count=${r.connections.length}';
    });

    await check('xmrConnectionsApi.getAutoSwitch', () async {
      final r = await client.xmrConnectionsApi.getAutoSwitch();
      return 'autoSwitch=${r.autoSwitch}';
    });

    await check('priceApi.getMarketPrices', () async {
      final r = await client.priceApi.getMarketPrices(MarketPricesRequest());
      return 'pairs=${r.marketPrice.length}';
    });

    await check('systemApi.getTradeStatistics', () async {
      final r = await client.systemApi.getTradeStatistics();
      return 'stats=${r.tradeStatistics.length}';
    });

    await check('offersApi.getOffers(USD)', () async {
      final r = await client.offersApi.getOffers(
        GetOffersRequest(direction: 'BUY', currencyCode: 'USD'),
      );
      return 'offers=${r.offers.length}';
    });

    await check('auth rejection on wrong password', () async {
      final bad = HavenoClient(
        host: host,
        port: port,
        apiPassword: 'definitely-wrong-password',
        maxRetries: 0,
      );
      try {
        await bad.getVersion();
        throw StateError('Expected HavenoAuthException');
      } on HavenoAuthException catch (e) {
        return 'caught ${e.runtimeType} (gRPC ${e.statusCode})';
      } finally {
        await bad.disconnect();
      }
    });

    await check('disconnect() guard', () async {
      final tmp = HavenoClient(host: host, port: port, apiPassword: password);
      await tmp.disconnect();
      try {
        await tmp.getVersion();
        throw StateError('Expected HavenoDisposedException');
      } on HavenoDisposedException catch (e) {
        return 'caught ${e.runtimeType}';
      }
    });

    await check('notificationsApi.registerNotificationListener', () async {
      final sub = client.notificationsApi
          .registerNotificationListener(RegisterNotificationListenerRequest())
          .listen((_) {});
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await sub.cancel();
      return 'stream opened & cancelled cleanly';
    });
  } finally {
    await client.disconnect();
  }

  print('=== Summary: $passed passed, $failed failed ===');
  if (failed > 0) exit(1);
}
