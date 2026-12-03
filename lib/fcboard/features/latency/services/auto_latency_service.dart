import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:fl_clash/clash/clash.dart';
import 'latency_foreground_gate.dart';
import 'dart:async';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/fcboard/features/latency/services/mihomo_latency_runner.dart';
// operation_coordinator已废弃，移除相关代码
import 'package:fl_clash/fcboard/core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 初始化文件级日志器
const _logger = FileLogger('auto_latency_service.dart');

class AutoLatencyService with WidgetsBindingObserver {
  static final AutoLatencyService _instance = AutoLatencyService._internal();
  factory AutoLatencyService() => _instance;
  AutoLatencyService._internal();
  Timer? _periodicTimer;
  LatencyForegroundGate? _foregroundGate;
  Timer? _resumeRetryTimer;
  int _resumeGeneration = 0;
  bool get _foregroundReady => _foregroundGate?.allowsTesting ?? false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isServiceActive) return;
    if (state != AppLifecycleState.resumed) {
      _resumeGeneration++;
      _resumeRetryTimer?.cancel();
      _foregroundGate?.pause();
      invalidateLatencyTests();
      _periodicTimer?.cancel();
      _nodeChangeTimer?.cancel();
      _connectionGeneration++;
      _activeProxy = null;
      _activeTestToken = null;
      return;
    }
    unawaited(_resumeAfterCoreReady());
  }

  Future<void> _resumeAfterCoreReady() async {
    final generation = ++_resumeGeneration;
    _resumeRetryTimer?.cancel();
    final gate = _foregroundGate;
    if (gate == null) return;
    final ready = await gate.resume(() async {
      // Yield until the other lifecycle observers have reconciled VPN status.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      for (var attempt = 0; attempt < 4; attempt++) {
        if (!_isServiceActive ||
            WidgetsBinding.instance.lifecycleState !=
                AppLifecycleState.resumed) {
          return false;
        }
        try {
          if (!globalState.isCoreSwitchingNotifier.value) {
            if (Platform.isIOS) {
              final connected = await const MethodChannel('fastcat/vpn')
                  .invokeMethod<bool>('isConnected')
                  .timeout(const Duration(seconds: 3));
              if (connected == true) {
                final groups = await clashCore
                    .getProxiesGroups()
                    .timeout(const Duration(seconds: 3));
                if (groups.isNotEmpty) return true;
              } else if (!globalState.isStart && connected == false) {
                return true; // Offline tests use the isolated probe core.
              }
            } else if (globalState.coreStatusReadyNotifier.value) {
              return true;
            }
          }
        } catch (_) {
          // Readiness failure is not a node timeout; retain the previous RTT.
        }
        if (attempt < 3) {
          await Future<void>.delayed(const Duration(milliseconds: 500));
        }
      }
      return false;
    });
    if (generation != _resumeGeneration ||
        !_isServiceActive ||
        !identical(gate, _foregroundGate)) {
      return;
    }
    if (!ready) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _resumeRetryTimer = Timer(const Duration(seconds: 15), () {
          if (_isServiceActive &&
              WidgetsBinding.instance.lifecycleState ==
                  AppLifecycleState.resumed) {
            unawaited(_resumeAfterCoreReady());
          }
        });
      }
      return;
    }
    _logger.info('前台 VPN 通信就绪，恢复自动测速');
    _startPeriodicTesting();
    await testCurrentNode(forceTest: true);
  }

  String? _lastTestedProxy;
  String? _activeProxy;
  Object? _activeTestToken;
  DateTime? _lastTestTime;
  bool _isServiceActive = false;
  WidgetRef? _ref;
  final Map<String, DateTime> _proxyTestCache = {};
  static const int _cacheMinutes = 2;
  static const Duration _nodeChangeDebounce = Duration(milliseconds: 800);
  static const Duration _periodicInterval = Duration(minutes: 10);
  int _connectionGeneration = 0;

  // 操作协调器已废弃
  // final OperationCoordinator _coordinator = OperationCoordinator();
  void initialize(WidgetRef ref) {
    if (_ref == ref && _isServiceActive) {
      _logger.debug('服务已使用相同ref初始化，跳过重复初始化');
      return;
    }
    _ref = ref;
    if (!_isServiceActive) {
      _isServiceActive = true;
      _foregroundGate = LatencyForegroundGate(
          foreground: WidgetsBinding.instance.lifecycleState == null ||
              WidgetsBinding.instance.lifecycleState ==
                  AppLifecycleState.resumed);
      WidgetsBinding.instance.addObserver(this);
      globalState.coreStatusReadyNotifier.addListener(_handleCoreReady);
      _startPeriodicTesting();
      _logger.info('自动延迟测试服务已启动');
    } else {
      _logger.debug('自动延迟测试服务已激活，更新ref引用');
    }
  }

  void dispose() {
    _resumeGeneration++;
    _resumeRetryTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _foregroundGate?.pause();
    _foregroundGate = null;
    invalidateLatencyTests();
    _periodicTimer?.cancel();
    _periodicTimer = null;
    _nodeChangeTimer?.cancel();
    _nodeChangeTimer = null;
    globalState.coreStatusReadyNotifier.removeListener(_handleCoreReady);
    _isServiceActive = false;
    _ref = null;
    _proxyTestCache.clear();
    _logger.info('自动延迟测试服务已停止');
  }

  bool _ensureServiceActive() {
    if (!_isServiceActive || _ref == null || !_foregroundReady) {
      _logger.warning('服务未激活或ref为空');
      return false;
    }

    if (!globalState.coreStatusReadyNotifier.value ||
        globalState.isCoreSwitchingNotifier.value) {
      _logger.debug('Clash 内核尚未就绪，跳过延迟测试');
      return false;
    }

    if (!_isRefValid()) {
      _logger.warning('Ref已失效，服务不可用');
      return false;
    }

    try {
      final groups = _ref!.read(groupsProvider);
      if (groups.isEmpty) {
        _logger.debug('代理组数据尚未加载，跳过测试');
        return false;
      }

      final config = _ref!.read(patchClashConfigProvider);
      final mode = config.mode;
      if (mode != Mode.global && mode != Mode.rule) {
        _logger.debug('当前模式($mode)不支持延迟测试');
        return false;
      }
    } catch (e) {
      _logger.error('无法获取代理组或配置数据', e);
      return false;
    }
    return true;
  }

  Future<void> testCurrentNode({bool forceTest = false}) async {
    if (!_ensureServiceActive()) {
      return;
    }
    if (!_isRefValid()) {
      _logger.warning('Ref已失效，跳过延迟测试');
      return;
    }
    try {
      final currentProxy = _getCurrentSelectedProxy();
      if (currentProxy == null) {
        _logger.debug('未找到当前代理，跳过测试');
        return;
      }

      // Startup, connection recovery, and node-selection callbacks can arrive
      // together. Never launch a second probe for the same selected node.
      if (_activeProxy == currentProxy.name) return;

      if (!forceTest) {
        if (!_shouldTestProxy(currentProxy.name)) {
          _logger.debug('代理 ${currentProxy.name} 无需重复测试（缓存有效）');
          return;
        }

        if (_lastTestedProxy == currentProxy.name && _lastTestTime != null) {
          final timeSinceLastTest = DateTime.now().difference(_lastTestTime!);
          if (timeSinceLastTest.inSeconds < 5) {
            _logger.debug(
                '代理 ${currentProxy.name} 刚刚测试过(${timeSinceLastTest.inSeconds}s前)，跳过重复测试');
            return;
          }
        }
      }

      _logger.info('开始测试节点延迟: ${currentProxy.name}');
      _activeProxy = currentProxy.name;
      final token = Object();
      _activeTestToken = token;
      final testUrl = _ref!.read(appSettingProvider).testUrl;
      try {
        await testNodeLatency(currentProxy, testUrl);
      } finally {
        if (identical(_activeTestToken, token)) {
          _activeProxy = null;
          _activeTestToken = null;
        }
      }
      if (!_foregroundReady) return;
      _lastTestedProxy = currentProxy.name;
      _lastTestTime = DateTime.now();
      _proxyTestCache[currentProxy.name] = DateTime.now();
      _logger.info('节点延迟测试完成: ${currentProxy.name}');
    } catch (e) {
      _logger.error('延迟测试失败', e);
    }
  }

  Future<void> testProxy(Proxy proxy, {bool forceTest = false}) async {
    if (!_isServiceActive || _ref == null || !_foregroundReady) {
      _logger.warning('服务未激活或ref为空，跳过指定节点测试');
      return;
    }

    if (!globalState.coreStatusReadyNotifier.value ||
        globalState.isCoreSwitchingNotifier.value) {
      _logger.debug('Clash 内核尚未就绪，跳过指定节点延迟测试');
      return;
    }

    if (!_isRefValid()) {
      _logger.warning('Ref已失效，跳过指定节点延迟测试');
      return;
    }

    try {
      if (!forceTest && !_shouldTestProxy(proxy.name)) {
        _logger.debug('指定节点 ${proxy.name} 无需重复测试（缓存有效）');
        return;
      }

      _logger.info('开始测试指定节点延迟: ${proxy.name}');
      final testUrl = _ref!.read(appSettingProvider).testUrl;
      await testNodeLatency(proxy, testUrl);
      _proxyTestCache[proxy.name] = DateTime.now();
      _logger.info('指定节点延迟测试完成: ${proxy.name}');
    } catch (e) {
      _logger.error('指定节点延迟测试失败', e);
    }
  }

  Future<void> testCurrentGroupNodes({
    int maxNodes = 5,
    void Function(String proxyName)? onResult,
    bool includeRecentlyTested = false,
  }) async {
    if (!_ensureServiceActive()) {
      return;
    }
    if (!_isRefValid()) {
      _logger.warning('Ref已失效，跳过批量延迟测试');
      return;
    }
    try {
      final currentGroup = _getCurrentGroup();
      if (currentGroup == null || currentGroup.all.isEmpty) {
        _logger.debug('未找到当前组或组为空，跳过批量测试');
        return;
      }
      final recentlyTested = _lastTestedProxy ?? _activeProxy;
      final nodesToTest = currentGroup.all
          .where((proxy) {
            if (includeRecentlyTested) return true;
            if (proxy.name == recentlyTested || proxy.name == _activeProxy) {
              return false;
            }
            final resolved = globalState.appController
                .getProxyCardState(proxy.name)
                .proxyName;
            return resolved != recentlyTested && resolved != _activeProxy;
          })
          .take(maxNodes)
          .toList();
      _logger.info('AutoLatencyService',
          '开始批量测试当前组 ${currentGroup.name} 的节点，数量: ${nodesToTest.length}');
      _logger.debug('AutoLatencyService',
          '测试节点列表: ${nodesToTest.map((p) => p.name).join(', ')}');
      final testUrl = _ref!.read(appSettingProvider).testUrl;
      await testNodesLatency(nodesToTest, testUrl, onResult);
      _logger.info('批量延迟测试完成');
    } catch (e) {
      _logger.error('批量延迟测试失败', e);
    }
  }

  Timer? _nodeChangeTimer;

  void _handleCoreReady() {
    if (!_isServiceActive || !globalState.coreStatusReadyNotifier.value) return;
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      if (!_isServiceActive || !globalState.coreStatusReadyNotifier.value) {
        return;
      }
      unawaited(testCurrentNode());
    });
  }

  void onNodeChanged() {
    _nodeChangeTimer?.cancel();
    _nodeChangeTimer = Timer(_nodeChangeDebounce, () {
      testCurrentNode();
    });
  }

  void onConnectionStatusChanged(bool isConnected) {
    final generation = ++_connectionGeneration;
    _activeTestToken = null;
    _activeProxy = null;
    if (!isConnected) {
      _nodeChangeTimer?.cancel();
      _nodeChangeTimer = null;
      return;
    }
    Future.delayed(const Duration(seconds: 2), () {
      if (generation != _connectionGeneration) return;
      testCurrentNode(forceTest: true);
    });
  }

  void _startPeriodicTesting() {
    _periodicTimer?.cancel();
    if (!_foregroundReady) return;
    _periodicTimer = Timer.periodic(_periodicInterval, (_) {
      if (_ref == null || !_isRefValid()) return;
      final isConnected = _ref!.read(runTimeProvider) != null;
      if (!isConnected) return;
      testCurrentNode();
    });
  }

  bool _shouldTestProxy(String proxyName) {
    final lastTestTime = _proxyTestCache[proxyName];
    if (lastTestTime == null) {
      return true;
    }
    final now = DateTime.now();
    final timeSinceLastTest = now.difference(lastTestTime);
    final shouldTest = timeSinceLastTest.inMinutes >= _cacheMinutes;
    if (!shouldTest) {
      _logger.debug('代理 $proxyName 缓存有效，距上次测试 ${timeSinceLastTest.inSeconds}s');
    }
    return shouldTest;
  }

  bool _isRefValid() {
    if (_ref == null) return false;
    try {
      _ref!.read(groupsProvider);
      return true;
    } catch (e) {
      if (e.toString().contains('disposed')) {
        _logger.warning('检测到ref已disposed，清理服务状态');
        _ref = null;
        return false;
      }
      return true;
    }
  }

  Proxy? _getCurrentSelectedProxy() {
    if (_ref == null || !_isRefValid()) {
      _logger.warning('ref无效，无法获取当前代理');
      return null;
    }
    try {
      final groups = _ref!.read(groupsProvider);
      final selectedMap = _ref!.read(selectedMapProvider);
      final mode =
          _ref!.read(patchClashConfigProvider.select((state) => state.mode));
      if (groups.isEmpty) {
        _logger.debug('代理组为空，无法获取当前代理');
        return null;
      }
      _logger.debug('当前模式: $mode, 组数量: ${groups.length}', null);

      final currentGroup = _findCurrentGroup(groups, selectedMap, mode);
      if (currentGroup == null || currentGroup.all.isEmpty) {
        _logger.debug('当前组为空或无代理节点');
        return null;
      }

      _logger.debug(
          '找到当前组: ${currentGroup.name}, 类型: ${currentGroup.type}, 节点数: ${currentGroup.all.length}',
          null);

      final selectedProxy =
          _getSelectedProxyFromGroup(currentGroup, selectedMap, groups);
      if (selectedProxy != null) {
        _logger.debug('最终选中的代理: ${selectedProxy.name}');
        return selectedProxy;
      }

      final fallbackProxy = currentGroup.all.first;
      _logger.debug('使用备用代理: ${fallbackProxy.name}');
      return fallbackProxy;
    } catch (e) {
      _logger.error('获取当前代理失败', e);
      return null;
    }
  }

  Group? _findCurrentGroup(
      List<Group> groups, Map<String, String> selectedMap, Mode mode) {
    if (mode == Mode.global) {
      return groups.firstWhere(
        (group) => group.name == GroupName.GLOBAL.name,
        orElse: () => groups.first,
      );
    } else if (mode == Mode.rule) {
      for (final group in groups) {
        if (group.hidden == true || group.name == GroupName.GLOBAL.name) {
          continue;
        }
        final selectedProxyName = selectedMap[group.name];
        if (selectedProxyName != null && selectedProxyName.isNotEmpty) {
          final referencedGroup =
              groups.where((g) => g.name == selectedProxyName).firstOrNull;
          if (referencedGroup != null &&
              referencedGroup.type == GroupType.URLTest) {
            return referencedGroup;
          }
          return group;
        }
      }
      return groups
              .where(
                (group) =>
                    group.hidden != true && group.name != GroupName.GLOBAL.name,
              )
              .firstOrNull ??
          groups.first;
    }
    return null;
  }

  Proxy? _getSelectedProxyFromGroup(
      Group group, Map<String, String> selectedMap, List<Group> allGroups) {
    final selectedProxyName = selectedMap[group.name] ?? '';
    _logger.debug('组 ${group.name} 的选中代理: $selectedProxyName');

    String realNodeName = '';

    if (group.type == GroupType.URLTest || group.type == GroupType.Fallback) {
      realNodeName = group.now?.isNotEmpty == true ? group.now! : '';
      if (realNodeName.isEmpty && group.all.isNotEmpty) {
        realNodeName = group.all.first.name;
        _logger.debug('${group.type}组now为空，使用第一个节点: $realNodeName');
      }
      _logger.debug('${group.type}组当前节点: $realNodeName');
    } else {
      if (selectedProxyName.isNotEmpty) {
        final referencedGroup =
            allGroups.where((g) => g.name == selectedProxyName).firstOrNull;
        if (referencedGroup != null) {
          return _getSelectedProxyFromGroup(
              referencedGroup, selectedMap, allGroups);
        } else {
          final realName = group.getCurrentSelectedName(selectedProxyName);
          if (realName != selectedProxyName &&
              group.all.any((p) => p.name == realName)) {
            realNodeName = realName;
          } else if (group.all.any((p) => p.name == selectedProxyName)) {
            realNodeName = selectedProxyName;
          } else {
            realNodeName = group.all.isNotEmpty ? group.all.first.name : '';
            _logger.debug('选中的代理不存在，使用默认节点: $realNodeName');
          }
        }
      } else {
        realNodeName = group.all.isNotEmpty ? group.all.first.name : '';
        _logger.debug('未选择代理，使用默认节点: $realNodeName');
      }
      _logger.debug('Selector组当前节点: $realNodeName');
    }

    if (realNodeName.isNotEmpty &&
        group.all.any((p) => p.name == realNodeName)) {
      final proxy = group.all.firstWhere((proxy) => proxy.name == realNodeName);
      final isRealProxy = !allGroups.any((g) => g.name == realNodeName);
      if (isRealProxy) {
        _logger.debug('找到真实代理节点: ${proxy.name}');
        return proxy;
      } else {
        _logger.debug('节点 $realNodeName 是组引用，递归查找真实节点');
        final referencedGroup =
            allGroups.firstWhere((g) => g.name == realNodeName);
        return _getSelectedProxyFromGroup(
            referencedGroup, selectedMap, allGroups);
      }
    }

    _logger.debug('未找到有效的代理节点');
    return null;
  }

  Group? _getCurrentGroup() {
    if (_ref == null || !_isRefValid()) return null;
    try {
      final groups = _ref!.read(groupsProvider);
      final selectedMap = _ref!.read(selectedMapProvider);
      final mode =
          _ref!.read(patchClashConfigProvider.select((state) => state.mode));
      if (groups.isEmpty) return null;
      if (mode == Mode.global) {
        return groups.firstWhere(
          (group) => group.name == GroupName.GLOBAL.name,
          orElse: () => groups.first,
        );
      } else if (mode == Mode.rule) {
        for (final group in groups) {
          if (group.hidden == true) continue;
          if (group.name == GroupName.GLOBAL.name) continue;
          final selectedProxyName = selectedMap[group.name];
          if (selectedProxyName != null && selectedProxyName.isNotEmpty) {
            return group;
          }
        }
        return groups.firstWhere(
          (group) =>
              group.hidden != true && group.name != GroupName.GLOBAL.name,
          orElse: () => groups.first,
        );
      }
      return null;
    } catch (e) {
      _logger.error('获取当前组失败', e);
      return null;
    }
  }
}

final autoLatencyService = AutoLatencyService();
