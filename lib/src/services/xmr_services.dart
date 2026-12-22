import 'package:grpc/grpc.dart';

import '../call_executor.dart';
import '../generated/grpc.pb.dart';
import '../generated/grpc.pbgrpc.dart' as generated;

/// Typed wrapper for `XmrConnectionsClient` (all 9 RPCs).
class XmrConnectionsService {
  final generated.XmrConnectionsClient _client;
  final HavenoCallExecutor _exec;

  const XmrConnectionsService(this._client, this._exec);

  Future<AddConnectionReply> addConnection(
    AddConnectionRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'addConnection',
    (o) => _client.addConnection(request, options: o),
    options: options,
  );

  Future<RemoveConnectionReply> removeConnection(
    RemoveConnectionRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'removeConnection',
    (o) => _client.removeConnection(request, options: o),
    options: options,
  );

  Future<GetConnectionReply> getConnection(
    GetConnectionRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getConnection',
    (o) => _client.getConnection(request, options: o),
    options: options,
    retryable: true,
  );

  Future<GetConnectionsReply> getConnections(
    GetConnectionsRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getConnections',
    (o) => _client.getConnections(request, options: o),
    options: options,
    retryable: true,
  );

  Future<SetConnectionReply> setConnection(
    SetConnectionRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'setConnection',
    (o) => _client.setConnection(request, options: o),
    options: options,
  );

  Future<CheckConnectionReply> checkConnection(
    CheckConnectionRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'checkConnection',
    (o) => _client.checkConnection(request, options: o),
    options: options,
    retryable: true,
  );

  Future<GetBestConnectionReply> getBestConnection(
    GetBestConnectionRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getBestConnection',
    (o) => _client.getBestConnection(request, options: o),
    options: options,
    retryable: true,
  );

  Future<SetAutoSwitchReply> setAutoSwitch(
    SetAutoSwitchRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'setAutoSwitch',
    (o) => _client.setAutoSwitch(request, options: o),
    options: options,
  );

  Future<GetAutoSwitchReply> getAutoSwitch({CallOptions? options}) =>
      _exec.runUnary(
        'getAutoSwitch',
        (o) => _client.getAutoSwitch(GetAutoSwitchRequest(), options: o),
        options: options,
        retryable: true,
      );
}

/// Typed wrapper for `XmrNodeClient` (all 4 RPCs).
class XmrNodeService {
  final generated.XmrNodeClient _client;
  final HavenoCallExecutor _exec;

  const XmrNodeService(this._client, this._exec);

  Future<IsXmrNodeOnlineReply> isXmrNodeOnline({CallOptions? options}) =>
      _exec.runUnary(
        'isXmrNodeOnline',
        (o) => _client.isXmrNodeOnline(IsXmrNodeOnlineRequest(), options: o),
        options: options,
        retryable: true,
      );

  Future<GetXmrNodeSettingsReply> getXmrNodeSettings({CallOptions? options}) =>
      _exec.runUnary(
        'getXmrNodeSettings',
        (o) =>
            _client.getXmrNodeSettings(GetXmrNodeSettingsRequest(), options: o),
        options: options,
        retryable: true,
      );

  Future<StartXmrNodeReply> startXmrNode(
    StartXmrNodeRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'startXmrNode',
    (o) => _client.startXmrNode(request, options: o),
    options: options,
  );

  Future<StopXmrNodeReply> stopXmrNode({CallOptions? options}) =>
      _exec.runUnary(
        'stopXmrNode',
        (o) => _client.stopXmrNode(StopXmrNodeRequest(), options: o),
        options: options,
      );
}
