import 'package:flutter/services.dart' show PlatformException;
import 'dart:async';
import 'dart:io';
import 'package:fl_clash/services/desktop_tun.dart';
import 'package:fl_clash/services/mac_tun_service.dart';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/single_flight.dart';
import 'package:fl_clash/services/connection_repair_helper.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/fcboard/config/gateway_config.dart';
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/features/initialization/initialization.dart';
import 'package:fl_clash/fcboard/features/profile/providers/profile_import_provider.dart';
import 'package:fl_clash/fcboard/features/shared/services/diagnostic_bundle_service.dart';
import 'package:fl_clash/fcboard/features/shared/services/service_endpoint_health_service.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:fl_clash/fcboard/features/subscription/services/subscription_status_service.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _desktopTunRouteProvider =
    FutureProvider.autoDispose<DesktopTunRoute?>((ref) async {
  final tun =
      ref.watch(patchClashConfigProvider.select((config) => config.tun));
  final connected =
      ref.watch(proxyStateProvider.select((state) => state.isStart));
  ref.watch(realTunEnableProvider);
  if (!system.isDesktop ||
      !connected ||
      (!tun.enable && !(Platform.isMacOS && macTunService.hasObservedTun))) {
    return null;
  }
  return inspectDesktopTunRoute();
});

final _windowsHelperStatusProvider =
    FutureProvider.autoDispose<WindowsHelperRuntimeStatus?>((ref) async {
  if (!Platform.isWindows) return null;
  return request.getHelperRuntimeStatus();
});

final _systemProxyHealthProvider =
    FutureProvider.autoDispose<_SystemProxyHealth>((ref) async {
  final proxyState = ref.watch(proxyStateProvider);
  final applied = ref.watch(realTunEnableProvider);
  final tunActive = !system.isDesktop
      ? applied
      : isDesktopTunVerified(
          applied, ref.watch(_desktopTunRouteProvider).asData?.value);
  if (!system.isDesktop || proxy == null) {
    return _SystemProxyHealth.notRequired(
      expectedPort: proxyState.port,
      tunActive: tunActive,
    );
  }

  final actual = await proxy!.getSystemProxyStatus();
  final listening = proxyState.isStart
      ? await _isLocalProxyListening(proxyState.port)
      : false;
  return _SystemProxyHealth(
    coreRunning: proxyState.isStart,
    tunActive: tunActive,
    configuredEnabled: proxyState.systemProxy,
    expectedHost: '127.0.0.1',
    expectedPort: proxyState.port,
    listening: listening,
    actualAvailable: actual.available,
    actualEnabled: actual.enabled,
    actualConsistent: actual.consistent,
    actualHost: actual.host,
    actualPort: actual.port,
    source: actual.source,
  );
});

class ConnectionHealthDialog extends ConnectionHealthView {
  const ConnectionHealthDialog({super.key});

  static Future<void> show(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            appBar: AppBar(title: Text(l10n.fcboardConnectionHealth)),
            body: const ConnectionHealthView(),
          );
        },
      ),
    );
  }
}

class ConnectionHealthView extends ConsumerStatefulWidget {
  const ConnectionHealthView({super.key, this.showHeader = true});

  final bool showHeader;

  @override
  ConsumerState<ConnectionHealthView> createState() =>
      _ConnectionHealthViewState();
}

class _ConnectionHealthViewState extends ConsumerState<ConnectionHealthView> {
  bool _isRefreshing = false;
  bool _isRepairing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final initState = ref.watch(initializationProvider);
    final userState = ref.watch(fcboardUserProvider);
    final subscriptionInfo =
        ref.watch(subscriptionInfoProvider) ?? userState.subscriptionInfo;
    final profileInfo = ref.watch(currentProfileProvider)?.subscriptionInfo;
    final groups = ref.watch(groupsProvider);
    final importState = ref.watch(profileImportProvider);
    final gatewayRuntime = GatewayRuntimeService.instance;
    gatewayRuntime.syncFromCurrentConfig();
    final activeGateway = gatewayRuntime.activeConfig;
    final currentProxy = _resolveCurrentProxy(ref);
    final endpointHealth = ref.watch(serviceEndpointHealthProvider);
    final helperStatus = ref.watch(_windowsHelperStatusProvider);
    final networkProps = ref.watch(networkSettingProvider);
    final patchConfig = ref.watch(patchClashConfigProvider);
    final realTunEnable = ref.watch(realTunEnableProvider);
    final route = ref.watch(_desktopTunRouteProvider).asData?.value;
    final tunApplied = !system.isDesktop
        ? realTunEnable
        : isDesktopTunVerified(realTunEnable, route);
    final releasePending = Platform.isMacOS &&
        !patchConfig.tun.enable &&
        macTunService.hasObservedTun &&
        route != DesktopTunRoute.adapterDown;
    final overrideDns = ref.watch(overrideDnsProvider);
    final systemProxyHealth = ref.watch(_systemProxyHealthProvider);

