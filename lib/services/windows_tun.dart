import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/l10n/l10n.dart';

enum WindowsTunPreparation { ready, restartWithHelper, needsAuthorization }

Future<WindowsTunPreparation> prepareWindowsTun({
  required bool helperOwnsCore,
  required bool userRequestedAuthorization,
  required Future<bool> Function() helperReady,
  required Future<bool> Function() authorize,
}) async {
  if (helperOwnsCore) return WindowsTunPreparation.ready;
  if (await helperReady() ||
      (userRequestedAuthorization && await authorize())) {
    return WindowsTunPreparation.restartWithHelper;
  }
  return WindowsTunPreparation.needsAuthorization;
}

enum WindowsTunRoute { selected, other, adapterDown, unknown }

Future<WindowsTunRoute> inspectWindowsTunRoute(String device) async {
  if (device.isEmpty) return WindowsTunRoute.unknown;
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
        ? WindowsTunRoute.values.firstWhere((route) => route.name == value,
            orElse: () => WindowsTunRoute.unknown)
        : WindowsTunRoute.unknown;
  } on ProcessException {
    return WindowsTunRoute.unknown;
  }
}

String windowsTunRouteLabel(WindowsTunRoute route, AppLocalizations l10n) =>
    switch (route) {
      WindowsTunRoute.selected => l10n.windowsTunRouteSelected,
      WindowsTunRoute.other => l10n.windowsTunRouteOther,
      WindowsTunRoute.adapterDown => l10n.windowsTunAdapterDown,
      WindowsTunRoute.unknown => l10n.windowsTunRouteUnknown,
    };
