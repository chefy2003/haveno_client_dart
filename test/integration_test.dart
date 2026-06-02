import 'package:test/test.dart';
import 'package:haveno_client_dart/haveno_client_dart.dart';
import 'package:haveno_client_dart/src/generated/grpc.pb.dart';
import 'package:grpc/grpc.dart';

void main() {
  late HavenoClient client;
  const host = 'localhost';
  const port = 9998;
  const apiPassword = 'test';
  final callOptions = CallOptions(metadata: {'password': apiPassword});

  setUp(() {
    client = HavenoClient(host: host, port: port);
  });

  tearDown(() async {
    await client.disconnect();
  });

  group('Haveno Integration Tests', () {
    test('Should connect and retrieve version', () async {
      final response = await client.version.getVersion(GetVersionRequest(), options: callOptions);
      expect(response.version, isNotEmpty);
      print('   Connected to Haveno version: ${response.version}');
    });

    test('Should check if account is initialized', () async {
      final response = await client.account.isAppInitialized(IsAppInitializedRequest(), options: callOptions);
      // We don't expect a specific value, just that the call succeeds
      expect(response.isAppInitialized, isNotNull);
    });

    test('Should list payment methods and verify PR #2030', () async {
      final response = await client.paymentAccounts.getPaymentMethods(GetPaymentMethodsRequest(), options: callOptions);
      expect(response.paymentMethods, isNotEmpty);
      
      final supportedIds = response.paymentMethods.map((m) => m.id).toList();
      expect(supportedIds, contains('PIX'));
      expect(supportedIds, contains('BIZUM'));
      expect(supportedIds, contains('WESTERN_UNION'));
    });

    test('Should retrieve PIX payment account form', () async {
      final response = await client.paymentAccounts.getPaymentAccountForm(
        GetPaymentAccountFormRequest(paymentMethodId: 'PIX'),
        options: callOptions
      );
      expect(response.paymentAccountForm.id.name, equals('PIX'));
      expect(response.paymentAccountForm.fields, isNotEmpty);
    });
  });
}