    final subscriptionStatus = userState.isAuthenticated
        ? subscriptionStatusService.checkSubscriptionStatus(
            userState: userState,
            profileSubscriptionInfo: profileInfo,
          )
        : null;
    final subscriptionOk = subscriptionStatus == null ||
        subscriptionStatus.type == SubscriptionStatusType.valid;
    final gatewayOk = activeGateway != null && initState.isReady;
    final nodeOk = groups.isNotEmpty && currentProxy != null;
    final allHealthy = gatewayOk && subscriptionOk && nodeOk;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      children: [
        if (widget.showHeader)
          Row(
            children: [
              Icon(
                allHealthy ? Icons.verified_outlined : Icons.health_and_safety,
                color: allHealthy
                    ? XbUiStatusColor.success(context)
                    : theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.fcboardConnectionHealth,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: XbFontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        if (widget.showHeader) const SizedBox(height: 8),
        if (widget.showHeader)
          Text(
            l10n.fcboardConnectionHealthSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        if (widget.showHeader) const SizedBox(height: 16),
        _ConnectionSectionHeader(l10n.fcboardDiagnosticBusinessServices),
        _EndpointHealthCard(
          icon: Icons.cloud_done_outlined,
          title: l10n.fcboardServerStatus,
          summary: endpointHealth,
          business: true,
          fallbackHealthy: initState.isReady,
          fallbackText: initState.currentStepDescription ??
              initState.errorMessage ??
              l10n.fcboardNeedsAttention,
        ),
        _EndpointHealthCard(
          icon: Icons.hub_outlined,
          title: l10n.fcboardGatewayStatus,
          summary: endpointHealth,
          business: false,
          fallbackHealthy: gatewayOk,
          fallbackText: activeGateway == null
              ? l10n.fcboardNoGatewayActive
              : l10n.fcboardHealthy,
        ),
        _HealthRow(
          icon: Icons.card_membership_outlined,
          title: l10n.fcboardSubscriptionHealth,
          value: subscriptionStatus?.getMessage(context) ??
              (subscriptionInfo == null
                  ? l10n.fcboardNoAvailableSubscription
                  : l10n.fcboardHealthy),
          detail: [
            if (subscriptionStatus?.getDetailMessage(context) != null)
              subscriptionStatus!.getDetailMessage(context)!,
            if (importState.message?.trim().isNotEmpty == true)
              l10n.fcboardHealthSubscriptionImport(importState.message!),
          ].join('\n'),
          healthy: subscriptionOk && !importState.isImporting,
        ),
        _DeviceHealthRow(fallbackDeviceLimit: subscriptionInfo?.deviceLimit),
        _ConnectionSectionHeader(l10n.fcboardDiagnosticProxyAndSystem),
        _HealthRow(
          icon: Icons.language_outlined,
          title: l10n.fcboardNodeHealth,
          value: importState.isImporting
              ? l10n.fcboardImportingSubscription
              : nodeOk
                  ? '${l10n.fcboardCurrentNode}: ${currentProxy.name}'
                  : l10n.fcboardNoAvailableNodes,
          detail: l10n.fcboardNodeCount(_countNodes(groups)),
          healthy: nodeOk && !importState.isImporting,
        ),
        if (Platform.isWindows) _HelperHealthRow(summary: helperStatus),
        _HealthRow(
          icon: Icons.power_settings_new,
          title: l10n.core,
          value: globalState.appState.runTime != null
              ? l10n.fcboardHealthCoreRunning
              : l10n.notConnected,
          detail: globalState.coreSwitchStatusNotifier.value.localizedLabel(
            l10n,
          ),
          healthy: globalState.appState.runTime != null,
        ),
        _HealthRow(
          icon: Icons.stacked_line_chart,
          title: l10n.action_tun,
          value: patchConfig.tun.enable &&
                  ref.watch(desktopTunNeedsAuthorizationProvider)
              ? desktopTunAuthorizationLabel(
                  ref.watch(desktopTunAuthorizationResultProvider), l10n)
              : route == DesktopTunRoute.adapterDown
                  ? l10n.windowsTunAdapterDown
                  : (patchConfig.tun.enable || releasePending)
                      ? (tunApplied
                          ? l10n.fcboardHealthTunApplied
                          : l10n.fcboardHealthTunPending)
                      : l10n.fcboardHealthDisabled,
          detail: route != null
              ? desktopTunRouteLabel(route, l10n)
              : 'stack=${patchConfig.tun.stack.name}, route=${networkProps.routeMode.name}',
          healthy: (!patchConfig.tun.enable && !releasePending) ||
              (tunApplied && route != DesktopTunRoute.adapterDown),
        ),
        _HealthRow(
          icon: Icons.dns_outlined,
          title: l10n.fcboardHealthDns,
          value: overrideDns
              ? l10n.fcboardHealthDnsCustom
              : l10n.fcboardHealthDnsDefault,
          detail: 'autoSetSystemDns=${networkProps.autoSetSystemDns}',
          healthy: true,
        ),
        _SystemProxyHealthRow(
          summary: systemProxyHealth,
          configuredEnabled: networkProps.systemProxy,
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _isRepairing
              ? null
              : () async {
                  setState(() => _isRepairing = true);
                  try {
                    await showConnectionRepair(context);
                  } finally {
                    if (mounted) setState(() => _isRepairing = false);
                  }
                },
          icon: _isRepairing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.build_circle_outlined),
          label: Text(l10n.fcboardOneClickRepair),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            await DiagnosticBundleService.copyReport(context, ref, l10n);
            if (context.mounted) {
              FCboardNotification.showSuccess(
                l10n.fcboardNetworkDiagnosticsCopied,
              );
            }
          },
          icon: const Icon(Icons.content_copy_outlined),
          label: Text(l10n.fcboardNetworkDiagnosticsCopyReport),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _isRefreshing
              ? null
              : () async {
                  setState(() => _isRefreshing = true);
                  try {
                    await ref.read(initializationProvider.notifier).refresh();
                    await ref
                        .read(fcboardUserProvider.notifier)
                        .refreshSubscriptionInfo();
                    ref.invalidate(_windowsHelperStatusProvider);
                    ref.invalidate(_systemProxyHealthProvider);
                    ref.invalidate(_desktopTunRouteProvider);
                    ref.invalidate(serviceEndpointHealthProvider);
                  } finally {
                    if (mounted) setState(() => _isRefreshing = false);
                  }
                },
          icon: _isRefreshing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          label: Text(l10n.fcboardRefreshStatus),
        ),
      ],
    );
  }
}

