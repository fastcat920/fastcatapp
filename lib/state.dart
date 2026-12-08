import 'package:fl_clash/services/mac_tun_service.dart';
import 'security/local_test_profile_scope.dart';
import 'dart:async';
import 'package:fl_clash/services/runtime_task_runner.dart';
import 'package:fl_clash/common/diagnostic_log_buffer.dart';
import 'dart:convert';
import 'dart:ffi' show Pointer;
import 'dart:io';

import 'package:animations/animations.dart';
import 'package:dio/dio.dart';
import 'package:fl_clash/clash/clash.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/plugins/service.dart';
import 'package:fl_clash/services/core_switch_status.dart';
import 'package:fl_clash/widgets/dialog.dart';
import 'package:fl_clash/widgets/scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_js/flutter_js.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'common/common.dart';
import 'controller.dart';
import 'models/models.dart';
import 'security/profile_vault.dart';
import 'security/profile_yaml_parser.dart';
import 'fcboard/config/fcboard_config.dart';
import 'fcboard/features/auth/utils/support_url_helper.dart';
import 'fcboard/features/settings/models/fastcat_paired_config.dart';

typedef UpdateTasks = List<FutureOr Function()>;

class GlobalState {
  static GlobalState? _instance;
  Map<CacheTag, double> cacheScrollPosition = {};
  Map<CacheTag, FixedMap<String, double>> cacheHeightMap = {};
  bool isService = false;
  Timer? timer;
  final _desktopTasks = RuntimeTaskRunner(
    onError: (error) => commonPrint.log('[RuntimeTasks] update failed: $error'),
  );
  Timer? groupsUpdateTimer;
  late Config config;
  late AppState appState;
  bool isPre = true;
  String? coreSHA256;
  late PackageInfo packageInfo;
  Function? updateCurrentDelayDebounce;
  late Measure measure;
  late CommonTheme theme;
  Color configuredThemeColor = const Color(defaultPrimaryColor);
  DateTime? startTime;
  DateTime? appBackgroundedAt;
  DateTime? latencyWarmupUntil;
  final isCoreSwitchingNotifier = ValueNotifier<bool>(false);
  bool isDisconnectCleanup = false;
  DateTime? suppressConnectionCleanupUntil;
  final coreStatusReadyNotifier = ValueNotifier<bool>(false);
  final coreStatusRecoveringNotifier = ValueNotifier<bool>(false);
  final coreSwitchStatusNotifier =
      ValueNotifier<CoreSwitchStatus>(CoreSwitchStatus.idle);

  UpdateTasks tasks = [];
  final navigatorKey = GlobalKey<NavigatorState>();
  AppController? _appController;
  GlobalKey<CommonScaffoldState> homeScaffoldKey = GlobalKey();
  bool isInit = false;

  bool get isStart => startTime != null && startTime!.isBeforeNow;

  bool get shouldSuppressConnectionCleanup =>
      isDisconnectCleanup ||
      (suppressConnectionCleanupUntil?.isAfter(DateTime.now()) ?? false);

  bool get shouldWarmUpLatencyAfterResume =>
      latencyWarmupUntil?.isAfter(DateTime.now()) ?? false;

  AppController get appController => _appController!;

  set appController(AppController appController) {
    _appController = appController;
    isInit = true;
  }

  GlobalState._internal();

  void updateCoreSwitchStatus(
    CoreSwitchStage stage, {
    String? message,
  }) {
    coreSwitchStatusNotifier.value = CoreSwitchStatus(
      stage: stage,
      message: message,
    );
  }

  void resetCoreSwitchStatus() {
    coreSwitchStatusNotifier.value = CoreSwitchStatus.idle;
  }

  factory GlobalState() {
    _instance ??= GlobalState._internal();
    return _instance!;
  }

  initApp(int version) async {
    coreSHA256 = const String.fromEnvironment("CORE_SHA256");
    isPre = const String.fromEnvironment("APP_ENV", defaultValue: 'stable') !=
        'stable';
    appState = AppState(
      version: version,
      viewSize: Size.zero,
      requests: FixedList(maxLength),
      logs: DiagnosticLogBuffer(),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
    );
    await init();
  }

