import 'package:fl_clash/manager/android_rotation_policy.dart';
import 'package:fl_clash/fcboard/features/notice/providers/notice_bootstrap.dart';
import 'package:fl_clash/fcboard/core/content_locale.dart';
import 'package:fl_clash/providers/config.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/plugins/tile.dart';
import 'package:fl_clash/plugins/vpn.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/fcboard/config/fcboard_config.dart';
import 'package:fl_clash/fcboard/config/utils/theme_config_loader.dart';
import 'package:fl_clash/fcboard/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:desktop_webview_window/desktop_webview_window.dart';

import 'application.dart';
import 'fcboard/features/shared/widgets/privacy_gate.dart';
import 'clash/core.dart';
import 'clash/lib.dart';
import 'common/common.dart';
import 'common/boot_diag.dart';
import 'common/desktop_shared_preferences_store.dart';
import 'common/macos_startup_diagnostics.dart';
import 'enum/enum.dart';
import 'security/profile_vault.dart';
import 'models/models.dart';
import 'models/core.dart' as core_models;
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/infrastructure/infrastructure.dart';
import 'package:fl_clash/fcboard/infrastructure/cache/content_cache_scope.dart';
import 'package:fl_clash/fcboard/services/services.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:webview_win_floating/webview_plugin.dart';

