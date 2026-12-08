import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:fl_clash/fcboard/router/adaptive_navigation_frame.dart';
import 'package:fl_clash/fcboard/widgets/navigation/mobile_navigation_bar.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/android_rotation_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'rotation uses the whole display in dp, including the 600dp boundary',
      (tester) async {
    final requests = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setPreferredOrientations') {
        requests.add(call.arguments);
      }
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(780, 1600);
    tester.view.display.size = const Size(1198, 1800);
    addTearDown(tester.view.reset);
    addTearDown(tester.view.display.reset);
    await tester.pumpWidget(const AndroidRotationPolicy(child: SizedBox()));
    // Keep the window phone-sized as the display unfolds and rotates.
    tester.view.display.size = const Size(1200, 1800);
    await tester.pump();
    tester.view.display.size = const Size(1800, 1200);
    await tester.pump();
    tester.view.display.size = const Size(780, 1600);
    await tester.pump();
    expect(requests, [
      ['DeviceOrientation.portraitUp'],
      [],
      ['DeviceOrientation.portraitUp'],
    ]);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
        'fixed header, capped body and bottom tabs in ${brightness.name} mode',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1200, 800);
      addTearDown(tester.view.reset);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
      tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 20);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      var tapped = -1;
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
        theme: ThemeData(brightness: brightness),
        localizationsDelegates: const [AppLocalizations.delegate],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(1.8)),
          child: child!,
        ),
        home: AdaptiveNavigationFrame(
          bottomOnly: true,
          extendBody: true,
          sideNavigation: const Text('side navigation'),
          bottomNavigation: MobileNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (value) => tapped = value),
          child: Builder(
              builder: (context) => FastCatPageScaffold(
                    rootPage: true,
                    appBar: AppBar(title: const Text('Title')),
                    body: ListView.builder(
                        controller: controller,
                        padding:
                            AndroidHandheldLayout.rootScrollInsets(context) +
                                const EdgeInsets.symmetric(vertical: 12),
                        itemCount: 100,
                        itemExtent: 60,
                        itemBuilder: (context, index) => Text('Item $index')),
                  )),
        ),
      )));
      await tester.pumpAndSettle();
      final title = find.text('Title');
      final list = find.byType(ListView);
      final origin = tester.getTopLeft(title);
      expect(tester.getSize(list).width, 760);
      expect(tester.getTopLeft(list).dx, 220);
      expect(origin.dx, 236);
      final capsule = find
          .byWidgetPredicate((w) => w is Material && w.shape is StadiumBorder);
      expect(tester.getSize(capsule).width, 440);
      expect(tester.getCenter(capsule).dx, 600);
      final barMaterial = find
          .descendant(of: find.byType(AppBar), matching: find.byType(Material))
          .first;
      expect(tester.widget<Material>(barMaterial).color, Colors.transparent);
      expect(tester.getTopLeft(list).dy, 0);
      expect(tester.getBottomRight(list).dy, 800);
      expect(
          tester.getTopLeft(find.text('Item 0')).dy, 24 + kToolbarHeight + 12);
      expect(tester.getBottomRight(capsule).dy, 800 - 20 - 8);
      expect(tester.widget<Material>(capsule).color!.a, closeTo(0.82, 0.01));
      for (final offset in [24.0, 48.0, 96.0, 0.0]) {
        controller.jumpTo(offset);
        await tester.pumpAndSettle();
        final alpha = tester.widget<Material>(barMaterial).color!.a;
        expect(alpha, closeTo((offset / 48).clamp(0.0, 1.0) * 0.85, 0.01));
      }
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.getBottomRight(find.text('Item 99')).dy,
          lessThanOrEqualTo(tester.getTopLeft(capsule).dy - 12));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(title), origin);
      expect(tester.widget<Material>(barMaterial).color,
          isNot(Colors.transparent));
      final listState = tester.state(find.byType(Scrollable));
      tester.view.physicalSize = const Size(360, 760);
      await tester.pumpAndSettle();
      expect(find.text('side navigation'), findsNothing);
      expect(tester.getSize(list).width, 360);
      expect(tester.getSize(capsule).width, 328);
      expect(tester.state(find.byType(Scrollable)), same(listState));
      final tabs = find.descendant(of: capsule, matching: find.byType(InkWell));
      expect(tabs, findsNWidgets(4));
      for (var i = 0; i < 4; i++) {
        await tester.tap(tabs.at(i));
        expect(tapped, i);
      }
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