  init() async {
    packageInfo = await PackageInfo.fromPlatform();
    final savedConfig = await preferences.getConfig();
    config = savedConfig ?? Config(themeProps: defaultThemeProps);
    config = config.copyWith(
      themeProps: config.themeProps.copyWith(
        // Flutter 3.27 compatibility; Color.toARGB32 was added later.
        // ignore: deprecated_member_use
        primaryColor: configuredThemeColor.value,
      ),
    );
    await globalState.migrateOldData(config);
    await AppLocalizations.load(
      utils.getLocaleForString(config.appSetting.locale) ??
          WidgetsBinding.instance.platformDispatcher.locale,
    );
  }

  String get ua => config.patchClashConfig.globalUa ?? packageInfo.ua;

  startUpdateTasks([UpdateTasks? tasks]) async {
    if (system.isDesktop) {
      if (tasks != null) this.tasks = tasks;
      _desktopTasks.start(this.tasks);
      return;
    }
    if (timer != null && timer!.isActive == true) return;
    if (tasks != null) {
      this.tasks = tasks;
    }
    await executorUpdateTask();
    timer = Timer(const Duration(seconds: 1), () async {
      startUpdateTasks();
    });
  }

  executorUpdateTask() async {
    for (final task in tasks) {
      await task();
    }
    timer = null;
  }

  stopUpdateTasks() {
    if (system.isDesktop) {
      _desktopTasks.stop();
      return;
    }
    if (timer == null || timer?.isActive == false) return;
    timer?.cancel();
    timer = null;
  }

  Future<bool> handleStart([UpdateTasks? tasks]) =>
      _startRouting(tasks, publish: true);

  Future<bool> prepareStart({Future<void> Function()? repairListener}) =>
      _startRouting(null, publish: false, repairListener: repairListener);

  void commitStarted([UpdateTasks? tasks]) {
    startTime ??= DateTime.now();
    startUpdateTasks(tasks);
  }

  Future<bool> _startRouting(UpdateTasks? tasks,
      {required bool publish, Future<void> Function()? repairListener}) async {
    var listenerStarted = false;
    var vpnStartAttempted = false;
    final vpnService = service;
    try {
      if (Platform.isMacOS) await macTunService.prepareForConnection();
      if (!Platform.isIOS) {
        var listenerResult = await clashCore.startListener();
        if (!listenerResult && repairListener != null) {
          commonPrint
              .log('VPN listener rejected start, reapplying local profile');
          await repairListener();
          listenerResult = await clashCore.startListener();
        }
        if (!listenerResult) {
          throw StateError('Clash listener 启动失败');
        }
        listenerStarted = true;
      }
      if (vpnService != null) {
        vpnStartAttempted = true;
        final vpnStarted = await vpnService.startVpn();
        if (vpnStarted != true) {
          throw StateError('系统 VPN 返回启动失败');
        }
      }
      if (publish) commitStarted(tasks);
      return true;
    } catch (e) {
      startTime = null;
      stopUpdateTasks();
      if (vpnStartAttempted) {
        try {
          await vpnService?.stopVpn();
        } catch (_) {}
      }
      if (listenerStarted && !Platform.isIOS) {
        try {
          await clashCore.stopListener();
        } catch (_) {}
      }
      final msg = e
          .toString()
          .replaceFirst('Bad state: ', '')
          .replaceFirst('PlatformException(VPN_ERROR, ', '')
          .replaceFirst(RegExp(r', null, null\)$'), '');
      commonPrint.log("VPN start failed: $msg");
      showNotifier("VPN启动失败: $msg");
      return false;
    }
  }

  Future updateStartTime() async {
    startTime = await clashLib?.getRunTime();
  }

  Future handleStop() async {
    startTime = null;
    stopUpdateTasks();
    // Release system routing before waiting for a potentially stalled core.
    // Keep the caller waiting for both steps: a detached stop could otherwise
    // run after the next connection has already started.
    try {
      await service?.stopVpn();
    } finally {
      if (!Platform.isIOS) {
        if (await clashCore.stopListener() != true) {
          throw StateError('Core listener stop was not acknowledged');
        }
      }
    }
  }

