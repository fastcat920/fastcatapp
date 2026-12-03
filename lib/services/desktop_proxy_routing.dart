import 'dart:io';

/// System routing is part of startup, not a notification after publishing it.
Future<void> startVerifiedDesktopProxy({
  required bool enabled,
  required Future<bool?> Function() start,
  required Future<bool> Function() matches,
}) async {
  if (!enabled) return;
  if (await start() != true || !await matches()) {
    throw StateError('System proxy setup was not verified');
  }
}

/// An acknowledged SOCKS method verifies the mixed listener without contacting a node.
Future<void> verifyMixedProxyGreeting(int port) async {
  const timeout = Duration(seconds: 2);
  final socket = await Socket.connect(InternetAddress.loopbackIPv4, port,
      timeout: timeout);
  try {
    socket.add([5, 2, 0, 2]); // Offer anonymous and password authentication.
    await socket.flush().timeout(timeout);
    final reply = await socket
        .expand<int>((chunk) => chunk)
        .take(2)
        .toList()
        .timeout(timeout);
    if (reply.length != 2 ||
        reply[0] != 5 ||
        (reply[1] != 0 && reply[1] != 2)) {
      throw StateError(
          'Local mixed proxy did not acknowledge the SOCKS handshake');
    }
  } finally {
    socket.destroy();
  }
}
