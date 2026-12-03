import 'dart:async';
import 'dart:io';

import 'package:fl_clash/clash/clash.dart';
import 'package:fl_clash/common/common.dart' show system;
import 'package:fl_clash/common/sensitive_masker.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:fl_clash/fcboard/features/diagnostics/services/current_diagnostic_node.dart';
import 'package:fl_clash/fcboard/features/diagnostics/services/network_diagnostic_snapshot.dart';
import 'package:fl_clash/fcboard/features/diagnostics/services/local_proxy_probe.dart';
import 'package:fl_clash/fcboard/features/diagnostics/services/native_network_probe.dart';
import 'package:fl_clash/fcboard/features/shared/services/diagnostic_bundle_service.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Self-service diagnostics for DNS and HTTPS reachability.
class NetCheckPage extends ConsumerStatefulWidget {
  const NetCheckPage({super.key, this.showVpnStatus = true});

  final bool showVpnStatus;

  @override
  ConsumerState<NetCheckPage> createState() => _NetCheckPageState();
}

class _NetCheckPageState extends ConsumerState<NetCheckPage> {
  static const _defaultDomain = 'www.google.com';
  static const _deviceHttpTargets = [
    'http://connect.rom.miui.com/generate_204',
    'http://wifi.vivo.com.cn/generate_204',
    'http://connectivitycheck.platform.hicloud.com/generate_204',
  ];
  static const _deviceHttpsTargets = [
    (
      url: 'https://connect.rom.miui.com/generate_204',
      status: HttpStatus.noContent
    ),
    (
      url: 'https://connectivitycheck.platform.hicloud.com/generate_204',
      status: HttpStatus.noContent
    ),
    (url: 'https://www.baidu.com/', status: HttpStatus.ok),
  ];
  static const _proxyTargets = [
    'https://www.gstatic.com/generate_204',
    'https://www.google.com/generate_204',
    'https://www.youtube.com/generate_204',
  ];