final _connectionRepair = SingleFlight<String?>();

Future<void> showConnectionRepair(
  BuildContext context, {
  @visibleForTesting
  Future<String?> Function(ProviderContainer)? repairOperation,
}) async {
  // Capture the app's provider container before awaiting. WidgetRef belongs to
  // this page and becomes invalid when the user navigates away during repair.
  final container = ProviderScope.containerOf(context, listen: false);
  final l10n = AppLocalizations.of(context);
  late int repairId;
  void step(String message) =>
      commonPrint.log('[ConnectionHealth] id=$repairId $message');
  Future<void> recordState(String phase) async {
    try {
      final state = container.read(proxyStateProvider);
      final actual =
          system.isDesktop ? await proxy?.getSystemProxyStatus() : null;
      step('state=$phase coreRunning=${state.isStart} '
          'tunRequested=${container.read(patchClashConfigProvider).tun.enable} '
          'tunApplied=${container.read(realTunEnableProvider)} '
          'proxyRequested=${state.systemProxy} '
          'proxyAvailable=${actual?.available} proxyEnabled=${actual?.enabled} '
          'proxyMatches=${actual?.matches("127.0.0.1", state.port)} '
          'source=${actual?.source}');
    } catch (error) {
      step('state=$phase read failed: $error');
    }
  }

  Future<String?> runRepair() async {
    await recordState('before');
    final canStartAuthorized = await prepareConnectionRepairHelper(
      isWindows: Platform.isWindows,
      tunRequested: container.read(patchClashConfigProvider).tun.enable,
      ensureHelper: () async {
        step('step=windows_helper');
        final ready = await windows?.registerService(reportProgress: false);
        container.invalidate(_windowsHelperStatusProvider);
        return ready == true;
      },
    );
    if (!canStartAuthorized) return l10n.fcboardProxyRepairHelperFailed;
    if (Platform.isWindows) {
      step('step=flush_dns');
      await Process.run('ipconfig', ['/flushdns']);
    } else if (Platform.isMacOS) {
      step('step=restore_dns');
      await system.setMacOSDns(true);
    }
    if (container.read(currentProfileProvider) != null) {
      step('step=apply_profile');
      // An explicit repair click may retry previously denied TUN authorization.
      if (container.read(patchClashConfigProvider).tun.enable &&
          !container.read(realTunEnableProvider)) {
        step('step=retry_tun_authorization');
        if (Platform.isMacOS) {
          try {
            await globalState.appController.retryMacTunForRepair();
          } on PlatformException catch (error) {
            return error.message ?? l10n.tunSetupFailed;
          } on StateError catch (error) {
            return error.message;
          }
        } else {
          globalState.appController.resetTunAdminDenied();
        }
      }
      await globalState.appController.applyProfile(silence: true);
      if (system.isDesktop &&
          container.read(desktopTunNeedsAuthorizationProvider) &&
          container.read(patchClashConfigProvider).tun.enable &&
          !container.read(realTunEnableProvider)) {
        return Platform.isWindows
            ? l10n.fcboardProxyRepairHelperFailed
            : desktopTunAuthorizationLabel(null, l10n);
      }
    }

    final proxyState = container.read(proxyStateProvider);
    final tunActive = container.read(realTunEnableProvider);
    if (system.isDesktop && proxy != null) {
      // Only clear a proxy endpoint that belongs to this client. This removes
      // stale 127.0.0.1 settings after a core crash without touching a user's
      // unrelated manual or corporate proxy configuration.
      Future<void> clearStaleLocalSystemProxy() async {
        final actual = await proxy!.getSystemProxyStatus();
        if (actual.matches('127.0.0.1', proxyState.port)) {
          await proxy!.stopProxy();
        }
      }

      if (!proxyState.isStart) {
        await clearStaleLocalSystemProxy();
        return l10n.fcboardProxyRepairCoreNotRunning;
      }
      if (!tunActive) {
        step('step=check_local_listener');
        final listening = await _waitForLocalProxy(proxyState.port);
        if (!listening) {
          await clearStaleLocalSystemProxy();
          return l10n.fcboardProxyRepairPortUnavailable;
        }
        step('step=write_system_proxy');
        final started = await proxy?.repairProxy(
          proxyState.port,
          proxyState.bassDomain,
        );
        if (!container.read(proxyStateProvider).isStart) {
          await clearStaleLocalSystemProxy();
          return l10n.fcboardProxyRepairCoreNotRunning;
        }
        if (started != true) {
          return l10n.fcboardProxyRepairWriteFailed;
        }
        step('step=verify_system_proxy');
        final actual = await proxy!.getSystemProxyStatus();
        if (!actual.matches('127.0.0.1', proxyState.port)) {
          return l10n.fcboardProxyRepairVerifyFailed;
        }
        container.read(networkSettingProvider.notifier).updateState(
              (state) => state.copyWith(systemProxy: true),
            );
      }
    }
    step('step=refresh_services');
    await container.read(initializationProvider.notifier).refresh();
    step('step=refresh_subscription');
    await container.read(fcboardUserProvider.notifier).refreshSubscriptionInfo(
          importProfile: false,
        );
    container.invalidate(serviceEndpointHealthProvider);
    container.invalidate(_systemProxyHealthProvider);
    container.invalidate(_desktopTunRouteProvider);
    return null;
  }

  final commonScaffoldState = context.commonScaffoldState;
  String? repairError;
  Future<void> executeRepair() async {
    repairError = await _connectionRepair.run(() async {
      final id = repairId = DateTime.now().microsecondsSinceEpoch;
      final elapsed = Stopwatch()..start();
      final version = globalState.isInit
          ? '${globalState.packageInfo.version}+${globalState.packageInfo.buildNumber}'
          : 'unknown';
      commonPrint.log('[ConnectionHealth] repair started id=$id '
          'client=$version platform=${Platform.operatingSystem} '
          'system=${Platform.operatingSystemVersion} '
          'environment=${const String.fromEnvironment("APP_ENV", defaultValue: "stable")}');
      try {
        final error = await (repairOperation == null
            ? globalState.appController.runConnectionRepair(runRepair)
            : repairOperation(container));
        commonPrint.log('[ConnectionHealth] repair completed id=$id '
            'success=${error == null} elapsedMs=${elapsed.elapsedMilliseconds}'
            '${error == null ? '' : ' reason=$error'}');
        return error;
      } catch (error) {
        commonPrint.log('[ConnectionHealth] repair failed id=$id '
            'elapsedMs=${elapsed.elapsedMilliseconds}: $error');
        return switch (error) {
          DesktopTunRouteException() => error.localizedLabel(l10n),
          TimeoutException() => l10n.fcboardProxyRepairTimeout,
          _ => l10n.fcboardOperationFailed,
        };
      } finally {
        if (repairOperation == null) await recordState('after');
      }
    });
  }

  if (commonScaffoldState?.mounted == true) {
    await commonScaffoldState!.loadingRun<void>(
      executeRepair,
      title: l10n.fcboardOneClickRepair,
    );
  } else {
    await executeRepair();
  }
  if (context.mounted) {
    container.invalidate(_systemProxyHealthProvider);
    container.invalidate(_desktopTunRouteProvider);
    if (repairError == null) {
      FCboardNotification.showSuccess(l10n.fcboardRepairCompleted);
    } else {
      FCboardNotification.showError(repairError!);
    }
  }
}

