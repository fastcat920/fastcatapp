import 'dart:io';

import 'package:fl_clash/common/build_identity.dart';
import 'package:fl_clash/common/print.dart';

enum ConnectionPhase {
  subscription,
  subscriptionCache,
  previousDisconnect,
  coreRestart,
  profileApply,
  routingStart,
  tunRoute,
  vpnStatus,
  groups,
  nodeSelection,
  listener,
  systemProxy,
  routingStop,
  tunRelease,
  trafficReset,
}

enum ConnectionOutcome {
  connected,
  disconnected,
  blocked,
  cancelled,
  failed,
  cleanedUp
}

/// One bounded, local diagnostic record for a connection operation. Phase names
/// and outcomes are fixed and never include configuration, URLs or node names.
class ConnectionTiming {
  ConnectionTiming({required this.connecting})
      : _operationId = ++_sequence,
        _cleanup = false;

  ConnectionTiming.cleanup(ConnectionTiming parent)
      : _operationId = parent._operationId,
        connecting = false,
        _cleanup = true;

  static int _sequence = 0;
  final int _operationId;
  final bool _cleanup;
  final bool connecting;
  final Stopwatch _clock = Stopwatch()..start();
  final Map<ConnectionPhase, int> _durations = {};
  ConnectionPhase? _phase;
  int _phaseStarted = 0;

  void begin(ConnectionPhase phase) {
    if (!_clock.isRunning) return;
    final elapsed = _clock.elapsedMilliseconds;
    _endPhase(elapsed);
    _phase = phase;
    _phaseStarted = elapsed;
  }

  void finish(ConnectionOutcome outcome) {
    if (!_clock.isRunning) return;
    _clock.stop();
    final elapsed = _clock.elapsedMilliseconds;
    _endPhase(elapsed);
    final phases =
        _durations.entries.map((entry) => '${entry.key.name}=${entry.value}');
    commonPrint.log(
      '[ConnectionTiming] operationId=$_operationId action=${_cleanup ? 'disconnect_cleanup' : connecting ? 'connect' : 'disconnect'} '
      'platform=${Platform.operatingSystem} build=${BuildIdentity.commit} channel=${BuildIdentity.channel} '
      'outcome=${outcome.name} total_ms=$elapsed phase_ms=[${phases.join(',')}]',
    );
  }

  void _endPhase(int elapsed) {
    final phase = _phase;
    if (phase != null) {
      _durations.update(phase, (previous) => previous + elapsed - _phaseStarted,
          ifAbsent: () => elapsed - _phaseStarted);
    }
  }
}
