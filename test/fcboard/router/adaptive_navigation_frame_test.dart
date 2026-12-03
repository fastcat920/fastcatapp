import 'package:fl_clash/fcboard/router/adaptive_navigation_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('folding and split windows preserve the mounted page and input',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MaterialApp(
      home: AdaptiveNavigationFrame(
        sideNavigation: SizedBox(width: 96, child: Text('side')),
        bottomNavigation: Text('bottom'),
        child: TextField(),
      ),
    ));
    final state = tester.state(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'preserved');
    expect(find.text('side'), findsOneWidget);
    for (final size in [
      const Size(390, 844),
      const Size(1000, 740),
      const Size(480, 740),
      const Size(740, 1000)
    ]) {
      tester.view.physicalSize = size;
      await tester.pump();
      expect(tester.state(find.byType(TextField)), same(state));
      expect(find.text('preserved'), findsOneWidget);
      expect(find.text(size.width >= 600 ? 'side' : 'bottom'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
