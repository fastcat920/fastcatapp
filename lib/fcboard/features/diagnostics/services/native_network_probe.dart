import 'dart:async';
import 'dart:io';

enum NativeProbeStage { dns, tcp, tls, http }

/// A baseline that does not call Mihomo or use the system HTTP proxy.
/// This deliberately does NOT claim to bypass VPN/TUN routes or system DNS.
/// No response body or resolved address is retained.
Future<
    ({
      bool ok,
      int elapsedMs,
      int? statusCode,
      bool timedOut,
      NativeProbeStage? failureStage,
    })> probeNativeNetwork({
  required Uri target,
  int expectedStatus = HttpStatus.noContent,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final clock = Stopwatch()..start();
  final client = HttpClient()
    ..connectionTimeout = timeout
    ..findProxy = (_) => 'DIRECT';
  var connected = false;
  try {
    return await (() async {
      final request = await client.getUrl(target);
      connected = true;
      request.followRedirects = false;
      final response = await request.close();
      return (
        ok: response.statusCode == expectedStatus,
        elapsedMs: clock.elapsedMilliseconds,
        statusCode: response.statusCode,
        timedOut: false,
        failureStage: response.statusCode == expectedStatus
            ? null
            : NativeProbeStage.http,
      );
    })()
        .timeout(timeout);
  } catch (error) {
    final elapsedMs = clock.elapsedMilliseconds;
    client.close(force: true);
    // getUrl combines DNS, TCP, and TLS. Check the layers individually when
    // an ambiguous connection error occurs, with a separate, short limit.
    final stage = switch (error) {
      _ when connected => NativeProbeStage.http,
      TlsException() => NativeProbeStage.tls,
      TimeoutException() || SocketException() => await _checkConnection(
          target,
          timeout < const Duration(milliseconds: 1500)
              ? timeout
              : const Duration(milliseconds: 1500),
        ),
      _ => null,
    };
    return (
      ok: false,
      elapsedMs: elapsedMs,
      statusCode: null,
      timedOut: error is TimeoutException,
      failureStage: stage,
    );
  } finally {
    client.close(force: true);
  }
}

Future<NativeProbeStage?> _checkConnection(Uri target, Duration timeout) async {
  var stage = NativeProbeStage.dns;
  ConnectionTask<RawSocket>? pending;
  RawSocket? socket;
  var stopped = false;
  try {
    await (() async {
      if ((await InternetAddress.lookup(target.host)).isEmpty) {
        throw const SocketException('No resolved address');
      }
      if (stopped) return;
      stage = NativeProbeStage.tcp;
      final task = await RawSocket.startConnect(target.host, target.port);
      if (stopped) {
        task.socket.ignore();
        task.cancel();
        return;
      }
      pending = task;
      final raw = await task.socket;
      if (stopped) {
        await raw.close();
        return;
      }
      socket = raw;
      if (target.scheme == 'https') {
        stage = NativeProbeStage.tls;
        final secure = await RawSecureSocket.secure(raw, host: target.host);
        await secure.close();
      }
    })()
        .timeout(timeout);
    // If every layer works on the follow-up attempt, leave the original
    // failure unclassified.
    return null;
  } on Object {
    return stage;
  } finally {
    stopped = true;
    pending?.cancel();
    socket?.close().ignore();
  }
}
