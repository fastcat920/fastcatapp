import 'dart:convert';
import 'dart:io';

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

enum DesktopTunRoute { selected, other, adapterDown, unknown }

Future<Map?> readUnixTunState() async {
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

Future<DesktopTunRoute> inspectDesktopTunRoute(String device) async {
  if (Platform.isMacOS || Platform.isLinux) {
    try {
      final state = await readUnixTunState();
      if (state == null) return DesktopTunRoute.unknown;
      if (state['up'] != true) return DesktopTunRoute.adapterDown;
      final result = Platform.isMacOS
          ? await Process.run('/sbin/route', ['-n', 'get', '1.1.1.1'])
              .timeout(const Duration(seconds: 4))
          : await Process.run('ip', ['-4', 'route', 'get', '1.1.1.1'])
              .timeout(const Duration(seconds: 4));
      final name =
          unixRouteInterface(result.stdout.toString(), macOS: Platform.isMacOS);
      if (result.exitCode != 0 || name == null) return DesktopTunRoute.unknown;
      return state['device'] == name
          ? DesktopTunRoute.selected
          : DesktopTunRoute.other;
    } on Exception {
      return DesktopTunRoute.unknown;
    }
  }
  if (device.isEmpty) return DesktopTunRoute.unknown;
  const script = r"""
$ErrorActionPreference = 'Stop'
$adapter = Get-NetAdapter -IncludeHidden | Where-Object Name -eq $env:FASTCAT_TUN_DEVICE
if (!$adapter -or $adapter.Status -ne 'Up') { 'adapterDown'; exit }
$route = Find-NetRoute -RemoteIPAddress 1.1.1.1 | Where-Object { $_.DestinationPrefix }
if (!$route) { 'unknown' } elseif ($route.InterfaceIndex -contains $adapter.ifIndex) { 'selected' } else { 'other' }
""";
  try {
    final process = await Process.start(
        'powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', script],
        environment: {'FASTCAT_TUN_DEVICE': device});
    final output = process.stdout.transform(utf8.decoder).join();
    final errors = process.stderr.drain<void>();
    final code = await process.exitCode.timeout(const Duration(seconds: 8),
        onTimeout: () {
      process.kill();
      return -1;
    });
    await errors;
    final value = (await output).trim();
    return code == 0
        ? DesktopTunRoute.values.firstWhere((route) => route.name == value,
            orElse: () => DesktopTunRoute.unknown)
        : DesktopTunRoute.unknown;
  } on ProcessException {
    return DesktopTunRoute.unknown;
  }
}

String desktopTunRouteLabel(DesktopTunRoute route, AppLocalizations l10n) =>
    switch (route) {
      DesktopTunRoute.selected => l10n.desktopTunRouteSelected,
      DesktopTunRoute.other => l10n.desktopTunRouteOther,
      DesktopTunRoute.adapterDown => l10n.windowsTunAdapterDown,
      DesktopTunRoute.unknown => l10n.desktopTunRouteUnknown,
    };