Future<bool> _isLocalProxyListening(int port) async {
  Socket? socket;
  try {
    socket = await Socket.connect(
      InternetAddress.loopbackIPv4,
      port,
      timeout: const Duration(milliseconds: 800),
    );
    return true;
  } catch (_) {
    return false;
  } finally {
    socket?.destroy();
  }
}

Future<bool> _waitForLocalProxy(int port) async {
  for (var attempt = 0; attempt < 6; attempt++) {
    if (await _isLocalProxyListening(port)) return true;
    if (attempt < 5) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
  }
  return false;
}

int _countNodes(List<Group> groups) {
  final names = <String>{};
  for (final group in groups) {
    for (final proxy in group.all) {
      names.add(proxy.name);
    }
  }
  return names.length;
}

Proxy? _resolveCurrentProxy(WidgetRef ref) {
  final groups = ref.watch(groupsProvider);
  if (groups.isEmpty) return null;
  final selectedMap = ref.watch(selectedMapProvider);
  final mode = ref.watch(
    patchClashConfigProvider.select((state) => state.mode),
  );

  Group group;
  if (mode == Mode.global) {
    group = groups.firstWhere(
      (item) => item.name == GroupName.GLOBAL.name,
      orElse: () => groups.first,
    );
  } else {
    group = groups.firstWhere(
      (item) => item.hidden != true && item.name != GroupName.GLOBAL.name,
      orElse: () => groups.first,
    );
  }
  if (group.all.isEmpty) return null;
  final selectedName = selectedMap[group.name] ?? group.now ?? '';
  if (selectedName.isEmpty) return group.all.first;
  return group.all.firstWhere(
    (proxy) => proxy.name == selectedName,
    orElse: () => group.all.first,
  );
}

