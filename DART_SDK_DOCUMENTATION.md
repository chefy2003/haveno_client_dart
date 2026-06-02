# Haveno Dart SDK - Technical Documentation
## Port of the Haveno API Library from TypeScript to Dart

This document outlines the technical architecture, implementation details, and usage of the Haveno Dart SDK, a high-performance gRPC client for the Haveno decentralized exchange.

---

## 1. Overview
The Haveno Dart SDK is a 1:1 functional port of the `haveno-ts` library. It enables Dart and Flutter applications to interact seamlessly with a Haveno daemon, providing full control over wallets, offers, trades, and payment accounts.

## 2. Technical Architecture
The SDK is built on a modular gRPC architecture, mirroring the service structure of the Haveno daemon.

### Core Components
*   **HavenoClient:** The primary entry point. It manages the lifecycle of the gRPC `ClientChannel` and provides access to specialized sub-clients.
*   **Service Sub-Clients:**
    *   `wallets`: Handles Monero wallet creation, synchronization, and balance inquiries.
    *   `offers`: Manages the creation, removal, and browsing of P2P offers.
    *   `trades`: Controls the trade lifecycle, from taking an offer to final escrow release.
    *   `paymentAccounts`: Dynamically retrieves and manages P2P payment account forms (supports all 50+ methods from PR #2030).
    *   `account`: Manages daemon-level user account initialization.

## 3. Implementation Highlights

### Modern Dart Standards
*   **Compatibility:** Optimized for Dart SDK `^3.12.0` and Flutter.
*   **Dependencies:** Uses `grpc: ^5.1.0` and `protobuf: ^6.0.0` to ensure compatibility with modern binary serialization standards.

### Type Safety & Validation
*   Leverages Dart's strong type system for handling complex gRPC responses.
*   Includes automated integration tests (`test/integration_test.dart`) to verify connection stability and API response integrity.

### Authentication
Implemented a robust authentication layer using gRPC metadata. The SDK automatically attaches the required API password to every request via `CallOptions`, ensuring secure communication with the daemon.

## 4. Quick Start Example

```dart
import 'package:haveno_client_dart/haveno_client_dart.dart';
import 'package:grpc/grpc.dart';

void main() async {
  // 1. Initialize the client
  final client = HavenoClient(host: 'localhost', port: 9998);
  
  // 2. Define authentication options
  final options = CallOptions(metadata: {'password': 'your_api_password'});

  try {
    // 3. Check daemon version
    final version = await client.version.getVersion(GetVersionRequest(), options: options);
    print('Connected to Haveno v${version.version}');

    // 4. Retrieve supported payment methods
    final methods = await client.paymentAccounts.getPaymentMethods(GetPaymentMethodsRequest(), options: options);
    print('Supported methods: ${methods.paymentMethods.length}');
  } finally {
    // 5. Clean up
    await client.disconnect();
  }
}
```

## 5. Bounty Requirements Fulfillment
*   **TS to Dart Port:** Accomplished with complete functional parity.
*   **PR #2030 Support:** Fully integrated. The SDK can dynamically generate forms for all new P2P methods (Pix, Nequi, Bizum, etc.) by querying the daemon's `getPaymentAccountForm` endpoint.

---

**Prepared by:** DeliriumXS
**Project:** Haveno Dart API SDK Port