  Future<bool?> showMessage({
    String? title,
    required InlineSpan message,
    String? confirmText,
    bool cancelable = true,
  }) async {
    return await showCommonDialog<bool>(
      child: Builder(
        builder: (context) {
          return CommonDialog(
            title: title ?? appLocalizations.tip,
            actions: [
              if (cancelable)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  child: Text(appLocalizations.cancel),
                ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                },
                child: Text(confirmText ?? appLocalizations.confirm),
              )
            ],
            child: Container(
              width: 300,
              constraints: const BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                child: SelectableText.rich(
                  TextSpan(
                    style: Theme.of(context).textTheme.labelLarge,
                    children: [message],
                  ),
                  style: const TextStyle(
                    overflow: TextOverflow.visible,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<T?> showCommonDialog<T>({
    required Widget child,
    bool dismissible = true,
  }) async {
    final state = navigatorKey.currentState;
    if (state == null) return null;
    return await showModal<T>(
      context: state.context,
      configuration: FadeScaleTransitionConfiguration(
        barrierColor: Colors.black38,
        barrierDismissible: dismissible,
      ),
      builder: (_) => child,
      filter: commonFilter,
    );
  }

  Future<T?> safeRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    bool silence = true,
  }) async {
    try {
      final res = await futureFunction();
      return res;
    } catch (e) {
      commonPrint.log("$e");
      if (silence) {
        showNotifier(e.toString());
      } else {
        showMessage(
          title: title ?? appLocalizations.tip,
          message: TextSpan(
            text: e.toString(),
          ),
        );
      }
      return null;
    }
  }

  showNotifier(String text, {VoidCallback? onTap}) {
    if (text.isEmpty) {
      return;
    }
    navigatorKey.currentContext?.showNotifier(text, onTap: onTap);
  }

  openUrl(String url) async {
    final res = await showMessage(
      message: TextSpan(text: url),
      title: appLocalizations.externalLink,
      confirmText: appLocalizations.go,
    );
    if (res != true) {
      return;
    }
    launchUrl(Uri.parse(url));
  }

  Future<void> migrateOldData(Config config) async {
    final clashConfig = await preferences.getClashConfig();
    if (clashConfig != null) {
      config = config.copyWith(
        patchClashConfig: clashConfig,
      );
      preferences.clearClashConfig();
      preferences.saveConfig(config);
    }
  }

  CoreState getCoreState() {
    final currentProfile = config.currentProfile;
    return CoreState(
      vpnProps: config.vpnProps,
      onlyStatisticsProxy: config.appSetting.onlyStatisticsProxy,
      currentProfileName: currentProfile?.label ?? currentProfile?.id ?? "",
      bypassDomain: config.networkProps.bypassDomain,
    );
  }

  Future<SetupParams> getSetupParams({
    required ClashConfig pathConfig,
  }) async {
    final profileId = config.currentProfile?.id;
    if (profileId != null) {
      await ProfileVault.instance.snapshotRuntimeProviders(profileId);
      await ProfileVault.instance.prepareRuntimeProviders(profileId);
    }
    final clashConfig = await patchRawConfig(
      patchConfig: pathConfig,
    );
    final params = SetupParams(
      config: clashConfig,
      selectedMap: scopedProfileSelections(
          config.currentProfileId, config.currentProfile?.selectedMap ?? {}),
      testUrl: config.appSetting.testUrl,
    );
    return params;
  }

  Future<Map<String, dynamic>> patchRawConfig({
    required ClashConfig patchConfig,
  }) async {
    final profile = config.currentProfile;
    if (profile == null) {
      return {};
    }
    final profileId = profile.id;
    final configMap = await getProfileConfig(profileId);
    final rawConfig = await handleEvaluate(configMap);
    final realPatchConfig = patchConfig.copyWith(
      tun: patchConfig.tun.getRealTun(config.networkProps.routeMode),
    );
    rawConfig["external-controller"] = realPatchConfig.externalController.value;
    rawConfig["external-ui"] = "";
    rawConfig["interface-name"] = "";
    rawConfig["external-ui-url"] = "";
    rawConfig["tcp-concurrent"] = realPatchConfig.tcpConcurrent;
    rawConfig["unified-delay"] = realPatchConfig.unifiedDelay;
    rawConfig["ipv6"] = realPatchConfig.ipv6;
    rawConfig["log-level"] = realPatchConfig.logLevel.name;
    rawConfig["port"] = 0;
    rawConfig["socks-port"] = 0;
    rawConfig["keep-alive-interval"] = realPatchConfig.keepAliveInterval;
    rawConfig["mixed-port"] = realPatchConfig.mixedPort;
    rawConfig["port"] = realPatchConfig.port;
    rawConfig["socks-port"] = realPatchConfig.socksPort;
    rawConfig["redir-port"] = realPatchConfig.redirPort;
    rawConfig["tproxy-port"] = realPatchConfig.tproxyPort;
    rawConfig["find-process-mode"] = realPatchConfig.findProcessMode.name;
    rawConfig["allow-lan"] = realPatchConfig.allowLan;
    rawConfig["mode"] = realPatchConfig.mode.name;
    if (rawConfig["tun"] == null) {
      rawConfig["tun"] = {};
    }
    rawConfig["tun"]["enable"] = realPatchConfig.tun.enable;
    rawConfig["tun"]["device"] = realPatchConfig.tun.device;
    rawConfig["tun"]["dns-hijack"] = realPatchConfig.tun.dnsHijack;
    rawConfig["tun"]["stack"] = realPatchConfig.tun.stack.name;
    rawConfig["tun"]["route-address"] = realPatchConfig.tun.routeAddress;
    rawConfig["tun"]["auto-route"] = realPatchConfig.tun.autoRoute;
    rawConfig["geodata-loader"] = realPatchConfig.geodataLoader.name;
    if (rawConfig["sniffer"]?["sniff"] != null) {
      for (final value in (rawConfig["sniffer"]?["sniff"] as Map).values) {
        if (value["ports"] != null && value["ports"] is List) {
          value["ports"] =
              value["ports"]?.map((item) => item.toString()).toList() ?? [];
        }
      }
    }
    if (rawConfig["profile"] == null) {
      rawConfig["profile"] = {};
    }
    if (rawConfig["proxy-providers"] != null) {
      final proxyProviders = rawConfig["proxy-providers"] as Map;
      for (final key in proxyProviders.keys) {
        final proxyProvider = proxyProviders[key];
        if (proxyProvider["type"] != "http") {
          continue;
        }
        if (proxyProvider["url"] != null) {
          proxyProvider["path"] = await appPath.getRuntimeProvidersFilePath(
            profile.id,
            "proxies",
            proxyProvider["url"],
          );
        }
      }
    }

    if (rawConfig["rule-providers"] != null) {
      final ruleProviders = rawConfig["rule-providers"] as Map;
      for (final key in ruleProviders.keys) {
        final ruleProvider = ruleProviders[key];
        if (ruleProvider["type"] != "http") {
          continue;
        }
        if (ruleProvider["url"] != null) {
          ruleProvider["path"] = await appPath.getRuntimeProvidersFilePath(
            profile.id,
            "rules",
            ruleProvider["url"],
          );
        }
      }
    }

    rawConfig["profile"]["store-selected"] = false;
    rawConfig["geox-url"] = realPatchConfig.geoXUrl.toJson();
    // global-ua 为 null 时不写入，让 mihomo 使用默认值 "clash.meta/版本号"
    // 写入 null 会被 Go 解析为空字符串，导致请求不带 UA → 延迟测试全超时
    if (realPatchConfig.globalUa != null) {
      rawConfig["global-ua"] = realPatchConfig.globalUa;
    }
    if (rawConfig["hosts"] == null) {
      rawConfig["hosts"] = {};
    }
    for (final host in realPatchConfig.hosts.entries) {
      rawConfig["hosts"][host.key] = host.value.splitByMultipleSeparators;
    }
    if (rawConfig["dns"] == null) {
      rawConfig["dns"] = {};
    }
    final isEnableDns = rawConfig["dns"]["enable"] == true;
    final overrideDns = globalState.config.overrideDns;
    if (overrideDns || !isEnableDns) {
      // The Android system resolver can use the VPN DNS address after startup.
      // Feeding it back into the tunnel resolver can loop cold DNS queries.
      final useSystemFallback = !isEnableDns &&
          !(Platform.isAndroid && profileId == fastCatDirectProfileId);
      final dns = switch (useSystemFallback) {
        true => realPatchConfig.dns.copyWith(
            nameserver: [...realPatchConfig.dns.nameserver, "system://"]),
        false => realPatchConfig.dns,
      };
      rawConfig["dns"] = dns.toJson();
      rawConfig["dns"]["nameserver-policy"] = {};
      for (final entry in dns.nameserverPolicy.entries) {
        rawConfig["dns"]["nameserver-policy"][entry.key] =
            entry.value.splitByMultipleSeparators;
      }
    }
    // DIRECT connections bypass the VPN on Android, so their hostnames must
    // use the system resolver. Keep an explicit subscription setting, but add
    // the safe default when the profile does not provide one.
    final dnsConfig = rawConfig["dns"] as Map;
    final directNameservers = dnsConfig["direct-nameserver"];
    if (directNameservers == null ||
        (directNameservers is List && directNameservers.isEmpty)) {
      dnsConfig["direct-nameserver"] = ["system://"];
    }
    dnsConfig.putIfAbsent("direct-nameserver-follow-policy", () => false);
    var rules = [];
    if (rawConfig["rules"] != null) {
      rules = rawConfig["rules"];
    }
    rawConfig.remove("rules");

    final overrideData = profile.overrideData;
    if (overrideData.enable && config.scriptProps.currentScript == null) {
      if (overrideData.rule.type == OverrideRuleType.override) {
        rules = overrideData.runningRule;
      } else {
        rules = [...overrideData.runningRule, ...rules];
      }
    }
    // Keep the configured FastCat Support host direct before user rules.
    rawConfig["rule"] = [
      ...customerServiceDirectRules(FCboardConfig.fastCatSupportBaseUrl),
      ...rules,
    ];

    _migrateDeprecatedDnsFallbackFilter(rawConfig);
    if (Platform.isIOS && config.currentProfile == profile) {
      final paired = await pairedTestRuntimeConfig(
        rawConfig,
        activeId: profile.id,
        profiles: config.profiles,
        readText: ProfileVault.instance.readText,
      );
      if (config.currentProfile == profile) return paired;
    }
    return rawConfig;
  }

  void _migrateDeprecatedDnsFallbackFilter(Map<String, dynamic> rawConfig) {
    final dns = rawConfig["dns"];
    if (dns == null || dns is! Map) return;
    final fallbackFilter = dns["fallback-filter"];
    if (fallbackFilter == null || fallbackFilter is! Map) return;
    final geosite = fallbackFilter["geosite"];
    if (geosite == null || geosite is! List || geosite.isEmpty) return;

    final fallbackServers = (dns["fallback"] as List?)?.cast<String>() ?? [];
    final firstFallback =
        fallbackServers.isNotEmpty ? fallbackServers.first : "tls://8.8.4.4";

    final nameserverPolicy =
        (dns["nameserver-policy"] as Map<String, dynamic>?) ?? {};
    for (final entry in geosite) {
      final key = "geosite:$entry";
      if (!nameserverPolicy.containsKey(key)) {
        nameserverPolicy[key] = firstFallback;
      }
    }
    dns["nameserver-policy"] = nameserverPolicy;
    fallbackFilter["geosite"] = <String>[];
  }

  Future<Map<String, dynamic>> getProfileConfig(String profileId) async {
    final content = await ProfileVault.instance.readText(profileId);
    // Parse in the native core directly from memory. This preserves Mihomo's
    // exact config semantics without creating a plaintext YAML file.
    late Map<String, dynamic> configMap;
    try {
      final service = clashLibHandler;
      configMap = service == null
          ? await clashCore.getConfigContent(content)
          : await service.getConfigContent(content);
    } catch (error) {
      final message = error.toString();
      final unavailable = message.contains('CORE_METHOD_UNAVAILABLE') ||
          message.contains('unsupported action method');
      if (!unavailable) rethrow;
      commonPrint.log(
        'Native core does not support getConfigContent; using secure in-memory YAML fallback.',
      );
      configMap = parseProfileYaml(content);
    }
    if (configMap.containsKey("rule")) {
      configMap["rules"] = configMap["rule"];
    }
    configMap.remove("rule");
    return configMap;
  }

  Future<Map<String, dynamic>> handleEvaluate(
    Map<String, dynamic> config,
  ) async {
    final currentScript = globalState.config.scriptProps.currentScript;
    if (currentScript == null) {
      return config;
    }
    if (config["proxy-providers"] == null) {
      config["proxy-providers"] = {};
    }
    final configJs = json.encode(config);
    final runtime = getJavascriptRuntime();
    final res = await runtime.evaluateAsync("""
      ${currentScript.content}
      main($configJs)
    """);
    if (res.isError) {
      throw res.stringResult;
    }
    final value = switch (res.rawResult is Pointer) {
      true => runtime.convertValue<Map<String, dynamic>>(res),
      false => Map<String, dynamic>.from(res.rawResult),
    };
    return value ?? config;
  }
}

final globalState = GlobalState();

class DetectionState {
  static DetectionState? _instance;
  final Future<Result<IpInfo?>> Function(CancelToken) _lookup;
  final ({bool initialized, Object? identity}) Function() _readContext;
  final Duration debounceDuration;
  Timer? _startTimer;
  int _generation = 0;
  bool _disposed = false;
  CancelToken? cancelToken;

  final state = ValueNotifier<NetworkDetectionState>(
    const NetworkDetectionState(
      isTesting: false,
      isLoading: true,
      ipInfo: null,
    ),
  );

  DetectionState._internal()
      : _lookup = ((token) => request.checkIp(cancelToken: token)),
        _readContext = _currentContext,
        debounceDuration = const Duration(milliseconds: 1200);

  @visibleForTesting
  DetectionState.forTesting({
    required Future<Result<IpInfo?>> Function(CancelToken) lookup,
    required ({bool initialized, Object? identity}) Function() readContext,
    this.debounceDuration = Duration.zero,
  })  : _lookup = lookup,
        _readContext = readContext;

  factory DetectionState() {
    _instance ??= DetectionState._internal();
    return _instance!;
  }

  static ({bool initialized, Object? identity}) _currentContext() {
    final app = globalState.appState;
    if (!app.isInit) return (initialized: false, identity: null);
    return (
      initialized: true,
      identity: (
        app.runTime != null,
        globalState.startTime,
        app.checkIpNum,
        globalState.config.currentProfileId,
        globalState.config.patchClashConfig.mode,
        jsonEncode(globalState.config.currentProfile?.selectedMap ?? {}),
        jsonEncode(app.groups.map((group) => [group.name, group.now]).toList()),
        globalState.isCoreSwitchingNotifier.value,
      ),
    );
  }

  void startCheck() {
    if (_disposed) return;
    // Invalidate immediately, not after the debounce: a result for the old
    // connection must not flash on screen while the new check is queued.
    final generation = _invalidate();
    state.value = state.value.copyWith(
      isTesting: false,
      isLoading: true,
      ipInfo: null,
    );
    _startTimer = Timer(
      debounceDuration,
      () => unawaited(_checkIp(generation)),
    );
  }

  @visibleForTesting
  Future<void> checkNow() => _checkIp(_invalidate());

  int _invalidate() {
    _generation++;
    _startTimer?.cancel();
    _startTimer = null;
    cancelToken?.cancel('IP lookup superseded');
    cancelToken = null;
    return _generation;
  }

  Future<void> _checkIp(int generation) async {
    if (_disposed || generation != _generation) return;
    final context = _readContext();
    if (!context.initialized) {
      state.value = state.value.copyWith(
        isTesting: false,
        isLoading: false,
        ipInfo: null,
      );
      return;
    }
    final token = CancelToken();
    cancelToken = token;
    state.value = state.value.copyWith(
      isTesting: true,
      isLoading: true,
      ipInfo: null,
    );
    IpInfo? ipInfo;
    try {
      final result = await _lookup(token);
      if (!token.isCancelled && result.isSuccess) ipInfo = result.data;
    } catch (_) {
      // Failure must leave the card retryable, including unexpected adapters.
    } finally {
      if (!_disposed && generation == _generation) {
        final stillCurrent = context == _readContext();
        cancelToken = null;
        state.value = state.value.copyWith(
          isTesting: false,
          isLoading: false,
          ipInfo: stillCurrent && !token.isCancelled ? ipInfo : null,
        );
      }
    }
  }

  void dispose() {
    _disposed = true;
    _invalidate();
    state.dispose();
  }
}

final detectionState = DetectionState();
