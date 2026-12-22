import 'package:grpc/grpc.dart';

import 'call_executor.dart';
import 'config.dart';
import 'generated/grpc.pb.dart';
import 'generated/grpc.pbgrpc.dart' as generated;
import 'interceptors.dart';
import 'services/account_and_wallet_services.dart';
import 'services/market_services.dart';
import 'services/system_services.dart';
import 'services/xmr_services.dart';

/// Production-hardened Dart gRPC client for the Haveno P2P daemon.
///
/// Wires all 15 gRPC services (81 RPCs) onto a single shared [ClientChannel]
/// with automatic `password` metadata authentication, configurable TLS,
/// timeouts, safe retries for idempotent reads, and typed [HavenoException]
/// error mapping.
class HavenoClient {
  /// Effective client configuration.
  final HavenoClientConfig config;

  final ClientChannel _channel;
  late final HavenoCallExecutor _executor;
  bool _disposed = false;

  // Raw generated gRPC stubs (all wired with auth + user interceptors).
  late final generated.HelpClient help;
  late final generated.GetVersionClient version;
  late final generated.AccountClient account;
  late final generated.DisputesClient disputes;
  late final generated.DisputeAgentsClient disputeAgents;
  late final generated.NotificationsClient notifications;
  late final generated.XmrConnectionsClient xmrConnections;
  late final generated.XmrNodeClient xmrNode;
  late final generated.OffersClient offers;
  late final generated.PaymentAccountsClient paymentAccounts;
  late final generated.PriceClient price;
  late final generated.GetTradeStatisticsClient tradeStatistics;
  late final generated.ShutdownServerClient shutdownServer;
  late final generated.TradesClient trades;
  late final generated.WalletsClient wallets;

  // Hardened typed service facades with timeout, retry & error mapping.
  late final SystemService systemApi;
  late final AccountService accountApi;
  late final WalletsService walletsApi;
  late final OffersService offersApi;
  late final TradesService tradesApi;
  late final PaymentAccountsService paymentAccountsApi;
  late final PriceService priceApi;
  late final DisputesService disputesApi;
  late final DisputeAgentsService disputeAgentsApi;
  late final NotificationsService notificationsApi;
  late final XmrConnectionsService xmrConnectionsApi;
  late final XmrNodeService xmrNodeApi;

  /// Creates a [HavenoClient] using simple named parameters.
  ///
  /// For full control (custom TLS credentials, retry policy, interceptors), use
  /// [HavenoClient.fromConfig].
  factory HavenoClient({
    String host = 'localhost',
    int port = 9092,
    String? apiPassword,
    bool useTls = false,
    bool allowInsecureRemote = false,
    ChannelCredentials? credentials,
    Duration defaultTimeout = const Duration(seconds: 30),
    int maxRetries = 2,
    Duration retryBaseDelay = const Duration(milliseconds: 200),
    Duration maxRetryDelay = const Duration(seconds: 10),
    List<ClientInterceptor> interceptors = const [],
  }) {
    return HavenoClient.fromConfig(
      HavenoClientConfig(
        host: host,
        port: port,
        apiPassword: apiPassword,
        useTls: useTls,
        allowInsecureRemote: allowInsecureRemote,
        credentials: credentials,
        defaultTimeout: defaultTimeout,
        maxRetries: maxRetries,
        retryBaseDelay: retryBaseDelay,
        maxRetryDelay: maxRetryDelay,
        interceptors: interceptors,
      ),
    );
  }

  /// Creates a [HavenoClient] from a [HavenoClientConfig].
  HavenoClient.fromConfig(this.config)
    : _channel = ClientChannel(
        config.host,
        port: config.port,
        options: config.toChannelOptions(),
      ) {
    final allInterceptors = <ClientInterceptor>[
      PasswordAuthInterceptor(config.apiPassword),
      ...config.interceptors,
    ];

    help = generated.HelpClient(_channel, interceptors: allInterceptors);
    version = generated.GetVersionClient(
      _channel,
      interceptors: allInterceptors,
    );
    account = generated.AccountClient(_channel, interceptors: allInterceptors);
    disputes = generated.DisputesClient(
      _channel,
      interceptors: allInterceptors,
    );
    disputeAgents = generated.DisputeAgentsClient(
      _channel,
      interceptors: allInterceptors,
    );
    notifications = generated.NotificationsClient(
      _channel,
      interceptors: allInterceptors,
    );
    xmrConnections = generated.XmrConnectionsClient(
      _channel,
      interceptors: allInterceptors,
    );
    xmrNode = generated.XmrNodeClient(_channel, interceptors: allInterceptors);
    offers = generated.OffersClient(_channel, interceptors: allInterceptors);
    paymentAccounts = generated.PaymentAccountsClient(
      _channel,
      interceptors: allInterceptors,
    );
    price = generated.PriceClient(_channel, interceptors: allInterceptors);
    tradeStatistics = generated.GetTradeStatisticsClient(
      _channel,
      interceptors: allInterceptors,
    );
    shutdownServer = generated.ShutdownServerClient(
      _channel,
      interceptors: allInterceptors,
    );
    trades = generated.TradesClient(_channel, interceptors: allInterceptors);
    wallets = generated.WalletsClient(_channel, interceptors: allInterceptors);

    _executor = HavenoCallExecutor(config, () => _disposed);

    systemApi = SystemService(
      version,
      help,
      tradeStatistics,
      shutdownServer,
      _executor,
    );
    accountApi = AccountService(account, _executor);
    walletsApi = WalletsService(wallets, _executor);
    offersApi = OffersService(offers, _executor);
    tradesApi = TradesService(trades, _executor);
    paymentAccountsApi = PaymentAccountsService(paymentAccounts, _executor);
    priceApi = PriceService(price, _executor);
    disputesApi = DisputesService(disputes, _executor);
    disputeAgentsApi = DisputeAgentsService(disputeAgents, _executor);
    notificationsApi = NotificationsService(notifications, _executor);
    xmrConnectionsApi = XmrConnectionsService(xmrConnections, _executor);
    xmrNodeApi = XmrNodeService(xmrNode, _executor);
  }

  /// Target daemon hostname or IP.
  String get host => config.host;

  /// Target daemon port.
  int get port => config.port;

  /// Whether [disconnect] or [terminate] has already been called.
  bool get isDisposed => _disposed;

  /// Fetches Monero wallet balances via [walletsApi].
  Future<GetBalancesReply> getBalances({CallOptions? options}) =>
      walletsApi.getBalances(options: options);

  /// Fetches the running Haveno daemon version via [systemApi].
  Future<GetVersionReply> getVersion({CallOptions? options}) =>
      systemApi.getVersion(options: options);

  /// Checks whether the Haveno app has been initialized via [accountApi].
  Future<IsAppInitializedReply> isAppInitialized({CallOptions? options}) =>
      accountApi.isAppInitialized(options: options);

  /// Gracefully shuts down the underlying gRPC channel. Safe to call twice.
  Future<void> disconnect() async {
    if (_disposed) return;
    _disposed = true;
    await _channel.shutdown();
  }

  /// Forcefully terminates the underlying gRPC channel. Safe to call twice.
  Future<void> terminate() async {
    if (_disposed) return;
    _disposed = true;
    await _channel.terminate();
  }
}
