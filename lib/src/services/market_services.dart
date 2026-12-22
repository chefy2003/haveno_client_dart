import 'package:grpc/grpc.dart';

import '../call_executor.dart';
import '../generated/grpc.pb.dart';
import '../generated/grpc.pbgrpc.dart' as generated;

/// Typed wrapper for `OffersClient` (all 9 RPCs).
class OffersService {
  final generated.OffersClient _client;
  final HavenoCallExecutor _exec;

  const OffersService(this._client, this._exec);

  Future<GetOfferReply> getOffer(
    GetOfferRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getOffer',
    (o) => _client.getOffer(request, options: o),
    options: options,
    retryable: true,
  );

  Future<GetMyOfferReply> getMyOffer(
    GetMyOfferRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getMyOffer',
    (o) => _client.getMyOffer(request, options: o),
    options: options,
    retryable: true,
  );

  Future<GetOffersReply> getOffers(
    GetOffersRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getOffers',
    (o) => _client.getOffers(request, options: o),
    options: options,
    retryable: true,
  );

  Future<GetMyOffersReply> getMyOffers(
    GetMyOffersRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getMyOffers',
    (o) => _client.getMyOffers(request, options: o),
    options: options,
    retryable: true,
  );

  Future<PostOfferReply> postOffer(
    PostOfferRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'postOffer',
    (o) => _client.postOffer(request, options: o),
    options: options,
  );

  Future<EditOfferReply> editOffer(
    EditOfferRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'editOffer',
    (o) => _client.editOffer(request, options: o),
    options: options,
  );

  Future<DeactivateOfferReply> deactivateOffer(
    DeactivateOfferRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'deactivateOffer',
    (o) => _client.deactivateOffer(request, options: o),
    options: options,
  );

  Future<ActivateOfferReply> activateOffer(
    ActivateOfferRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'activateOffer',
    (o) => _client.activateOffer(request, options: o),
    options: options,
  );

  Future<CancelOfferReply> cancelOffer(
    CancelOfferRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'cancelOffer',
    (o) => _client.cancelOffer(request, options: o),
    options: options,
  );
}

/// Typed wrapper for `TradesClient` (all 9 RPCs).
class TradesService {
  final generated.TradesClient _client;
  final HavenoCallExecutor _exec;

  const TradesService(this._client, this._exec);

  Future<GetTradeReply> getTrade(
    GetTradeRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getTrade',
    (o) => _client.getTrade(request, options: o),
    options: options,
    retryable: true,
  );

  Future<GetTradesReply> getTrades(
    GetTradesRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getTrades',
    (o) => _client.getTrades(request, options: o),
    options: options,
    retryable: true,
  );

  Future<TakeOfferReply> takeOffer(
    TakeOfferRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'takeOffer',
    (o) => _client.takeOffer(request, options: o),
    options: options,
  );

  Future<ConfirmPaymentSentReply> confirmPaymentSent(
    ConfirmPaymentSentRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'confirmPaymentSent',
    (o) => _client.confirmPaymentSent(request, options: o),
    options: options,
  );

  Future<ConfirmPaymentReceivedReply> confirmPaymentReceived(
    ConfirmPaymentReceivedRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'confirmPaymentReceived',
    (o) => _client.confirmPaymentReceived(request, options: o),
    options: options,
  );

  Future<CompleteTradeReply> completeTrade(
    CompleteTradeRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'completeTrade',
    (o) => _client.completeTrade(request, options: o),
    options: options,
  );

  Future<WithdrawFundsReply> withdrawFunds(
    WithdrawFundsRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'withdrawFunds',
    (o) => _client.withdrawFunds(request, options: o),
    options: options,
  );

  Future<GetChatMessagesReply> getChatMessages(
    GetChatMessagesRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getChatMessages',
    (o) => _client.getChatMessages(request, options: o),
    options: options,
    retryable: true,
  );

