import 'dart:io';
import 'dart:async';
import 'package:proxy/proxy.dart' show SystemProxyStatus;
import 'package:fl_clash/services/desktop_tun.dart';
import 'package:fl_clash/services/mac_tun_service.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/build_identity.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/mihomo/mihomo.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/config/gateway_config.dart';
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/features/diagnostics/services/current_diagnostic_node.dart';
import 'package:fl_clash/fcboard/features/diagnostics/services/network_diagnostic_snapshot.dart';
import 'package:fl_clash/fcboard/features/initialization/initialization.dart';
import 'package:fl_clash/fcboard/features/profile/providers/profile_import_provider.dart';
import 'package:fl_clash/fcboard/features/shared/services/service_endpoint_health_service.dart';
import 'package:fl_clash/fcboard/features/subscription/services/subscription_status_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final deviceHealthSummaryProvider =
    FutureProvider.autoDispose<DeviceHealthSummary>((ref) async {
  final sdk = await ref.read(fcboardSdkProvider.future);
  final token = await sdk.getToken();
  if (token == null || token.isEmpty || !token.contains('dg_')) {
    throw Exception('device gateway session unavailable');
  }
  final headers = <String, String>{'Authorization': token};

  try {
    await sdk.httpService.postRequest(
      '/user/devices/heartbeat',
      <String, dynamic>{},
      headers: headers,
    );
  } catch (_) {}

  final response = await sdk.httpService.getRequest(
    '/user/devices',
    headers: headers,
  );
  final data = _mapOf(response['data']);
  return DeviceHealthSummary(
    activeCount: _intFromAny(data?['active_count']),
    deviceLimit: _intFromAnyOrNull(data?['device_limit']),
  );
});

class DeviceHealthSummary {
  const DeviceHealthSummary({
    required this.activeCount,
    required this.deviceLimit,
  });

  final int activeCount;
  final int? deviceLimit;

  String deviceLimitText(AppLocalizations l10n) {
    if (deviceLimit == null || deviceLimit == 0) {
      return l10n.fcboardDeviceUnlimited;
    }
    return '$deviceLimit';
  }
}

class DiagnosticBundleService {
  const DiagnosticBundleService._();

