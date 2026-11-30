import 'package:fl_clash/fcboard/features/subscription/widgets/home_brand_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('service badge leaves room for website at narrow widths',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final width in [369.0, 320.0]) {
      tester.view.physicalSize = Size(width, 700);
      for (final scale in [1.0, 1.3]) {
        var opened = false;
        await tester.pumpWidget(MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
              appBar: AppBar(
            titleSpacing: 16,
            title: const HomeBrandTitle(
                brandName: 'FastCat',
                badgeLabel: 'Recovering',
                badgeIcon: Icons.sync,
                badgeDetail: 'Checking service availability.',
                badgeForeground: Colors.black,
                badgeBackground: Colors.white,
                badgeBorder: Colors.grey),
            actions: [
              const SizedBox(width: 48),
              Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: TextButton.icon(
                      onPressed: () => opened = true,
                      icon: const Icon(Icons.language, size: 18),
                      label: const Text('Website'))),
            ],
          )),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.getTopRight(find.byIcon(Icons.sync)).dx,
            lessThan(tester.getTopLeft(find.text('Website')).dx));
        await tester.tap(find.text('Website'));
        expect(opened, isTrue);
      }
    }
  });
}
