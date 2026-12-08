import 'dart:ui' as ui;

import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:fl_clash/fcboard/router/adaptive_navigation_frame.dart';
import 'package:fl_clash/fcboard/widgets/navigation/mobile_navigation_bar.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/android_rotation_policy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final extended in [true, false]) {
    testWidgets(
        'nested page avoids capsule and fixed actions (extended=$extended)',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 700);
      tester.view.padding = const FakeViewPadding(bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(bottom: 24);
      addTearDown(tester.view.reset);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      const action = Key('bottom action');
      const lastRow = Key('last row');
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: AdaptiveNavigationFrame(
          bottomOnly: true,
          extendBody: extended,
          sideNavigation: const SizedBox(),
          bottomNavigation: MobileNavigationBar(
            selectedIndex: 3,
            onDestinationSelected: (_) {},
          ),
          child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (_) => FastCatPageScaffold(
                      appBar: AppBar(title: const Text('Settings')),
                      body: ListView(controller: controller, children: const [
                        SizedBox(height: 1500),
                        SizedBox(
                            key: lastRow, height: 48, child: Text('About')),
                      ]),
                      bottomNavigationBar:
                          const SizedBox(key: action, height: 48),
                    ),
                  )),
        ),
      )));
      await tester.pumpAndSettle();
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      final menuTop = tester.getTopLeft(find.byType(MobileNavigationBar)).dy;
      expect(tester.getBottomRight(find.byKey(action)).dy,
          lessThanOrEqualTo(menuTop));
      expect(tester.getBottomRight(find.byKey(lastRow)).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.byKey(action)).dy));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  testWidgets('root insets reserve capsule space without inherited padding',
      (tester) async {
    late EdgeInsets insets;
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(),
        child: Builder(builder: (context) {
          insets = AndroidHandheldLayout.rootScrollInsets(context);
          return const SizedBox();
        }),
      ),
    ));
    expect(insets.bottom, 66);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('subpage toolbar uses glass and preserves custom leading',
      (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(
      home: FastCatPageScaffold(
        appBar: AppBar(
          leading: const Icon(Icons.close),
          title: const Text('Details'),
        ),
        body: ListView(
          controller: controller,
          children: const [SizedBox(height: 2000)],
        ),
      ),
    ));
    controller.jumpTo(100);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(AndroidNavigationGlass)),
        findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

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
          bottomNavigation: StatefulBuilder(
            builder: (context, setState) => MobileNavigationBar(
              selectedIndex: tapped < 0 ? 0 : tapped,
              onDestinationSelected: (value) => setState(() => tapped = value),
            ),
          ),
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
      expect(tester.getBottomRight(capsule).dy, 800 - 20 - 2);
      expect(tester.getSize(capsule).height, 66);
      expect(
          find.descendant(
              of: find.byType(MobileNavigationBar),
              matching: find.byType(BackdropFilter)),
          findsNWidgets(2));
      final headerBlur = find.descendant(
          of: find.byType(AppBar), matching: find.byType(BackdropFilter));
      for (final offset in [24.0, 48.0, 96.0, 0.0]) {
        controller.jumpTo(offset);
        await tester.pumpAndSettle();
        expect(headerBlur, offset == 0 ? findsNothing : findsOneWidget);
      }
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.getBottomRight(find.text('Item 99')).dy,
          lessThanOrEqualTo(tester.getTopLeft(capsule).dy - 12));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(title), origin);
      expect(tester.widget<Material>(barMaterial).color, Colors.transparent);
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
        await tester.pumpAndSettle();
        expect(tapped, i);
        final indicator = find.descendant(
            of: find.byType(AnimatedAlign),
            matching: find.byType(DecoratedBox));
        final pill = tester.getRect(indicator);
        final label =
            find.descendant(of: tabs.at(i), matching: find.byType(Text));
        final icon =
            find.descendant(of: tabs.at(i), matching: find.byType(Icon));
        expect(pill.contains(tester.getCenter(icon)), isTrue);
        expect(pill.contains(tester.getCenter(label)), isTrue);
      }
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  testWidgets(
      'bottom fade covers the safe inset and passes taps outside the pill',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 640);
    tester.view.padding = const FakeViewPadding(bottom: 20);
    addTearDown(tester.view.reset);
    final capture = GlobalKey();
    var contentTaps = 0;
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
      theme: ThemeData(
          colorScheme: const ColorScheme.light(surface: Colors.white)),
      localizationsDelegates: const [AppLocalizations.delegate],
      home: RepaintBoundary(
          key: capture,
          child: Scaffold(
            extendBody: true,
            body: GestureDetector(
              onTap: () => contentTaps++,
              child: CustomPaint(
                  painter: _Stripes(), child: const SizedBox.expand()),
            ),
            bottomNavigationBar: MobileNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
          )),
    )));
    await tester.pumpAndSettle();
    final capsule = find
        .byWidgetPredicate((w) => w is Material && w.shape is StadiumBorder);
    expect(tester.getSize(capsule).height, 60);
    expect(tester.getBottomRight(capsule).dy, 618);
    final tabs = find.descendant(of: capsule, matching: find.byType(InkWell));
    expect(tester.getSize(tabs.first).height, greaterThanOrEqualTo(48));
    await tester.tapAt(const Offset(20, 605));
    expect(contentTaps, 1);
    final boundary =
        capture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final samples = await tester.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final bytes =
            (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        return [
          for (final y in [550, 554, 603, 639])
            bytes.getUint8((image.width * y + 700) * 4),
          // The black stripe gains light from its white neighbours only when blurred.
          bytes.getUint8((image.width * 630 + 82) * 4),
          bytes.getUint8((image.width * 630 + 700) * 4),
        ];
      } finally {
        image.dispose();
      }
    });
    expect(samples!.first, 0);
    expect(samples[1], closeTo(0, 3));
    expect(samples[2], greaterThan(samples[1]));
    expect(samples[3], greaterThan(samples[2]));
    expect(samples[3], closeTo(255 * .70, 3));
    expect(samples[4], greaterThan(samples[5] + 5));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
      'scrolled header softens detail progressively toward the status bar',
      (tester) async {
    final capture = GlobalKey();
    final controller = ScrollController();
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 640);
    tester.view.padding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(
          colorScheme: const ColorScheme.light(surface: Colors.white)),
      home: RepaintBoundary(
        key: capture,
        child: FastCatPageScaffold(
          rootPage: true,
          appBar: AppBar(toolbarHeight: 68, title: const Text('Title')),
          body: ListView(controller: controller, children: [
            CustomPaint(
                size: const Size(double.infinity, 2000), painter: _Stripes()),
          ]),
        ),
      ),
    ));
    controller.jumpTo(200);
    await tester.pumpAndSettle();
    final barBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    expect(barBottom, 24 + 68);
    final boundary =
        capture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final contrasts = await tester.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final bytes =
            (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        int red(int x, int y) => bytes.getUint8((image.width * y + x) * 4);
        return [
          for (final y in [
            3,
            (barBottom * .65).round(),
            barBottom.floor() - 1,
            barBottom.ceil(),
            barBottom.ceil() + 2
          ])
            (red(402, y) - red(406, y)).abs(),
          red(700, barBottom.floor() - 1),
          red(700, 1),
        ];
      } finally {
        image.dispose();
      }
    });
    expect(contrasts![0], lessThan(25));
    expect(contrasts[0] + 25, lessThan(contrasts[1]));
    expect(contrasts[1] + 25, lessThan(contrasts[2]));
    expect(contrasts[2], lessThan(contrasts[3]));
    expect(contrasts[2], closeTo(contrasts[3], 8),
        reason:
            'Detail just inside the AppBar should match the adjacent content');
    expect(contrasts[3], 255);
    expect(contrasts[4], 255);
    expect(contrasts[5], closeTo(0, 5));
    expect(contrasts[6], closeTo(255 * .70, 5));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}

class _Stripes extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(Colors.white, BlendMode.src);
    final paint = Paint()..color = Colors.black;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 4, size.height), paint);
    }
    // A solid patch isolates the tint opacity from the blur.
    canvas.drawRect(
        Rect.fromLTWH(size.width * .75, 0, size.width * .25, size.height),
        paint);
  }

  @override
  bool shouldRepaint(_Stripes oldDelegate) => false;
}
