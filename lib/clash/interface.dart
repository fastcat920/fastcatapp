import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:fl_clash/clash/message.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/security/provider_cache_config.dart';

mixin ClashInterface {
  Future<String> checkGeoData();

  Future<bool> init(InitParams params);

  Future<bool> preload();

  Future<bool> shutdown();

  Future<bool> get isInit;

  Future<bool> forceGc();

  FutureOr<String> validateConfig(String data);

  FutureOr<Result> getConfig(String path);

  FutureOr<Result> getConfigContent(String content);

  Future<String> asyncTestDelay(String url, String proxyName);

  Future<String> diagnoseProxy(String url, String proxyName);

  Future<String> streamingProbe(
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
  });

  Future<void> cancelStreamingProbes(String runId);

  FutureOr<String> updateConfig(UpdateParams updateParams);

  FutureOr<String> setupConfig(
    SetupParams setupParams, {
    Duration timeout = const Duration(minutes: 2),
  });

  FutureOr<Map> getProxies();

  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams);

  Future<bool> startListener();

  Future<bool> stopListener();

  FutureOr<String> getExternalProviders();

  FutureOr<String>? getExternalProvider(String externalProviderName);

  Future<String> updateGeoData(UpdateGeoDataParams params);

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  });

  Future<String> updateExternalProvider(String providerName);

  FutureOr<String> getTraffic();

  FutureOr<String> getTotalTraffic();

  FutureOr<String> getCountryCode(String ip);

  FutureOr<String> getMemory();

  Future<bool> resetTraffic();

  startLog();

  stopLog();

  Future<String> drainLogs();

  Future<bool> crash();

  FutureOr<String> getConnections();

  FutureOr<bool> closeConnection(String id);

  FutureOr<bool> closeConnections();

  FutureOr<bool> resetConnections();

  FutureOr<bool> clearNetworkCaches();

  Future<bool> setState(CoreState state);
}

mixin AndroidClashInterface {
  Future<bool> updateDns(String value);

  Future<AndroidVpnOptions?> getAndroidVpnOptions();

  Future<String> getCurrentProfileName();

  Future<DateTime?> getRunTime();
}

abstract class ClashHandlerInterface with ClashInterface {
  Map<String, Completer> callbackCompleterMap = {};
  bool _geoCheckTimedOut = false;

  /// Empty strings are valid success replies for these commands. Never use
  /// that value to stand in for a missing acknowledgement.
  static bool requiresAcknowledgement(ActionMethod method) => const {
        ActionMethod.setupConfig,
        ActionMethod.updateConfig,
        ActionMethod.validateConfig,
        ActionMethod.changeProxy,
        ActionMethod.updateGeoData,
        ActionMethod.sideLoadExternalProvider,
        ActionMethod.updateExternalProvider,
        ActionMethod.checkGeoData,
      }.contains(method);

  handleResult(ActionResult result) async {
    final completer = callbackCompleterMap[result.id];
    try {
      switch (result.method) {
        case ActionMethod.startListener:
          if (result.code == ResultType.error) {
            completer?.completeError(StateError(result.data.toString()));
          } else {
            completer?.complete(result.data);
          }
          return;
        case ActionMethod.message:
          clashMessage.controller.add(result.data);
          completer?.complete(true);
          return;
        case ActionMethod.getConfig:
        case ActionMethod.getConfigContent:
          completer?.complete(result.toResult);
          return;
        default:
          completer?.complete(result.data);
          return;
      }
    } catch (e) {
      commonPrint.log("${result.id} error $e");
    }
  }

  sendMessage(String message);

  reStart();

  FutureOr<bool> destroy();

  Future<T> invoke<T>({
    required ActionMethod method,
    dynamic data,
    Duration? timeout,
    FutureOr<T> Function()? onTimeout,
    T? defaultValue,
  }) async {
    final id = "${method.name}#${utils.id}";

    final completer = Completer<T>();
    callbackCompleterMap[id] = completer;

    dynamic mDefaultValue = defaultValue;
    if (mDefaultValue == null) {
      if (T == String) {
        mDefaultValue = "";
      } else if (T == bool) {
        mDefaultValue = false;
      } else if (T == Map) {
        mDefaultValue = {};
      }
    }

    final response = completer.safeFuture(
      timeout: timeout,
      onTimeout: onTimeout ??
          () {
            if (requiresAcknowledgement(method)) {
              throw TimeoutException('Core ${method.name} was not acknowledged',
                  timeout ?? const Duration(seconds: 30));
            }
            return mDefaultValue as T;
          },
      functionName: id,
    );
    // Observe asynchronous transport failures as well as synchronous ones.
    unawaited(Future.sync(() => sendMessage(
          json.encode(
            Action(
              id: id,
              method: method,
              data: data,
            ),
          ),
        )).then<void>((_) {}, onError: (Object error, StackTrace stack) {
      if (identical(callbackCompleterMap[id], completer) &&
          !completer.isCompleted) {
        completer.completeError(error, stack);
      }
    }));
    try {
      return await response;
    } finally {
      // Late replies are discarded, and successful requests don't occupy the
      // callback map until their original timeout expires.
      callbackCompleterMap.remove(id);
    }
  }