Future<void> main(List<String> args) async {
  if ((Platform.isWindows || Platform.isLinux || Platform.isMacOS) &&
      runWebViewTitleBarWidget(args)) {
    return;
  }

  globalState.isService = false;
  WidgetsFlutterBinding.ensureInitialized();
  MacOSStartupDiagnostics.armFirstFrameWatchdog();
  unawaited(bootDiagLog('main entered'));
  if (Platform.isWindows || Platform.isLinux) {
    WindowsWebViewPlatform.registerWith();
    unawaited(bootDiagLog('Desktop floating WebViewPlatform registered'));
  }
  BrandedDesktopSharedPreferencesStore.registerIfNeeded();
  unawaited(bootDiagLog('SharedPreferences store registered'));
  await ProfileVault.instance.clearAllRuntimeProviders();
  final profileMigrationTask =
      ProfileVault.instance.migrateAllLegacyProfiles().catchError(
    (Object error) {
      unawaited(bootDiagLog('legacy profile migration failed: $error'));
    },
  );
  const previewMode = bool.fromEnvironment('APP_PREVIEW_MODE');

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    unawaited(
      bootDiagLog(
        'FlutterError: ${SensitiveMasker.maskText(details.exceptionAsString())}',
      ),
    );
    debugPrint('[FlutterError] ${details.exceptionAsString()}');
    if (details.stack != null) {
      debugPrintStack(
        stackTrace: details.stack,
        label: '[FlutterError Stack]',
      );
    }
  };
  if (previewMode) {
    ErrorWidget.builder = (FlutterErrorDetails details) {
      debugPrint('[PreviewMode ErrorWidget] ${details.exceptionAsString()}');
      if (details.stack != null) {
        debugPrintStack(
          stackTrace: details.stack,
          label: '[PreviewMode ErrorWidget Stack]',
        );
      }
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Material(
          color: const Color(0xFFF7F9FC),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE1E6EF)),
                ),
                child: Text(
                  'Preview mode skipped a widget error.\n\n${details.exceptionAsString()}',
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    };
  }

  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(
      bootDiagLog('PlatformError: ${SensitiveMasker.maskText(error)}'),
    );
    debugPrint('[PlatformError] $error');
    debugPrintStack(stackTrace: stack, label: '[PlatformError Stack]');
    return false;
  };

  // Flux: read initial auth state once before runApp
  final prefs = await SharedPreferences.getInstance();
  unawaited(bootDiagLog('SharedPreferences loaded'));
  final initialHasToken = (prefs.getString('xboard_token') ?? '').isNotEmpty;
  final initialStorage = SharedPrefsStorage(prefs);
  final initialSnapshot = await _loadInitialUserSnapshot(
    initialStorage,
    initialHasToken: initialHasToken,
  );

  int? version;
  Future<void>? appInitialization;
  var appStateInitialized = false;
  try {
    final fastInitResult = await Future.wait([
      _initializeFCboardServicesWithPrefs(prefs),
      system.version,
    ]).timeout(const Duration(seconds: 15));

    version = fastInitResult[1] as int;

    await system.detectTV().timeout(const Duration(seconds: 3));
    final initTask = globalState.initApp(version);
    appInitialization = initTask;
    await initTask.timeout(const Duration(seconds: 15));
    appStateInitialized = true;
    // 优先加载缓存节点，避免启动时短暂显示"暂无可用节点"
    _loadCachedGroups(prefs);
    if (android != null) {
      await android!.init().timeout(const Duration(seconds: 10));
    }
    if (window != null) {
      await window!.init(version).timeout(const Duration(seconds: 15));
    }
    unawaited(bootDiagLog('window.init complete'));
  } catch (e, stack) {
    unawaited(bootDiagLog('startup init exception: $e'));
    debugPrint('[Main] 启动初始化异常: $e');
    debugPrintStack(stackTrace: stack);
    // 出错了也继续跑 runApp()，避免原生 splash 永久卡死
    version ??= await system.version.timeout(
      const Duration(seconds: 3),
      onTimeout: () => 0,
    );
    try {
      final fallbackTask = appInitialization ?? globalState.initApp(version);
      appInitialization = fallbackTask;
      await fallbackTask.timeout(const Duration(seconds: 10));
      appStateInitialized = true;
    } catch (fallbackError, fallbackStack) {
      unawaited(
        bootDiagLog('fallback app initialization failed: $fallbackError'),
      );
      debugPrint('[Main] 兜底应用初始化失败: $fallbackError');
      debugPrintStack(stackTrace: fallbackStack);
    }
    _loadCachedGroups(prefs);
  }
  if (appStateInitialized) {
    unawaited(
      profileMigrationTask
          .then((_) {
            // Read the IDs at execution time so a profile imported while the
            // legacy migration is finishing cannot be mistaken for an orphan.
            final retainedProfileIds = globalState.config.profiles
                .map((profile) => profile.id)
                .toSet();
            final currentProfileId = globalState.config.currentProfileId;
            if (currentProfileId != null) {
              retainedProfileIds.add(currentProfileId);
            }
            return ProfileVault.instance.pruneOrphanedProfiles(
              retainedProfileIds,
              // Startup maintenance runs beside normal initialization. A
              // grace period protects a newly written profile before its
              // metadata transaction has completed.
              minimumOrphanAge: const Duration(hours: 1),
            );
          })
          .then(
            (removed) => bootDiagLog(
              'profile cache startup cleanup removed $removed orphaned items',
            ),
          )
          .catchError((Object error) {
            unawaited(
                bootDiagLog('profile cache startup cleanup failed: $error'));
          }),
    );
  }
  unawaited(MacOSStartupDiagnostics.captureRendererInfo());

  HttpOverrides.global = FastcatHttpOverrides();
  WidgetsBinding.instance.addObserver(AppLifecycleObserver());

  final noticeLocale = appStateInitialized
      ? fcboardContentLocale(globalState.config.appSetting.locale)
      : 'en-US';
  final legacyNoticeScope = initialSnapshot.cacheScope == null
      ? null
      : '${initialSnapshot.cacheScope}:$noticeLocale';
  final initialNotices = initialHasToken
      ? await loadNoticeBootstrap(
          prefs: prefs,
          email: initialSnapshot.displayEmail,
          locale: noticeLocale,
          legacyScope: legacyNoticeScope)
      : null;

  runApp(ProviderScope(
    overrides: [
      initialNoticeBootstrapProvider.overrideWithValue(initialNotices),
      initialTokenProvider.overrideWithValue(initialHasToken),
      initialUserSnapshotProvider.overrideWithValue(initialSnapshot),
      storageProvider.overrideWith((ref) => initialStorage),
      userInfoProvider.overrideWith((ref) => initialSnapshot.userInfo),
      subscriptionInfoProvider.overrideWith(
        (ref) => initialSnapshot.subscriptionInfo,
      ),
    ],
    child: Consumer(builder: (context, ref, _) {
      final locale =
          ref.watch(appSettingProvider.select((state) => state.locale));
      final gate = PrivacyGate(
        preferences: prefs,
        localeTag: locale,
        child: const Application(),
      );
      return Platform.isAndroid && !system.isTV
          ? AndroidRotationPolicy(child: gate)
          : gate;
    }),
  ));
  unawaited(bootDiagLog('runApp called'));
}

Future<InitialUserSnapshot> _loadInitialUserSnapshot(
  StorageInterface storage, {
  required bool initialHasToken,
}) async {
  if (!initialHasToken) return const InitialUserSnapshot();

  final storageService = FCboardStorageService(storage);
  final token = (await storage.getString('xboard_token')).dataOrNull;
  final scope = ContentCacheScope.accountForToken(token);
  if (scope == null) return const InitialUserSnapshot();
  String? email;
  DomainUser? userInfo;
  DomainSubscription? subscriptionInfo;

  await Future.wait([
    () async {
      try {
        email = (await storageService.getUserEmail(scope: scope)).dataOrNull;
      } catch (_) {}
    }(),
    () async {
      try {
        userInfo =
            (await storageService.getDomainUser(scope: scope)).dataOrNull;
      } catch (_) {}
    }(),
    () async {
      try {
        subscriptionInfo =
            (await storageService.getDomainSubscription(scope: scope))
                .dataOrNull;
      } catch (_) {}
    }(),
  ]);

  return InitialUserSnapshot(
    cacheScope: scope,
    email: email,
    userInfo: userInfo,
    subscriptionInfo: subscriptionInfo,
  );
}

