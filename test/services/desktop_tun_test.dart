import 'package:fl_clash/services/desktop_tun.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
