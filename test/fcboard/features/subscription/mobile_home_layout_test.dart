import 'package:fl_clash/fcboard/features/subscription/widgets/mobile_home_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home connection state survives folding into a single column',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(
      body: MobileHomeLayout(
        information: SizedBox(), connection: TextField(),
        nodeSelector: SizedBox(), informationHeight: 148,
        connectionHeight: 284, nodeHeight: 64,
      ),
    )));
    final state = tester.state(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'keep connection');
    for (final size in [const Size(390, 844), const Size(1000, 900)]) {
      tester.view.physicalSize = size;
      await tester.pump();
      expect(tester.state(find.byType(TextField)), same(state));
      expect(find.text('keep connection'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('floating bars preserve the home controls within the usable area',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const bars = EdgeInsets.only(top: 80, bottom: 96);
    const connection = Key('connection');
    const node = Key('node');
    for (final size in [const Size(390, 920), const Size(760, 840)]) {
      tester.view.physicalSize = size;
      Rect? originalButton, originalNode;
      for (final extended in [false, true]) {
        await tester.pumpWidget(MaterialApp(
          home: Padding(
            padding: extended ? EdgeInsets.zero : bars,
            child: MobileHomeLayout(
              scrollInsets: extended ? bars : EdgeInsets.zero,
              information: const SizedBox.expand(),
              connection: const SizedBox.expand(key: connection),
              nodeSelector: const SizedBox.expand(key: node),
              informationHeight: 148, connectionHeight: 284, nodeHeight: 64,
            ),
          ),
        ));
        if (extended) {
          expect(tester.getRect(find.byKey(connection)), originalButton);
          expect(tester.getRect(find.byKey(node)), originalNode);
          expect(tester.getRect(find.byType(SingleChildScrollView)),
              Offset.zero & size);
        } else {
          originalButton = tester.getRect(find.byKey(connection));
          originalNode = tester.getRect(find.byKey(node));
        }
      }
    }
  });

  for (final size in [
    const Size(390, 650),
    const Size(1032, 1250),
    const Size(740, 300)
  ]) {
    testWidgets('Home cards align and remain reachable at $size',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const top = Key('information');
      const center = Key('connection');
      const bottom = Key('node');
      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(
        body: MobileHomeLayout(
          information: SizedBox.expand(key: top),
          connection: SizedBox.expand(key: center),
          nodeSelector: SizedBox.expand(key: bottom),
          informationHeight: 148,
          connectionHeight: 284,
          nodeHeight: 64,
        ),
      )));
      expect(tester.takeException(), isNull);
      if (size.width >= 720 && size.height >= 480) {
        expect(tester.getTopLeft(find.byKey(top)).dx,
            greaterThan(tester.getTopLeft(find.byKey(center)).dx));
        expect(tester.getBottomRight(find.byKey(bottom)).dy,
            lessThanOrEqualTo(size.height));
        return;
      }
      expect(tester.getTopLeft(find.byKey(top)), const Offset(16, 12));
      expect(tester.getSize(find.byKey(bottom)).width, size.width - 32);
      if (size.height >= 580) {
        expect(tester.getBottomRight(find.byKey(bottom)).dy, size.height - 24);
        final gapAbove = tester.getTopLeft(find.byKey(center)).dy -
            tester.getBottomRight(find.byKey(top)).dy;
        final gapBelow = tester.getTopLeft(find.byKey(bottom)).dy -
            tester.getBottomRight(find.byKey(center)).dy;
        expect(gapAbove, closeTo(gapBelow, 0.01));
      } else {
        await tester.drag(
            find.byType(SingleChildScrollView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.getBottomRight(find.byKey(bottom)).dy,
            lessThanOrEqualTo(size.height));
        expect(tester.takeException(), isNull);
      }
    });
  }
}
