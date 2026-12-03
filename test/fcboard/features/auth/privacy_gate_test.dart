import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/privacy_gate.dart';

void main() {
  for (final language in ['zh-CN', 'en']) {
    for (final size in [const Size(320, 360), const Size(800, 1200)]) {
      testWidgets('privacy actions stay side by side at $size in $language',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await tester.pumpWidget(PrivacyGate(
            preferences: prefs, localeTag: language, child: const SizedBox()));
        final zh = language.startsWith('zh');
        final privacy = find.text(zh ? '阅读隐私政策' : 'Read Privacy Policy');
        final terms = find.text(zh ? '阅读服务条款' : 'Read Terms of Service');
        final decline = find.text(zh ? '暂不同意' : 'Not now');
        final proceed = find.text(zh ? '同意并继续' : 'Agree and Continue');
        expect(decline.hitTestable(), findsOneWidget);
        expect(proceed.hitTestable(), findsOneWidget);
        expect(tester.getCenter(decline).dy, tester.getCenter(proceed).dy);
        expect(tester.getCenter(decline).dx,
            lessThan(tester.getCenter(proceed).dx));
        final declinePosition = tester.getCenter(decline);
        final proceedPosition = tester.getCenter(proceed);
        if (size.height < 500) {
          expect(tester.getBottomRight(find.byType(FilledButton)).dy,
              closeTo(size.height - 24, 1));
          expect(privacy.hitTestable(), findsNothing);
          await tester.scrollUntilVisible(privacy, 240,
              scrollable: find.byType(Scrollable));
          await tester.pumpAndSettle();
          expect(privacy.hitTestable(), findsOneWidget);
          expect(tester.getCenter(decline), declinePosition);
          expect(tester.getCenter(proceed), proceedPosition);
        } else {
          expect(tester.getBottomRight(find.byType(FilledButton)).dy,
              lessThan(size.height - 24));
        }
        expect(tester.getCenter(privacy).dy, tester.getCenter(terms).dy);
        expect(
            tester.getCenter(privacy).dx, lessThan(tester.getCenter(terms).dx));
        final button = tester.widget<TextButton>(
            find.widgetWithText(TextButton, zh ? '暂不同意' : 'Not now'));
        expect(button.style!.foregroundColor!.resolve({}),
            const Color(0xFFB3261E));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('focus can move directly between the two consent buttons',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PrivacyGate(
        preferences: prefs, localeTag: 'en', child: const SizedBox()));
    final decline = Focus.of(tester.element(find.text('Not now')));
    final proceed = Focus.of(tester.element(find.text('Agree and Continue')));
    decline.requestFocus();
    await tester.pumpAndSettle();
    expect(decline.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(proceed.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(decline.hasFocus, isTrue);
  });

  testWidgets(
      'application is not mounted before acknowledgement or after decline',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var mounted = false;
    await tester.pumpWidget(PrivacyGate(
        preferences: prefs,
        child: Builder(builder: (_) {
          mounted = true;
          return const SizedBox();
        })));
    expect(mounted, false);
    await tester.tap(find.text('Not now'));
    await tester.pump();
    expect(mounted, false);
    expect(prefs.getString(PrivacyGate.preferenceKey), isNull);
    await tester.ensureVisible(find.text('Agree and Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agree and Continue'));
    await tester.pumpAndSettle();
    expect(mounted, true);
    expect(prefs.getString(PrivacyGate.preferenceKey), PrivacyGate.version);
  });

  testWidgets(
      'current acknowledgement opens app; outdated acknowledgement asks again',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {PrivacyGate.preferenceKey: PrivacyGate.version});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PrivacyGate(
        preferences: prefs,
        child: const Text('app', textDirection: TextDirection.ltr)));
    expect(find.text('app'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await prefs.setString(PrivacyGate.preferenceKey, 'old');
    await tester.pumpWidget(PrivacyGate(
        preferences: prefs,
        child: const Text('app', textDirection: TextDirection.ltr)));
    expect(find.text('app'), findsNothing);
    expect(find.text('VPN Data Use'), findsOneWidget);
  });
  testWidgets('legacy iOS consent remains valid', (tester) async {
    SharedPreferences.setMockInitialValues({
      PrivacyGate.legacyApplePreferenceKey: PrivacyGate.version,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PrivacyGate(
        preferences: prefs,
        child: const Text('app', textDirection: TextDirection.ltr)));
    expect(find.text('app'), findsOneWidget);
  });

  testWidgets('notice follows client language and has no language switch',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PrivacyGate(
        preferences: prefs, localeTag: 'zh-CN', child: const SizedBox()));
    expect(find.text('VPN 数据使用说明'), findsOneWidget);
    expect(find.text('English'), findsNothing);
    await tester.pumpWidget(PrivacyGate(
        preferences: prefs, localeTag: 'en', child: const SizedBox()));
    expect(find.text('VPN Data Use'), findsOneWidget);
    expect(find.text('中文'), findsNothing);
  });
}
