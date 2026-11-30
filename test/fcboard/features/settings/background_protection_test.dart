import 'dart:async';
import 'package:fl_clash/fcboard/features/settings/pages/fastcat_background_protection_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('app');
  late Map<String, dynamic> data;
  late List<MethodCall> calls;
  setUp(() {
    data = {
      'manufacturer': 'Xiaomi',
      'vendorFamily': 'xiaomi',
      'batteryExempt': true,
      'backgroundRestricted': false,
      'appNotificationsEnabled': true,
      'notificationChannelExists': true,
      'notificationsEnabled': true
    };
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'getBackgroundProtection') return data;
      return {'opened': true, 'route': 'app_details'};
    });
  });
  tearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, null));

  Future<void> show(WidgetTester tester, {bool chinese = false}) async {
    await tester.pumpWidget(MaterialApp(
        locale: Locale(chinese ? 'zh' : 'en'),
        supportedLocales: const [Locale('zh'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const FastCatBackgroundProtectionPage()));
    await tester.pumpAndSettle();
  }

  Future<void> resume(WidgetTester tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  testWidgets('Chinese summary and collapsed vendor help', (tester) async {
    await show(tester, chinese: true);
    expect(find.text('连接保护'), findsOneWidget);
    expect(find.text('已开启'), findsOneWidget);
    expect(find.text('已允许'), findsOneWidget);
    expect(find.text('需手动设置'), findsOneWidget);
    expect(find.textContaining('无限制'), findsNothing);
    await tester.tap(find.text('设置帮助'));
    await tester.pumpAndSettle();
    expect(find.textContaining('开启快猫后台自启动'), findsOneWidget);
    expect(find.textContaining('仅表示系统电池优化'), findsOneWidget);
  });

  testWidgets('restricted background wins over battery exemption',
      (tester) async {
    await show(tester);
    expect(find.text('Allowed'), findsOneWidget);
    data['backgroundRestricted'] = true;
    await resume(tester);
    expect(find.text('Restricted'), findsOneWidget);
    expect(find.text('Allowed'), findsNothing);
    await tester.tap(find.text('Background activity'));
    await tester.pumpAndSettle();
    expect(calls.last.arguments, {'target': 'battery'});
    expect(find.text('Set manually'), findsOneWidget);
  });

  testWidgets('notification switch, missing channel and unknown are distinct',
      (tester) async {
    data['appNotificationsEnabled'] = false;
    await show(tester);
    expect(find.text('Off'), findsOneWidget);
    data['appNotificationsEnabled'] = true;
    data['notificationChannelExists'] = false;
    await resume(tester);
    expect(find.text('Check after connecting'), findsOneWidget);
    data = {};
    await resume(tester);
    expect(find.text('Unable to check'), findsNWidgets(2));
  });

  testWidgets('refresh timeout releases button and ignores late success',
      (tester) async {
    await show(tester);
    final pending = Completer<Map<String, dynamic>>();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) => pending.future);
    await tester.tap(find.byTooltip('Refresh status'));
    await tester.pump();
    expect(tester.widget<IconButton>(find.byType(IconButton).first).onPressed,
        isNull);
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
        find.text('Unable to check status. Please try again.'), findsOneWidget);
    expect(tester.widget<IconButton>(find.byType(IconButton).first).onPressed,
        isNotNull);
    pending.complete(data);
    await tester.pump();
    expect(find.text('Unable to check'), findsNWidgets(2));
  });
}