/// 从 SharedPreferences 恢复缓存的节点列表
void _loadCachedGroups(SharedPreferences prefs) {
  try {
    final cachedGroups = prefs.getString('cached_groups');
    if (cachedGroups != null) {
      final list = jsonDecode(cachedGroups) as List;
      final groups =
          list.map((e) => Group.fromJson(e as Map<String, dynamic>)).toList();
      globalState.appState = globalState.appState.copyWith(groups: groups);
    }
  } catch (_) {}
}

/// Initialize FCboard services using a pre-fetched SharedPreferences instance
/// to avoid a duplicate native call.
Future<void> _initializeFCboardServicesWithPrefs(SharedPreferences prefs) async {
  try {
    print('[Main] 开始初始化FCboard配置模块...');

    final themeColor = await ThemeConfigLoader.loadThemeColor();
    globalState.configuredThemeColor = Color(themeColor);
    final configSettings = await ConfigFileLoader.loadFromFile();
    print('[Main] FCboard 配置文件加载成功');

    await _loadSecurityConfig();
    print('[Main] 安全配置加载成功');

    await FCboardConfig.initialize(settings: configSettings);
    print('[Main] FCboard配置模块初始化成功');
    print('[Main] SDK 将在应用启动后由 fcboardSdkProvider 初始化');
  } catch (e) {
    print('[Main] FCboard服务初始化失败: $e');
    // 不 rethrow：runApp() 必须执行，初始化失败由 initializationProvider 兜底
  }
}

Future<void> _loadSecurityConfig() async {
  try {
    final certConfig = await ConfigFileLoaderHelper.getCertificateConfig();
    final certPath = certConfig['path'] as String?;
    final certEnabled = certConfig['enabled'] as bool? ?? true;

    if (certEnabled && certPath != null && certPath.isNotEmpty) {
      DomainRacingService.setCertificatePath(certPath);
      print('[Main] 证书路径配置: $certPath');
    }
  } catch (e) {
    print('[Main] 加载安全配置失败（使用默认值）: $e');
  }
}

class AppLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.detached) {
      FCboardSDK.instance.dispose();
      print('应用生命周期状态改变: $state, 所有服务资源已释放。');
    }
  }
}