  final _domainController = TextEditingController(text: _defaultDomain);
  bool _running = false;
  bool _copyingReport = false;
  bool _downloadStopping = false;
  String? _downloadRunId;
  DateTime? _runSession;
  ({String? node})? _runTarget;
  TabController? _diagnosticsTabs;
  int _runGeneration = 0;
  String? _vpnStatus;
  List<_StepResult> _dnsResults = [];
  List<_StepResult> _directResults = [];
  List<_StepResult> _deviceHttpResults = [];
  List<_StepResult> _proxyResults = [];
  List<_StepResult> _localProxyResults = [];
  List<_StepResult> _ipResults = [];
  List<_StepResult> _nodeLayerResults = [];
  NetworkDiagnosticSnapshot? _reportSnapshot;
  String? _networkType;
  String? _nodeName;
  NetworkDiagnosticDecision? _conclusion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tabs = DefaultTabController.maybeOf(context);
    if (tabs == _diagnosticsTabs) return;
    _diagnosticsTabs?.removeListener(_stopDownloadOnTabChange);
    _diagnosticsTabs = tabs;
    tabs?.addListener(_stopDownloadOnTabChange);
  }

  @override
  void dispose() {
    _diagnosticsTabs?.removeListener(_stopDownloadOnTabChange);
    _stopDownload();
    _domainController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_running) return;
    final l10n = AppLocalizations.of(context);
    if (ref.read(runTimeProvider) == null) {
      FCboardNotification.showInfo(
        l10n.fcboardNetworkDiagnosticsConnectFirst,
      );
      return;
    }
    final domain = _domainController.text.trim();
    if (domain.isEmpty) return;
    final generation = ++_runGeneration;
    final session = globalState.startTime;
    _runSession = session;
    final selectedNode = currentDiagnosticNodeName();
    _runTarget = selectedNode == null ? null : (node: selectedNode);
    NetworkDiagnosticSnapshotStore.clear();

    setState(() {
      _running = true;
      _vpnStatus = null;
      _dnsResults = [];
      _directResults = [];
      _deviceHttpResults = [];
      _proxyResults = [];
      _localProxyResults = [];
      _ipResults = [];
      _nodeLayerResults = [];
      _reportSnapshot = null;
      _networkType = null;
      _nodeName = null;
      _conclusion = null;
    });

    try {
      await _runDiagnostics(generation, domain, l10n, session);
    } catch (_) {
      if (_isRunValid(generation)) {
        FCboardNotification.showError(l10n.fcboardOperationFailed);
      }
    } finally {
      if (mounted && generation == _runGeneration) {
        _invalidateIfConnectionChanged(l10n);
        if (generation == _runGeneration) setState(() => _running = false);
      }
    }
  }

  Future<void> _runDiagnostics(
    int generation,
    String domain,
    AppLocalizations l10n,
    DateTime? session,
  ) async {
    final nodeName = _runTarget?.node ?? await _resolveCurrentNodeName();
    if (!_isRunValid(generation)) return;
    _runTarget = (node: nodeName);
    final networkType = await _resolveNetworkType(l10n);
    if (!_isRunValid(generation)) return;
    setState(() => _networkType = networkType);

    final connected = ref.read(runTimeProvider) != null;
    final startTime = globalState.startTime;
    var elapsedText = '';
    if (startTime != null) {
      final elapsed = DateTime.now().difference(startTime);
      elapsedText =
          '${l10n.fcboardNetworkDiagnosticsRunningTime} ${elapsed.inMinutes}m${elapsed.inSeconds % 60}s';
    }
    if (!mounted) return;
    setState(() {
      _vpnStatus = connected
          ? '${l10n.fcboardNetworkDiagnosticsConnected} $elapsedText'.trim()
          : l10n.fcboardNetworkDiagnosticsDisconnected;
    });

    final dnsMode = ref.read(patchClashConfigProvider).dns.enhancedMode;
    final dnsResults = await _checkDns(domain, l10n, dnsMode);
    if (!_isRunValid(generation)) return;
    setState(() => _dnsResults = dnsResults);

    final coreReady = globalState.coreStatusReadyNotifier.value;
    // An explicit HTTP DIRECT setting bypasses HTTP proxy configuration, not
    // the operating system's VPN/TUN routing. Keep that limitation visible.
    final directMayUseTun = ref.read(realTunEnableProvider) ||
        ref.read(patchClashConfigProvider).tun.enable ||
        Platform.isAndroid ||
        Platform.isIOS;
    final (
      deviceHttpResults,
      directResults,
      testedProxyResults,
      ipResults,
      rawNodeDiagnostic,
      testedNodeResult,
      localProxyResults,
    ) = await (
      Future.wait(
        _deviceHttpTargets.map((url) => _checkNativeRoute(
              url,
              _routeTargetLabel(url, l10n),
              l10n,
            )),
      ),
      Future.wait(
        _deviceHttpsTargets.map((target) => _checkNativeRoute(
              target.url,
              _routeTargetLabel(target.url, l10n),
              l10n,
              expectedStatus: target.status,
            )),
      ),
      nodeName == null || !coreReady
          ? Future.value(<_StepResult>[])
          : Future.wait(
              _proxyTargets.map((url) => _checkRoute(url, nodeName, l10n)),
            ),
      _checkIpConnectivity(l10n),
      _diagnoseNode(nodeName, coreReady: coreReady),
      nodeName == null || !coreReady
          ? Future.value(_StepResult.skipped(
              l10n.fcboardCurrentNode,
              l10n.fcboardNetworkDiagnosticsSkippedPrerequisite,
            ))
          : _checkCurrentNode(nodeName, l10n),
      _checkLocalProxy(l10n),
    ).wait;
    if (!_isRunValid(generation)) return;
    final nodeDiagnostic = connected
        ? normalizeNodeDiagnosticResult(rawNodeDiagnostic)
        : <String, dynamic>{
            'diagnostic-status': 'skipped_not_connected',
            'dns-status': 'skipped',
            'tcp-status': 'skipped',
            'proxy-status': 'skipped',
          };
    final missingPrerequisite =
        nodeDiagnosticHasMissingPrerequisite(nodeDiagnostic);
    final currentNodeResult = missingPrerequisite
        ? _StepResult.skipped(l10n.fcboardCurrentNode,
            l10n.fcboardNetworkDiagnosticsSkippedPrerequisite)
        : testedNodeResult;
    final proxyResults = missingPrerequisite
        ? _proxyTargets
            .map((url) => _StepResult.skipped(_routeTargetLabel(url, l10n),
                l10n.fcboardNetworkDiagnosticsSkippedPrerequisite))
            .toList()
        : testedProxyResults;
    final nodeLayerResults = _buildNodeLayerResults(
      nodeDiagnostic,
      l10n,
      currentNodeResult,
    );
    final conclusion = _buildConclusion(
      dnsResults,
      [...deviceHttpResults, ...directResults],
      proxyResults,
      ipResults,
      connected,
      nodeDiagnostic,
      directMayUseTun: directMayUseTun,
      localProxyOk: localProxyResults.isEmpty
          ? null
          : localProxyResults.every((item) => item.ok),
      networkDisconnected:
          networkType == l10n.fcboardNetworkDiagnosticsNetworkNone,
    );
    final conclusionMessage = _conclusionMessage(conclusion, l10n);
    final generatedAt = DateTime.now();
    final vpnStatus = _vpnStatus ?? '-';
    NetworkDiagnosticSnapshot buildSnapshot(
            [NetworkDiagnosticDownload? download]) =>
        NetworkDiagnosticSnapshot(
          generatedAt: generatedAt,
          networkType: networkType,
          vpnConnected: connected,
          vpnStatus: vpnStatus,
          nodeAvailable: nodeName != null,
          conclusion: conclusionMessage,
          conclusionSeverity: conclusion.severity,
          conclusionReason: conclusion.reason,
          dnsResults: _toSnapshotItems(dnsResults),
          ipResults: _toSnapshotItems(ipResults),
          nodeLayerResults: _toSnapshotItems(nodeLayerResults),
          directResults: _toSnapshotItems(directResults),
          deviceHttpResults: _toSnapshotItems(deviceHttpResults),
          proxyResults: _toSnapshotItems(proxyResults),
          nodeResult: sanitizeNetworkDiagnosticNodeResult(nodeDiagnostic),
          localProxyResults: _toSnapshotItems(localProxyResults),
          download: download,
        );
    final snapshot = buildSnapshot();
    setState(() {
      _nodeName = nodeName;
      _directResults = directResults;
      _deviceHttpResults = deviceHttpResults;
      _proxyResults = proxyResults;
      _localProxyResults = localProxyResults;
      _ipResults = ipResults;
      _nodeLayerResults = nodeLayerResults;
      _reportSnapshot = snapshot;
      _conclusion = conclusion;
    });
    final completedSnapshot = system.isTV
        ? snapshot
        : buildSnapshot(await _runDownload(nodeName, coreReady, session));
    if (!_isRunValid(generation)) return;
    NetworkDiagnosticSnapshotStore.save(completedSnapshot,
        session: session, node: nodeName);
    setState(() => _reportSnapshot = completedSnapshot);
  }

  Future<NetworkDiagnosticDownload> _runDownload(
    String? nodeName,
    bool coreReady,
    DateTime? session,
  ) async {
    if (session != globalState.startTime ||
        (_diagnosticsTabs?.index ?? 0) != 0 ||
        (nodeName != null && nodeName != currentDiagnosticNodeName())) {
      return const NetworkDiagnosticDownload(
          NetworkDiagnosticDownloadStatus.cancelled);
    }
    if (nodeName == null || !coreReady) {
      return const NetworkDiagnosticDownload(
          NetworkDiagnosticDownloadStatus.noNode);
    }
    final runId = 'download-${DateTime.now().microsecondsSinceEpoch}';
    setState(() {
      _downloadRunId = runId;
      _downloadStopping = false;
    });
    var result =
        const NetworkDiagnosticDownload(NetworkDiagnosticDownloadStatus.failed);
    try {
      final response = await clashCore.streamingProbe(
        '',
        nodeName,
        runId: runId,
        downloadSpeed: true,
        followRedirects: false,
        timeout: const Duration(seconds: 10),
      );
      if (response['download'] == null) _stopDownloadRequest(runId);
      result = NetworkDiagnosticDownload.fromProbe(response['download']);
    } catch (_) {
      _stopDownloadRequest(runId);
    }
    if (_downloadRunId != runId ||
        _downloadStopping ||
        session != globalState.startTime ||
        (mounted && nodeName != currentDiagnosticNodeName())) {
      result = NetworkDiagnosticDownload(
        NetworkDiagnosticDownloadStatus.cancelled,
        bytes: result.bytes,
        sampleUs: result.sampleUs,
      );
    }
    if (mounted && _downloadRunId == runId) {
      setState(() => _downloadRunId = null);
    }
    return result;
  }

  void _stopDownload() {
    final runId = _downloadRunId;
    if (runId == null || _downloadStopping) return;
    _downloadStopping = true;
    _stopDownloadRequest(runId);
  }

  void _stopDownloadRequest(String runId) {
    unawaited(clashCore.cancelStreamingProbes(runId).catchError((Object _) {}));
  }

  void _stopDownloadOnTabChange() {
    if ((_diagnosticsTabs?.index ?? 0) != 0) _stopDownload();
  }

  Future<Map<String, dynamic>> _diagnoseNode(
    String? nodeName, {
    required bool coreReady,
  }) async {
    if (!coreReady) return {'diagnostic-status': 'core_unavailable'};
    if (nodeName == null) {
      return {
        'diagnostic-status': 'complete',
        'failure-stage': 'configuration',
        'error': 'no selected proxy is available',
      };
    }
    try {
      return await clashCore
          .diagnoseProxy(_proxyTargets.first, nodeName)
          .timeout(const Duration(seconds: 17));
    } catch (_) {
      return {'diagnostic-status': 'unavailable'};
    }
  }

  bool _isRunValid(int generation) {
    return mounted &&
        generation == _runGeneration &&
        ref.read(runTimeProvider) != null &&
        _matchesRunConnection;
  }

  bool get _matchesRunConnection =>
      globalState.startTime == _runSession &&
      (_runTarget == null || currentDiagnosticNodeName() == _runTarget?.node);

  void _invalidateIfConnectionChanged(AppLocalizations l10n) {
    if ((!_running && _reportSnapshot == null) ||
        (ref.read(runTimeProvider) != null && _matchesRunConnection)) {
      return;
    }
    _invalidateRun(l10n, disconnected: ref.read(runTimeProvider) == null);
  }

  void _invalidateRun(AppLocalizations l10n, {required bool disconnected}) {
    _runGeneration++;
    _stopDownload();
    NetworkDiagnosticSnapshotStore.clear();
    if (!mounted) return;
    setState(() {
      _running = false;
      _downloadRunId = null;
      _vpnStatus =
          disconnected ? l10n.fcboardNetworkDiagnosticsDisconnected : null;
      _dnsResults = [];
      _directResults = [];
      _deviceHttpResults = [];
      _proxyResults = [];
      _localProxyResults = [];
      _ipResults = [];
      _nodeLayerResults = [];
      _reportSnapshot = null;
      _networkType = null;
      _nodeName = null;
      _conclusion = null;
    });
    if (disconnected) {
      FCboardNotification.showInfo(
        l10n.fcboardNetworkDiagnosticsDisconnectedInvalidated,
      );
    }
  }

  List<NetworkDiagnosticItem> _toSnapshotItems(List<_StepResult> results) {
    return results
        .map(
          (result) => NetworkDiagnosticItem(
            label: result.label,
            detail: _maskDetail(result.detail),
            elapsedMs: result.elapsedMs,
            status: result.skipped
                ? NetworkDiagnosticItemStatus.skipped
                : result.ok
                    ? NetworkDiagnosticItemStatus.success
                    : NetworkDiagnosticItemStatus.failure,
          ),
        )
        .toList(growable: false);
  }

  Future<String> _resolveNetworkType(AppLocalizations l10n) async {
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
            return l10n.fcboardNetworkDiagnosticsNetworkOther;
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

  List<_StepResult> _buildNodeLayerResults(
    Map<String, dynamic> data,
    AppLocalizations l10n,
    _StepResult currentNodeResult,
  ) {
    final results = <_StepResult>[currentNodeResult];
    if (data.isEmpty) return results;
    if (data['diagnostic-status'] == 'skipped_not_connected') {
      return [
        ...results,
        _StepResult.skipped(
          l10n.fcboardNetworkDiagnosticsNodeLayers,
          l10n.fcboardNetworkDiagnosticsVpnRequired,
        ),
      ];
    }
    if (data['diagnostic-status'] == 'unavailable' ||
        data['diagnostic-status'] == 'core_unavailable') {
      return [
        ...results,
        _StepResult.skipped(
          l10n.fcboardNetworkDiagnosticsNodeLayers,
          l10n.fcboardNetworkDiagnosticsCoreUnavailable,
        ),
      ];
    }
    final host = data['host']?.toString() ?? '';
    final port = data['port']?.toString() ?? '';
    final type = data['proxy-type']?.toString() ?? '-';
    final network = data['network']?.toString().toUpperCase() ?? '-';
    if (host.isNotEmpty && port.isNotEmpty) {
      results.add(_StepResult(
        label: l10n.fcboardNetworkDiagnosticsNodeEndpoint,
        ok: true,
        detail: '$type · $network · ${_maskHost(host)}:${_maskPort(port)}',
      ));
    }

    final dnsStatus = data['dns-status']?.toString();
    final resolvedIps = (data['resolved-ips'] as List<dynamic>? ?? const [])
        .map((value) => _maskIp(value.toString()))
        .where((value) => value.isNotEmpty)
        .join(', ');
    final dnsSkipped = dnsStatus == 'skipped' || dnsStatus == 'unavailable';
    results.add(_StepResult(
      label: l10n.fcboardNetworkDiagnosticsNodeDns,
      ok: dnsStatus == 'success',
      skipped: dnsSkipped,
      detail: dnsSkipped
          ? l10n.fcboardNetworkDiagnosticsSkippedPrerequisite
          : dnsStatus == 'success'
              ? resolvedIps.isEmpty
                  ? l10n.fcboardNetworkDiagnosticsNodeDnsSuccess
                  : '${l10n.fcboardNetworkDiagnosticsNodeDnsSuccess} · $resolvedIps'
              : l10n.fcboardNetworkDiagnosticsNodeDnsFailed,
      elapsedMs: _asInt(data['dns-elapsed-ms']),
    ));

    final failureStage = data['failure-stage']?.toString();
    final tcpStatus = data['tcp-status']?.toString();
    if (tcpStatus == 'skipped') {
      results.add(_StepResult.skipped(
        l10n.fcboardNetworkDiagnosticsNodeTcp,
        network == 'UDP'
            ? l10n.fcboardNetworkDiagnosticsTcpSkippedUdp
            : failureStage == 'dns'
                ? l10n.fcboardNetworkDiagnosticsNodeDnsFailed
                : l10n.fcboardNetworkDiagnosticsSkippedPrerequisite,
      ));
    } else {
      results.add(_StepResult(
        label: l10n.fcboardNetworkDiagnosticsNodeTcp,
        ok: tcpStatus == 'success',
        detail: _tcpStatusText(tcpStatus, l10n),
        elapsedMs: _asInt(data['tcp-elapsed-ms']),
      ));
    }

    final proxyStatus = data['proxy-status']?.toString();
    final proxySkipped =
        proxyStatus == 'skipped' || proxyStatus == 'unavailable';
    results.add(_StepResult(
      label: failureStage == 'tls'
          ? l10n.fcboardNetworkDiagnosticsNodeTls
          : l10n.fcboardNetworkDiagnosticsNodeHandshake,
      ok: proxyStatus == 'success',
      skipped: proxySkipped,
      detail: proxySkipped
          ? l10n.fcboardNetworkDiagnosticsSkippedPrerequisite
          : proxyStatus == 'success'
              ? l10n.fcboardNetworkDiagnosticsNodeHttpSuccess
              : _proxyFailureText(failureStage, l10n),
      elapsedMs: _asInt(data['http-elapsed-ms']),
    ));
    return results;
  }

  String _tcpStatusText(String? status, AppLocalizations l10n) {
    switch (status) {
      case 'success':
        return l10n.fcboardNetworkDiagnosticsTcpSuccess;
      case 'timeout':
        return l10n.fcboardNetworkDiagnosticsTcpTimeout;
      case 'refused':
        return l10n.fcboardNetworkDiagnosticsTcpRefused;
      case 'unreachable':
        return l10n.fcboardNetworkDiagnosticsTcpUnreachable;
      default:
        return l10n.fcboardNetworkDiagnosticsUnreachable;
    }
  }

  String _proxyFailureText(String? stage, AppLocalizations l10n) {
    switch (stage) {
      case 'dns':
        return l10n.fcboardNetworkDiagnosticsNodeDnsFailed;
      case 'tls':
        return l10n.fcboardNetworkDiagnosticsTlsFailed;
      case 'udp':
        return l10n.fcboardNetworkDiagnosticsUdpFailed;
      case 'tcp':
        return l10n.fcboardNetworkDiagnosticsTcpTimeout;
      case 'http':
        return l10n.fcboardNetworkDiagnosticsHttpFailed;
      case 'configuration':
        return l10n.fcboardNetworkDiagnosticsEndpointUnavailable;
      default:
        return l10n.fcboardNetworkDiagnosticsProtocolFailed;
    }
  }

  int _asInt(dynamic value) => value is num ? value.toInt() : 0;

  String _maskHost(String host) {
    if (InternetAddress.tryParse(host) != null) return _maskIp(host);
    final parts = host.split('.');
    if (parts.isEmpty) return '[masked-host]';
    return parts.map(_maskDomainPart).join('.');
  }

  String _maskDomainPart(String value) {
    if (value.isEmpty) return '*';
    if (value.length == 1) return '*';
    if (value.length == 2) return '${value[0]}*';
    return '${value[0]}${'*' * (value.length - 2)}${value[value.length - 1]}';
  }

  String _maskPort(String value) {
    return SensitiveMasker.maskPort(value);
  }

  String _maskIp(String value) {
    final address = InternetAddress.tryParse(value);
    if (address == null) return '';
    if (address.type == InternetAddressType.IPv4) {
      final parts = address.address.split('.');
      return '${parts.first}.***.***.${parts.last}';
    }
    final parts = address.address.split(':');
    return '${parts.first}:***:***:${parts.last}';
  }

  Future<List<_StepResult>> _checkDns(
    String domain,
    AppLocalizations l10n,
    DnsMode dnsMode,
  ) async {
    final stopwatch = Stopwatch()..start();
    try {
      final addresses = await InternetAddress.lookup(domain)
          .timeout(const Duration(seconds: 5));
      stopwatch.stop();
      if (addresses.isEmpty) {
        return [
          _StepResult.fail(
            'DNS',
            l10n.fcboardNetworkDiagnosticsEmptyResult,
            elapsedMs: stopwatch.elapsedMilliseconds,
          ),
        ];
      }
      return addresses.map((address) {
        final classification = _classifyAddress(address, dnsMode);
        return _StepResult(
          label: address.type == InternetAddressType.IPv4 ? 'A' : 'AAAA',
          ok: classification != _AddressClassification.suspicious,
          detail: classification == _AddressClassification.suspicious
              ? '${address.address} — ${l10n.fcboardNetworkDiagnosticsSuspiciousAddress}'
              : classification == _AddressClassification.expectedFakeIp
                  ? '${address.address} — ${l10n.fcboardNetworkDiagnosticsExpectedFakeIp}'
                  : address.address,
          elapsedMs: stopwatch.elapsedMilliseconds,
        );
      }).toList();
    } on TimeoutException {
      stopwatch.stop();
      return [
        _StepResult.fail(
          'DNS',
          l10n.fcboardNetworkDiagnosticsTimeout,
          elapsedMs: stopwatch.elapsedMilliseconds,
        ),
      ];
    } on SocketException catch (error) {
      stopwatch.stop();
      return [
        _StepResult.fail(
          'DNS',
          error.osError?.message ?? error.message,
          elapsedMs: stopwatch.elapsedMilliseconds,
        ),
      ];
    } catch (error) {
      stopwatch.stop();
      return [
        _StepResult.fail(
          'DNS',
          error.toString(),
          elapsedMs: stopwatch.elapsedMilliseconds,
        ),
      ];
    }
  }

  _AddressClassification _classifyAddress(
    InternetAddress address,
    DnsMode dnsMode,
  ) {
    final raw = address.rawAddress;
    if (address.type == InternetAddressType.IPv4) {
      if (raw.length != 4) return _AddressClassification.suspicious;
      final a = raw[0];
      final b = raw[1];
      if (a == 198 && (b == 18 || b == 19) && dnsMode == DnsMode.fakeIp) {
        return _AddressClassification.expectedFakeIp;
      }
      final suspicious = a == 0 ||
          a == 10 ||
          a == 127 ||
          (a == 169 && b == 254) ||
          (a == 172 && b >= 16 && b <= 31) ||
          (a == 192 && b == 168) ||
          (a == 100 && b >= 64 && b <= 127) ||
          (a == 198 && (b == 18 || b == 19)) ||
          a >= 224;
      return suspicious
          ? _AddressClassification.suspicious
          : _AddressClassification.public;
    }
    if (raw.length != 16) return _AddressClassification.suspicious;
    final suspicious = raw.every((byte) => byte == 0) ||
        (raw[0] == 0xfe && (raw[1] & 0xc0) == 0x80) ||
        (raw[0] & 0xfe) == 0xfc;
    return suspicious
        ? _AddressClassification.suspicious
        : _AddressClassification.public;
  }

  Future<String?> _resolveCurrentNodeName() async {
    for (var attempt = 0; attempt < 6; attempt++) {
      final name = currentDiagnosticNodeName();
      if (name != null) return name;
      if (attempt < 5) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
    }
    return null;
  }

  Future<_StepResult> _checkCurrentNode(
    String nodeName,
    AppLocalizations l10n,
  ) async {
    try {
      final controller = globalState.appController;
      final proxyState = controller.getProxyCardState(nodeName);
      final resolvedName =
          proxyState.proxyName.isEmpty ? nodeName : proxyState.proxyName;
      final testUrl = controller.getRealTestUrl(proxyState.testUrl);
      final delay = await clashCore
          .getDelay(testUrl, resolvedName)
          .timeout(const Duration(seconds: 8));
      final value = delay.value;
      if (value == null || value <= 0) {
        final failureLabel =
            delay.effectiveFailureKind == DelayFailureKind.timeout
                ? l10n.fcboardTimeout
                : l10n.fcboardLatencyTestFailed;
        return _StepResult.fail(
          l10n.fcboardCurrentNode,
          '$resolvedName · $failureLabel',
        );
      }
      return _StepResult(
        label: l10n.fcboardCurrentNode,
        ok: true,
        detail: resolvedName,
        elapsedMs: value,
      );
    } on TimeoutException {
      return _StepResult.fail(
        l10n.fcboardCurrentNode,
        '$nodeName · ${l10n.fcboardTimeout}',
      );
    } catch (_) {
      return _StepResult.fail(
        l10n.fcboardCurrentNode,
        '$nodeName · ${l10n.fcboardNetworkDiagnosticsUnreachable}',
      );
    }
  }

  Future<_StepResult> _checkRoute(
    String url,
    String proxyName,
    AppLocalizations l10n,
  ) async {
    final stopwatch = Stopwatch()..start();
    final label = _routeTargetLabel(url, l10n);
    try {
      final delay = await clashCore
          .getDelay(url, proxyName)
          .timeout(const Duration(seconds: 8));
      stopwatch.stop();
      final value = delay.value;
      return _StepResult(
        label: label,
        ok: value != null && value > 0,
        detail: proxyName == 'DIRECT'
            ? 'DIRECT'
            : l10n.fcboardNetworkDiagnosticsViaNode,
        elapsedMs: value ?? 0,
      );
    } on TimeoutException {
      stopwatch.stop();
      return _StepResult.fail(label, l10n.fcboardNetworkDiagnosticsTimeout,
          elapsedMs: stopwatch.elapsedMilliseconds);
    } catch (error) {
      stopwatch.stop();
      return _StepResult.fail(label, error.toString(),
          elapsedMs: stopwatch.elapsedMilliseconds);
    }
  }

  Future<List<_StepResult>> _checkLocalProxy(AppLocalizations l10n) async {
    if (!(Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
      return [];
    }
    final port = ref.read(proxyStateProvider).port;
    final mode = ref.read(patchClashConfigProvider).mode;
    var route = mode.name;
    try {
      final live = await clashCore
          .getProxiesGroups()
          .timeout(const Duration(seconds: 3));
      if (mode == Mode.global) {
        var name = 'GLOBAL';
        final chain = <String>[];
        while (!chain.contains(name) && chain.length < 10) {
          chain.add(name);
          final group = live.getGroup(name);
          if (group == null || group.realNow.isEmpty) break;
          name = group.realNow;
        }
        route = chain.join(' → ');
      }
    } catch (_) {
      // Keep route state unknown, never replace it with a displayed node.
      route = '${mode.name} · ?';
    }
    final result = await probeLocalProxy(
      port: port,
      target: Uri.parse('https://www.google.com/generate_204'),
    );
    return [
      _StepResult(
        label: 'Google · 127.0.0.1:$port',
        ok: result.ok,
        detail:
            '$route · ${result.ok ? l10n.fcboardNetworkDiagnosticsReachable : l10n.fcboardNetworkDiagnosticsUnreachable}',
        elapsedMs: result.elapsedMs,
      ),
    ];
  }

  String _routeTargetLabel(String url, AppLocalizations l10n) {
    return switch (Uri.parse(url).host) {
      'connect.rom.miui.com' => l10n.fcboardNetworkDiagnosticsTargetXiaomi204,
      'wifi.vivo.com.cn' => l10n.fcboardNetworkDiagnosticsTargetVivo204,
      'connectivitycheck.platform.hicloud.com' =>
        l10n.fcboardNetworkDiagnosticsTargetHuawei204,
      'www.baidu.com' => l10n.fcboardNetworkDiagnosticsTargetBaidu,
      'www.gstatic.com' => 'gstatic',
      'www.google.com' => 'Google',
      'www.youtube.com' => 'YouTube',
      final host => host,
    };
  }

  Future<List<_StepResult>> _checkIpConnectivity(AppLocalizations l10n) async {
    return Future.wait([
      _checkNativeRoute('https://ipv4.icanhazip.com', 'IPv4', l10n,
          expectedStatus: HttpStatus.ok),
      _checkNativeRoute(
        'https://ipv6.icanhazip.com',
        'IPv6',
        l10n,
        expectedStatus: HttpStatus.ok,
      ),
    ]);
  }

  Future<_StepResult> _checkNativeRoute(
    String url,
    String label,
    AppLocalizations l10n, {
    int expectedStatus = HttpStatus.noContent,
  }) async {
    final result = await probeNativeNetwork(
      target: Uri.parse(url),
      expectedStatus: expectedStatus,
    );
    final failure = result.timedOut
        ? l10n.fcboardTimeout
        : l10n.fcboardNetworkDiagnosticsUnreachable;
    final stage = result.failureStage;
    final detail = switch (result.statusCode) {
      final int code => 'HTTP $code',
      null when stage != null => '${stage.name.toUpperCase()} · $failure',
      _ => failure,
    };
    return _StepResult(
      label: label,
      ok: result.ok,
      detail: detail,
      elapsedMs: result.elapsedMs,
    );
  }

  NetworkDiagnosticDecision _buildConclusion(
    List<_StepResult> dns,
    List<_StepResult> direct,
    List<_StepResult> proxy,
    List<_StepResult> ip,
    bool connected,
    Map<String, dynamic> nodeDiagnostic, {
    required bool networkDisconnected,
    bool? localProxyOk,
    bool directMayUseTun = false,
  }) {
    final dnsOk = dns.isNotEmpty && dns.every((item) => item.ok);
    final directOk = direct.any((item) => item.ok);
    final directAllOk = direct.isNotEmpty && direct.every((item) => item.ok);
    final proxyOk = proxy.any((item) => !item.skipped && item.ok);
    final ipOk = ip.any((item) => item.ok);
    final failureStage = nodeDiagnostic['failure-stage']?.toString();
    final tcpStatus = nodeDiagnostic['tcp-status']?.toString();
    final diagnosticUnavailable =
        nodeDiagnostic['diagnostic-status'] == 'unavailable' ||
            nodeDiagnostic['diagnostic-status'] == 'core_unavailable';
    return evaluateNetworkDiagnostic(
      networkDisconnected: networkDisconnected,
      connected: connected,
      dnsOk: dnsOk,
      directOk: directOk,
      directAllOk: directAllOk,
      proxyOk: proxyOk,
      proxyEmpty: proxy.every((item) => item.skipped),
      ipOk: ipOk,
      diagnosticUnavailable: diagnosticUnavailable,
      failureStage: failureStage,
      tcpStatus: tcpStatus,
      localProxyOk: localProxyOk,
      directMayUseTun: directMayUseTun,
    );
  }

  String _conclusionMessage(
    NetworkDiagnosticDecision conclusion,
    AppLocalizations l10n,
  ) {
    return switch (conclusion.reason) {
      NetworkDiagnosticReason.configuration =>
        l10n.fcboardNetworkDiagnosticsConclusionConfiguration,
      NetworkDiagnosticReason.coreUnavailable =>
        l10n.fcboardNetworkDiagnosticsConclusionCoreUnavailable,
      NetworkDiagnosticReason.routeUncertain =>
        l10n.fcboardNetworkDiagnosticsConclusionRouteUncertain,
      NetworkDiagnosticReason.localProxy =>
        l10n.fcboardNetworkDiagnosticsLocalProxyFailed,
      NetworkDiagnosticReason.noNetwork =>
        l10n.fcboardNetworkDiagnosticsConclusionNoNetwork,
      NetworkDiagnosticReason.disconnectedHealthy =>
        l10n.fcboardNetworkDiagnosticsConclusionDisconnectedHealthy,
      NetworkDiagnosticReason.disconnectedDns =>
        l10n.fcboardNetworkDiagnosticsConclusionDisconnectedDns,
      NetworkDiagnosticReason.disconnectedNetwork =>
        l10n.fcboardNetworkDiagnosticsConclusionDisconnectedNetwork,
      NetworkDiagnosticReason.dns =>
        l10n.fcboardNetworkDiagnosticsConclusionDns,
      NetworkDiagnosticReason.network =>
        l10n.fcboardNetworkDiagnosticsConclusionNetwork,
      NetworkDiagnosticReason.nodeDns =>
        l10n.fcboardNetworkDiagnosticsConclusionNodeDns,
      NetworkDiagnosticReason.tcp =>
        l10n.fcboardNetworkDiagnosticsConclusionTcp,
      NetworkDiagnosticReason.tcpRefused =>
        l10n.fcboardNetworkDiagnosticsConclusionTcpRefused,
      NetworkDiagnosticReason.tls =>
        l10n.fcboardNetworkDiagnosticsConclusionTls,
      NetworkDiagnosticReason.protocol =>
        l10n.fcboardNetworkDiagnosticsConclusionProtocol,
      NetworkDiagnosticReason.udp =>
        l10n.fcboardNetworkDiagnosticsConclusionUdp,
      NetworkDiagnosticReason.nodeUnknown =>
        l10n.fcboardNetworkDiagnosticsConclusionNodeUnknown,
      NetworkDiagnosticReason.proxy =>
        l10n.fcboardNetworkDiagnosticsConclusionProxy,
      NetworkDiagnosticReason.proxyWorking =>
        l10n.fcboardNetworkDiagnosticsConclusionProxyWorking,
      NetworkDiagnosticReason.healthy =>
        l10n.fcboardNetworkDiagnosticsConclusionHealthy,
    };
  }

  Future<void> _copyReport() async {
    if (_copyingReport) return;
    final l10n = AppLocalizations.of(context);
    final snapshot = _reportSnapshot;
    final generation = _runGeneration;
    if (snapshot == null || !_isRunValid(generation)) return;
    setState(() => _copyingReport = true);
    try {
      final networkReport =
          DiagnosticBundleService.buildNetworkReport(snapshot, l10n);
      final serviceReport = await DiagnosticBundleService.buildReport(
        context,
        ref,
        l10n,
        includeNetworkDiagnostics: false,
        includeMetadata: false,
        refreshServices: false,
      ).timeout(const Duration(seconds: 10));
      if (!_isRunValid(generation)) return;
      final latencyReport =
          DiagnosticBundleService.buildCurrentNodeLatencyReport(ref);
      final report = '$networkReport\n$serviceReport\n$latencyReport';
      await Clipboard.setData(ClipboardData(text: report))
          .timeout(const Duration(seconds: 3));
      if (!mounted) return;
      FCboardNotification.showSuccess(l10n.fcboardNetworkDiagnosticsCopied);
    } catch (_) {
      if (mounted) FCboardNotification.showError(l10n.fcboardOperationFailed);
    } finally {
      if (mounted) setState(() => _copyingReport = false);
    }
  }

  String _maskDetail(String value) {
    return SensitiveMasker.maskText(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final connected = ref.watch(runTimeProvider) != null;
    final download = _reportSnapshot?.download;
    void invalidate() => _invalidateIfConnectionChanged(l10n);
    ref.listen(selectedMapProvider, (_, __) => invalidate());
    ref.listen(currentGroupsStateProvider, (_, __) => invalidate());
    ref.listen(
        currentProfileProvider.select((profile) => profile?.currentGroupName),
        (_, __) => invalidate());
    ref.listen(patchClashConfigProvider.select((config) => config.mode),
        (_, __) => invalidate());
    ref.listen(runTimeProvider, (_, __) => invalidate());
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      children: [
        _DiagnosticPanel(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _domainController,
                  enabled: connected && !_running,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _start(),
                  decoration: InputDecoration(
                    labelText: l10n.fcboardNetworkDiagnosticsTestDomain,
                    hintText: _defaultDomain,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: !connected || _running ? null : _start,
                      style: XbUiButton.filledPrimary(
                        context,
                        busy: _running,
                      ),
                      icon: _running
                          ? SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            )
                          : const Icon(Icons.play_arrow),
                      label: Text(
                        _running
                            ? l10n.fcboardNetworkDiagnosticsRunning
                            : l10n.fcboardNetworkDiagnosticsStart,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed:
                          _running || _copyingReport || _reportSnapshot == null
                              ? null
                              : _copyReport,
                      icon: _copyingReport
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.copy_outlined),
                      label: Text(l10n.fcboardNetworkDiagnosticsCopyReport),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (!connected) ...[
          const SizedBox(height: 12),
          _ConnectionRequiredCard(
            message: l10n.fcboardNetworkDiagnosticsConnectFirst,
          ),
        ],
        if (widget.showVpnStatus) ...[
          _SectionHeader(l10n.fcboardNetworkDiagnosticsVpnStatus),
          _DiagnosticStatusRow(
            icon: connected ? Icons.shield : Icons.shield_outlined,
            title: l10n.fcboardNetworkDiagnosticsVpnStatus,
            detail: _vpnStatus ??
                (connected
                    ? l10n.fcboardNetworkDiagnosticsConnected
                    : l10n.fcboardNetworkDiagnosticsDisconnected),
            healthy: connected,
          ),
        ],
        if (_conclusion != null) ...[
          _SectionHeader(l10n.fcboardNetworkDiagnosticsConclusion),
          _DiagnosticStatusRow(
            icon: Icons.analytics_outlined,
            title: l10n.fcboardNetworkDiagnosticsConclusion,
            detail: _conclusionMessage(_conclusion!, l10n),
            healthy: switch (_conclusion!.severity) {
              NetworkDiagnosticSeverity.healthy => true,
              NetworkDiagnosticSeverity.warning => null,
              NetworkDiagnosticSeverity.error => false,
            },
          ),
        ],
        if (_downloadRunId != null || download != null) ...[
          const SizedBox(height: 12),
          _DiagnosticStatusRow(
            icon: Icons.speed_outlined,
            title: l10n.fcboardNetworkDiagnosticsDownloadSpeed,
            detail: l10n.fcboardNetworkDiagnosticsDownloadRunning,
            detailParts: download?.describe(l10n),
            healthy: switch (download?.status) {
              NetworkDiagnosticDownloadStatus.complete => true,
              NetworkDiagnosticDownloadStatus.failed => false,
              _ => null,
            },
          ),
          if (_downloadRunId != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed:
                    _downloadStopping ? null : () => setState(_stopDownload),
                child: Text(l10n.fcboardNetworkDiagnosticsDownloadCancel),
              ),
            ),
        ],
        if (_networkType != null) ...[
          _SectionHeader(l10n.fcboardNetworkDiagnosticsNetworkType),
          _DiagnosticStatusRow(
            icon: Icons.lan_outlined,
            title: l10n.fcboardNetworkDiagnosticsNetworkType,
            detail: _networkType!,
            healthy: _networkType != l10n.fcboardNetworkDiagnosticsNetworkNone,
          ),
        ],
        if (_dnsResults.isNotEmpty) ...[
          _SectionHeader(l10n.fcboardNetworkDiagnosticsDns),
          _ResultList(results: _dnsResults),
        ],
        if (_ipResults.isNotEmpty) ...[
          _SectionHeader(
            l10n.fcboardNetworkDiagnosticsIpConnectivity,
            note: l10n.fcboardNetworkDiagnosticsNativeRouteNote,
          ),
          _ResultList(results: _ipResults),
        ],
        if (_nodeLayerResults.isNotEmpty) ...[
          _SectionHeader(l10n.fcboardNetworkDiagnosticsNodeLayers),
          _ResultList(results: _nodeLayerResults),
        ],
        if (_deviceHttpResults.isNotEmpty) ...[
          _SectionHeader(
            l10n.fcboardNetworkDiagnosticsDeviceHttp,
            note: l10n.fcboardNetworkDiagnosticsNativeRouteNote,
          ),
          _ResultList(results: _deviceHttpResults),
        ],
        if (_directResults.isNotEmpty) ...[
          _SectionHeader(
            l10n.fcboardNetworkDiagnosticsDirectHttps,
            note: l10n.fcboardNetworkDiagnosticsNativeRouteNote,
          ),
          _ResultList(results: _directResults),
        ],
        if (_localProxyResults.isNotEmpty) ...[
          _SectionHeader(l10n.fcboardNetworkDiagnosticsLocalProxy),
          _ResultList(results: _localProxyResults),
        ],
        if (_proxyResults.isNotEmpty) ...[
          _SectionHeader(l10n.fcboardNetworkDiagnosticsProxyHttps),
          if (_nodeName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${l10n.fcboardNetworkDiagnosticsNode}: $_nodeName',
                style: theme.textTheme.bodySmall,
              ),
            ),
          _ResultList(results: _proxyResults),
        ],
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              [
                l10n.fcboardNetworkDiagnosticsDescription,
                if (!system.isTV)
                  l10n.fcboardNetworkDiagnosticsDownloadTrafficNote,
              ].join('\n'),
              style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text, {this.note});

  final String text;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: XbFontWeight.bold,
            ),
          ),
          if (note case final text?) ...[
            const SizedBox(height: 4),
            Text(text, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _ResultList extends StatelessWidget {
  const _ResultList({required this.results});

  final List<_StepResult> results;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final result in results)
          _DiagnosticStatusRow(
            icon: result.skipped
                ? Icons.remove_circle_outline
                : result.ok
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
            title: result.label,
            detail: result.detail,
            trailing: result.elapsedMs > 0 ? '${result.elapsedMs}ms' : null,
            healthy: result.skipped ? null : result.ok,
          ),
      ],
    );
  }
}

