import 'dart:ui';

import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/fcboard/features/diagnostics/services/network_diagnostic_snapshot.dart';
import 'package:fl_clash/fcboard/features/shared/services/diagnostic_bundle_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  test('failed download reports the endpoint HTTP status', () {
    final download = NetworkDiagnosticDownload.fromProbe({
      'status': 'failed',
      'http-status': 403,
    });
    expect(
        download.describe(AppLocalizations.current), ['未能测得下载速度', 'HTTP 403']);
  });

  test('cached diagnostics apply only to their connection and node', () {
    addTearDown(NetworkDiagnosticSnapshotStore.clear);
    final session = DateTime.utc(2026, 9, 1);
    final snapshot = NetworkDiagnosticSnapshot(
      generatedAt: session,
      networkType: 'Wi-Fi',
      vpnConnected: true,
      vpnStatus: 'connected',
      nodeAvailable: true,
      conclusion: 'ok',
      conclusionSeverity: NetworkDiagnosticSeverity.healthy,
      conclusionReason: NetworkDiagnosticReason.healthy,
      dnsResults: const [],
      ipResults: const [],
      nodeLayerResults: const [],
      directResults: const [],
      proxyResults: const [],
      nodeResult: const {},
    );
    NetworkDiagnosticSnapshotStore.save(snapshot, session: session, node: 'A');

    expect(
        NetworkDiagnosticSnapshotStore.forConnection(
            session: session, node: 'A'),
        same(snapshot));
    expect(
        NetworkDiagnosticSnapshotStore.forConnection(
            session: session, node: 'B'),
        isNull);
    expect(
        NetworkDiagnosticSnapshotStore.forConnection(
            session: session.add(const Duration(seconds: 1)), node: 'A'),
        isNull);
    expect(
        NetworkDiagnosticSnapshotStore.forConnection(session: null, node: 'A'),
        isNull);

    NetworkDiagnosticSnapshotStore.clear();
    expect(
        NetworkDiagnosticSnapshotStore.forConnection(
            session: session, node: 'A'),
        isNull);
  });

  test('network report includes client and system versions', () {
    final snapshot = NetworkDiagnosticSnapshot(
      generatedAt: DateTime.utc(2026, 9, 1),
      networkType: 'Wi-Fi',
      vpnConnected: true,
      vpnStatus: 'connected',
      nodeAvailable: true,
      conclusion: 'ok',
      conclusionSeverity: NetworkDiagnosticSeverity.healthy,
      conclusionReason: NetworkDiagnosticReason.healthy,
      dnsResults: const [],
      ipResults: const [
        NetworkDiagnosticItem(
          label: 'IPv4',
          detail: '可连接',
          elapsedMs: 123,
          status: NetworkDiagnosticItemStatus.success,
        ),
        NetworkDiagnosticItem(
          label: 'IPv6',
          detail: '可连接',
          elapsedMs: 456,
          status: NetworkDiagnosticItemStatus.success,
        ),
      ],
      nodeLayerResults: const [],
      deviceHttpResults: const [
        NetworkDiagnosticItem(
          label: 'vivo 204',
          detail: 'HTTP 204',
          elapsedMs: 12,
          status: NetworkDiagnosticItemStatus.success,
        ),
      ],
      directResults: const [
        NetworkDiagnosticItem(
          label: '小米 204',
          detail: 'TLS · 超时',
          elapsedMs: 8000,
          status: NetworkDiagnosticItemStatus.failure,
        ),
      ],
      proxyResults: const [],
      nodeResult: const {},
      download: const NetworkDiagnosticDownload(
        NetworkDiagnosticDownloadStatus.complete,
        bytes: 50000000,
        sampleUs: 5000000,
      ),
    );

    final report = DiagnosticBundleService.buildNetworkReport(
      snapshot,
      AppLocalizations.current,
      clientVersion: '3.6.0+8',
      systemVersion: 'macOS 15.6.1',
    );

    expect(report, contains('客户端版本: 3.6.0+8'));
    expect(
      report,
      contains('下载测速:\n'
          '  平均下载速度: 80.00 Mbps\n'
          '  采样用时: 5.00 秒\n'
          '  总下载量: 50.00 MB'),
    );
    expect(report, contains('IPv4: 可连接 (123ms)'));
    expect(report, contains('IPv6: 可连接 (456ms)'));
    expect(report, contains('本机 HTTP 204:'));
    expect(report, contains('vivo 204: HTTP 204 (12ms)'));
    expect(report, contains('本机 HTTPS（不经内核测试接口）:'));
    expect(report, contains('小米 204: TLS · 超时 (8000ms)'));
    expect('经系统路由测试，可能受 VPN 影响。'.allMatches(report), hasLength(3));
    expect(report, contains('系统: macOS 15.6.1'));
  });
}