class _DeviceHealthRow extends ConsumerWidget {
  const _DeviceHealthRow({this.fallbackDeviceLimit});

  final int? fallbackDeviceLimit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(deviceHealthSummaryProvider);
    final fallbackLimitText =
        fallbackDeviceLimit == null || fallbackDeviceLimit == 0
            ? l10n.fcboardDeviceUnlimited
            : '$fallbackDeviceLimit';
    return _HealthRow(
      icon: Icons.devices_outlined,
      title: l10n.fcboardDeviceHealth,
      value: summary.when(
        data: (data) => l10n.fcboardDeviceSummary(
          data.activeCount,
          data.deviceLimitText(l10n),
        ),
        loading: () => l10n.loading,
        error: (_, __) => l10n.fcboardDeviceSummary('-', fallbackLimitText),
      ),
      healthy: !summary.hasError,
    );
  }
}

class _EndpointHealthCard extends StatelessWidget {
  const _EndpointHealthCard({
    required this.icon,
    required this.title,
    required this.summary,
    required this.business,
    required this.fallbackHealthy,
    required this.fallbackText,
  });

  final IconData icon;
  final String title;
  final AsyncValue<ServiceEndpointHealthSnapshot> summary;
  final bool business;
  final bool fallbackHealthy;
  final String fallbackText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return summary.when(
      loading: () => _buildContainer(
        context,
        healthy: fallbackHealthy,
        headerValue: l10n.fcboardServiceCheckingEndpoints,
        children: const [
          Padding(
            padding: EdgeInsets.fromLTRB(12, 2, 12, 14),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        ],
      ),
      error: (_, __) => _buildContainer(
        context,
        healthy: false,
        headerValue: l10n.fcboardServiceStatusUnavailable,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Text(
              fallbackText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      data: (snapshot) {
        final items = business ? snapshot.businessApis : snapshot.gateways;
        final current = _currentEndpoint(items);
        final supported = !business || snapshot.businessStatusSupported;
        final unsupported = business &&
            snapshot.businessStatusError == ServiceEndpointState.unsupported;
        final headerValue = current == null
            ? unsupported
                ? l10n.fcboardServiceStatusUnsupported
                : supported
                    ? fallbackText
                    : l10n.fcboardServiceStatusUnavailable
            : [
                _serviceEndpointStateLabel(l10n, current.state),
                if (current.latencyMs != null && current.latencyMs! >= 0)
                  l10n.fcboardServiceLatency(current.latencyMs!),
              ].join(' · ');
        final healthy = current?.healthy ?? (fallbackHealthy && supported);
        return _buildContainer(
          context,
          healthy: healthy,
          headerValue: headerValue,
          children: [
            if (current == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                child: Text(
                  headerValue,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              _EndpointStatusRow(item: current, business: business),
          ],
        );
      },
    );
  }

  Widget _buildContainer(
    BuildContext context, {
    required bool healthy,
    required String headerValue,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final statusColor = healthy
        ? XbUiStatusColor.success(context)
        : XbUiStatusColor.pending(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          childrenPadding: EdgeInsets.zero,
          leading: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: statusColor, size: 18),
          ),
          title: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: XbFontWeight.bold,
            ),
          ),
          subtitle: Text(
            headerValue,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          children: children,
        ),
      ),
    );
  }