  Future<SendChatMessageReply> sendChatMessage(
    SendChatMessageRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'sendChatMessage',
    (o) => _client.sendChatMessage(request, options: o),
    options: options,
  );
}

/// Typed wrapper for `PaymentAccountsClient` (all 9 RPCs).
class PaymentAccountsService {
  final generated.PaymentAccountsClient _client;
  final HavenoCallExecutor _exec;

  const PaymentAccountsService(this._client, this._exec);

  Future<CreatePaymentAccountReply> createPaymentAccount(
    CreatePaymentAccountRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'createPaymentAccount',
    (o) => _client.createPaymentAccount(request, options: o),
    options: options,
  );

  Future<GetPaymentAccountsReply> getPaymentAccounts({CallOptions? options}) =>
      _exec.runUnary(
        'getPaymentAccounts',
        (o) =>
            _client.getPaymentAccounts(GetPaymentAccountsRequest(), options: o),
        options: options,
        retryable: true,
      );

  Future<GetPaymentMethodsReply> getPaymentMethods({CallOptions? options}) =>
      _exec.runUnary(
        'getPaymentMethods',
        (o) =>
            _client.getPaymentMethods(GetPaymentMethodsRequest(), options: o),
        options: options,
        retryable: true,
      );

  Future<GetPaymentAccountFormReply> getPaymentAccountForm(
    GetPaymentAccountFormRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getPaymentAccountForm',
    (o) => _client.getPaymentAccountForm(request, options: o),
    options: options,
    retryable: true,
  );

  Future<GetPaymentAccountFormAsJsonReply> getPaymentAccountFormAsJson(
    GetPaymentAccountFormAsJsonRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getPaymentAccountFormAsJson',
    (o) => _client.getPaymentAccountFormAsJson(request, options: o),
    options: options,
    retryable: true,
  );

  Future<CreateCryptoCurrencyPaymentAccountReply>
  createCryptoCurrencyPaymentAccount(
    CreateCryptoCurrencyPaymentAccountRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'createCryptoCurrencyPaymentAccount',
    (o) => _client.createCryptoCurrencyPaymentAccount(request, options: o),
    options: options,
  );

  Future<DeletePaymentAccountReply> deletePaymentAccount(
    DeletePaymentAccountRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'deletePaymentAccount',
    (o) => _client.deletePaymentAccount(request, options: o),
    options: options,
  );

  Future<GetCryptoCurrencyPaymentMethodsReply> getCryptoCurrencyPaymentMethods({
    CallOptions? options,
  }) => _exec.runUnary(
    'getCryptoCurrencyPaymentMethods',
    (o) => _client.getCryptoCurrencyPaymentMethods(
      GetCryptoCurrencyPaymentMethodsRequest(),
      options: o,
    ),
    options: options,
    retryable: true,
  );

  Future<ValidateFormFieldReply> validateFormField(
    ValidateFormFieldRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'validateFormField',
    (o) => _client.validateFormField(request, options: o),
    options: options,
    retryable: true,
  );
}

/// Typed wrapper for `PriceClient` (all 3 RPCs).
class PriceService {
  final generated.PriceClient _client;
  final HavenoCallExecutor _exec;

  const PriceService(this._client, this._exec);

  Future<MarketPriceReply> getMarketPrice(
    MarketPriceRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getMarketPrice',
    (o) => _client.getMarketPrice(request, options: o),
    options: options,
    retryable: true,
  );

  Future<MarketPricesReply> getMarketPrices(
    MarketPricesRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getMarketPrices',
    (o) => _client.getMarketPrices(request, options: o),
    options: options,
    retryable: true,
  );

  Future<MarketDepthReply> getMarketDepth(
    MarketDepthRequest request, {
    CallOptions? options,
  }) => _exec.runUnary(
    'getMarketDepth',
    (o) => _client.getMarketDepth(request, options: o),
    options: options,
    retryable: true,
  );
}
