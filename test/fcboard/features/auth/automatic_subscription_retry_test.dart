import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/fcboard/domain/domain.dart';
import 'package:fl_clash/fcboard/features/auth/models/auth_state.dart';
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/features/initialization/models/initialization_state.dart';
import 'package:fl_clash/fcboard/features/initialization/providers/initialization_provider.dart';
import 'package:fl_clash/fcboard/features/profile/providers/profile_import_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Startup extends FCboardInitializationNotifier {
  _Startup(super.ref) {
    state = const InitializationState(status: InitializationStatus.ready);
  }
  @override
  Future<void> initialize() async {}
}

class _Auth extends FCboardUserAuthNotifier {
  @override
  UserAuthState build() => const UserAuthState(
        isAuthenticated: true,
        subscriptionInfo: DomainSubscription(
            subscribeUrl: 'https://example.test/sub',
            email: 'test@example.test',
            uuid: 'test',
            planId: 1,
            transferLimit: 100,
            uploadedBytes: 0,
            downloadedBytes: 0),
      );
}

class _Importer extends ProfileImportNotifier {
  _Importer(super.ref);
  int calls = 0;
  bool? background;
  @override
  Future<bool> importSubscription(String url,
      {bool forceRefresh = false, bool backgroundAccountSync = false}) async {
    background = backgroundAccountSync;
    calls++;
    return calls > 1;
  }
}

void main() {
  testWidgets(
      'failed automatic import retries; in-flight and success deduplicate',
      (tester) async {
    final previous = globalState.coreStatusReadyNotifier.value;
    globalState.coreStatusReadyNotifier.value = true;
    final container = ProviderContainer(overrides: [
      initializationProvider.overrideWith(_Startup.new),
      fcboardUserAuthProvider.overrideWith(_Auth.new),
      profileImportProvider.overrideWith(_Importer.new),
      currentProfileProvider.overrideWithValue(null),
    ]);
    final auth = container.read(fcboardUserAuthProvider.notifier);
    final importer =
        container.read(profileImportProvider.notifier) as _Importer;
    for (var attempt = 0; attempt < 3; attempt++) {
      auth.retryAutomaticSubscriptionImport();
      auth.retryAutomaticSubscriptionImport();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump();
      expect(importer.background, isTrue);
      expect(importer.calls, attempt == 0 ? 1 : 2);
    }
    container.dispose();
    globalState.coreStatusReadyNotifier.value = previous;
    await tester.pump(const Duration(seconds: 1));
  });
}
