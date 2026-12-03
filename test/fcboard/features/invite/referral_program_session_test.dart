import 'dart:async';

import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/features/auth/providers/session_epoch_provider.dart';
import 'package:fl_clash/fcboard/features/invite/providers/referral_program_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';

class _FCboard extends Fake implements FCboardApi {
  Future<FCboardReferralProgram?> result = Future.value(null);
  int calls = 0;

  @override
  Future<FCboardReferralProgram?> getReferralProgram() {
    calls++;
    return result;
  }
}

class _Sdk extends Fake implements FCboardSDK {
  _Sdk(this.fcboard);

  @override
  final FCboardApi fcboard;
}

void main() {
  test(
      'referral program cannot reuse old in-flight refresh after account switch',
      () async {
    final old = Completer<FCboardReferralProgram?>();
    final fresh = Completer<FCboardReferralProgram?>();
    final api = _FCboard()..result = old.future;
    final sdk = _Sdk(api);
    final container = ProviderContainer(overrides: [
      fcboardSdkProvider.overrideWith((ref) async => sdk),
    ]);
    addTearDown(container.dispose);
    container.read(referralProgramProvider);
    await Future<void>.delayed(Duration.zero);
    expect(api.calls, 1);
    api.result = fresh.future;
    container.read(sessionEpochProvider.notifier).state++;
    expect(container.read(referralProgramProvider).program, isNull);
    await Future<void>.delayed(Duration.zero);
    expect(api.calls, 2);
    fresh.complete(const FCboardReferralProgram(effectiveInvites: 2));
    await Future<void>.delayed(Duration.zero);
    expect(
        container.read(referralProgramProvider).program?.effectiveInvites, 2);
    old.complete(const FCboardReferralProgram(effectiveInvites: 99));
    await Future<void>.delayed(Duration.zero);
    expect(
        container.read(referralProgramProvider).program?.effectiveInvites, 2);
  });
}
