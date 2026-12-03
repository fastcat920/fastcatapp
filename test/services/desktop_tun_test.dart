import 'dart:async';
import 'dart:io';

import 'package:fl_clash/services/desktop_tun.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:fl_clash/services/mac_tun_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('fastcat/mac_core');
  for (final installed in [false, true]) {
    for (final explicit in [false, true]) {
      test('Mac helper available=$installed explicit=$explicit', () async {
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        final calls = <String>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          return call.method == 'authorize' || installed;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        expect(await MacTunService().prepare(explicit: explicit),
            installed || explicit);
        expect(calls, ['available', if (!installed && explicit) 'authorize']);
      });
    }
  }
  test('Mac shares a system prompt and can retry after cancellation', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final service = MacTunService();
    final prompt = Completer<void>();
    final shown = Completer<void>();
    var prompts = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'available') return false;
      if (++prompts > 1) return true;
      shown.complete();
      await prompt.future;
      throw PlatformException(code: 'MAC_TUN_CANCELLED');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final first = service.prepare(explicit: true);
    await shown.future;
    final second = service.prepare(explicit: true);
    final failure = Future.wait([
      for (final future in [first, second])
        expectLater(future, throwsA(isA<PlatformException>())),
    ]);
    prompt.complete();
    await failure;
    expect(prompts, 1);
    expect(await service.prepare(explicit: false), isFalse);
    expect(await service.prepare(explicit: true), isTrue);
    expect(prompts, 2);
  });

  test('Mac diagnostic repair does not wait on an interactive approval',
      () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final service = MacTunService();
    final backgroundApproval = Completer<bool>();
    final settingsOpened = Completer<void>();
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'available':
          return false;
        case 'authorize':
          settingsOpened.complete();
          return backgroundApproval.future;
        case 'authorizeForRepair':
          throw PlatformException(code: 'MAC_TUN_CANCELLED');
        default:
          fail('Unexpected method: ${call.method}');
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final interactive = service.prepare(explicit: true);
    await settingsOpened.future;
    await expectLater(
      service.prepare(explicit: true, resumeAfterApproval: false),
      throwsA(isA<PlatformException>()
          .having((error) => error.code, 'code', 'MAC_TUN_CANCELLED')),
    );
    backgroundApproval.complete(true);
    expect(await interactive, isTrue);
  });

  test('Mac only publishes a verified route and rolls back on listener failure',
      () async {
    var up = false;
    final service = MacTunService(
      interval: Duration.zero,
      readState: () async => {
        'up': up,
        'device': up ? 'utun5' : '',
        'routeProbe': up ? '198.51.100.5' : '',
      },
      lookup: (_) async => up ? 'utun5' : 'en0',
    );
    final applied = <bool>[];
    final published = <bool>[];
    var fail = true;
    Future<void> toggle(bool target) => service.switchRoute(
          enabled: target,
          previous: up,
          apply: (value) async {
            applied.add(value);
            up = value;
          },
          verifyProxy: () async {
            if (fail && up) throw StateError('listener unavailable');
          },
          publishState: published.add,
        );
    await expectLater(toggle(true), throwsStateError);
    expect(applied, [true, false]);
    expect(published, [false]);
    fail = false;
    await toggle(true);
    await toggle(false);
    expect(published, [false, true, false]);
  });

  test('Mac reports rollback failure and publishes the observed route',
      () async {
    final service = MacTunService(
      readState: () async => {
        'up': true,
        'device': 'utun7',
        'routeProbe': '198.51.100.7',
      },
      lookup: (_) async => 'utun7',
    );
    final attempts = <bool>[];
    final published = <bool>[];
    await expectLater(
      service.switchRoute(
        enabled: false,
        previous: true,
        apply: (value) async {
          attempts.add(value);
          throw StateError(value ? 'restore rejected' : 'disable rejected');
        },
        verifyProxy: () async => fail('unexpected proxy verification'),
        publishState: published.add,
      ),
      throwsA(isA<StateError>().having(
        (e) => e.message,
        'reason',
        allOf(contains('disable rejected'), contains('restore rejected')),
      )),
    );
    expect(attempts, [false, true]);
    expect(published, [true]);
  });

  test('Mac waits for stable activation and route release for a split route',
      () async {
    var up = true;
    final observations = [
      'en0',
      'utun4',
      'en0',
      'utun4',
      'utun4',
      'utun4',
      'en0',
      'utun4',
      'en0',
      'en0'
    ].iterator;
    final service = MacTunService(
      interval: Duration.zero,
      readState: () async => {
        'up': up,
        'device': up ? 'utun4' : '',
        'routeProbe': up ? '198.51.100.42' : ''
      },
      lookup: (address) async {
        expect(address, '198.51.100.42');
        expect(observations.moveNext(), isTrue);
        return observations.current;
      },
    );
    await service.confirm(enabled: true);
    up = false;
    await service.confirm(enabled: false);
    expect(observations.moveNext(), isFalse);
    expect(service.hasObservedTun, isFalse);
  });
  test('Mac rejects a lingering route and retains it for diagnostics',
      () async {
    var up = true;
    final service = MacTunService(
      interval: const Duration(milliseconds: 1),
      timeout: const Duration(milliseconds: 100),
      readState: () async => {
        'up': up,
        'device': up ? 'utun9' : '',
        'routeProbe': up ? '8.8.8.8' : ''
      },
      lookup: (_) async => 'utun9',
    );
    await service.confirm(enabled: true);
    up = false;
    await expectLater(service.confirm(enabled: false), throwsStateError);
    expect(await service.inspect(), DesktopTunRoute.lingering);
  });
  test('reads the selected interface from macOS and Linux route lookups', () {
    expect(unixRouteInterface('  interface: utun7\n', macOS: true), 'utun7');
    expect(unixRouteInterface('1.1.1.1 dev tun0 table 2022', macOS: false),
        'tun0');
    expect(unixRouteInterface('1.1.1.1 via 10.0.0.1 dev eth0', macOS: false),
        'eth0');
    expect(unixRouteInterface('unreachable', macOS: false), isNull);
  });
  test('verify the actual device against a destination from the core',
      () async {
    final route = await inspectCoreTunRoute(
      readState: () async => {
        'up': true,
        'device': 'FastCat Tunnel',
        'routeProbe': '2001:db8:10::1',
      },
      lookup: (target) async {
        expect(target.type, InternetAddressType.IPv6);
        expect(target.address, '2001:db8:10::1');
        return 'fastcat tunnel';
      },
      ignoreCase: true,
    );
    expect(route, DesktopTunRoute.selected);
  });
  test('an adapter can be up while traffic uses another interface', () async {
    final route = await inspectCoreTunRoute(
      readState: () async => {
        'up': true,
        'device': 'tun4',
        'routeProbe': '203.0.113.2',
      },
      lookup: (_) async => 'tun0',
    );
    expect(route, DesktopTunRoute.other);
    expect(isDesktopTunVerified(true, route), isFalse);
  });
  test('missing core reply and an adapter that is down are distinct', () async {
    Future<String?> unused(InternetAddress _) async =>
        fail('unexpected lookup');
    for (final (state, expected) in [
      (null, DesktopTunRoute.unknown),
      ({'up': false}, DesktopTunRoute.adapterDown),
      (
        {'up': true, 'device': 'tun0', 'routeProbe': 'not-an-ip'},
        DesktopTunRoute.unknown
      ),
    ]) {
      expect(
          await inspectCoreTunRoute(
              readState: () async => state, lookup: unused),
          expected);
    }
  });
  test(
      'activation waits for an emerging route and rejects a persistent mismatch',
      () async {
    var samples = 0;
    await confirmDesktopTunActivation(
      inspect: () async =>
          ++samples == 1 ? DesktopTunRoute.other : DesktopTunRoute.selected,
      interval: Duration.zero,
    );
    expect(samples, 2);
    await expectLater(
      confirmDesktopTunActivation(
        inspect: () async => DesktopTunRoute.other,
        timeout: const Duration(milliseconds: 25),
        interval: const Duration(milliseconds: 5),
      ),
      throwsA(isA<DesktopTunRouteException>()
          .having((error) => error.route, 'route', DesktopTunRoute.other)),
    );
  });
  for (final owns in [false, true]) {
    for (final ready in [false, true]) {
      for (final explicit in [false, true]) {
        for (final granted in [false, true]) {
          test('owned=$owns ready=$ready manual=$explicit granted=$granted',
              () async {
            var checks = 0;
            var prompts = 0;
            final result = await prepareDesktopTun(
              coreAuthorized: owns,
              userRequestedAuthorization: explicit,
              canStartAuthorized: () async {
                checks++;
                return ready;
              },
              authorize: () async {
                prompts++;
                return granted;
              },
            );
            expect(checks, owns ? 0 : 1);
            expect(prompts, !owns && !ready && explicit ? 1 : 0);
            expect(
                result,
                owns
                    ? DesktopTunPreparation.ready
                    : ready || (explicit && granted)
                        ? DesktopTunPreparation.restartAuthorized
                        : DesktopTunPreparation.needsAuthorization);
          });
        }
      }
    }
  }
}
