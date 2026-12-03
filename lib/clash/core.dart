import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:fl_clash/clash/clash.dart';
import 'package:fl_clash/clash/interface.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/services.dart';

import 'geo_asset_store.dart';
import '../security/ios_profile_config.dart';

class ClashCore {
  static final _geoAssets = GeoAssetStore(
    loadAsset: (name) async {
      final data = await rootBundle.load('assets/data/$name');
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    },
    onRestored: (name) => commonPrint.log('[GeoData] restored bundled $name'),
  );
  static ClashCore? _instance;
  late ClashHandlerInterface clashInterface;
  Timer? _logPollingTimer;
  bool _isDrainingLogs = false;

  ClashCore._internal() {
    if (Platform.isAndroid) {
      clashInterface = clashLib!;
    } else if (Platform.isIOS) {
      clashInterface = clashIOS!;
    } else {
      clashInterface = clashService!;
    }
  }

  factory ClashCore() {
    _instance ??= ClashCore._internal();
    return _instance!;
  }

  Future<bool> preload() {
    return clashInterface.preload();
  }

  static Future<void> initGeo({bool validate = true}) async {
    final homePath = await appPath.homeDirPath;
    // The Android service isolate owns ClashLibHandler, not the main-isolate
    // ClashLib singleton. Its quick-start path prepares assets before init.
    final canUseMainCore = !(Platform.isAndroid && globalState.isService);
    final nativeReady = validate && canUseMainCore && await clashCore.isInit;
    await _geoAssets.ensure(homePath,
        checkGeoData:
            nativeReady ? clashCore.clashInterface.checkGeoData : null);
  }

  Future<bool> init() async {
    await initGeo(validate: false);
    final homeDirPath = await appPath.homeDirPath;
    final initialized = await clashInterface.init(
      InitParams(
        homeDir: homeDirPath,
        version: globalState.appState.version,
      ),
    );
    if (initialized) await initGeo();
    // 日志订阅依赖已经初始化完成的内核消息通道。旧顺序会在 Android
    // 冷启动时过早发送 startLog，且 openLogs 已为 true 时不会再补发。
    if (globalState.config.appSetting.openLogs) {
      clashCore.startLog();
    } else {
      clashCore.stopLog();
    }
    return initialized;
  }

  Future<bool> setState(CoreState state) async {
    return await clashInterface.setState(state);
  }

  shutdown() async {
    await clashInterface.shutdown();
  }

  FutureOr<bool> get isInit => clashInterface.isInit;

  FutureOr<String> validateConfig(String data) {
    return clashInterface.validateConfig(data);
  }

  Future<String> updateConfig(UpdateParams updateParams) async {
    return await clashInterface.updateConfig(updateParams);
  }

  Future<String> updateRoutingMode(Mode mode) {
    const timeout = Duration(seconds: 10);
    return clashInterface.invoke<String>(
      method: ActionMethod.updateConfig,
      data: json.encode({
        'mode': mode.name,
        'deadlineUnixMs': DateTime.now().add(timeout).millisecondsSinceEpoch,
      }),
      timeout: timeout,
    );
  }

  Future<String> updateLogLevel(LogLevel level) =>
      clashInterface.invoke<String>(
        method: ActionMethod.updateConfig,
        data: json.encode({'log-level': level.name}),
      );

  Future<String> setupConfig(
    SetupParams setupParams, {
    Duration timeout = const Duration(minutes: 2),
  }) async {
    return await clashInterface.setupConfig(setupParams, timeout: timeout);
  }

  Future<List<Group>> getProxiesGroups() async {
    final proxies = await clashInterface.getProxies();
    if (proxies.isEmpty) return [];
    final globalProxy = proxies[UsedProxy.GLOBAL.name];
    if (globalProxy == null) return [];
    final allList = globalProxy["all"];
    if (allList == null || allList is! List) return [];
    final groupNames = [
      UsedProxy.GLOBAL.name,
      ...allList.where((e) {
        final proxy = proxies[e] ?? {};
        return GroupTypeExtension.valueList.contains(proxy['type']);
      })
    ];
    final groupsRaw = groupNames
        .map((groupName) {
          final group = proxies[groupName];
          if (group == null) return null;
          final groupMap = Map<String, dynamic>.from(group as Map);
          groupMap["all"] = ((groupMap["all"] ?? []) as List)
              .map((name) => proxies[name])
              .where((proxy) => proxy != null)
              .map((proxy) => Map<String, dynamic>.from(proxy as Map))
              .toList();
          return groupMap;
        })
        .where((g) => g != null)
        .toList();
    return groupsRaw
        .map(
          (e) => Group.fromJson(e!),
        )
        .toList();
  }

