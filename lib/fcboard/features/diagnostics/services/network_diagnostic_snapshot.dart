import 'package:fl_clash/common/sensitive_masker.dart';
import 'package:fl_clash/l10n/l10n.dart';

/// Older cores initialize downstream stages as failed/unavailable even when
/// configuration, DNS or TCP failed before those stages could run.
Map<String, dynamic> normalizeNodeDiagnosticResult(
    Map<String, dynamic> source) {
  final result = Map<String, dynamic>.from(source);
  if (result['failure-stage'] == 'configuration' ||
      result['error']?.toString().toLowerCase().contains('proxy not found') ==
          true) {
    result['failure-stage'] = 'configuration';
    result['dns-status'] = 'skipped';
    result['tcp-status'] = 'skipped';
    result['proxy-status'] = 'skipped';
  } else if (result.isEmpty ||
      result['diagnostic-status'] == 'unavailable' ||
      result['diagnostic-status'] == 'core_unavailable') {
    result['diagnostic-status'] ??= 'unavailable';
    result['dns-status'] = 'skipped';
    result['tcp-status'] = 'skipped';
    result['proxy-status'] = 'skipped';
  } else if (result['failure-stage'] == 'dns') {
    result['tcp-status'] = 'skipped';
    result['proxy-status'] = 'skipped';
  } else if (result['failure-stage'] == 'tcp') {
    result['proxy-status'] = 'skipped';
  }
  return result;
}

bool nodeDiagnosticHasMissingPrerequisite(Map<String, dynamic> result) =>
    result['failure-stage'] == 'configuration' ||
    result['diagnostic-status'] == 'core_unavailable';

Map<String, dynamic> sanitizeNetworkDiagnosticNodeResult(
  Map<String, dynamic> source,
) {
  final sanitized = Map<String, dynamic>.from(source);
  final host = source['host']?.toString();
  if (host != null && host.isNotEmpty) {
    sanitized['host'] = SensitiveMasker.maskText(host);
  }
  final port = source['port']?.toString();
  if (port != null && port.isNotEmpty) {
    sanitized['port'] = SensitiveMasker.maskPort(port);
  }
  final resolvedIps = source['resolved-ips'];
  if (resolvedIps is List) {
    sanitized['resolved-ips'] = resolvedIps
        .map((value) => SensitiveMasker.maskText(value.toString()))
        .toList(growable: false);
  }
  final error = source['error']?.toString();
  if (error != null && error.isNotEmpty) {
    sanitized['error'] = SensitiveMasker.maskText(error);
  }
  return sanitized;
}

class NetworkDiagnosticSnapshot {
  const NetworkDiagnosticSnapshot({
    required this.generatedAt,
    required this.networkType,
    required this.vpnConnected,
    required this.vpnStatus,
    required this.nodeAvailable,
    required this.conclusion,
    required this.conclusionSeverity,
    required this.conclusionReason,
    required this.dnsResults,
    required this.ipResults,
    required this.nodeLayerResults,
    required this.directResults,
    this.deviceHttpResults = const [],
    required this.proxyResults,
    required this.nodeResult,
    this.localProxyResults = const [],
    this.download,
  });

  final DateTime generatedAt;
  final String networkType;
  final bool vpnConnected;
  final String vpnStatus;
  final bool nodeAvailable;
  final String conclusion;
  final NetworkDiagnosticSeverity conclusionSeverity;
  final NetworkDiagnosticReason conclusionReason;
  final List<NetworkDiagnosticItem> dnsResults;
  final List<NetworkDiagnosticItem> ipResults;
  final List<NetworkDiagnosticItem> nodeLayerResults;
  final List<NetworkDiagnosticItem> directResults;
  final List<NetworkDiagnosticItem> deviceHttpResults;
  final List<NetworkDiagnosticItem> proxyResults;
  final Map<String, dynamic> nodeResult;
  final List<NetworkDiagnosticItem> localProxyResults;
  final NetworkDiagnosticDownload? download;
}

enum NetworkDiagnosticDownloadStatus { complete, failed, cancelled, noNode }

class NetworkDiagnosticDownload {
  const NetworkDiagnosticDownload(this.status,
      {this.bytes = 0, this.sampleUs = 0, this.httpStatus});

