# FCboard Flutter SDK

FastCat uses this package for FCboard authentication, account data, subscriptions,
payments, tickets and notices. The SDK initializes a single API implementation.

```dart
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';

final sdk = FCboardSDK.instance;
await sdk.initialize('https://gateway.example.com', apiPrefix: '/api/v1');
```

The API prefix may come from signed remote configuration. Existing auth data
and local storage keys remain compatible with prior FastCat versions.
