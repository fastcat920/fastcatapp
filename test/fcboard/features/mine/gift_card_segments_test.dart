import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/features/mine/pages/gift_card_page.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'switching gift card sections preserves the code and isolates record errors',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        fcboardSdkProvider
            .overrideWith((ref) async => throw StateError('offline')),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        home: const GiftCardPage(),
      ),
    ));
    await tester.pumpAndSettle();
    final labels =
        AppLocalizations.of(tester.element(find.byType(GiftCardPage)));
    await tester.enterText(find.byType(TextField), 'EXAMPLE');
    expect(find.text(labels.fcboardGiftCardUsageGuideItem1), findsOneWidget);
    await tester.tap(find.text(labels.fcboardGiftCardRedemptionRecords));
    await tester.pumpAndSettle();
    expect(find.text(labels.fcboardGiftCardUsageGuideItem1), findsNothing);
    expect(find.text(labels.fcboardRetry), findsOneWidget);
    await tester.tap(find.text(labels.fcboardUsageInstructions));
    await tester.pumpAndSettle();
    expect(find.text(labels.fcboardRetry), findsNothing);
    expect(find.text('EXAMPLE'), findsOneWidget);
  });
}