  ServiceEndpointHealthItem? _currentEndpoint(
    List<ServiceEndpointHealthItem> source,
  ) {
    if (source.isEmpty) return null;
    for (final item in source) {
      if (item.active) return item;
    }
    return source.first;
  }
}

class _EndpointStatusRow extends StatelessWidget {
  const _EndpointStatusRow({required this.item, required this.business});

  final ServiceEndpointHealthItem item;
  final bool business;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = _serviceEndpointStatusColor(context, item.state);
    final role = item.active
        ? l10n.fcboardServiceInUse
        : item.primary
            ? l10n.fcboardServicePrimary
            : l10n.fcboardServiceBackup(item.index - 1);
    final endpointName = business
        ? l10n.fcboardBusinessApiLabel(item.index)
        : l10n.fcboardGatewayApiLabel(item.index);
    final details = <String>[
      _serviceEndpointStateLabel(l10n, item.state),
      if (item.latencyMs != null && item.latencyMs! >= 0)
        l10n.fcboardServiceLatency(item.latencyMs!),
      if (item.recoveryRequired > 0 &&
          item.recoverySuccessCount > 0 &&
          item.state == ServiceEndpointState.recovering)
        l10n.fcboardServiceRecoveryProgress(
          item.recoverySuccessCount,
          item.recoveryRequired,
        ),
      if (item.circuitRemainingSeconds > 0)
        l10n.fcboardServiceCircuitRemaining(item.circuitRemainingSeconds),
      if (item.statusCode != null) 'HTTP ${item.statusCode}',
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        endpointName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: XbFontWeight.semibold,
                        ),
                      ),
                    ),
                    Text(
                      role,
                      style: theme.textTheme.labelSmall?.copyWith(color: color),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  details.join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Color _serviceEndpointStatusColor(
  BuildContext context,
  ServiceEndpointState state,
) {
  return switch (state) {
    ServiceEndpointState.healthy => XbUiStatusColor.success(context),
    ServiceEndpointState.recovering ||
    ServiceEndpointState.circuitOpen =>
      XbUiStatusColor.pending(context),
    ServiceEndpointState.unknown ||
    ServiceEndpointState.unsupported =>
      Theme.of(context).colorScheme.onSurfaceVariant,
    _ => Theme.of(context).colorScheme.error,
  };
}

String _serviceEndpointStateLabel(
  AppLocalizations l10n,
  ServiceEndpointState state,
) {
  return switch (state) {
    ServiceEndpointState.healthy => l10n.fcboardServiceStateHealthy,
    ServiceEndpointState.recovering => l10n.fcboardServiceStateRecovering,
    ServiceEndpointState.circuitOpen => l10n.fcboardServiceStateCircuitOpen,
    ServiceEndpointState.timeout => l10n.fcboardServiceStateTimeout,
    ServiceEndpointState.serviceError => l10n.fcboardServiceStateServerError,
    ServiceEndpointState.unreachable => l10n.fcboardServiceStateUnreachable,
    ServiceEndpointState.unavailable => l10n.fcboardServiceStateUnavailable,
    ServiceEndpointState.unsupported ||
    ServiceEndpointState.unknown =>
      l10n.fcboardServiceStateUnknown,
  };
}

class _HelperHealthRow extends StatelessWidget {
  const _HelperHealthRow({required this.summary});

  final AsyncValue<WindowsHelperRuntimeStatus?> summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!Platform.isWindows) {
      return _HealthRow(
        icon: Icons.admin_panel_settings_outlined,
        title: l10n.fcboardHealthHelper,
        value: l10n.fcboardHealthHelperNotRequired,
        healthy: true,
      );
    }
    return summary.when(
      data: (status) {
        final healthy = status?.tokenMatches == true;
        return _HealthRow(
          icon: Icons.admin_panel_settings_outlined,
          title: l10n.fcboardHealthHelper,
          value: healthy
              ? l10n.fcboardHealthHelperAvailable
              : l10n.fcboardHealthHelperUnavailable,
          detail: status == null
              ? l10n.fcboardHealthHelperNoResponse
              : [
                  'version=${status.version.isEmpty ? '-' : status.version}',
                  'core=${status.coreRunning ? 'running' : 'stopped'}',
                  'pid=${status.corePid ?? '-'}',
                  'servicePathMatches=${status.servicePathMatches ?? '-'}',
                  if (status.recentLogs.isNotEmpty)
                    'stderr=${status.recentLogs.last.trim()}',
                ].join('\n'),
          healthy: healthy,
        );
      },
      loading: () => _HealthRow(
        icon: Icons.admin_panel_settings_outlined,
        title: l10n.fcboardHealthHelper,
        value: l10n.fcboardHealthHelperChecking,
        healthy: true,
      ),
      error: (error, _) => _HealthRow(
        icon: Icons.admin_panel_settings_outlined,
        title: l10n.fcboardHealthHelper,
        value: l10n.fcboardHealthHelperCheckFailed,
        detail: SensitiveMasker.maskText(error.toString()),
        healthy: false,
      ),
    );
  }
}

