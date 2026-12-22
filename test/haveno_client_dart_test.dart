import 'dart:async';

import 'package:grpc/grpc.dart';
import 'package:haveno_client_dart/haveno_client_dart.dart';
import 'package:haveno_client_dart/src/generated/grpc.pbgrpc.dart' as generated;
import 'package:test/test.dart';

const _expectedPassword = 'secret-test-password';

void _verifyAuth(ServiceCall call) {
  final pwd = call.clientMetadata?['password'];
  if (pwd != _expectedPassword) {
    throw GrpcError.unauthenticated('Invalid password');
  }
}

class _MockGetVersionService extends generated.GetVersionServiceBase {
  int attempts = 0;
  int failCount = 0;
  Duration delay = Duration.zero;

  @override
  Future<GetVersionReply> getVersion(
    ServiceCall call,
    GetVersionRequest request,
  ) async {
    _verifyAuth(call);
    attempts++;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (failCount > 0) {
      failCount--;
      throw GrpcError.unavailable('Transient outage');
    }
    return GetVersionReply(version: '1.2.3-mock');
  }
}

class _MockWalletsService extends generated.WalletsServiceBase {
  @override
  Future<GetBalancesReply> getBalances(
    ServiceCall call,
    GetBalancesRequest request,
  ) async {
    _verifyAuth(call);
    return GetBalancesReply();
  }

  @override
  Future<LockWalletReply> lockWallet(
    ServiceCall call,
    LockWalletRequest request,
  ) async {
    _verifyAuth(call);
    return LockWalletReply();
  }

  @override
  Future<UnlockWalletReply> unlockWallet(
    ServiceCall call,
    UnlockWalletRequest request,
  ) async {
    _verifyAuth(call);
    return UnlockWalletReply();
  }

