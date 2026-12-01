import 'package:fl_clash/services/windows_tun.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final owns in [false, true]) {
    for (final ready in [false, true]) {
      for (final explicit in [false, true]) {
        for (final granted in [false, true]) {
          test('owned=$owns ready=$ready manual=$explicit granted=$granted',
              () async {
            var checks = 0;
            var prompts = 0;
            final result = await prepareWindowsTun(
              helperOwnsCore: owns,
              userRequestedAuthorization: explicit,
              helperReady: () async {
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
                    ? WindowsTunPreparation.ready
                    : ready || (explicit && granted)
                        ? WindowsTunPreparation.restartWithHelper
                        : WindowsTunPreparation.needsAuthorization);
          });
        }
      }
    }
  }
}