class _SystemProxyHealthRow extends StatelessWidget {
  const _SystemProxyHealthRow({
    required this.summary,
    required this.configuredEnabled,
  });

  final AsyncValue<_SystemProxyHealth> summary;
  final bool configuredEnabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!system.isDesktop) {
      return _HealthRow(
        icon: Icons.settings_ethernet,
        title: l10n.systemProxy,
        value: l10n.fcboardHealthHelperNotRequired,
        healthy: true,
      );
    }
    return summary.when(
      data: (health) {
        final value = health.tunActive
            ? l10n.fcboardProxyStatusTunActive
            : !health.coreRunning
                ? (health.actualEnabled
                    ? l10n.fcboardProxyStatusStale
                    : l10n.fcboardHealthDisabled)
                : !health.configuredEnabled
                    ? l10n.fcboardProxyStatusClientDisabled
                    : !health.listening
                        ? l10n.fcboardProxyStatusPortUnavailable
                        : !health.actualAvailable
                            ? l10n.fcboardProxyStatusReadFailed
                            : !health.actualEnabled
                                ? l10n.fcboardProxyStatusSystemDisabled
                                : !health.actualMatches
                                    ? l10n.fcboardProxyStatusMismatch
                                    : l10n.fcboardHealthEnabled;
        final actual = !health.actualAvailable
            ? l10n.fcboardNetworkDiagnosticsUnavailable
            : !health.actualEnabled
                ? l10n.fcboardHealthDisabled
                : '${health.actualHost ?? '-'}:${health.actualPort ?? '-'}';
        return _HealthRow(
          icon: Icons.settings_ethernet,
          title: l10n.systemProxy,
          value: value,
          detail: [
            '${l10n.fcboardProxyExpectedAddress}: ${health.expectedHost}:${health.expectedPort}',
            '${l10n.fcboardProxyLocalPort}: ${health.listening ? l10n.fcboardProxyListening : l10n.fcboardProxyNotListening}',
            '${l10n.fcboardProxyActualAddress}: $actual',
            '${l10n.fcboardProxyClientSetting}: ${configuredEnabled ? l10n.fcboardHealthEnabled : l10n.fcboardHealthDisabled}',
            if (health.source?.isNotEmpty == true)
              '${l10n.fcboardProxyStatusSource}: ${health.source}',
          ].join('\n'),
          healthy: health.healthy,
        );
      },
      loading: () => _HealthRow(
        icon: Icons.settings_ethernet,
        title: l10n.systemProxy,
        value: l10n.fcboardHealthHelperChecking,
        healthy: true,
      ),
      error: (error, _) => _HealthRow(
        icon: Icons.settings_ethernet,
        title: l10n.systemProxy,
        value: l10n.fcboardProxyStatusReadFailed,
        detail: SensitiveMasker.maskText(error.toString()),
        healthy: false,
      ),
    );
  }
}

