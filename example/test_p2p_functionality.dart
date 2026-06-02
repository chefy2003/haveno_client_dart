import 'package:haveno_client_dart/haveno_client_dart.dart';
import 'package:haveno_client_dart/src/generated/grpc.pb.dart';
import 'package:grpc/grpc.dart';

void main() async {
  print('--- Haveno P2P Test Report ---');
  final client = HavenoClient(host: 'localhost', port: 9998);
  
  // Set the password if required. 
  // Based on the daemon startup, we used --apiPassword=test
  final callOptions = CallOptions(metadata: {'password': 'test'});

  try {
    print('1. Checking Daemon Version...');
    final version = await client.version.getVersion(GetVersionRequest(), options: callOptions);
    print('   Version: ${version.version}');

    print('2. Checking if Account is Initialized...');
    final isInit = await client.account.isAppInitialized(IsAppInitializedRequest(), options: callOptions);
    print('   Is Initialized: ${isInit.isAppInitialized}');

    print('3. Creating/Opening Account...');
    // We try to create/open the account.
    // Use "test_dart_wallet" / "12345" as requested.
    try {
       await client.account.createAccount(CreateAccountRequest(password: '12345'), options: callOptions);
       print('   Account created successfully.');
    } catch (e) {
       print('   Account creation failed (maybe already exists), trying to open...');
       await client.account.openAccount(OpenAccountRequest(password: '12345'), options: callOptions);
       print('   Account opened successfully.');
    }

    print('4. Verifying P2P Payment Methods (PR #2030)...');
    final paymentMethods = await client.paymentAccounts.getPaymentMethods(GetPaymentMethodsRequest(), options: callOptions);
    print('   Number of supported payment methods: ${paymentMethods.paymentMethods.length}');
    
    final p2pMethodsToCheck = ['PIX', 'NEQUI', 'BIZUM', 'SATISPAY', 'TIKKIE', 'WESTERN_UNION'];
    for (var method in p2pMethodsToCheck) {
      final exists = paymentMethods.paymentMethods.any((m) => m.id == method);
      print('   Method $method supported: ${exists ? "YES" : "NO"}');
    }
    
    print('5. Testing P2P Capabilities (Payment Account Forms)...');
    // Try to get a form for one of the new methods, e.g., PIX
    try {
      final pixForm = await client.paymentAccounts.getPaymentAccountForm(GetPaymentAccountFormRequest(paymentMethodId: 'PIX'), options: callOptions);
      print('   PIX Form ID: ${pixForm.paymentAccountForm.id}');
      print('   PIX Fields: ${pixForm.paymentAccountForm.fields.map((f) => f.id).toList()}');
    } catch (e) {
      print('   Could not retrieve PIX form: $e');
    }
    
    print('--- End of Report ---');
  } catch (e) {
    print('Error during test: $e');
  } finally {
    await client.disconnect();
  }
}
