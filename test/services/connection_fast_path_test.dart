import 'package:fl_clash/services/connection_subscription_policy.dart';
import 'package:fl_clash/services/connection_timing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 2);

  bool fastPath({
    Duration? age = const Duration(seconds: 59),
    int limit = 1000,
    int used = 899,
    DateTime? expiresAt,
    DateTime? nextResetAt,
  }) =>
      canReuseVerifiedSubscription(
        verificationAge: age,
        now: now,
        transferLimit: limit,
        usedBytes: used,
        expiresAt: expiresAt,
        nextResetAt: nextResetAt,
      );

  test('only a recent verification can use the subscription fast path', () {
    expect(fastPath(), isTrue);
    expect(fastPath(age: null), isFalse);
    expect(fastPath(age: const Duration(minutes: 1)), isFalse);
  });

  test('quota and time boundaries require a fresh online check', () {
    expect(fastPath(limit: 0), isFalse);
    expect(fastPath(used: 900), isFalse);
    expect(fastPath(used: 1000), isFalse);
    expect(fastPath(used: -1), isFalse);
    expect(fastPath(expiresAt: now), isFalse);
    expect(fastPath(expiresAt: now.add(const Duration(hours: 1))), isFalse);
    expect(fastPath(expiresAt: now.add(const Duration(hours: 2))), isTrue);
    expect(fastPath(nextResetAt: now.add(const Duration(minutes: 1))), isFalse);
    expect(fastPath(nextResetAt: now.add(const Duration(minutes: 2))), isTrue);
  });

  test('disconnect and its cleanup share an ID and report once each', () {
    final output = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) output.add(message);
    };
    addTearDown(() => debugPrint = original);

    final disconnect = ConnectionTiming(connecting: false);
    disconnect.begin(ConnectionPhase.routingStop);
    final cleanup = ConnectionTiming.cleanup(disconnect);
    disconnect.finish(ConnectionOutcome.disconnected);
    disconnect.finish(ConnectionOutcome.failed);
    cleanup.begin(ConnectionPhase.trafficReset);
    cleanup.finish(ConnectionOutcome.cleanedUp);

    expect(output, hasLength(2));
    expect(output.first,
        matches(r'action=disconnect .+outcome=disconnected .+routingStop=\d+'));
    expect(
        output.last,
        matches(
            r'action=disconnect_cleanup .+outcome=cleanedUp .+trafficReset=\d+'));
    final operation = RegExp(r'operationId=(\d+)');
    expect(operation.firstMatch(output.first)![1],
        operation.firstMatch(output.last)![1]);
  });
}
