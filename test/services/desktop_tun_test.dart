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
