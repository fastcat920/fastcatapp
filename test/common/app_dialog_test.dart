import 'package:fl_clash/common/app_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in AppDialogSize.values) {
    testWidgets('uses the outer width for ${size.name}', (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final width in [369.0, 1024.0]) {
        await tester.binding.setSurfaceSize(Size(width, 800));
        await tester.pumpWidget(MaterialApp(
            home: AppDialogSurface(
          size: size,
          title: const Text('Title'),
          content: const Text('Message'),
        )));
        await tester.pumpAndSettle();
        final surface = find
            .descendant(
                of: find.byType(Dialog), matching: find.byType(Material))
            .first;
        expect(tester.getSize(surface).width,
            width < size.width ? width - 2 * size.margin : size.width);
      }
    });
  }

  testWidgets('large English actions stack and remain tappable',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 550));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var pressed = false;
    await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
      data: const MediaQueryData(
          size: Size(320, 550), textScaler: TextScaler.linear(1.3)),
      child: AppDialogSurface(
        title: const Text('Confirm new period'),
        content: const Text('Review your subscription before continuing.'),
        actions: [
          OutlinedButton(onPressed: () {}, child: const Text('Cancel')),
          FilledButton(
              onPressed: () => pressed = true,
              child: const Text('Start next billing period')),
        ],
      ),
    )));
    final cancel = tester.getRect(find.byType(OutlinedButton));
    final confirm = tester.getRect(find.byType(FilledButton));
    expect(confirm.top, greaterThanOrEqualTo(cancel.bottom + 8));
    expect(confirm.height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Start next billing period'));
    expect(pressed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