class _DiagnosticPanel extends StatelessWidget {
  const _DiagnosticPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: XbUiCardStyle.background(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: XbUiTokens.cardBorder(context)),
      ),
      child: child,
    );
  }
}

class _ConnectionRequiredCard extends StatelessWidget {
  const _ConnectionRequiredCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = XbUiStatusColor.pending(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

class _DiagnosticStatusRow extends StatelessWidget {
  const _DiagnosticStatusRow({
    required this.icon,
    required this.title,
    required this.detail,
    this.detailParts,
    this.trailing,
    this.healthy,
  });

  final IconData icon;
  final String title;
  final String detail;
  final List<String>? detailParts;
  final String? trailing;
  final bool? healthy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = healthy == true
        ? XbUiStatusColor.success(context)
        : healthy == false
            ? XbUiStatusColor.error(context)
            : XbUiStatusColor.pending(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: XbUiCardStyle.background(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: XbUiTokens.cardBorder(context)),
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
                DefaultTextStyle.merge(
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.25,
                  ),
                  child: detailParts == null
                      ? Text(detail)
                      : Wrap(
                          spacing: 16,
                          runSpacing: 4,
                          children:
                              detailParts!.map((part) => Text(part)).toList(),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                trailing!,
                style: theme.textTheme.bodySmall?.copyWith(color: statusColor),
              ),
            ),
          Icon(
            healthy == true
                ? Icons.check_circle
                : healthy == false
                    ? Icons.error
                    : Icons.info,
            color: statusColor,
            size: 18,
          ),
        ],
      ),
    );
  }
}

class _StepResult {
  const _StepResult({
    required this.label,
    required this.ok,
    required this.detail,
    this.elapsedMs = 0,
    this.skipped = false,
  });

  factory _StepResult.fail(
    String label,
    String detail, {
    int elapsedMs = 0,
  }) =>
      _StepResult(
        label: label,
        ok: false,
        detail: detail,
        elapsedMs: elapsedMs,
      );

  factory _StepResult.skipped(String label, String detail) => _StepResult(
        label: label,
        ok: true,
        detail: detail,
        skipped: true,
      );

  final String label;
  final bool ok;
  final String detail;
  final int elapsedMs;
  final bool skipped;
}

enum _AddressClassification { public, expectedFakeIp, suspicious }