  static Future<String> buildReport(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    bool includeNetworkDiagnostics = true,
    bool includeMetadata = true,
    bool refreshServices = true,
  }) async {
    final initState = ref.read(initializationProvider);
    final userState = ref.read(fcboardUserProvider);
    final subscription =
        ref.read(subscriptionInfoProvider) ?? userState.subscriptionInfo;
    final profileInfo = ref.read(currentProfileProvider)?.subscriptionInfo;
    final importState = ref.read(profileImportProvider);
    final groups = ref.read(groupsProvider);
    final patchConfig = ref.read(patchClashConfigProvider);
    final networkProps = ref.read(networkSettingProvider);
    final overrideDns = ref.read(overrideDnsProvider);
    final realTunEnable = ref.read(realTunEnableProvider);
    final proxyState = ref.read(proxyStateProvider);
    final gatewayRuntime = GatewayRuntimeService.instance
      ..syncFromCurrentConfig();
    final activeGateway = gatewayRuntime.activeConfig;
    final currentProxy = _resolveCurrentProxy(ref);
    final latestGatewayEvent = gatewayRuntime.recentEvents.isNotEmpty
        ? gatewayRuntime.recentEvents.last.message
        : null;
    final subscriptionStatus = userState.isAuthenticated
        ? subscriptionStatusService.checkSubscriptionStatus(
            userState: userState,
            profileSubscriptionInfo: profileInfo,
          )
        : null;
    final subscriptionOk = subscriptionStatus == null
        ? subscription != null
        : subscriptionStatus.type == SubscriptionStatusType.valid;
    final subscriptionValue = subscriptionStatus?.getMessage(context) ??
        (subscription == null
            ? l10n.fcboardNoAvailableSubscription
            : l10n.fcboardHealthy);
    final subscriptionDetail = subscriptionStatus?.getDetailMessage(context);
    ServiceEndpointHealthSnapshot? endpointHealth;
    try {
      if (ref.exists(serviceEndpointHealthProvider)) {
        endpointHealth = ref.read(serviceEndpointHealthProvider).asData?.value;
      }
      if (refreshServices) {
        endpointHealth = await ref
            .read(serviceEndpointHealthProvider.future)
            .timeout(const Duration(seconds: 5));
      }
    } catch (_) {}
    final coreRunning = globalState.appState.runTime != null;
    final vpnConnected = globalState.isStart;
    final activeGatewayHealth = _activeEndpoint(endpointHealth?.gateways);
    final activeBusinessHealth = _activeEndpoint(endpointHealth?.businessApis);
    final gatewayOk = activeGatewayHealth?.healthy ??
        (activeGateway != null && initState.isReady);
    final serverOk = activeBusinessHealth?.healthy ?? initState.isReady;
    final nodeCount = _countNodes(groups);
    final nodesOk = currentProxy != null && !importState.isImporting;
    final desktopTun = system.isDesktop && patchConfig.tun.enable;
    final needsAuthorization =
        desktopTun && ref.read(desktopTunNeedsAuthorizationProvider);
    final inspectMacRelease = Platform.isMacOS && macTunService.hasObservedTun;
    final route = (desktopTun || inspectMacRelease) && coreRunning
        ? await inspectDesktopTunRoute().timeout(const Duration(seconds: 3),
            onTimeout: () => DesktopTunRoute.unknown)
        : null;
    final tunApplied = !system.isDesktop
        ? realTunEnable
        : isDesktopTunVerified(realTunEnable, route);
    final tunPending = (patchConfig.tun.enable &&
            (!tunApplied || route == DesktopTunRoute.adapterDown)) ||
        (inspectMacRelease &&
            !patchConfig.tun.enable &&
            route != DesktopTunRoute.adapterDown);
    final actualProxy = system.isDesktop && proxy != null
        ? await proxy!
            .getSystemProxyStatus()
            .timeout(const Duration(seconds: 3),
                onTimeout: () => const SystemProxyStatus.unavailable())
        : null;
    final localProxyListening = coreRunning && system.isDesktop
        ? await _probeLocalProxy(proxyState.port)
        : false;
    final actualProxyMatches =
        actualProxy?.matches('127.0.0.1', proxyState.port) == true;
    final systemProxyHealthy = !system.isDesktop ||
        tunApplied ||
        (coreRunning &&
            networkProps.systemProxy &&
            localProxyListening &&
            actualProxyMatches);
    final systemProxyValue = tunApplied
        ? l10n.fcboardProxyStatusTunActive
        : !coreRunning
            ? l10n.fcboardHealthDisabled
            : !networkProps.systemProxy
                ? l10n.fcboardProxyStatusClientDisabled
                : !localProxyListening
                    ? l10n.fcboardProxyStatusPortUnavailable
                    : actualProxy?.available != true
                        ? l10n.fcboardProxyStatusReadFailed
                        : actualProxy?.enabled != true
                            ? l10n.fcboardProxyStatusSystemDisabled
                            : !actualProxyMatches
                                ? l10n.fcboardProxyStatusMismatch
                                : l10n.fcboardHealthEnabled;
    final actualProxyValue = actualProxy?.available != true
        ? l10n.fcboardNetworkDiagnosticsUnavailable
        : actualProxy?.enabled != true
            ? l10n.fcboardHealthDisabled
            : '${actualProxy?.host ?? '-'}:${actualProxy?.port ?? '-'}';
    DeviceHealthSummary? deviceSummary;
    try {
      if (ref.exists(deviceHealthSummaryProvider)) {
        deviceSummary = ref.read(deviceHealthSummaryProvider).asData?.value;
      }
      if (refreshServices) {
        deviceSummary = await ref
            .read(deviceHealthSummaryProvider.future)
            .timeout(const Duration(seconds: 5));
      }
    } catch (_) {}
    final helperStatus = Platform.isWindows
        ? await request
            .getHelperRuntimeStatus()
            .timeout(const Duration(seconds: 3), onTimeout: () => null)
        : null;
    final snapshot = NetworkDiagnosticSnapshotStore.forConnection(
      session: ref.read(runTimeProvider) == null ? null : globalState.startTime,
      node: currentDiagnosticNodeName(),
    );
    final networkError =
        snapshot?.conclusionSeverity == NetworkDiagnosticSeverity.error;
    final networkWarning =
        snapshot?.conclusionSeverity == NetworkDiagnosticSeverity.warning;
    final networkType = includeMetadata
        ? snapshot?.networkType ?? await _resolveNetworkType(l10n)
        : null;

    final problems = <String>[
      if (!coreRunning) l10n.fcboardDiagnosticIssueCore,
      if (!serverOk) l10n.fcboardServerStatus,
      if (!gatewayOk) l10n.fcboardDiagnosticIssueGateway,
      if (!subscriptionOk) l10n.fcboardSubscriptionHealth,
      if (deviceSummary == null) l10n.fcboardDeviceHealth,
      if (!nodesOk) l10n.fcboardDiagnosticIssueNodes,
      if (!systemProxyHealthy) l10n.fcboardDiagnosticIssueProxy,
    ];
    final overall = problems.isNotEmpty || networkError
        ? l10n.fcboardDiagnosticOverallAbnormal
        : tunPending || networkWarning
            ? l10n.fcboardDiagnosticOverallAttention
            : snapshot == null
                ? l10n.fcboardDiagnosticOverallServiceHealthy
                : l10n.fcboardDiagnosticOverallHealthy;

    final buffer = StringBuffer()
      ..writeln(
        '=== ${includeMetadata ? l10n.fcboardDiagnosticSummaryTitle : l10n.fcboardDiagnosticServiceStatus} ===',
      );
    if (includeMetadata) {
      buffer
        ..writeln(
          '${l10n.fcboardNetworkDiagnosticsTime}: ${_fmt(DateTime.now())}',
        )
        ..writeln(
          '${l10n.fcboardStreamingReportVersion}: ${_clientVersionLabel()}',
        )
        ..writeln('build_identity: ${BuildIdentity.label}')
        ..writeln(
          '${l10n.fcboardStreamingReportSystem}: ${_systemVersionLabel()}',
        )
        ..writeln('${l10n.fcboardNetworkDiagnosticsNetworkType}: $networkType')
        ..writeln(
          '${l10n.fcboardNetworkDiagnosticsVpnStatus}: '
          '${vpnConnected ? l10n.fcboardNetworkDiagnosticsConnected : l10n.fcboardNetworkDiagnosticsDisconnected}',
        );
    }
    buffer
      ..writeln()
      ..writeln('${l10n.fcboardDiagnosticOverall}: $overall');

    _writeSection(buffer, l10n.fcboardDiagnosticBusinessServices, [
      _ReportItem(
        serverOk,
        l10n.fcboardServerStatus,
        activeBusinessHealth == null
            ? endpointHealth?.businessStatusError ==
                    ServiceEndpointState.unsupported
                ? l10n.fcboardServiceStatusUnsupported
                : initState.isReady
                    ? l10n.fcboardHealthy
                    : initState.currentStepDescription ??
                        initState.errorMessage ??
                        l10n.fcboardNeedsAttention
            : '${l10n.fcboardServiceInUse}: '
                '${activeBusinessHealth.address} · '
                '${_endpointStateLabel(l10n, activeBusinessHealth.state)}',
        details: _endpointReportDetails(
          endpointHealth?.businessApis ?? const [],
          l10n,
          business: true,
          checkedAt: endpointHealth?.checkedAt,
          source: endpointHealth?.businessStatusSource,
        ),
      ),
      _ReportItem(
        gatewayOk,
        l10n.fcboardGatewayStatus,
        activeGatewayHealth == null
            ? activeGateway == null
                ? l10n.fcboardNoGatewayActive
                : '${l10n.fcboardCurrentGateway}: '
                    '${gatewayDisplayLabel(activeGateway.baseUrl)}'
            : '${l10n.fcboardServiceInUse}: '
                '${activeGatewayHealth.address} · '
                '${_endpointStateLabel(l10n, activeGatewayHealth.state)}',
        details: [
          ..._endpointReportDetails(
            endpointHealth?.gateways ?? const [],
            l10n,
            business: false,
            checkedAt: endpointHealth?.checkedAt,
          ),
          if ((endpointHealth?.gateways.isEmpty ?? true))
            l10n.fcboardGatewayCandidateCount(gatewayRuntime.candidates.length),
          if (latestGatewayEvent != null)
            '${l10n.fcboardHealthLastEvent}: '
                '${SensitiveMasker.maskText(latestGatewayEvent)}',
        ],
      ),
      _ReportItem(
        subscriptionOk,
        l10n.fcboardSubscriptionHealth,
        subscriptionValue,
        details: [
          if (subscriptionDetail != null) subscriptionDetail,
          if (importState.message?.trim().isNotEmpty == true)
            l10n.fcboardHealthSubscriptionImport(importState.message!),
        ],
      ),
      _ReportItem(
        deviceSummary != null,
        l10n.fcboardDeviceHealth,
        l10n.fcboardDeviceSummary(
          deviceSummary?.activeCount ?? '-',
          deviceSummary?.deviceLimitText(l10n) ??
              _deviceLimitText(subscription?.deviceLimit, l10n),
        ),
      ),
    ]);

    _writeSection(buffer, l10n.fcboardDiagnosticProxyAndSystem, [
      _ReportItem(
        nodesOk,
        l10n.fcboardNodeHealth,
        importState.isImporting
            ? l10n.fcboardImportingSubscription
            : currentProxy == null
                ? l10n.fcboardNoAvailableNodes
                : '${l10n.fcboardCurrentNode}: [redacted-node]',
        details: [l10n.fcboardNodeCount(nodeCount)],
      ),
      if (Platform.isWindows)
        _ReportItem(
          helperStatus?.tokenMatches == true,
          l10n.fcboardHealthHelper,
          helperStatus?.tokenMatches == true
              ? l10n.fcboardHealthHelperAvailable
              : l10n.fcboardHealthHelperUnavailable,
          details: [
            if (helperStatus?.version != null)
              'Version: ${helperStatus?.version}',
          ],
        ),
      _ReportItem(
        coreRunning,
        l10n.core,
        coreRunning ? l10n.fcboardHealthCoreRunning : l10n.notConnected,
        details: [
          globalState.coreSwitchStatusNotifier.value.localizedLabel(l10n),
        ],
      ),
      _ReportItem(
        !tunPending,
        l10n.action_tun,
        needsAuthorization
            ? desktopTunAuthorizationLabel(
                ref.read(desktopTunAuthorizationResultProvider), l10n)
            : route == DesktopTunRoute.adapterDown
                ? l10n.windowsTunAdapterDown
                : tunApplied
                    ? l10n.fcboardHealthTunApplied
                    : patchConfig.tun.enable || tunPending
                        ? l10n.fcboardHealthTunPending
                        : l10n.fcboardHealthDisabled,
        warning: tunPending,
        details: [
          if (route != null) desktopTunRouteLabel(route, l10n),
          'stack=${patchConfig.tun.stack.name}, '
              'route=${networkProps.routeMode.name}',
        ],
      ),
      _ReportItem(
        true,
        l10n.fcboardHealthDns,
        overrideDns
            ? l10n.fcboardHealthDnsCustom
            : l10n.fcboardHealthDnsDefault,
        details: [
          'autoSetSystemDns=${networkProps.autoSetSystemDns}',
        ],
      ),
      if (system.isDesktop)
        _ReportItem(
          systemProxyHealthy,
          l10n.systemProxy,
          systemProxyValue,
          details: [
            '${l10n.fcboardProxyExpectedAddress}: '
                '127.0.0.1:${proxyState.port}',
            '${l10n.fcboardProxyLocalPort}: '
                '${localProxyListening ? l10n.fcboardProxyListening : l10n.fcboardProxyNotListening}',
            '${l10n.fcboardProxyActualAddress}: $actualProxyValue',
            '${l10n.fcboardProxyClientSetting}: '
                '${networkProps.systemProxy ? l10n.fcboardHealthEnabled : l10n.fcboardHealthDisabled}',
            if (actualProxy?.source?.isNotEmpty == true)
              '${l10n.fcboardProxyStatusSource}: ${actualProxy?.source}',
          ],
        ),
    ]);

    if (includeNetworkDiagnostics) {
      buffer
        ..writeln()
        ..writeln('[${l10n.fcboardDiagnosticLatestNetwork}]');
      if (snapshot == null) {
        buffer.writeln('- ${l10n.fcboardDiagnosticNetworkNotRun}');
      } else {
        _writeNetworkSummary(buffer, snapshot, l10n);
      }
    }

    buffer
      ..writeln()
      ..writeln('[${l10n.fcboardDiagnosticSuggestion}]')
      ..writeln(
        networkError || networkWarning
            ? _networkSuggestion(snapshot!, l10n)
            : problems.isNotEmpty
                ? l10n.fcboardDiagnosticSuggestionRepair
                : needsAuthorization
                    ? desktopTunAuthorizationLabel(
                        ref.read(desktopTunAuthorizationResultProvider), l10n)
                    : tunPending
                        ? l10n.fcboardDiagnosticSuggestionTun
                        : snapshot == null
                            ? l10n.fcboardDiagnosticSuggestionRunNetwork
                            : l10n.fcboardDiagnosticSuggestionNone,
      );
    if (needsAuthorization) buffer.writeln(l10n.desktopTunAuthorizeHint);
    return buffer.toString();
  }

  static String buildNetworkReport(
    NetworkDiagnosticSnapshot snapshot,
    AppLocalizations l10n, {
    String? clientVersion,
    String? systemVersion,
  }) {
    final buffer = StringBuffer()
      ..writeln('=== ${l10n.fcboardNetworkDiagnosticsReportTitle} ===')
      ..writeln(
        '${l10n.fcboardNetworkDiagnosticsTime}: '
        '${snapshot.generatedAt.toIso8601String()}',
      )
      ..writeln(
        '${l10n.fcboardStreamingReportVersion}: '
        '${_clientVersionLabel(clientVersion)}',
      )
      ..writeln('build_identity: ${BuildIdentity.label}')
      ..writeln(
        '${l10n.fcboardStreamingReportSystem}: '
        '${_systemVersionLabel(systemVersion)}',
      )
      ..writeln('${l10n.fcboardNetworkDiagnosticsDomain}: [redacted-domain]')
      ..writeln(
        '${l10n.fcboardNetworkDiagnosticsNetworkType}: ${snapshot.networkType}',
      )
      ..writeln('vpn_connected: ${snapshot.vpnConnected}')
      ..writeln();
    _writeNetworkSummary(
      buffer,
      snapshot,
      l10n,
      includeSnapshotTime: false,
    );
    return buffer.toString();
  }

  static Future<void> copyReport(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final text = await buildReport(context, ref, l10n);
    await Clipboard.setData(ClipboardData(text: text));
  }

  static String buildCurrentNodeLatencyReport(WidgetRef ref) {
    final gateway = ref.read(coreGatewayProvider);
    final groups = gateway.getGroups();
    if (groups.isEmpty) {
      return '[node_latency_snapshot]\nstatus: no_available_group\n';
    }
    final currentGroupName = gateway.getCurrentGroupName();
    final group = groups.firstWhere(
      (item) => item.name == currentGroupName,
      orElse: () => groups.firstWhere(
        (item) => !item.hidden && item.name != 'GLOBAL',
        orElse: () => groups.first,
      ),
    );
    final seen = <String>{};
    final buffer = StringBuffer()
      ..writeln('[node_latency_snapshot]')
      ..writeln('source: latest_client_result (no_retest)')
      ..writeln('group: [redacted-group]');
    var nodeIndex = 0;
    for (final node in group.nodes) {
      final name = node.name;
      if (!seen.add(name)) continue;
      nodeIndex++;
      final value = switch (node.delayMs) {
        null => 'not_tested',
        < 0 => node.timedOut ? 'timeout' : 'failed',
        final delay => '${delay}ms',
      };
      buffer.writeln('- node_$nodeIndex: $value');
    }
    if (seen.isEmpty) buffer.writeln('status: no_available_nodes');
    return buffer.toString();
  }

  static void _writeNetworkSummary(
    StringBuffer buffer,
    NetworkDiagnosticSnapshot snapshot,
    AppLocalizations l10n, {
    bool includeSnapshotTime = true,
  }) {
    if (includeSnapshotTime) {
      buffer.writeln(
        '${l10n.fcboardDiagnosticNetworkSnapshotTime}: '
        '${_fmt(snapshot.generatedAt)}',
      );
    }
    buffer
      ..writeln(
        '${l10n.fcboardNetworkDiagnosticsVpnStatus}: ${snapshot.vpnStatus}',
      )
      ..writeln(
        '${l10n.fcboardNetworkDiagnosticsNode}: '
        '${snapshot.nodeAvailable ? '[redacted-node]' : '-'}',
      )
      ..writeln(
        '${l10n.fcboardNetworkDiagnosticsConclusion}: ${snapshot.conclusion}',
      );
    _writeNetworkItems(
      buffer,
      l10n.fcboardNetworkDiagnosticsDns,
      snapshot.dnsResults,
    );
    _writeNetworkItems(
      buffer,
      l10n.fcboardNetworkDiagnosticsIpConnectivity,
      snapshot.ipResults,
      note: l10n.fcboardNetworkDiagnosticsNativeRouteNote,
    );
    if (snapshot.nodeResult.isNotEmpty) {
      _writeNetworkItems(
        buffer,
        l10n.fcboardNetworkDiagnosticsNodeLayers,
        snapshot.nodeLayerResults,
      );
      buffer
        ..writeln(
          '  diagnostic_status: '
          '${snapshot.nodeResult['diagnostic-status'] ?? 'legacy'}',
        )
        ..writeln(
          '  target_port: '
          '${SensitiveMasker.maskPort(snapshot.nodeResult['port']?.toString() ?? '-')}',
        )
        ..writeln('  transport: ${snapshot.nodeResult['network'] ?? '-'}')
        ..writeln('  proxy_type: ${snapshot.nodeResult['proxy-type'] ?? '-'}')
        ..writeln(
          '  failure_stage: ${snapshot.nodeResult['failure-stage'] ?? '-'}',
        )
        ..writeln('  tcp_status: ${snapshot.nodeResult['tcp-status'] ?? '-'}')
        ..writeln(
          '  error: ${_maskNetworkValue(snapshot.nodeResult['error']?.toString() ?? '-')}',
        );
    }
    if (snapshot.deviceHttpResults.isNotEmpty) {
      _writeNetworkItems(
        buffer,
        l10n.fcboardNetworkDiagnosticsDeviceHttp,
        snapshot.deviceHttpResults,
        note: l10n.fcboardNetworkDiagnosticsNativeRouteNote,
      );
    }
    _writeNetworkItems(
      buffer,
      l10n.fcboardNetworkDiagnosticsDirectHttps,
      snapshot.directResults,
      note: l10n.fcboardNetworkDiagnosticsNativeRouteNote,
    );
    _writeNetworkItems(
      buffer,
      l10n.fcboardNetworkDiagnosticsProxyHttps,
      snapshot.proxyResults,
    );
    _writeNetworkItems(
      buffer,
      l10n.fcboardNetworkDiagnosticsLocalProxy,
      snapshot.localProxyResults,
    );
    final download = snapshot.download;
    if (download != null) {
      buffer
        ..writeln()
        ..writeln('${l10n.fcboardNetworkDiagnosticsDownloadSpeed}:');
      for (final line in download.describe(l10n)) {
        buffer.writeln('  $line');
      }
    }
  }

  static void _writeSection(
    StringBuffer buffer,
    String title,
    List<_ReportItem> items,
  ) {
    buffer
      ..writeln()
      ..writeln('[$title]');
    for (final item in items) {
      final marker = item.warning
          ? '⚠'
          : item.ok
              ? '✓'
              : '✗';
      buffer.writeln('$marker ${item.label}: ${item.value}');
      for (final detail in item.details.where((item) => item.isNotEmpty)) {
        buffer.writeln('  $detail');
      }
    }
  }

  static void _writeNetworkItems(
    StringBuffer buffer,
    String title,
    List<NetworkDiagnosticItem> items, {
    String? note,
  }) {
    buffer
      ..writeln()
      ..writeln('$title:');
    if (items.isEmpty) {
      buffer.writeln('  -');
      return;
    }
    if (note != null) buffer.writeln('  $note');
    for (final item in items) {
      final elapsed = item.elapsedMs > 0 ? '${item.elapsedMs}ms' : '—';
      buffer.writeln(
        '  ${item.marker} ${item.label}: '
        '${_maskNetworkValue(item.detail)} ($elapsed)',
      );
    }
  }

  static String _networkSuggestion(
    NetworkDiagnosticSnapshot snapshot,
    AppLocalizations l10n,
  ) {
    return switch (snapshot.conclusionReason) {
      NetworkDiagnosticReason.configuration ||
      NetworkDiagnosticReason.coreUnavailable ||
      NetworkDiagnosticReason.routeUncertain =>
        snapshot.conclusion,
      NetworkDiagnosticReason.noNetwork ||
      NetworkDiagnosticReason.disconnectedDns ||
      NetworkDiagnosticReason.disconnectedNetwork ||
      NetworkDiagnosticReason.dns ||
      NetworkDiagnosticReason.network =>
        l10n.fcboardDiagnosticSuggestionNetwork,
      NetworkDiagnosticReason.nodeDns ||
      NetworkDiagnosticReason.tcp ||
      NetworkDiagnosticReason.tcpRefused ||
      NetworkDiagnosticReason.tls ||
      NetworkDiagnosticReason.protocol ||
      NetworkDiagnosticReason.udp ||
      NetworkDiagnosticReason.nodeUnknown ||
      NetworkDiagnosticReason.proxy ||
      NetworkDiagnosticReason.localProxy =>
        l10n.fcboardDiagnosticSuggestionNode,
      NetworkDiagnosticReason.disconnectedHealthy ||
      NetworkDiagnosticReason.proxyWorking =>
        snapshot.conclusion,
      NetworkDiagnosticReason.healthy => l10n.fcboardDiagnosticSuggestionNone,
    };
  }

  static String _maskNetworkValue(String value) {
    return SensitiveMasker.maskText(value);
  }

  static Future<String> _resolveNetworkType(AppLocalizations l10n) async {
    try {
      final results = await Connectivity().checkConnectivity();
      if (results.isEmpty || results.contains(ConnectivityResult.none)) {
        return l10n.fcboardNetworkDiagnosticsNetworkNone;
      }
      return results.map((result) {
        switch (result) {
          case ConnectivityResult.wifi:
            return 'Wi-Fi';
          case ConnectivityResult.mobile:
            return l10n.fcboardNetworkDiagnosticsNetworkMobile;
          case ConnectivityResult.ethernet:
            return l10n.fcboardNetworkDiagnosticsNetworkEthernet;
          case ConnectivityResult.vpn:
            return 'VPN';
          case ConnectivityResult.bluetooth:
            return 'Bluetooth';
          case ConnectivityResult.other:
          case ConnectivityResult.satellite:
            return l10n.fcboardNetworkDiagnosticsNetworkOther;
          case ConnectivityResult.none:
            return l10n.fcboardNetworkDiagnosticsNetworkNone;
        }
      }).join(' + ');
    } catch (_) {
      return l10n.fcboardNetworkDiagnosticsUnavailable;
    }
  }

  static Proxy? _resolveCurrentProxy(WidgetRef ref) {
    final groups = ref.read(groupsProvider);
    if (groups.isEmpty) return null;
    final selectedMap = ref.read(selectedMapProvider);
    final mode = ref.read(
      patchClashConfigProvider.select((state) => state.mode),
    );

    final group = mode == Mode.global
        ? groups.firstWhere(
            (item) => item.name == GroupName.GLOBAL.name,
            orElse: () => groups.first,
          )
        : groups.firstWhere(
            (item) => item.hidden != true && item.name != GroupName.GLOBAL.name,
            orElse: () => groups.first,
          );
    if (group.all.isEmpty) return null;
    final selectedName = selectedMap[group.name] ?? group.now ?? '';
    if (selectedName.isEmpty) return group.all.first;
    return group.all.firstWhere(
      (proxy) => proxy.name == selectedName,
      orElse: () => group.all.first,
    );
  }

  static ServiceEndpointHealthItem? _activeEndpoint(
    List<ServiceEndpointHealthItem>? items,
  ) {
    if (items == null || items.isEmpty) return null;
    for (final item in items) {
      if (item.active) return item;
    }
    return items.first;
  }

  static List<String> _endpointReportDetails(
    List<ServiceEndpointHealthItem> items,
    AppLocalizations l10n, {
    required bool business,
    DateTime? checkedAt,
    String? source,
  }) {
    if (items.isEmpty) return const [];
    final ordered = List<ServiceEndpointHealthItem>.from(items)
      ..sort((a, b) {
        if (a.active != b.active) return a.active ? -1 : 1;
        return a.index.compareTo(b.index);
      });
    return [
      if (checkedAt != null)
        '${l10n.fcboardServiceCheckedAt}: ${_fmt(checkedAt)}',
      if (source?.isNotEmpty == true)
        '${l10n.fcboardServiceStatusSource}: $source',
      for (final item in ordered)
        '${item.healthy ? '✓' : item.state == ServiceEndpointState.recovering || item.state == ServiceEndpointState.circuitOpen ? '⚠' : '✗'} '
            '[${item.active ? l10n.fcboardServiceInUse : item.primary ? l10n.fcboardServicePrimary : l10n.fcboardServiceBackup(item.index - 1)}] '
            '${business ? l10n.fcboardBusinessApiLabel(item.index) : l10n.fcboardGatewayApiLabel(item.index)}: '
            '${item.address} · ${_endpointStateLabel(l10n, item.state)}'
            '${item.latencyMs == null ? '' : ' · ${l10n.fcboardServiceLatency(item.latencyMs!)}'}'
            '${item.recoveryRequired > 0 && item.recoverySuccessCount > 0 ? ' · ${l10n.fcboardServiceRecoveryProgress(item.recoverySuccessCount, item.recoveryRequired)}' : ''}'
            '${item.circuitRemainingSeconds > 0 ? ' · ${l10n.fcboardServiceCircuitRemaining(item.circuitRemainingSeconds)}' : ''}'
            '${item.statusCode == null ? '' : ' · HTTP ${item.statusCode}'}',
    ];
  }

  static String _endpointStateLabel(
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

  static int _countNodes(List<Group> groups) {
    final names = <String>{};
    for (final group in groups) {
      for (final proxy in group.all) {
        names.add(proxy.name);
      }
    }
    return names.length;
  }

  static String _deviceLimitText(
    int? deviceLimit,
    AppLocalizations l10n,
  ) {
    if (deviceLimit == null || deviceLimit == 0) {
      return l10n.fcboardDeviceUnlimited;
    }
    return '$deviceLimit';
  }

  static String _platformLabel() {
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isLinux) return 'Linux';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    return Platform.operatingSystem;
  }

  static String _clientVersionLabel([String? override]) {
    final explicit = override?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    try {
      final version = globalState.packageInfo.version.trim();
      final buildNumber = globalState.packageInfo.buildNumber.trim();
      if (version.isEmpty) return '-';
      return buildNumber.isEmpty ? version : '$version+$buildNumber';
    } catch (_) {
      return '-';
    }
  }

  static String _systemVersionLabel([String? override]) {
    final explicit = override?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final version = Platform.operatingSystemVersion
        .replaceAll(RegExp(r'[\r\n]+'), ' ')
        .trim();
    final platform = _platformLabel();
    return version.isEmpty ? platform : '$platform $version';
  }

  static Future<bool> _probeLocalProxy(int port) async {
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

  static String _fmt(DateTime value) {
    final local = value.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}:${two(local.second)}';
  }
}

class _ReportItem {
  const _ReportItem(
    this.ok,
    this.label,
    this.value, {
    this.warning = false,
    this.details = const [],
  });

  final bool ok;
  final String label;
  final String value;
  final bool warning;
  final List<String> details;
}

Map<String, dynamic>? _mapOf(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}

int _intFromAny(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

int? _intFromAnyOrNull(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