class _SystemProxyHealth {
  const _SystemProxyHealth({
    required this.coreRunning,
    required this.tunActive,
    required this.configuredEnabled,
    required this.expectedHost,
    required this.expectedPort,
    required this.listening,
    required this.actualAvailable,
    required this.actualEnabled,
    required this.actualConsistent,
    this.actualHost,
    this.actualPort,
    this.source,
  });

  factory _SystemProxyHealth.notRequired({
    required int expectedPort,
    required bool tunActive,
  }) {
    return _SystemProxyHealth(
      coreRunning: false,
      tunActive: tunActive,
      configuredEnabled: false,
      expectedHost: '127.0.0.1',
      expectedPort: expectedPort,
      listening: false,
      actualAvailable: false,
      actualEnabled: false,
      actualConsistent: false,
    );
  }

  final bool coreRunning;
  final bool tunActive;
  final bool configuredEnabled;
  final String expectedHost;
  final int expectedPort;
  final bool listening;
  final bool actualAvailable;
  final bool actualEnabled;
  final bool actualConsistent;
  final String? actualHost;
  final int? actualPort;
  final String? source;

  bool get actualMatches =>
      actualAvailable &&
      actualEnabled &&
      actualConsistent &&
      actualHost == expectedHost &&
      actualPort == expectedPort;

  bool get healthy {
    if (tunActive) return true;
    if (!coreRunning) return !actualEnabled;
    return configuredEnabled && listening && actualMatches;
  }
}

class _HealthRow extends StatelessWidget {
  const _HealthRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.healthy,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? detail;
  final bool healthy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = healthy
        ? XbUiStatusColor.success(context)
        : XbUiStatusColor.pending(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: statusColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: XbFontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (detail != null && detail!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.72),
                      height: 1.25,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            healthy ? Icons.check_circle : Icons.info,
            color: statusColor,
            size: 18,
          ),
        ],
      ),
    );
  }
}

class _ConnectionSectionHeader extends StatelessWidget {
  const _ConnectionSectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: XbFontWeight.bold,
        ),
      ),
    );
  }
}
