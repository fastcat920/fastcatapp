import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'mac_tun_service.dart';

import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/clash/service.dart';
import 'package:fl_clash/enum/enum.dart';

enum DesktopTunPreparation { ready, restartAuthorized, needsAuthorization }

Future<DesktopTunPreparation> prepareDesktopTun({
  required bool coreAuthorized,
  required bool userRequestedAuthorization,
  required Future<bool> Function() canStartAuthorized,
  required Future<bool> Function() authorize,
}) async {
  if (coreAuthorized) return DesktopTunPreparation.ready;
  if (await canStartAuthorized() ||
      (userRequestedAuthorization && await authorize())) {
    return DesktopTunPreparation.restartAuthorized;
  }
  return DesktopTunPreparation.needsAuthorization;
}

String desktopTunAuthorizationLabel(
        AuthorizeCode? result, AppLocalizations l10n) =>
    switch (result) {
      AuthorizeCode.cancelled => l10n.tunAuthorizationCancelled,
      AuthorizeCode.toolsMissing => l10n.tunToolsMissing,
      AuthorizeCode.readOnly => l10n.tunReadOnly,
      AuthorizeCode.policyDenied => l10n.tunSystemDenied,
      AuthorizeCode.helperFailed => l10n.fcboardProxyRepairHelperFailed,
      AuthorizeCode.ineffective => l10n.tunPrivilegesIneffective,
      AuthorizeCode.error => l10n.tunSetupFailed,
      _ => Platform.isMacOS
          ? l10n.macTunFirstAuthorization
          : l10n.windowsTunAuthorization,
    };

enum DesktopTunRoute { selected, other, adapterDown, unknown, lingering }

Future<Map?> readDesktopTunState() async {
  if (clashService?.isConnected != true) return null;
  try {
    final value = await clashService!.invoke<dynamic>(
      method: ActionMethod.getDesktopTunState,
      timeout: const Duration(seconds: 2),
    );
    return value is Map ? value : null;
  } on Exception {
    return null;
  }
}

String? unixRouteInterface(String output, {required bool macOS}) {
  if (macOS) {
    return RegExp(r'^\s*interface:\s*(\S+)', multiLine: true)
        .firstMatch(output)
        ?.group(1);
  }
  return RegExp(r'(?:^|\s)dev\s+(\S+)').firstMatch(output)?.group(1);
}

Future<String?> macRouteInterface(String target) async {
  final address = InternetAddress.tryParse(target);
  if (address == null) return null;
  try {
    final result = await Process.run('/sbin/route', [
      '-n',
      'get',
      if (address.type == InternetAddressType.IPv6) '-inet6',
      address.address,
    ], environment: {
      'LC_ALL': 'C'
    }).timeout(const Duration(seconds: 2));
    if (result.exitCode == 0) {
      return unixRouteInterface(result.stdout.toString(), macOS: true);
    }
    // An IPv6-only test destination may have no route at all once TUN is off.
    // Preserve null for unknown lookup errors such as permission failures.
    if (result.stderr.toString().contains('not in table')) return '';
  } on Exception {
    return null;
  }
  return null;
}

Future<DesktopTunRoute> inspectDesktopTunRoute() async {
  if (Platform.isMacOS) return macTunService.inspect();
  return inspectCoreTunRoute(
    readState: readDesktopTunState,
    lookup: Platform.isWindows ? _windowsRouteInterface : _linuxRouteInterface,
    ignoreCase: Platform.isWindows,
  );
}

