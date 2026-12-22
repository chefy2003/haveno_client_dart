import 'package:grpc/grpc.dart';

import '../call_executor.dart';
import '../generated/grpc.pb.dart';
import '../generated/grpc.pbgrpc.dart' as generated;

/// Typed wrapper for `AccountClient` (all 10 RPCs).
class AccountService {
  final generated.AccountClient _client;
  final HavenoCallExecutor _exec;

  const AccountService(this._client, this._exec);

  Future<AccountExistsReply> accountExists({CallOptions? options}) =>
      _exec.runUnary(
        'accountExists',
        (o) => _client.accountExists(AccountExistsRequest(), options: o),
        options: options,
        retryable: true,
      );

  Future<IsAccountOpenReply> isAccountOpen({CallOptions? options}) =>
      _exec.runUnary(
        'isAccountOpen',
        (o) => _client.isAccountOpen(IsAccountOpenRequest(), options: o),
        options: options,
        retryable: true,
      );

  Future<CreateAccountReply> createAccount(
    CreateAccountRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'createAccount',
    (o) => _client.createAccount(request, options: o),
    options: options,
  );

  Future<OpenAccountReply> openAccount(
    OpenAccountRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'openAccount',
    (o) => _client.openAccount(request, options: o),
    options: options,
  );

  Future<IsAppInitializedReply> isAppInitialized({CallOptions? options}) =>
      _exec.runUnary(
        'isAppInitialized',
        (o) => _client.isAppInitialized(IsAppInitializedRequest(), options: o),
        options: options,
        retryable: true,
      );

  Future<ChangePasswordReply> changePassword(
    ChangePasswordRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'changePassword',
    (o) => _client.changePassword(request, options: o),
    options: options,
  );

  Future<CloseAccountReply> closeAccount({CallOptions? options}) =>
      _exec.runUnary(
        'closeAccount',
        (o) => _client.closeAccount(CloseAccountRequest(), options: o),
        options: options,
      );

  Future<DeleteAccountReply> deleteAccount(
    DeleteAccountRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'deleteAccount',
    (o) => _client.deleteAccount(request, options: o),
    options: options,
  );

  /// Streams account backup chunks from the Haveno daemon.
  Stream<BackupAccountReply> backupAccount(
    BackupAccountRequest request, {
    CallOptions? options,
  }) => _exec.runStream(
    'backupAccount',
    (o) => _client.backupAccount(request, options: o),
    options: options,
  );

  Future<RestoreAccountReply> restoreAccount(
    RestoreAccountRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'restoreAccount',
    (o) => _client.restoreAccount(request, options: o),
    options: options,
  );
}

/// Typed wrapper for `WalletsClient` (all 15 RPCs).
class WalletsService {
  final generated.WalletsClient _client;
  final HavenoCallExecutor _exec;

  const WalletsService(this._client, this._exec);

  Future<GetBalancesReply> getBalances({CallOptions? options}) =>
      _exec.runUnary(
        'getBalances',
        (o) => _client.getBalances(GetBalancesRequest(), options: o),
        options: options,
        retryable: true,
      );

  Future<GetXmrSeedReply> getXmrSeed({CallOptions? options}) => _exec.runUnary(
    'getXmrSeed',
    (o) => _client.getXmrSeed(GetXmrSeedRequest(), options: o),
    options: options,
    retryable: false,
  );

  Future<GetXmrPrimaryAddressReply> getXmrPrimaryAddress({
    CallOptions? options,
  }) => _exec.runUnary(
    'getXmrPrimaryAddress',
    (o) =>
        _client.getXmrPrimaryAddress(GetXmrPrimaryAddressRequest(), options: o),
    options: options,
    retryable: true,
  );

  Future<GetXmrNewSubaddressReply> getXmrNewSubaddress(
    GetXmrNewSubaddressRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getXmrNewSubaddress',
    (o) => _client.getXmrNewSubaddress(request, options: o),
    options: options,
  );

  Future<GetXmrTxsReply> getXmrTxs(
    GetXmrTxsRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getXmrTxs',
    (o) => _client.getXmrTxs(request, options: o),
    options: options,
    retryable: true,
  );

  Future<CreateXmrTxReply> createXmrTx(
    CreateXmrTxRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'createXmrTx',
    (o) => _client.createXmrTx(request, options: o),
    options: options,
  );

  Future<CreateXmrSweepTxsReply> createXmrSweepTxs(
    CreateXmrSweepTxsRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'createXmrSweepTxs',
    (o) => _client.createXmrSweepTxs(request, options: o),
    options: options,
  );

  Future<RelayXmrTxsReply> relayXmrTxs(
    RelayXmrTxsRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'relayXmrTxs',
    (o) => _client.relayXmrTxs(request, options: o),
    options: options,
  );

  Future<GetAddressBalanceReply> getAddressBalance(
    GetAddressBalanceRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getAddressBalance',
    (o) => _client.getAddressBalance(request, options: o),
    options: options,
    retryable: true,
  );

  Future<GetFundingAddressesReply> getFundingAddresses({
    CallOptions? options,
  }) => _exec.runUnary(
    'getFundingAddresses',
    (o) =>
        _client.getFundingAddresses(GetFundingAddressesRequest(), options: o),
    options: options,
    retryable: true,
  );

  Future<SetWalletPasswordReply> setWalletPassword(
    SetWalletPasswordRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'setWalletPassword',
    (o) => _client.setWalletPassword(request, options: o),
    options: options,
  );

  Future<RemoveWalletPasswordReply> removeWalletPassword(
    RemoveWalletPasswordRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'removeWalletPassword',
    (o) => _client.removeWalletPassword(request, options: o),
    options: options,
  );

  Future<LockWalletReply> lockWallet({CallOptions? options}) => _exec.runUnary(
    'lockWallet',
    (o) => _client.lockWallet(LockWalletRequest(), options: o),
    options: options,
  );

  Future<UnlockWalletReply> unlockWallet(
    UnlockWalletRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'unlockWallet',
    (o) => _client.unlockWallet(request, options: o),
    options: options,
  );

  Future<GetWalletHeightReply> getHeight({CallOptions? options}) =>
      _exec.runUnary(
        'getHeight',
        (o) => _client.getHeight(GetWalletHeightRequest(), options: o),
        options: options,
        retryable: true,
      );
}
