import 'package:fl_clash/fcboard/domain/domain.dart';
import 'package:fl_clash/fcboard/features/auth/auth.dart';
import 'package:fl_clash/fcboard/features/subscription/providers/fcboard_subscription_provider.dart';
import 'package:fl_clash/fcboard/features/subscription/widgets/subscription_usage_card.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Auth extends FCboardUserAuthNotifier {
  @override
  UserAuthState build() => const UserAuthState(isInitialized: true);
}

class _Plans extends FCboardSubscriptionNotifier {
  @override
  List<DomainPlan> build() => [];
}

void main() {
  for (final hasExpiry in [false, true]) {
    testWidgets('home plan centers its content with expiry=$hasExpiry',
        (tester) async {
      final now = DateTime.now();
      final plan = DomainSubscription(
        subscribeUrl: '',
        email: '',
        uuid: '',
        planId: 1,
        planName:
            'An example with a long subscription name that wraps on a small screen',
        transferLimit: 1000000000,
        uploadedBytes: 10,
        downloadedBytes: 20,
        expiredAt: hasExpiry ? now.add(const Duration(days: 30)) : null,
        nextResetAt: hasExpiry ? now.add(const Duration(days: 10)) : null,
      );
      await tester.pumpWidget(ProviderScope(
        overrides: [
          fcboardUserProvider.overrideWith(_Auth.new),
          fcboardSubscriptionProvider.overrideWith(_Plans.new),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: Scaffold(
              body: Center(
                  child: SizedBox(
            width: 320,
            child: SubscriptionUsageCard(
              subscriptionInfo: plan,
              fixedHeight: 136,
              showActions: false,
              contentAlignment: MainAxisAlignment.center,
              prefixUsedTraffic: true,
            ),
          ))),
        ),
      ));
      await tester.pumpAndSettle();
      final card = tester.getRect(find.byType(SubscriptionUsageCard));
      final title = tester.getRect(find.text(plan.planName!));
      final usage = tester.getRect(find.textContaining(' / '));
      expect(title.top - card.top, closeTo(card.bottom - usage.bottom, 0.5));
      expect(tester.takeException(), isNull);
    });
  }
}
