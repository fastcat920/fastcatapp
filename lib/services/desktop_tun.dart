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
          ? l10n.macTunAllowBackgroundService
          : l10n.windowsTunAuthorization,
    };

enum DesktopTunRoute { selected, other, adapterDown, unknown, lingering }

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

Future<String?> macRouteInterface(String target) async {
  final address = InternetAddress.tryParse(target);
  if (address == null) return null;
  try {
    final result = await Process.run('/sbin/route', [
      '-n',
      'get',
      if (address.type == InternetAddressType.IPv6) '-inet6',
      address.address,
    ], environment: {'LC_ALL': 'C'}).timeout(const Duration(seconds: 2));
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

Future<DesktopTunRoute> inspectDesktopTunRoute(String device) async {
  if (Platform.isMacOS) return macTunService.inspect();
  if (Platform.isLinux) {
    try {
      final state = await readUnixTunState();
      if (state == null) return DesktopTunRoute.unknown;
      if (state['up'] != true) return DesktopTunRoute.adapterDown;
      final result = await Process.run('ip', ['-4', 'route', 'get', '1.1.1.1'])
          .timeout(const Duration(seconds: 4));
      final name = unixRouteInterface(result.stdout.toString(), macOS: false);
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
      DesktopTunRoute.selected ||
      DesktopTunRoute.lingering =>
        l10n.desktopTunRouteSelected,
      DesktopTunRoute.other => l10n.desktopTunRouteOther,
      DesktopTunRoute.adapterDown => l10n.windowsTunAdapterDown,
      DesktopTunRoute.unknown => l10n.desktopTunRouteUnknown,
    };
