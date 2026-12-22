import 'package:grpc/grpc.dart';

import '../call_executor.dart';
import '../generated/grpc.pb.dart';
import '../generated/grpc.pbgrpc.dart' as generated;

/// Typed wrapper for `GetVersion`, `Help`, `GetTradeStatistics`, and
/// `ShutdownServer`.
class SystemService {
  final generated.GetVersionClient _version;
  final generated.HelpClient _help;
  final generated.GetTradeStatisticsClient _stats;
  final generated.ShutdownServerClient _shutdown;
  final HavenoCallExecutor _exec;

  const SystemService(
    this._version,
    this._help,
    this._stats,
    this._shutdown,
    this._exec,
  );

  /// Returns the running Haveno daemon version.
  Future<GetVersionReply> getVersion({CallOptions? options}) => _exec.runUnary(
    'getVersion',
    (o) => _version.getVersion(GetVersionRequest(), options: o),
    options: options,
    retryable: true,
  );

  /// Returns help text for the specified gRPC method.
  Future<GetMethodHelpReply> getMethodHelp(
    GetMethodHelpRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getMethodHelp',
    (o) => _help.getMethodHelp(request, options: o),
    options: options,
    retryable: true,
  );

  /// Returns aggregated trade statistics from the daemon.
  Future<GetTradeStatisticsReply> getTradeStatistics({CallOptions? options}) =>
      _exec.runUnary(
        'getTradeStatistics',
        (o) =>
            _stats.getTradeStatistics(GetTradeStatisticsRequest(), options: o),
        options: options,
        retryable: true,
      );

  /// Requests a graceful shutdown of the Haveno daemon.
  Future<StopReply> stop({CallOptions? options}) => _exec.runUnary(
    'stop',
    (o) => _shutdown.stop(StopRequest(), options: o),
    options: options,
  );
}

/// Typed wrapper for `NotificationsClient`.
class NotificationsService {
  final generated.NotificationsClient _client;
  final HavenoCallExecutor _exec;

  const NotificationsService(this._client, this._exec);

  /// Opens the server-streaming notification listener.
  Stream<NotificationMessage> registerNotificationListener(
    RegisterNotificationListenerRequest request, {
    CallOptions? options,
  }) => _exec.runStream(
    'registerNotificationListener',
    (o) => _client.registerNotificationListener(request, options: o),
    options: options,
  );

  /// Sends a notification event through the daemon.
  Future<SendNotificationReply> sendNotification(
    SendNotificationRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'sendNotification',
    (o) => _client.sendNotification(request, options: o),
    options: options,
  );
}

/// Typed wrapper for `DisputesClient`.
class DisputesService {
  final generated.DisputesClient _client;
  final HavenoCallExecutor _exec;

  const DisputesService(this._client, this._exec);

  Future<GetDisputeReply> getDispute(
    GetDisputeRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getDispute',
    (o) => _client.getDispute(request, options: o),
    options: options,
    retryable: true,
  );

  Future<GetDisputesReply> getDisputes(
    GetDisputesRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getDisputes',
    (o) => _client.getDisputes(request, options: o),
    options: options,
    retryable: true,
  );

  Future<OpenDisputeReply> openDispute(
    OpenDisputeRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'openDispute',
    (o) => _client.openDispute(request, options: o),
    options: options,
  );

  Future<ResolveDisputeReply> resolveDispute(
    ResolveDisputeRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'resolveDispute',
    (o) => _client.resolveDispute(request, options: o),
    options: options,
  );

  Future<SendDisputeChatMessageReply> sendDisputeChatMessage(
    SendDisputeChatMessageRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'sendDisputeChatMessage',
    (o) => _client.sendDisputeChatMessage(request, options: o),
    options: options,
  );
}

/// Typed wrapper for `DisputeAgentsClient`.
class DisputeAgentsService {
  final generated.DisputeAgentsClient _client;
  final HavenoCallExecutor _exec;

  const DisputeAgentsService(this._client, this._exec);

  Future<RegisterDisputeAgentReply> registerDisputeAgent(
    RegisterDisputeAgentRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'registerDisputeAgent',
    (o) => _client.registerDisputeAgent(request, options: o),
    options: options,
  );

  Future<UnregisterDisputeAgentReply> unregisterDisputeAgent(
    UnregisterDisputeAgentRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'unregisterDisputeAgent',
    (o) => _client.unregisterDisputeAgent(request, options: o),
    options: options,
  );
}