@pragma('vm:entry-point')
Future<void> _service(List<String> flags) async {
  globalState.isService = true;
  WidgetsFlutterBinding.ensureInitialized();
  final quickStart = flags.contains("quick");
  AndroidVpnOptions? recoveryVpnOptions;
  for (final flag in flags) {
    if (!flag.startsWith('vpn-options=')) continue;
    try {
      final encoded = flag.substring('vpn-options='.length);
      final decoded = utf8.decode(base64.decode(encoded));
      recoveryVpnOptions = AndroidVpnOptions.fromJson(
        json.decode(decoded) as Map<String, dynamic>,
      );
    } catch (error) {
      debugPrint('Unable to decode persisted VPN options: $error');
    }
  }
  final clashLibHandler = ClashLibHandler();
  await globalState.init();

  tile?.addListener(
    _TileListenerWithService(
      onStop: () async {
        await app?.tip(appLocalizations.stopVpn);
        try {
          if (!await clashLibHandler.stopListener()) {
            debugPrint('Core rejected listener stop');
          }
        } catch (error) {
          debugPrint('Core listener stop failed: $error');
        } finally {
          await vpn?.stop();
        }
      },
    ),
  );

  vpn?.handleGetStartForegroundParams = () {
    final traffic = clashLibHandler.getTraffic();
    final startedAt = clashLibHandler.getRunTime();
    return json.encode({
      'title': localizedAppNameForLocale(
        fcboardContentLocale(globalState.config.appSetting.locale),
      ),
      'content': '↑ ${traffic.up.show}/s   ↓ ${traffic.down.show}/s',
      'status': appLocalizations.connected,
      'stopLabel': appLocalizations.trayDisconnect,
      'connectedAt': startedAt?.millisecondsSinceEpoch,
    });
  };

  vpn?.handleHeartbeat = () {
    try {
      final runTime = clashLibHandler.getRunTime();
      final totalTraffic = clashLibHandler.getTotalTraffic(true);
      return <String, Object?>{
        'healthy': runTime != null,
        'runtime': runTime?.millisecondsSinceEpoch,
        'trafficTotal': totalTraffic.up.value + totalTraffic.down.value,
      };
    } catch (error) {
      debugPrint('VPN heartbeat failed: $error');
      return const <String, Object?>{'healthy': false};
    }
  };

  vpn?.handlePhysicalPathChanged = () async {
    final action = core_models.Action(
      id: 'vpn-path-${DateTime.now().microsecondsSinceEpoch}',
      method: ActionMethod.clearNetworkCaches,
      data: null,
    );
    await clashLibHandler.invokeAction(json.encode(action));
  };

  vpn?.handleRecoverDataPlane = () async {
    try {
      final closeConnections = core_models.Action(
        id: 'vpn-dataplane-close-${DateTime.now().microsecondsSinceEpoch}',
        method: ActionMethod.closeConnections,
        data: null,
      );
      final clearCaches = core_models.Action(
        id: 'vpn-dataplane-cache-${DateTime.now().microsecondsSinceEpoch}',
        method: ActionMethod.clearNetworkCaches,
        data: null,
      );
      await clashLibHandler
          .invokeAction(json.encode(closeConnections))
          .timeout(const Duration(seconds: 2));
      await clashLibHandler
          .invokeAction(json.encode(clearCaches))
          .timeout(const Duration(seconds: 2));
      return true;
    } catch (error) {
      debugPrint('VPN data-plane soft recovery failed: $error');
      return false;
    }
  };

  vpn?.handlePrepareRecovery = () async {
    try {
      final action = core_models.Action(
        id: 'vpn-recovery-${DateTime.now().microsecondsSinceEpoch}',
        method: ActionMethod.shutdown,
        data: null,
      );
      await clashLibHandler
          .invokeAction(json.encode(action))
          .timeout(const Duration(seconds: 2));
      return true;
    } catch (error) {
      debugPrint('Core shutdown before VPN recovery failed: $error');
      return false;
    }
  };

  vpn?.addListener(
    _VpnListenerWithService(
      onDnsChanged: (String dns) {
        print("handle dns $dns");
        clashLibHandler.updateDns(dns);
      },
    ),
  );
  void Function()? closeMainIpc;
  void attachMain() {
    closeMainIpc?.call();
    closeMainIpc = _handleMainIpc(clashLibHandler);
  }

  vpn?.handleAttachMain = attachMain;
  attachMain();
  if (quickStart) {
    commonPrint.log("quick start");
    Future(() async {
      var stage = 'profile';
      try {
        if (globalState.config.currentProfile == null) {
          throw StateError('Missing current profile');
        }
        final homeDirPath = await appPath.homeDirPath;
        final version = await system.version;
        final clashConfig = globalState.config.patchClashConfig.copyWith.tun(
          enable: true,
        );
        await ClashCore.initGeo(validate: false);
        final params = await globalState.getSetupParams(
          pathConfig: clashConfig,
        );
        stage = 'core';
        final res = await clashLibHandler.quickStart(
          InitParams(
            homeDir: homeDirPath,
            version: version,
          ),
          params,
          globalState.getCoreState(),
        );
        if (res.isNotEmpty) throw StateError('Core rejected quick start');
        stage = 'tunnel';
        final started = await vpn?.start(
          recoveryVpnOptions ?? clashLibHandler.getAndroidVpnOptions(),
        );
        if (started != true || !await clashLibHandler.startListener()) {
          throw StateError('Quick VPN recovery did not start its listeners');
        }
      } catch (error, stack) {
        debugPrint('Quick VPN start failed at $stage (${error.runtimeType})');
        await app?.tip(appLocalizations.fcboardNetworkConnectionFailed);
        debugPrintStack(stackTrace: stack);
        await vpn?.stop();
      }
    });
  }
}

void Function()? _handleMainIpc(ClashLibHandler clashLibHandler) {
  final sendPort = IsolateNameServer.lookupPortByName(mainIsolate);
  if (sendPort == null) {
    return null;
  }
  final serviceReceiverPort = ReceivePort();
  serviceReceiverPort.listen((message) async {
    final res = await clashLibHandler.invokeAction(message);
    sendPort.send(res);
  });
  sendPort.send(serviceReceiverPort.sendPort);
  final messageReceiverPort = ReceivePort();
  clashLibHandler.attachMessagePort(
    messageReceiverPort.sendPort.nativePort,
  );
  messageReceiverPort.listen((message) {
    sendPort.send(message);
  });
  return () {
    serviceReceiverPort.close();
    messageReceiverPort.close();
  };
}

@immutable
class _TileListenerWithService with TileListener {
  final Function() _onStop;

  const _TileListenerWithService({
    required Function() onStop,
  }) : _onStop = onStop;

  @override
  void onStop() {
    _onStop();
  }
}

@immutable
class _VpnListenerWithService with VpnListener {
  final Function(String dns) _onDnsChanged;

  const _VpnListenerWithService({
    required Function(String dns) onDnsChanged,
  }) : _onDnsChanged = onDnsChanged;

  @override
  void onDnsChanged(String dns) {
    super.onDnsChanged(dns);
    _onDnsChanged(dns);
  }
}