  @override
  Future<String> checkGeoData() async {
    if (_geoCheckTimedOut) {
      throw StateError('代理内核未响应 Geo 检查，请重新初始化或更新客户端');
    }
    try {
      return await invoke<String>(
        method: ActionMethod.checkGeoData,
        timeout: const Duration(seconds: 10),
      );
    } on TimeoutException {
      // Profile application and rollback share the same core. Once this
      // handshake fails, do not repeat the full timeout for every queued job.
      _geoCheckTimedOut = true;
      rethrow;
    }
  }

  @override
  Future<bool> init(InitParams params) {
    _geoCheckTimedOut = false;
    return invoke<bool>(
      method: ActionMethod.initClash,
      data: json.encode({
        ...params.toJson(),
        if (providerCacheConfiguration() case final cache?)
          'provider-cache': cache,
      }),
    );
  }

  @override
  Future<bool> setState(CoreState state) {
    return invoke<bool>(
      method: ActionMethod.setState,
      data: json.encode(state),
    );
  }

  @override
  shutdown() async {
    return await invoke<bool>(
      method: ActionMethod.shutdown,
      timeout: Duration(seconds: 1),
    );
  }

  @override
  Future<bool> get isInit {
    return invoke<bool>(
      method: ActionMethod.getIsInit,
    );
  }

  @override
  Future<bool> forceGc() {
    return invoke<bool>(
      method: ActionMethod.forceGc,
    );
  }

  @override
  FutureOr<String> validateConfig(String data) {
    return invoke<String>(
      method: ActionMethod.validateConfig,
      data: data,
    );
  }

  @override
  Future<String> updateConfig(UpdateParams updateParams) async {
    const timeout = Duration(seconds: 30);
    return await invoke<String>(
      method: ActionMethod.updateConfig,
      data: json.encode({
        ...updateParams.toJson(),
        'deadlineUnixMs': DateTime.now().add(timeout).millisecondsSinceEpoch,
      }),
      timeout: timeout,
    );
  }

  @override
  Future<Result> getConfig(String path) async {
    final res = await invoke<Result>(
      method: ActionMethod.getConfig,
      data: path,
      timeout: Duration(minutes: 2),
      defaultValue: Result.success(<String, dynamic>{}),
    );
    return res;
  }

  @override
  Future<Result> getConfigContent(String content) async {
    return invoke<Result>(
      method: ActionMethod.getConfigContent,
      data: content,
      timeout: const Duration(seconds: 3),
      onTimeout: () => Result.error(
        'CORE_METHOD_UNAVAILABLE:getConfigContent',
      ),
    );
  }

  @override
  Future<String> setupConfig(
    SetupParams setupParams, {
    Duration timeout = const Duration(minutes: 2),
  }) async {
    final deadline = DateTime.now().add(timeout).millisecondsSinceEpoch;
    final data = await Isolate.run(() => json.encode({
          ...setupParams.toJson(),
          'deadlineUnixMs': deadline,
        }));
    return await invoke<String>(
      method: ActionMethod.setupConfig,
      data: data,
      timeout: timeout,
      onTimeout: () => throw TimeoutException(
        'Core configuration was not acknowledged',
        timeout,
      ),
    );
  }

  @override
  Future<bool> crash() {
    return invoke<bool>(
      method: ActionMethod.crash,
    );
  }

  @override
  Future<Map> getProxies() {
    return invoke<Map>(
      method: ActionMethod.getProxies,
      timeout: const Duration(seconds: 5),
    );
  }