  factory NetworkDiagnosticDownload.fromProbe(Object? value) {
    if (value is! Map) {
      return const NetworkDiagnosticDownload(
          NetworkDiagnosticDownloadStatus.failed);
    }
    final bytes = value['bytes'] as int? ?? 0;
    final sampleUs = value['sample-us'] as int? ?? 0;
    final status = switch (value['status']) {
      'complete' when bytes > 0 && sampleUs > 0 =>
        NetworkDiagnosticDownloadStatus.complete,
      'no-node' => NetworkDiagnosticDownloadStatus.noNode,
      'cancelled' => NetworkDiagnosticDownloadStatus.cancelled,
      _ => NetworkDiagnosticDownloadStatus.failed,
    };
    return NetworkDiagnosticDownload(status,
        bytes: bytes,
        sampleUs: sampleUs,
        httpStatus: value['http-status'] as int?);
  }

  final NetworkDiagnosticDownloadStatus status;
  final int bytes;
  final int sampleUs;
  final int? httpStatus;

  List<String> describe(AppLocalizations l10n) {
    final summary = switch (status) {
      NetworkDiagnosticDownloadStatus.complete =>
        '${l10n.fcboardNetworkDiagnosticsDownloadAverageSpeed}: '
            '${(bytes * 8 / sampleUs).toStringAsFixed(2)} Mbps',
      NetworkDiagnosticDownloadStatus.failed =>
        l10n.fcboardNetworkDiagnosticsDownloadFailed,
      NetworkDiagnosticDownloadStatus.cancelled =>
        l10n.fcboardNetworkDiagnosticsDownloadCancelled,
      NetworkDiagnosticDownloadStatus.noNode =>
        l10n.fcboardNetworkDiagnosticsDownloadNoNode,
    };
    return [
      summary,
      if (status == NetworkDiagnosticDownloadStatus.failed &&
          httpStatus != null &&
          httpStatus != 200)
        'HTTP $httpStatus',
      if (sampleUs > 0)
        '${l10n.fcboardNetworkDiagnosticsDownloadSampleTime}: '
            '${(sampleUs / 1000000).toStringAsFixed(2)} '
            '${l10n.fcboardNetworkDiagnosticsDownloadSecondsUnit}',
      if (bytes > 0)
        '${l10n.fcboardNetworkDiagnosticsDownloadTotalBytes}: '
            '${(bytes / 1000000).toStringAsFixed(2)} MB',
      if (status == NetworkDiagnosticDownloadStatus.complete &&
          sampleUs < 1000000)
        l10n.fcboardNetworkDiagnosticsDownloadShort,
    ];
  }
}

enum NetworkDiagnosticSeverity { healthy, warning, error }

enum NetworkDiagnosticReason {
  noNetwork,
  disconnectedHealthy,
  disconnectedDns,
  disconnectedNetwork,
  dns,
  network,
  nodeDns,
  tcp,
  tcpRefused,
  tls,
  protocol,
  udp,
  nodeUnknown,
  proxy,
  proxyWorking,
  healthy,
  localProxy,
  configuration,
  coreUnavailable,
  routeUncertain,
}

class NetworkDiagnosticDecision {
  const NetworkDiagnosticDecision(this.reason, this.severity);

  final NetworkDiagnosticReason reason;
  final NetworkDiagnosticSeverity severity;
}