  Future<Map<String, dynamic>> diagnoseProxy(
    String url,
    String proxyName,
  ) async {
    final data = await clashInterface.diagnoseProxy(url, proxyName);
    return Map<String, dynamic>.from(json.decode(data) as Map);
  }

  Future<Map<String, dynamic>> streamingProbe(
    String url,
    String proxyName, {
    String? runId,
    String method = 'GET',
    String? body,
    Map<String, String> headers = const {},
    bool followRedirects = true,
    bool phaseTiming = false,
    bool downloadSpeed = false,
    Duration timeout = const Duration(seconds: 8),
    int maxBodySize = 256 * 1024,
  }) async {
    final data = await clashInterface.streamingProbe(
      url,
      proxyName,
      runId: runId,
      method: method,
      body: body,
      headers: headers,
      followRedirects: followRedirects,
      phaseTiming: phaseTiming,
      downloadSpeed: downloadSpeed,
      timeout: timeout,
      maxBodySize: maxBodySize,
    );
    return Map<String, dynamic>.from(json.decode(data) as Map);
  }

  Future<void> cancelStreamingProbes(String runId) =>
      clashInterface.cancelStreamingProbes(runId);

  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams) async {
    return await clashInterface.changeProxy(changeProxyParams);
  }

  Future<List<Connection>> getConnections() async {
    final res = await clashInterface.getConnections();
    final connectionsData = json.decode(res) as Map;
    final connectionsRaw = connectionsData['connections'] as List? ?? [];
    return connectionsRaw.map((e) => Connection.fromJson(e)).toList();
  }

  FutureOr<bool> closeConnection(String id) =>
      clashInterface.closeConnection(id);

  FutureOr<bool> closeConnections() => clashInterface.closeConnections();

  Future<bool> resetConnections() => clashInterface.resetConnections();

  FutureOr<bool> clearNetworkCaches() => clashInterface.clearNetworkCaches();

  Future<List<ExternalProvider>> getExternalProviders() async {
    final externalProvidersRawString =
        await clashInterface.getExternalProviders();
    if (externalProvidersRawString.isEmpty) {
      return [];
    }
    return Isolate.run<List<ExternalProvider>>(
      () {
        final externalProviders =
            (json.decode(externalProvidersRawString) as List<dynamic>)
                .map(
                  (item) => ExternalProvider.fromJson(item),
                )
                .toList();
        return externalProviders;
      },
    );
  }

  Future<ExternalProvider?> getExternalProvider(
      String externalProviderName) async {
    final externalProvidersRawString =
        await clashInterface.getExternalProvider(externalProviderName);
    if (externalProvidersRawString.isEmpty) {
      return null;
    }
    if (externalProvidersRawString.isEmpty) {
      return null;
    }
    return ExternalProvider.fromJson(json.decode(externalProvidersRawString));
  }

  Future<String> updateGeoData(UpdateGeoDataParams params) {
    return clashInterface.updateGeoData(params);
  }

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) {
    return clashInterface.sideLoadExternalProvider(
        providerName: providerName, data: data);
  }

  Future<String> updateExternalProvider({
    required String providerName,
  }) async {
    return clashInterface.updateExternalProvider(providerName);
  }

  Future<bool> startListener() async {
    return clashInterface.startListener();
  }

  Future<bool> stopListener() async {
    return clashInterface.stopListener();
  }

  Future<Delay> getDelay(String url, String proxyName) async {
    final connected = globalState.isStart;
    final delay = await _measureDelay(url, proxyName);
    final details = {
      'node': proxyName,
      'vpn': connected ? 'connected' : 'disconnected',
      'delay_ms': delay.value,
      if (delay.effectiveFailureKind case final failure?)
        'failure_kind': failure.name,
    };
    commonPrint.log('[NodeLatency] ${jsonEncode(details)}');
    return delay;
  }

  Future<Delay> _measureDelay(String url, String proxyName) async {
    if (Platform.isIOS && globalState.isCoreSwitchingNotifier.value) {
      throw StateError('VPN 正在连接，请稍后测速');
    }
    if (Platform.isIOS && globalState.isStart) {
      final connected = await const MethodChannel('fastcat/vpn')
          .invokeMethod<bool>('isConnected')
          .timeout(const Duration(seconds: 3));
      if (connected != true) {
        throw StateError('系统 VPN 未就绪，请重新连接后测速');
      }
    }
    if (Platform.isIOS && !globalState.isStart) {
      await initGeo(validate: false);
      final config = iosProfileConfig(await globalState.patchRawConfig(
        patchConfig: globalState.config.patchClashConfig,
      ));
      config['rules'] = config.remove('rule') ?? config['rules'] ?? [];
      final String? data;
      try {
        data = await const MethodChannel('fastcat/latency')
            .invokeMethod<String>('test', {
          'home': await appPath.homeDirPath,
          'config': json.encode(config),
          'data': json.encode(
              {'proxy-name': proxyName, 'test-url': url, 'timeout': 5000}),
        }).timeout(const Duration(seconds: 20));
      } on TimeoutException {
        return Delay(
          name: proxyName,
          url: url,
          value: -1,
          failureKind: DelayFailureKind.timeout,
        );
      }
      if (data == null || data.isEmpty) {
        throw StateError('Latency core returned no result');
      }
      return Delay.fromJson(json.decode(data));
    }
    final data = await clashInterface.asyncTestDelay(url, proxyName);
    if (data.isEmpty) {
      return Delay(name: proxyName, url: url, value: -1);
    }
    try {
      final delay = Delay.fromJson(json.decode(data));
      return delay.url.isEmpty ? delay.copyWith(url: url) : delay;
    } catch (_) {
      return Delay(name: proxyName, url: url, value: -1);
    }
  }

  Future<Map<String, dynamic>> getConfig(String id) async {
    final profilePath = await appPath.getProfilePath(id);
    final res = await clashInterface.getConfig(profilePath);
    if (res.isSuccess) {
      return Map<String, dynamic>.from(res.data as Map);
    } else {
      throw res.message;
    }
  }

  Future<Map<String, dynamic>> getConfigContent(String content) async {
    final res = await clashInterface.getConfigContent(content);
    if (res.isSuccess) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    throw res.message;
  }

  Future<Traffic> getTraffic() async {
    final trafficString = await clashInterface.getTraffic();
    if (trafficString.isEmpty) {
      return Traffic();
    }
    return Traffic.fromMap(json.decode(trafficString));
  }

  Future<IpInfo?> getCountryCode(String ip) async {
    final countryCode = await clashInterface.getCountryCode(ip);
    if (countryCode.isEmpty) {
      return null;
    }
    return IpInfo(
      ip: ip,
      countryCode: countryCode,
    );
  }

  Future<Traffic> getTotalTraffic() async {
    final totalTrafficString = await clashInterface.getTotalTraffic();
    if (totalTrafficString.isEmpty) {
      return Traffic();
    }
    return Traffic.fromMap(json.decode(totalTrafficString));
  }

  Future<int> getMemory() async {
    final value = await clashInterface.getMemory();
    if (value.isEmpty) {
      return 0;
    }
    return int.parse(value);
  }

  Future<bool> resetTraffic() => clashInterface.resetTraffic();

  startLog() {
    clashInterface.startLog();
    _logPollingTimer ??= Timer.periodic(
      const Duration(milliseconds: 750),
      (_) => unawaited(_drainLogs()),
    );
    unawaited(_drainLogs());
  }

  stopLog() {
    _logPollingTimer?.cancel();
    _logPollingTimer = null;
    clashInterface.stopLog();
  }

  Future<void> _drainLogs() async {
    if (_isDrainingLogs) return;
    _isDrainingLogs = true;
    try {
      final raw = await clashInterface.drainLogs();
      final decoded = json.decode(raw);
      if (decoded is! List) return;
      for (final item in decoded) {
        if (item is Map) {
          clashMessage.controller.add(Map<String, Object?>.from(item));
        }
      }
    } catch (_) {
      // Core/service can be restarting; the next polling tick retries.
    } finally {
      _isDrainingLogs = false;
    }
  }

  requestGc() {
    clashInterface.forceGc();
  }

  destroy() async {
    _logPollingTimer?.cancel();
    _logPollingTimer = null;
    await clashInterface.destroy();
  }
}

final clashCore = ClashCore();