  @override
  Future<GetWalletHeightReply> getHeight(
    ServiceCall call,
    GetWalletHeightRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<CreateXmrSweepTxsReply> createXmrSweepTxs(
    ServiceCall call,
    CreateXmrSweepTxsRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<CreateXmrTxReply> createXmrTx(
    ServiceCall call,
    CreateXmrTxRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<GetAddressBalanceReply> getAddressBalance(
    ServiceCall call,
    GetAddressBalanceRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<GetFundingAddressesReply> getFundingAddresses(
    ServiceCall call,
    GetFundingAddressesRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<GetXmrNewSubaddressReply> getXmrNewSubaddress(
    ServiceCall call,
    GetXmrNewSubaddressRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<GetXmrPrimaryAddressReply> getXmrPrimaryAddress(
    ServiceCall call,
    GetXmrPrimaryAddressRequest request,
  ) async => throw GrpcError.unimplemented();

  int seedAttempts = 0;

  @override
  Future<GetXmrSeedReply> getXmrSeed(
    ServiceCall call,
    GetXmrSeedRequest request,
  ) async {
    _verifyAuth(call);
    seedAttempts++;
    throw GrpcError.unavailable('Do not auto-retry seed retrieval');
  }

  @override
  Future<GetXmrTxsReply> getXmrTxs(
    ServiceCall call,
    GetXmrTxsRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<RelayXmrTxsReply> relayXmrTxs(
    ServiceCall call,
    RelayXmrTxsRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<RemoveWalletPasswordReply> removeWalletPassword(
    ServiceCall call,
    RemoveWalletPasswordRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<SetWalletPasswordReply> setWalletPassword(
    ServiceCall call,
    SetWalletPasswordRequest request,
  ) async => throw GrpcError.unimplemented();
}

class _MockAccountService extends generated.AccountServiceBase {
  @override
  Future<IsAppInitializedReply> isAppInitialized(
    ServiceCall call,
    IsAppInitializedRequest request,
  ) async {
    _verifyAuth(call);
    return IsAppInitializedReply(isAppInitialized: true);
  }

  @override
  Future<AccountExistsReply> accountExists(
    ServiceCall call,
    AccountExistsRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Stream<BackupAccountReply> backupAccount(
    ServiceCall call,
    BackupAccountRequest request,
  ) async* {
    throw GrpcError.unimplemented();
  }

  @override
  Future<ChangePasswordReply> changePassword(
    ServiceCall call,
    ChangePasswordRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<CloseAccountReply> closeAccount(
    ServiceCall call,
    CloseAccountRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<CreateAccountReply> createAccount(
    ServiceCall call,
    CreateAccountRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<DeleteAccountReply> deleteAccount(
    ServiceCall call,
    DeleteAccountRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<IsAccountOpenReply> isAccountOpen(
    ServiceCall call,
    IsAccountOpenRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<OpenAccountReply> openAccount(
    ServiceCall call,
    OpenAccountRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<RestoreAccountReply> restoreAccount(
    ServiceCall call,
    RestoreAccountRequest request,
  ) async => throw GrpcError.unimplemented();
}

class _MockOffersService extends generated.OffersServiceBase {
  int postAttempts = 0;

  @override
  Future<PostOfferReply> postOffer(
    ServiceCall call,
    PostOfferRequest request,
  ) async {
    _verifyAuth(call);
    postAttempts++;
    throw GrpcError.unavailable('Should not retry non-idempotent postOffer');
  }

  @override
  Future<ActivateOfferReply> activateOffer(
    ServiceCall call,
    ActivateOfferRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<CancelOfferReply> cancelOffer(
    ServiceCall call,
    CancelOfferRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<DeactivateOfferReply> deactivateOffer(
    ServiceCall call,
    DeactivateOfferRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<EditOfferReply> editOffer(
    ServiceCall call,
    EditOfferRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<GetMyOfferReply> getMyOffer(
    ServiceCall call,
    GetMyOfferRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<GetMyOffersReply> getMyOffers(
    ServiceCall call,
    GetMyOffersRequest request,
  ) async => throw GrpcError.unimplemented();

  @override
  Future<GetOfferReply> getOffer(
    ServiceCall call,
    GetOfferRequest request,
  ) async => throw GrpcError.notFound('Offer missing');

  @override
  Future<GetOffersReply> getOffers(
    ServiceCall call,
    GetOffersRequest request,
  ) async {
    _verifyAuth(call);
    return GetOffersReply();
  }
}

class _MockNotificationsService extends generated.NotificationsServiceBase {
  bool shouldError = false;

  @override
  Stream<NotificationMessage> registerNotificationListener(
    ServiceCall call,
    RegisterNotificationListenerRequest request,
  ) async* {
    _verifyAuth(call);
    yield NotificationMessage(title: 'First', message: 'Hello');
    if (shouldError) {
      throw GrpcError.unavailable('Stream dropped');
    }
    yield NotificationMessage(title: 'Second', message: 'World');
  }

  @override
  Future<SendNotificationReply> sendNotification(
    ServiceCall call,
    SendNotificationRequest request,
  ) async => throw GrpcError.unimplemented();
}

void main() {
  group('HavenoClientConfig & Exceptions', () {
    test('defaults and TLS credentials selection', () {
      final cfg = HavenoClientConfig();
      expect(cfg.host, 'localhost');
      expect(cfg.port, 9092);
      expect(cfg.useTls, isFalse);
      expect(cfg.effectiveCredentials.isSecure, isFalse);

      final tlsCfg = HavenoClientConfig(
        host: 'haveno.example.com',
        useTls: true,
      );
      expect(tlsCfg.effectiveCredentials.isSecure, isTrue);
    });

    test('security guards reject insecure remote hosts and invalid config', () {
      expect(
        () => HavenoClientConfig(host: 'haveno.example.com'),
        throwsArgumentError,
      );
      expect(
        () => HavenoClientConfig(
          host: 'haveno.example.com',
          allowInsecureRemote: true,
        ),
        returnsNormally,
      );
      expect(() => HavenoClientConfig(host: '127.0.0.1'), returnsNormally);
      expect(() => HavenoClientConfig(host: '::1'), returnsNormally);
      expect(() => HavenoClientConfig(port: 0), throwsRangeError);
      expect(() => HavenoClientConfig(port: 70000), throwsRangeError);
      expect(() => HavenoClientConfig(maxRetries: -1), throwsRangeError);
      expect(() => HavenoClientConfig(maxRetries: 99), throwsRangeError);
      expect(
        () => HavenoClientConfig(defaultTimeout: Duration.zero),
        throwsArgumentError,
      );
    });

    test('redacts apiPassword in toString()', () {
      const secret = 'super-secret-token-xyz';
      final cfg = HavenoClientConfig(apiPassword: secret);
      final interceptor = PasswordAuthInterceptor(secret);
      expect(cfg.toString(), isNot(contains(secret)));
      expect(interceptor.toString(), isNot(contains(secret)));
      expect(cfg.toString(), contains('hasApiPassword: true'));
      expect(interceptor.toString(), contains('hasPassword: true'));
    });

    test('maps GrpcError status codes to typed HavenoException subtypes', () {
      expect(
        HavenoException.fromError('op', GrpcError.unauthenticated('no')),
        isA<HavenoAuthException>(),
      );
      expect(
        HavenoException.fromError('op', GrpcError.permissionDenied('no')),
        isA<HavenoPermissionException>(),
      );
      expect(
        HavenoException.fromError('op', GrpcError.notFound('no')),
        isA<HavenoNotFoundException>(),
      );
      expect(
        HavenoException.fromError('op', GrpcError.invalidArgument('no')),
        isA<HavenoInvalidArgumentException>(),
      );
      expect(
        HavenoException.fromError('op', GrpcError.alreadyExists('no')),
        isA<HavenoAlreadyExistsException>(),
      );
      expect(
        HavenoException.fromError('op', GrpcError.deadlineExceeded('no')),
        isA<HavenoTimeoutException>(),
      );
      expect(
        HavenoException.fromError('op', GrpcError.unavailable('no')),
        isA<HavenoUnavailableException>(),
      );
      expect(
        HavenoException.fromError('op', GrpcError.cancelled('no')),
        isA<HavenoCancelledException>(),
      );
    });
  });

  group('HavenoClient against in-process gRPC server', () {
    late Server server;
    late int port;
    late _MockGetVersionService versionSvc;
    late _MockWalletsService walletsSvc;
    late _MockOffersService offersSvc;
    late _MockNotificationsService notifSvc;
    late HavenoClient client;

    setUp(() async {
      versionSvc = _MockGetVersionService();
      walletsSvc = _MockWalletsService();
      offersSvc = _MockOffersService();
      notifSvc = _MockNotificationsService();

      server = Server.create(
        services: [
          versionSvc,
          walletsSvc,
          _MockAccountService(),
          offersSvc,
          notifSvc,
        ],
      );
      await server.serve(address: '127.0.0.1', port: 0);
      port = server.port!;

      client = HavenoClient(
        host: '127.0.0.1',
        port: port,
        apiPassword: _expectedPassword,
        defaultTimeout: const Duration(seconds: 2),
        maxRetries: 2,
        retryBaseDelay: const Duration(milliseconds: 20),
      );
    });

    tearDown(() async {
      await client.disconnect();
      await server.shutdown();
    });

    test('exposes all 15 raw stubs and typed facades', () {
      expect(client.help, isNotNull);
      expect(client.version, isNotNull);
      expect(client.account, isNotNull);
      expect(client.disputes, isNotNull);
      expect(client.disputeAgents, isNotNull);
      expect(client.notifications, isNotNull);
      expect(client.xmrConnections, isNotNull);
      expect(client.xmrNode, isNotNull);
      expect(client.offers, isNotNull);
      expect(client.paymentAccounts, isNotNull);
      expect(client.price, isNotNull);
      expect(client.tradeStatistics, isNotNull);
      expect(client.shutdownServer, isNotNull);
      expect(client.trades, isNotNull);
      expect(client.wallets, isNotNull);
    });

    test('authenticates automatically and returns typed replies', () async {
      final version = await client.getVersion();
      expect(version.version, '1.2.3-mock');

      final init = await client.isAppInitialized();
      expect(init.isAppInitialized, isTrue);

      final balances = await client.getBalances();
      expect(balances, isA<GetBalancesReply>());
    });

    test('throws HavenoAuthException on wrong API password', () async {
      final badClient = HavenoClient(
        host: '127.0.0.1',
        port: port,
        apiPassword: 'wrong',
        maxRetries: 0,
      );
      try {
        await expectLater(
          badClient.getVersion(),
          throwsA(isA<HavenoAuthException>()),
        );
      } finally {
        await badClient.disconnect();
      }
    });

    test('retries transient UNAVAILABLE on idempotent read RPCs', () async {
      versionSvc.failCount = 1;
      final res = await client.getVersion();
      expect(res.version, '1.2.3-mock');
      expect(versionSvc.attempts, 2);
    });

    test('does not retry non-idempotent write RPCs or getXmrSeed', () async {
      await expectLater(
        client.offersApi.postOffer(PostOfferRequest()),
        throwsA(isA<HavenoUnavailableException>()),
      );
      expect(offersSvc.postAttempts, 1);

      await expectLater(
        client.walletsApi.getXmrSeed(),
        throwsA(isA<HavenoUnavailableException>()),
      );
      expect(walletsSvc.seedAttempts, 1);
    });

    test('maps NOT_FOUND to HavenoNotFoundException', () async {
      await expectLater(
        client.offersApi.getOffer(GetOfferRequest(id: 'missing')),
        throwsA(isA<HavenoNotFoundException>()),
      );
    });

    test('maps timeout to HavenoTimeoutException', () async {
      versionSvc.delay = const Duration(milliseconds: 500);
      final fastClient = HavenoClient(
        host: '127.0.0.1',
        port: port,
        apiPassword: _expectedPassword,
        defaultTimeout: const Duration(milliseconds: 80),
        maxRetries: 0,
      );
      try {
        await expectLater(
          fastClient.getVersion(),
          throwsA(isA<HavenoTimeoutException>()),
        );
      } finally {
        await fastClient.disconnect();
      }
    });

    test('streams notifications and maps stream errors', () async {
      final items = await client.notificationsApi
          .registerNotificationListener(RegisterNotificationListenerRequest())
          .toList();
      expect(items.map((e) => e.title).toList(), ['First', 'Second']);

      notifSvc.shouldError = true;
      await expectLater(
        client.notificationsApi
            .registerNotificationListener(RegisterNotificationListenerRequest())
            .toList(),
        throwsA(isA<HavenoUnavailableException>()),
      );
    });

    test('disconnect is idempotent and guards subsequent calls', () async {
      await client.disconnect();
      expect(client.isDisposed, isTrue);
      await client.disconnect();
      await expectLater(
        client.getVersion(),
        throwsA(isA<HavenoDisposedException>()),
      );
    });
  });
}