  @override
  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams) {
    return invoke<String>(
      method: ActionMethod.changeProxy,
      data: json.encode(changeProxyParams),
      timeout: const Duration(seconds: 5),
    );
  }

  @override
  FutureOr<String> getExternalProviders() {
    return invoke<String>(
      method: ActionMethod.getExternalProviders,
    );
  }

  @override
  FutureOr<String> getExternalProvider(String externalProviderName) {
    return invoke<String>(
      method: ActionMethod.getExternalProvider,
      data: externalProviderName,
    );
  }

  @override
  Future<String> updateGeoData(UpdateGeoDataParams params) {
    return invoke<String>(
        method: ActionMethod.updateGeoData,
        data: json.encode(params),
        timeout: Duration(minutes: 1));
  }

  @override
  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) {
    return invoke<String>(
      method: ActionMethod.sideLoadExternalProvider,
      data: json.encode({
        "providerName": providerName,
        "data": data,
      }),
    );
  }

  @override
  Future<String> updateExternalProvider(String providerName) {
    return invoke<String>(
      method: ActionMethod.updateExternalProvider,
      data: providerName,
      timeout: Duration(minutes: 1),
    );
  }

  @override
  FutureOr<String> getConnections() {
    return invoke<String>(
      method: ActionMethod.getConnections,
    );
  }

  @override
  Future<bool> closeConnections() {
    return invoke<bool>(
      method: ActionMethod.closeConnections,
    );
  }

  @override
  Future<bool> resetConnections() {
    return invoke<bool>(
      method: ActionMethod.resetConnections,
    );
  }

  @override
  Future<bool> clearNetworkCaches() {
    return invoke<bool>(
      method: ActionMethod.clearNetworkCaches,
    );
  }

  @override
  Future<bool> closeConnection(String id) {
    return invoke<bool>(
      method: ActionMethod.closeConnection,
      data: id,
    );
  }

  @override
  FutureOr<String> getTotalTraffic() {
    return invoke<String>(
      method: ActionMethod.getTotalTraffic,
    );
  }

  @override
  FutureOr<String> getTraffic() {
    return invoke<String>(
      method: ActionMethod.getTraffic,
    );
  }

  @override
  Future<bool> resetTraffic() => invoke<bool>(
        method: ActionMethod.resetTraffic,
        timeout: const Duration(seconds: 2),
      );

  @override
  startLog() {
    invoke(method: ActionMethod.startLog);
  }

  @override
  stopLog() {
    invoke<bool>(
      method: ActionMethod.stopLog,
    );
  }

  @override
  Future<String> drainLogs() {
    return invoke<String>(
      method: ActionMethod.drainLogs,
      timeout: const Duration(seconds: 3),
      onTimeout: () => '[]',
    );
  }

  @override
  Future<bool> startListener() {
    return invoke<bool>(
      method: ActionMethod.startListener,
    );
  }

  @override
  stopListener() {
    return invoke<bool>(
      method: ActionMethod.stopListener,
    );
  }

  @override
  Future<String> asyncTestDelay(String url, String proxyName) {
    final delayParams = {
      "proxy-name": proxyName,
      "timeout": httpTimeoutDuration.inMilliseconds,
      "test-url": url,
    };
    return invoke<String>(
      method: ActionMethod.asyncTestDelay,
      data: json.encode(delayParams),
      timeout: Duration(
        milliseconds: httpTimeoutDuration.inMilliseconds + 1000,
      ),
      onTimeout: () {
        return json.encode(
          Delay(
            name: proxyName,
            value: -1,
            url: url,
            failureKind: DelayFailureKind.timeout,
          ),
        );
      },
    );
  }

  @override
  Future<String> diagnoseProxy(String url, String proxyName) {
    const stageTimeout = Duration(seconds: 5);
    final params = {
      "proxy-name": proxyName,
      "timeout": stageTimeout.inMilliseconds,
      "test-url": url,
    };
    return invoke<String>(
      method: ActionMethod.diagnoseProxy,
      data: json.encode(params),
      timeout: Duration(
        milliseconds: stageTimeout.inMilliseconds * 3 + 1000,
      ),
      onTimeout: () => json.encode({
        'diagnostic-status': 'unavailable',
        'dns-status': 'unavailable',
        'tcp-status': 'unavailable',
        'proxy-status': 'failed',
        'failure-stage': 'diagnostic',
        'error': 'diagnostic request timed out',
      }),
    );
  }

  @override
  Future<String> streamingProbe(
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
  }) {
    final params = {
      if (runId != null) 'run-id': runId,
      'proxy-name': proxyName,
      'url': url,
      'method': method,
      if (body != null) 'body': body,
      'timeout': timeout.inMilliseconds,
      'max-body-size': maxBodySize,
      'headers': headers,
      'no-redirect': !followRedirects,
      if (phaseTiming) 'phase-timing': true,
      if (downloadSpeed) 'download-speed': true,
    };
    return invoke<String>(
      method: ActionMethod.streamingProbe,
      data: json.encode(params),
      timeout: timeout + const Duration(seconds: 2),
      onTimeout: () => json.encode({
        'ok': false,
        'status-code': 0,
        'final-url': url,
        'headers': <String, String>{},
        'body': '',
        'elapsed-ms': timeout.inMilliseconds,
        'truncated': false,
        'error': 'streaming probe timed out',
      }),
    );
  }

  @override
  Future<void> cancelStreamingProbes(String runId) async {
    await invoke<String>(
      method: ActionMethod.cancelStreamingProbes,
      data: runId,
      timeout: const Duration(seconds: 3),
      onTimeout: () => '',
    );
  }

  @override
  FutureOr<String> getCountryCode(String ip) {
    return invoke<String>(
      method: ActionMethod.getCountryCode,
      data: ip,
    );
  }

  @override
  FutureOr<String> getMemory() {
    return invoke<String>(
      method: ActionMethod.getMemory,
    );
  }
}