NetworkDiagnosticDecision evaluateNetworkDiagnostic({
  required bool networkDisconnected,
  required bool connected,
  required bool dnsOk,
  required bool directOk,
  required bool directAllOk,
  required bool proxyOk,
  required bool proxyEmpty,
  required bool ipOk,
  required bool diagnosticUnavailable,
  required String? failureStage,
  required String? tcpStatus,
  bool? localProxyOk,
  bool directMayUseTun = false,
}) {
  const error = NetworkDiagnosticSeverity.error;

  // Missing proxies/configuration are not failed DNS or a broken LAN. These
  // findings must precede the downstream failures caused by an empty core.
  if (connected && !proxyOk && failureStage == 'configuration') {
    return const NetworkDiagnosticDecision(
      NetworkDiagnosticReason.configuration,
      error,
    );
  }
  if (connected && !proxyOk && diagnosticUnavailable) {
    return const NetworkDiagnosticDecision(
      NetworkDiagnosticReason.coreUnavailable,
      NetworkDiagnosticSeverity.warning,
    );
  }

  // When every end-to-end probe fails, loss of the underlying network makes
  // node-layer errors downstream symptoms and should win over them.
  if (networkDisconnected && !directOk && !ipOk && !proxyOk) {
    return const NetworkDiagnosticDecision(
      NetworkDiagnosticReason.noNetwork,
      error,
    );
  }
  // A successful HTTPS request through the selected node is the strongest
  // end-to-end signal. DIRECT-only failures can still happen when the local
  // network filters a probe target, and must not be reported as total loss of
  // connectivity.
  if (connected && proxyOk) {
    if (localProxyOk == false) {
      return const NetworkDiagnosticDecision(
          NetworkDiagnosticReason.localProxy, error);
    }
    if (!dnsOk || !directAllOk || !ipOk) {
      return const NetworkDiagnosticDecision(
        NetworkDiagnosticReason.proxyWorking,
        NetworkDiagnosticSeverity.warning,
      );
    }
    return const NetworkDiagnosticDecision(
      NetworkDiagnosticReason.healthy,
      NetworkDiagnosticSeverity.healthy,
    );
  }
  if (!directOk && !ipOk) {
    if (connected && directMayUseTun) {
      return const NetworkDiagnosticDecision(
        NetworkDiagnosticReason.routeUncertain,
        NetworkDiagnosticSeverity.warning,
      );
    }
    return NetworkDiagnosticDecision(
      connected
          ? NetworkDiagnosticReason.network
          : NetworkDiagnosticReason.disconnectedNetwork,
      error,
    );
  }
  if (!dnsOk) {
    return NetworkDiagnosticDecision(
      connected
          ? NetworkDiagnosticReason.dns
          : NetworkDiagnosticReason.disconnectedDns,
      error,
    );
  }
  if (!connected) {
    return const NetworkDiagnosticDecision(
      NetworkDiagnosticReason.disconnectedHealthy,
      NetworkDiagnosticSeverity.warning,
    );
  }

  if (!diagnosticUnavailable) {
    switch (failureStage) {
      case 'dns':
        return const NetworkDiagnosticDecision(
          NetworkDiagnosticReason.nodeDns,
          error,
        );
      case 'tcp':
        return NetworkDiagnosticDecision(
          tcpStatus == 'refused'
              ? NetworkDiagnosticReason.tcpRefused
              : NetworkDiagnosticReason.tcp,
          error,
        );
      case 'tls':
        return const NetworkDiagnosticDecision(
          NetworkDiagnosticReason.tls,
          error,
        );
      case 'protocol':
        return const NetworkDiagnosticDecision(
          NetworkDiagnosticReason.protocol,
          error,
        );
      case 'udp':
        return const NetworkDiagnosticDecision(
          NetworkDiagnosticReason.udp,
          error,
        );
    }
  }
  if (proxyEmpty) {
    return const NetworkDiagnosticDecision(
      NetworkDiagnosticReason.nodeUnknown,
      NetworkDiagnosticSeverity.warning,
    );
  }
  if (!proxyOk) {
    return const NetworkDiagnosticDecision(
      NetworkDiagnosticReason.proxy,
      error,
    );
  }
  return const NetworkDiagnosticDecision(
    NetworkDiagnosticReason.healthy,
    NetworkDiagnosticSeverity.healthy,
  );
}

class NetworkDiagnosticItem {
  const NetworkDiagnosticItem({
    required this.label,
    required this.detail,
    required this.elapsedMs,
    required this.status,
  });

  final String label;
  final String detail;
  final int elapsedMs;
  final NetworkDiagnosticItemStatus status;

  String get marker => switch (status) {
        NetworkDiagnosticItemStatus.success => '✓',
        NetworkDiagnosticItemStatus.warning => '⚠',
        NetworkDiagnosticItemStatus.failure => '✗',
        NetworkDiagnosticItemStatus.skipped => '-',
      };
}

enum NetworkDiagnosticItemStatus { success, warning, failure, skipped }

class NetworkDiagnosticSnapshotStore {
  const NetworkDiagnosticSnapshotStore._();

  static ({
    NetworkDiagnosticSnapshot snapshot,
    DateTime session,
    String? node
  })? _latest;

  static void save(NetworkDiagnosticSnapshot snapshot,
      {required DateTime? session, required String? node}) {
    if (session == null) return;
    _latest = (snapshot: snapshot, session: session, node: node);
  }

  static NetworkDiagnosticSnapshot? forConnection(
      {required DateTime? session, required String? node}) {
    final latest = _latest;
    if (latest == null || latest.session != session || latest.node != node) {
      return null;
    }
    return latest.snapshot;
  }

  static void clear() => _latest = null;
}