/// Neither the configured adapter name nor a successful core reply proves
/// that the OS has installed the routes. Query from the desktop app, not the
/// core's outbound sockets (which can intentionally bypass TUN).
Future<DesktopTunRoute> inspectCoreTunRoute({
  required Future<Map?> Function() readState,
  required Future<String?> Function(InternetAddress) lookup,
  bool ignoreCase = false,
}) async {
  final state = await readState();
  if (state?['up'] == false) return DesktopTunRoute.adapterDown;
  final device = state?['device'];
  final probe = state?['routeProbe'];
  if (state?['up'] != true || device is! String || device.isEmpty) {
    return DesktopTunRoute.unknown;
  }
  final target = probe is String ? InternetAddress.tryParse(probe) : null;
  if (target == null) return DesktopTunRoute.unknown;
  final actual = await lookup(target);
  if (actual == null || actual.isEmpty) return DesktopTunRoute.unknown;
  return (ignoreCase
          ? actual.toLowerCase() == device.toLowerCase()
          : actual == device)
      ? DesktopTunRoute.selected
      : DesktopTunRoute.other;
}

class DesktopTunRouteException implements Exception {
  const DesktopTunRouteException(this.route);
  final DesktopTunRoute route;

  String localizedLabel(AppLocalizations l10n) =>
      desktopTunRouteLabel(route, l10n);

  @override
  String toString() => 'TUN route verification failed: ${route.name}';
}

/// Network services can install their route shortly after the adapter appears.
/// Poll until a lookup agrees, without probing an external service.
Future<void> confirmDesktopTunActivation({
  Future<DesktopTunRoute> Function() inspect = inspectDesktopTunRoute,
  Duration timeout = const Duration(seconds: 6),
  Duration interval = const Duration(milliseconds: 200),
}) async {
  final clock = Stopwatch()..start();
  var lastRoute = DesktopTunRoute.unknown;
  while (clock.elapsed < timeout) {
    try {
      lastRoute = await inspect().timeout(timeout - clock.elapsed);
    } on TimeoutException {
      break;
    }
    if (lastRoute == DesktopTunRoute.selected) return;
    final remaining = timeout - clock.elapsed;
    if (remaining <= Duration.zero) break;
    await Future<void>.delayed(remaining < interval ? remaining : interval);
  }
  throw DesktopTunRouteException(lastRoute);
}

Future<String?> _linuxRouteInterface(InternetAddress target) async {
  final output = await _readRouteCommand(
    'ip',
    [
      target.type == InternetAddressType.IPv6 ? '-6' : '-4',
      'route',
      'get',
      target.address
    ],
    timeout: const Duration(seconds: 2),
  );
  return output == null ? null : unixRouteInterface(output, macOS: false);
}

Future<String?> _windowsRouteInterface(InternetAddress target) {
  const script = r"""
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$route = Find-NetRoute -RemoteIPAddress $env:FASTCAT_TUN_PROBE |
  Where-Object { $_.DestinationPrefix } | Select-Object -First 1
if ($route) { $route.InterfaceAlias }
""";
  return _readRouteCommand(
    'powershell.exe',
    ['-NoProfile', '-NonInteractive', '-Command', script],
    environment: {'FASTCAT_TUN_PROBE': target.address},
    timeout: const Duration(seconds: 4),
  );
}

Future<String?> _readRouteCommand(
  String executable,
  List<String> arguments, {
  Map<String, String>? environment,
  required Duration timeout,
}) async {
  try {
    final process =
        await Process.start(executable, arguments, environment: environment);
    final output = process.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .join();
    final errors = process.stderr.drain<void>();
    final result =
        await Future.wait<Object?>([process.exitCode, output, errors])
            .timeout(timeout, onTimeout: () {
      process.kill();
      return const [null, null, null];
    });
    return result[0] == 0 ? (result[1] as String).trim() : null;
  } on Exception {
    return null;
  }
}

bool isDesktopTunVerified(bool applied, DesktopTunRoute? route) =>
    applied && route == DesktopTunRoute.selected;

String desktopTunRouteLabel(DesktopTunRoute route, AppLocalizations l10n) =>
    switch (route) {
      DesktopTunRoute.selected ||
      DesktopTunRoute.lingering =>
        l10n.desktopTunRouteSelected,
      DesktopTunRoute.other => l10n.desktopTunRouteOther,
      DesktopTunRoute.adapterDown => l10n.windowsTunAdapterDown,
      DesktopTunRoute.unknown => l10n.desktopTunRouteUnknown,
    };
