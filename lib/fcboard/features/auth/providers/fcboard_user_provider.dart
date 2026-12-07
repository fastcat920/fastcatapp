import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/fcboard/features/settings/utils/account_routing_store.dart';
import 'package:fl_clash/fcboard/features/auth/utils/customer_service_helper.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/fcboard/features/auth/auth.dart';
import 'package:fl_clash/fcboard/services/services.dart';
import 'package:fl_clash/fcboard/features/profile/providers/profile_import_provider.dart';
import 'package:fl_clash/fcboard/core/core.dart';
import 'package:fl_clash/fcboard/domain/domain.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart'
    hide FCboardException;
import 'package:fl_clash/fcboard/adapter/state/user_state.dart';
import 'package:fl_clash/fcboard/adapter/state/subscription_state.dart';
import 'package:fl_clash/fcboard/adapter/state/plan_state.dart';
import 'package:fl_clash/fcboard/adapter/state/order_state.dart';
import 'package:fl_clash/fcboard/features/initialization/initialization.dart';
import 'package:fl_clash/fcboard/config/fcboard_config.dart';
import 'package:fl_clash/fcboard/config/gateway_config.dart';
import 'package:fl_clash/common/sensitive_masker.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/fcboard/features/subscription/services/subscription_guard_service.dart';
import 'package:fl_clash/fcboard/features/invite/providers/referral_program_provider.dart';
import 'package:fl_clash/fcboard/utils/backend_message_mapper.dart';
import 'package:fl_clash/fcboard/features/connectivity/connectivity.dart';
import 'package:fl_clash/fcboard/features/notice/providers/notice_provider.dart';
import 'package:fl_clash/security/profile_vault.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/common/serial_operation_queue.dart';
import 'package:fl_clash/services/connection_subscription_policy.dart';
import 'package:fl_clash/fcboard/infrastructure/cache/content_cache_scope.dart';
import 'session_epoch_provider.dart';
import 'package:tgo_widget/tgo_widget.dart';

// 初始化文件级日志器
const _logger = FileLogger('fcboard_user_provider.dart');

class LogoutProtectedException implements Exception {
  const LogoutProtectedException();

  @override
  String toString() => 'Logout is protected while the service is unavailable';
}

// main() 中 runApp 前读取的初始 token 状态，通过 ProviderScope.overrides 注入
// 默认 false，override 后为实际值
final initialTokenProvider = Provider<bool>((_) => false);

class InitialUserSnapshot {
  final String? email;
  final DomainUser? userInfo;
  final DomainSubscription? subscriptionInfo;
  final String? cacheScope;

  const InitialUserSnapshot({
    this.email,
    this.userInfo,
    this.subscriptionInfo,
    this.cacheScope,
  });

  String? get displayEmail {
    if (email?.isNotEmpty == true) return email;
    if (userInfo?.email.isNotEmpty == true) return userInfo?.email;
    if (subscriptionInfo?.email.isNotEmpty == true) {
      return subscriptionInfo?.email;
    }
    return null;
  }
}

final initialUserSnapshotProvider =
    Provider<InitialUserSnapshot>((_) => const InitialUserSnapshot());

// 使用领域模型
final userInfoProvider = StateProvider<DomainUser?>((ref) => null);
final subscriptionInfoProvider =
    StateProvider<DomainSubscription?>((ref) => null);
final userUIStateProvider = StateProvider<UIState>((ref) => const UIState());

class FCboardUserAuthNotifier extends Notifier<UserAuthState> {
  late final FCboardStorageService _storageService;
  bool _hasRetriedWithNewDomain = false;
  bool _isEnsuringUserSnapshot = false;
  Future<DomainSubscription?>? _accountRefreshFuture;
  Future<bool>? _connectionSubscriptionRefresh;
  DomainSubscription? _verifiedSubscription;
  Stopwatch? _subscriptionVerificationAge;
  int _authGeneration = 0;
  bool _isTokenExpiryActive = false;
  bool _isDisconnectingExpiredSession = false;
  String? _automaticSubscriptionImportKey;
  String? _cacheScope;
  bool _disposed = false;
  final _tokenWrites = SerialOperationQueue();
  Future<void>? _logoutFuture;
  bool _loginPending = false;
  bool _sessionClosing = false;

  int _nextAuthGeneration() {
    _accountRefreshFuture = null;
    _connectionSubscriptionRefresh = null;
    _verifiedSubscription = null;
    _subscriptionVerificationAge = null;
    _isEnsuringUserSnapshot = false;
    final generation = ++_authGeneration;
    ref.read(sessionEpochProvider.notifier).state++;
    return generation;
  }

  bool _isAuthGenerationActive(int generation) =>
      !_disposed && !_sessionClosing && generation == _authGeneration;

  Future<bool> _persistUser(DomainUser user, int generation) async {
    if (!_isAuthGenerationActive(generation)) return false;
    final scope = _cacheScope ?? await ContentCacheScope.account();
    if (!_isAuthGenerationActive(generation)) return false;
    if (scope != null) {
      await _storageService.saveDomainUser(user, scope: scope);
    }
    return _isAuthGenerationActive(generation);
  }

  Future<DomainSubscription?> _saveFetchedSubscription(
      SubscriptionModel response, int generation) async {
    if (!_isAuthGenerationActive(generation)) return null;
    final age = Stopwatch()..start();
    final fetched = _mapSubscription(response);
    final subscription = _mergeSubscriptionWithCache(fetched);
    final scope = _cacheScope ?? await ContentCacheScope.account();
    if (!_isAuthGenerationActive(generation)) return null;
    if (scope != null) {
      await _storageService.saveDomainSubscription(subscription, scope: scope);
    }
    if (!_isAuthGenerationActive(generation)) return null;
    // Fields filled in from a saved plan do not establish a fresh entitlement.
    final complete = fetched.planId > 0 &&
        fetched.transferLimit > 0 &&
        response.u != null &&
        response.d != null &&
        fetched.uploadedBytes >= 0 &&
        fetched.downloadedBytes >= 0 &&
        fetched.expiredAt == subscription.expiredAt;
    _verifiedSubscription = complete ? subscription : null;
    _subscriptionVerificationAge = complete ? age : null;
    ref.read(subscriptionInfoProvider.notifier).state = subscription;
    return subscription;
  }

  bool get canCheckConnectionSubscription =>
      state.isAuthenticated &&
      !_isTokenExpiryActive &&
      _isAuthGenerationActive(_authGeneration);

  bool get canReuseSubscriptionForConnect {
    if (!canCheckConnectionSubscription || state.userInfo?.banned == true) {
      return false;
    }
    final subscription = ref.read(subscriptionInfoProvider);
    if (subscription == null ||
        !identical(subscription, _verifiedSubscription)) {
      return false;
    }
    final profileExpiry =
        ref.read(currentProfileProvider)?.subscriptionInfo?.expire;
    return canReuseVerifiedSubscription(
      verificationAge: _subscriptionVerificationAge?.elapsed,
      now: DateTime.now(),
      transferLimit: subscription.transferLimit,
      usedBytes: subscription.totalUsedBytes,
      expiresAt: subscription.expiredAt ??
          (profileExpiry != null && profileExpiry > 0
              ? DateTime.fromMillisecondsSinceEpoch(profileExpiry * 1000)
              : null),
      nextResetAt: subscription.nextResetAt,
    );
  }

  @override
  UserAuthState build() {
    _storageService = ref.read(storageServiceProvider);
    // Flux 式：main() 已在 runApp 前同步读出 token，直接设置初始状态
    // isInitialized = true 从第一帧起就成立，spinner 永远不会出现
    final hasToken = ref.read(initialTokenProvider);
    final initialSnapshot = ref.read(initialUserSnapshotProvider);
    _cacheScope = initialSnapshot.cacheScope;
    ref.onDispose(() => _disposed = true);

    // Token 过期提示存在期间，如果外部入口（托盘、快捷开关等）重新建立连接，
    // 立即再次断开，避免失效会话继续使用代理。
    ref.listen(runTimeProvider, (_, next) {
      if (_isTokenExpiryActive && next != null) {
        unawaited(_disconnectExpiredSession());
      }
    });

    // The SDK emits only confirmed failures of the current account session.
    final sub = FCboardAuthEvents.onUnauthorized.listen((event) {
      if (_disposed ||
          _sessionClosing ||
          !FCboardSDK.instance.isInitialized ||
          FCboardSDK.instance.httpService.tokenManager
                  ?.isCurrentSession(event.sessionIdentity) !=
              true) {
        return;
      }
      if (state.isAuthenticated) {
        final code = switch (event.reason) {
          AuthFailureReason.deviceKickedByNewLogin =>
            SessionTerminationCode.deviceKickedByNewLogin,
          AuthFailureReason.deviceRevoked =>
            SessionTerminationCode.deviceRevoked,
          AuthFailureReason.deviceSessionExpired =>
            SessionTerminationCode.deviceSessionExpired,
          AuthFailureReason.tokenExpired => SessionTerminationCode.tokenExpired,
          AuthFailureReason.unauthorized => SessionTerminationCode.tokenExpired,
        };
        _logger.warning(
          'SDK 检测到认证失败: code=${event.code ?? code}, reason=${event.reason}',
        );
        _showTokenExpiredDialog(code: code);
      }
    });
    ref.onDispose(sub.cancel);

    return UserAuthState(
      isAuthenticated: hasToken,
      isInitialized: true,
      email: hasToken ? initialSnapshot.displayEmail : null,
      userInfo: hasToken ? initialSnapshot.userInfo : null,
      subscriptionInfo: hasToken ? initialSnapshot.subscriptionInfo : null,
    );
  }

  Future<bool> quickAuth() async {
    // isInitialized 已在 build() 中设为 true，无需再次设置
    // 只根据当前认证状态启动后台任务
    if (state.isAuthenticated) {
      _logger.info('quickAuth：有 token，启动后台数据加载和 token 验证');
      final generation = _authGeneration;
      _loadCachedDataInBackground(generation);
      _backgroundTokenValidation(generation);
      return true;
    } else {
      _logger.info('quickAuth：无 token，留在登录页');
      return false;
    }
  }

  /// 后台并行加载缓存数据（不阻塞路由决策）
  ///
  /// email / userInfo / subscriptionInfo 只影响 UI 展示，不影响路由，
  /// 因此在 isInitialized=true 之后异步加载，不阻塞 loading 页面消失。
  void _loadCachedDataInBackground(int generation) {
    Future(() async {
      final scope = _cacheScope ?? await ContentCacheScope.account();
      if (scope == null || !_isAuthGenerationActive(generation)) return;
      String? email;
      DomainUser? userInfo;
      DomainSubscription? subscriptionInfo;

      // 三个读取并行执行，各自独立容错
      await Future.wait([
        () async {
          try {
            final result = await _storageService
                .getUserEmail(scope: scope)
                .timeout(const Duration(seconds: 3));
            email = result.dataOrNull;
          } catch (_) {}
        }(),
        () async {
          try {
            final result = await _storageService
                .getDomainUser(scope: scope)
                .timeout(const Duration(seconds: 3));
            userInfo = result.dataOrNull;
          } catch (_) {}
        }(),
        () async {
          try {
            final result = await _storageService
                .getDomainSubscription(scope: scope)
                .timeout(const Duration(seconds: 3));
            subscriptionInfo = result.dataOrNull;
          } catch (_) {}
        }(),
      ]);

      if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
        _logger.info('后台缓存加载取消：认证会话已变化');
        return;
      }

      _applyCachedUserSnapshot(
        email: email,
        userInfo: userInfo,
        subscriptionInfo: subscriptionInfo,
        allowInitialImport: true,
      );

      _logger.info('后台缓存数据加载完成: email=${SensitiveMasker.maskText(email)}');
    });
  }

  Future<void> ensureUserSnapshotLoaded() async {
    if (!state.isAuthenticated || _isEnsuringUserSnapshot) {
      return;
    }

    final hasDisplaySnapshot = (state.email?.isNotEmpty == true ||
            ref.read(userInfoProvider)?.email.isNotEmpty == true ||
            ref.read(subscriptionInfoProvider)?.email.isNotEmpty == true) &&
        (ref.read(subscriptionInfoProvider)?.planName?.trim().isNotEmpty ==
                true ||
            state.subscriptionInfo?.planName?.trim().isNotEmpty == true);

    _isEnsuringUserSnapshot = true;
    final generation = _authGeneration;
    try {
      final scope = _cacheScope ?? await ContentCacheScope.account();
      if (scope == null || !_isAuthGenerationActive(generation)) return;
      String? cachedEmail;
      DomainUser? cachedUser;
      DomainSubscription? cachedSubscription;

      await Future.wait([
        () async {
          try {
            final result = await _storageService
                .getUserEmail(scope: scope)
                .timeout(const Duration(seconds: 3));
            cachedEmail = result.dataOrNull;
          } catch (_) {}
        }(),
        () async {
          try {
            final result = await _storageService
                .getDomainUser(scope: scope)
                .timeout(const Duration(seconds: 3));
            cachedUser = result.dataOrNull;
          } catch (_) {}
        }(),
        () async {
          try {
            final result = await _storageService
                .getDomainSubscription(scope: scope)
                .timeout(const Duration(seconds: 3));
            cachedSubscription = result.dataOrNull;
          } catch (_) {}
        }(),
      ]);

      if (_isAuthGenerationActive(generation) && state.isAuthenticated) {
        _applyCachedUserSnapshot(
          email: cachedEmail,
          userInfo: cachedUser,
          subscriptionInfo: cachedSubscription,
          allowInitialImport: false,
        );
      }

      if (!hasDisplaySnapshot &&
          _isAuthGenerationActive(generation) &&
          state.isAuthenticated) {
        unawaited(_refreshUserSnapshotInBackground(generation));
      }
    } finally {
      if (_isAuthGenerationActive(generation)) _isEnsuringUserSnapshot = false;
    }
  }

  void _applyCachedUserSnapshot({
    required String? email,
    required DomainUser? userInfo,
    required DomainSubscription? subscriptionInfo,
    required bool allowInitialImport,
  }) {
    if (email != null || userInfo != null || subscriptionInfo != null) {
      final snapshotEmail = (email?.isNotEmpty == true)
          ? email
          : userInfo?.email.isNotEmpty == true
              ? userInfo?.email
              : subscriptionInfo?.email.isNotEmpty == true
                  ? subscriptionInfo?.email
                  : state.email;
      state = state.copyWith(
        email: snapshotEmail,
        userInfo: userInfo ?? state.userInfo,
        subscriptionInfo: subscriptionInfo ?? state.subscriptionInfo,
      );
    }
    if (userInfo != null) {
      ref.read(userInfoProvider.notifier).state = userInfo;
    }
    if (subscriptionInfo != null) {
      ref.read(subscriptionInfoProvider.notifier).state = subscriptionInfo;
      if (allowInitialImport && subscriptionInfo.subscribeUrl.isNotEmpty) {
        _startPostLoginSubscriptionImport(
          subscriptionInfo.subscribeUrl,
          _authGeneration,
        );
      }
    }
  }

  Future<void> _refreshUserSnapshotInBackground(int generation) async {
    try {
      if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
        return;
      }

      DomainUser? userInfo = ref.read(userInfoProvider) ?? state.userInfo;
      DomainSubscription? subscriptionInfo =
          ref.read(subscriptionInfoProvider) ?? state.subscriptionInfo;

      try {
        clearGetUserInfoCache();
        ref.invalidate(getUserInfoProvider);
        final userModel = await ref.read(getUserInfoProvider.future);
        if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
          return;
        }
        userInfo = _mapUser(userModel);
        if (!await _persistUser(userInfo, generation)) return;
        ref.read(userInfoProvider.notifier).state = userInfo;
      } catch (e) {
        _logger.info('后台刷新用户缓存失败: $e');
      }

      try {
        if (!_isAuthGenerationActive(generation)) return;
        clearGetSubscriptionCache();
        ref.invalidate(getSubscriptionProvider);
        final subscriptionModel =
            await ref.read(getSubscriptionProvider.future);
        if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
          return;
        }
        final refreshed =
            await _saveFetchedSubscription(subscriptionModel, generation);
        if (refreshed == null) return;
        subscriptionInfo = refreshed;
      } catch (e) {
        _logger.info('后台刷新订阅缓存失败: $e');
      }

      if (!_isAuthGenerationActive(generation)) return;
      state = state.copyWith(
        email: userInfo?.email.isNotEmpty == true
            ? userInfo?.email
            : subscriptionInfo?.email.isNotEmpty == true
                ? subscriptionInfo?.email
                : state.email,
        userInfo: userInfo,
        subscriptionInfo: subscriptionInfo,
      );
    } catch (e) {
      _logger.info('后台刷新用户快照异常: $e');
    }
  }

  void _backgroundTokenValidation(int generation) {
    // 等待 SDK 就绪后再验证（最多 20 秒），避免 SDK 未初始化时误判 token 失效
    Future(() async {
      try {
        _logger.info('后台验证：等待 SDK 初始化...');
        const maxWait = Duration(seconds: 20);
        final deadline = DateTime.now().add(maxWait);
        while (!FCboardSDK.instance.isInitialized &&
            DateTime.now().isBefore(deadline)) {
          await Future.delayed(const Duration(seconds: 1));
        }
        if (!FCboardSDK.instance.isInitialized) {
          _logger.info('后台验证：SDK 未就绪（超时），跳过 token 验证');
          return;
        }

        _logger.info('后台验证token有效性...');
        if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
          _logger.info('后台验证取消：认证会话已变化');
          return;
        }
        // 使用 getUserInfo 验证 token
        try {
          await ref.read(getUserInfoProvider.future);
          _logger.info('Token验证成功，静默更新用户数据');
          await _silentUpdateUserData(generation);
        } catch (e) {
          if (!_isAuthGenerationActive(generation)) return;
          final code = sessionTerminationCodeFromError(e);
          if (code != null) {
            _logger.info('Token验证失败（auth错误），显示会话终止提示: $e');
            _showTokenExpiredDialog(code: code);
          } else {
            _logger.info('Token验证失败（网络/其他错误），保持当前登录状态: $e');
          }
        }
      } catch (e) {
        _logger.info('后台token验证异常: $e');
      }
    });
  }

  Future<void> _silentUpdateUserData(int generation) async {
    if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
      _logger.info('静默更新取消：认证会话已变化');
      return;
    }
    try {
      // 强制清除缓存，确保每次启动都获取最新数据
      clearGetSubscriptionCache();
      clearGetUserInfoCache();
      ref.invalidate(getSubscriptionProvider);
      ref.invalidate(getUserInfoProvider);

      // 获取订阅信息
      final subscriptionModel = await ref.read(getSubscriptionProvider.future);
      if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
        _logger.info('静默更新中止：认证会话已变化');
        return;
      }
      DomainUser? userInfoData;

      // 获取用户信息
      try {
        final userModel = await ref.read(getUserInfoProvider.future);
        if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
          _logger.info('静默更新中止：认证会话已变化');
          return;
        }
        userInfoData = _mapUser(userModel);

        if (!await _persistUser(userInfoData, generation)) return;
        ref.read(userInfoProvider.notifier).state = userInfoData;
      } catch (e) {
        _logger.info('静默更新用户信息失败: $e');
      }

      final subscriptionData =
          await _saveFetchedSubscription(subscriptionModel, generation);
      if (subscriptionData == null) return;
      state = state.copyWith(
        email: userInfoData?.email.isNotEmpty == true
            ? userInfoData?.email
            : subscriptionData.email.isNotEmpty
                ? subscriptionData.email
                : state.email,
        userInfo: userInfoData ?? state.userInfo,
        subscriptionInfo: subscriptionData,
      );

      if (subscriptionData.subscribeUrl.isNotEmpty) {
        // 本地已有同一订阅的可用 Profile 时优先恢复本地节点，避免服务器
        // 抖动导致每次启动都进入长时间的“订阅加载中”。
        _startPostLoginSubscriptionImport(
          subscriptionData.subscribeUrl,
          generation,
        );
      } else {
        _logger.info('[后台验证] 订阅URL为空，跳过配置导入');
      }

      _logger.info('静默更新用户数据完成');
    } catch (e) {
      _logger.info('静默更新用户数据失败: $e');
    }
  }

  void _showTokenExpiredDialog({
    String code = SessionTerminationCode.tokenExpired,
  }) {
    if (!state.isAuthenticated) return;
    if (_isTokenExpiryActive) {
      final preferred = preferSpecificSessionTerminationCode(
        state.errorMessage,
        code,
      );
      if (preferred != state.errorMessage) {
        state = state.copyWith(errorMessage: preferred);
      }
      return;
    }
    _isTokenExpiryActive = true;
    state = state.copyWith(
      errorMessage: code,
    );
    unawaited(_disconnectExpiredSession());
  }

  Future<void> _disconnectExpiredSession() async {
    if (_isDisconnectingExpiredSession) return;
    _isDisconnectingExpiredSession = true;
    _logger.warning('登录状态已过期，立即断开代理连接');
    try {
      const retryInterval = Duration(milliseconds: 250);
      const maxAttempts = 40;
      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        final controller = globalState.appController;
        if (controller.isCoreSwitching) {
          await Future.delayed(retryInterval);
          continue;
        }

        final isConnected = ref.read(runTimeProvider) != null ||
            globalState.appState.runTime != null;
        if (!isConnected) {
          _logger.info('登录过期断开检查完成：当前未连接');
          return;
        }

        try {
          final stopped = await controller.updateStatus(false);
          if (stopped) {
            _logger.info('登录过期后已断开代理连接');
            return;
          }
        } catch (e) {
          _logger.error('登录过期断开连接失败，将重试: $e');
        }
        await Future.delayed(retryInterval);
      }
      _logger.error('登录过期后未能在限定时间内确认连接已断开');
    } finally {
      _isDisconnectingExpiredSession = false;
    }
  }

  void clearTokenExpiredError() {
    if (isSessionTerminationCode(state.errorMessage)) {
      state = state.copyWith(errorMessage: null);
    }
  }

  Future<void> handleTokenExpired() async {
    _logger.info('处理token过期，执行统一会话清理');
    try {
      await logout(allowWhenServiceUnavailable: true);
    } finally {
      _isTokenExpiryActive = false;
    }
  }

  Future<bool> login(String email, String password) async {
    if (_loginPending || _logoutFuture != null) return false;
    _loginPending = true;
    try {
      return await _login(email, password);
    } finally {
      _loginPending = false;
    }
  }

  Future<bool> _login(String email, String password) async {
    final generation = _nextAuthGeneration();
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      // 切号前先清内存态，避免旧账号套餐/用户信息短暂闪现
      _clearSessionScopedProvidersForLogin();
      _logger.info('开始登录: ${SensitiveMasker.maskText(email)}');

      // 登录始终使用统一配置解析器选出的网关，不再按用户切换 OSS。
      await _refreshSdkForLogin();

      if (!_isAuthGenerationActive(generation)) return false;
      final deviceInfo = await FCboardDeviceIdentityService.buildLoginPayload();
      if (!_isAuthGenerationActive(generation)) return false;
      // The convenience SDK login persists immediately; claim the result first
      // so a cancelled/older login can never replace the current device token.
      final token = await FCboardSDK.instance.auth.login(
        email,
        password,
        deviceInfo: deviceInfo,
      );
      if (!_isAuthGenerationActive(generation)) {
        _logger.info('登录结果丢弃：认证会话已变化');
        return false;
      }

      if (token == null) {
        final connectivity = await Connectivity().checkConnectivity();
        if (!_isAuthGenerationActive(generation)) return false;
        final noNetwork = connectivity.contains(ConnectivityResult.none);
        final configFailed = ref.read(initializationProvider).isFailed;
        state = state.copyWith(
          isLoading: false,
          errorMessage: noNetwork
              ? '[NETWORK_ERROR]'
              : configFailed
                  ? '[CONFIG_LOAD_FAILED]'
                  : '[CREDENTIALS_ERROR]',
        );
        return false;
      }

      final committed = await _tokenWrites.run(() async {
        if (!_isAuthGenerationActive(generation)) return false;
        await FCboardSDK.instance.saveToken(token);
        return _isAuthGenerationActive(generation);
      });
      if (!committed) return false;
      _cacheScope = ContentCacheScope.accountForToken(token);
      ref.read(sessionEpochProvider.notifier).state++;

      _logger.info('登录成功，开始统一登录后初始化');
      return await _initializeAuthenticatedSession(
        generation: generation,
        email: email,
      );
    } catch (e) {
      if (!_isAuthGenerationActive(generation)) return false;
      _logger.info('登录出错: $e (${e.runtimeType})');

      // 网络层面的错误（本机断网、DNS 解析失败、连接超时等）
      final errStr = e.toString();
      if (_isAccountDisabledMessage(errStr)) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: _normalizeLoginError(errStr),
        );
        return false;
      }
      final isNetworkError = errStr.contains('SocketException') ||
          errStr.contains('HandshakeException') ||
          errStr.contains('Connection refused') ||
          errStr.contains('No address associated') ||
          errStr.contains('Network is unreachable') ||
          errStr.contains('Connection reset') ||
          errStr.contains('Host lookup failed') ||
          e is TimeoutException;
      if (isNetworkError) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: '[NETWORK_ERROR]',
        );
        return false;
      }

      // 业务错误（密码错误/账号封禁等）直接展示后端消息，不重试
      if (e is ApiException) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: _normalizeLoginError(e.message),
        );
        return false;
      }
      if (e is AuthException) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: _normalizeLoginError(e.message),
        );
        return false;
      }

      // 网络异常（域名被墙/超时等）自动重新探测域名并重试一次
      if (e is NetworkException && !_hasRetriedWithNewDomain) {
        _hasRetriedWithNewDomain = true;
        _logger.info('网络异常，尝试重新探测域名...');
        state = state.copyWith(errorMessage: '正在切换线路重试...');
        try {
          await ref.read(initializationProvider.notifier).refresh();
          if (!_isAuthGenerationActive(generation)) return false;
          final initState = ref.read(initializationProvider);
          if (initState.isReady) {
            _logger.info('域名重新探测成功，重试登录');
            final result = await _login(email, password);
            _hasRetriedWithNewDomain = false;
            return result;
          }
        } catch (retryError) {
          _logger.info('域名重新探测失败: $retryError');
        }
        _hasRetriedWithNewDomain = false;
      }

      if (!_isAuthGenerationActive(generation)) return false;

      String errorMessage = '[CONFIG_LOAD_FAILED]';
      if (e is FCboardException) {
        errorMessage = _normalizeLoginError(e.message);
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMessage,
      );
      return false;
    }
  }

  /// Completes a PC/TV QR authorization.  The gateway issued this token for
  /// this device only after the already signed-in phone confirmed it.
  Future<bool> loginWithQrToken(String token, {String? email}) async {
    if (_loginPending || _logoutFuture != null) return false;
    _loginPending = true;
    final generation = _nextAuthGeneration();
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      _clearSessionScopedProvidersForLogin();
      final committed = await _tokenWrites.run(() async {
        if (!_isAuthGenerationActive(generation)) return false;
        await FCboardSDK.instance.saveToken(token);
        return _isAuthGenerationActive(generation);
      });
      if (!committed) return false;
      _cacheScope = ContentCacheScope.accountForToken(token);
      ref.read(sessionEpochProvider.notifier).state++;
      state = state.copyWith(
        isAuthenticated: true,
        isInitialized: true,
        isLoading: true,
        email: email?.isNotEmpty == true ? email : state.email,
      );
      return await _initializeAuthenticatedSession(
        generation: generation,
        email: email,
      );
    } catch (e) {
      if (!_isAuthGenerationActive(generation)) return false;
      _logger.warning('扫码登录完成失败: $e');
      await _tokenWrites.run(() async {
        if (_isAuthGenerationActive(generation)) {
          await FCboardSDK.instance.clearToken();
        }
      });
      if (!_isAuthGenerationActive(generation)) return false;
      state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          errorMessage: '[NETWORK_ERROR]');
      return false;
    } finally {
      _loginPending = false;
    }
  }

  Future<void> _refreshSdkForLogin() async {
    // Preparing a login must not tear down a ready SDK or refetch OSS.
    await ref
        .read(initializationProvider.notifier)
        .initialize()
        .timeout(const Duration(seconds: 25));
    if (!ref.read(initializationProvider).isReady) {
      throw StateError(ref.read(initializationProvider).errorMessage ??
          appLocalizations.fcboardInitFailed);
    }
    final runtime = GatewayRuntimeService.instance;
    await runtime.bootstrapFromCurrentConfig();
    final active = runtime.activeConfig;
    final age = active?.lastVerifiedAt == null
        ? null
        : DateTime.now().difference(active!.lastVerifiedAt!);
    final allowed = active != null &&
        FCboardConfig.gatewayUrls.any((url) =>
            url.replaceAll(RegExp(r'/+$'), '') ==
            active.baseUrl.replaceAll(RegExp(r'/+$'), ''));
    if (allowed &&
        active.verificationStatus == GatewayVerificationStatus.verified &&
        age != null &&
        !age.isNegative &&
        age < const Duration(minutes: 1)) {
      return;
    }
    final verified = await runtime
        .verifyAndActivateBestCandidate(userAgent: globalState.ua)
        .timeout(const Duration(seconds: 12), onTimeout: () => null);
    if (verified == null) {
      throw StateError(appLocalizations.fcboardGatewayUnavailable);
    }
  }

  void _clearSessionScopedProvidersForLogin() {
    _cacheScope = null;
    ref.read(userInfoProvider.notifier).state = null;
    ref.read(subscriptionInfoProvider.notifier).state = null;
    clearGetUserInfoCache();
    clearGetSubscriptionCache();
    clearGetPlansCache();
    clearGetOrdersCache();
    ref.invalidate(getUserInfoProvider);
    ref.invalidate(getSubscriptionProvider);
    ref.invalidate(getPlansProvider);
    ref.invalidate(getOrdersProvider);
    ref.read(groupsProvider.notifier).value = [];
    ref.read(delayDataSourceProvider.notifier).value = {};
    ref.read(currentProfileIdProvider.notifier).value = null;
    ref.read(profileImportProvider.notifier).clearState();
    _automaticSubscriptionImportKey = null;
    state = state.copyWith(
      isAuthenticated: false,
      userInfo: null,
      subscriptionInfo: null,
      email: null,
    );
  }

  Future<bool> _initializeAuthenticatedSession({
    required int generation,
    String? email,
  }) async {
    DomainUser? userInfo;
    DomainSubscription? subscriptionInfo;

    try {
      if (!_isAuthGenerationActive(generation)) return false;
      clearGetUserInfoCache();
      ref.invalidate(getUserInfoProvider);
      final model = await ref.read(getUserInfoProvider.future);
      if (!_isAuthGenerationActive(generation)) return false;
      userInfo = _mapUser(model);
      ref.read(userInfoProvider.notifier).state = userInfo;
      if (!await _persistUser(userInfo, generation)) return false;
      if (_cacheScope != null) {
        await _storageService.saveUserEmail(userInfo.email, scope: _cacheScope);
      }
    } catch (error) {
      _logger.warning('[登录后初始化] 获取用户信息失败，继续加载订阅: $error');
    }

    try {
      if (!_isAuthGenerationActive(generation)) return false;
      clearGetSubscriptionCache();
      ref.invalidate(getSubscriptionProvider);
      final model = await ref.read(getSubscriptionProvider.future);
      if (!_isAuthGenerationActive(generation)) return false;
      subscriptionInfo = await _saveFetchedSubscription(model, generation);
      if (subscriptionInfo == null) return false;
    } catch (error) {
      _logger.warning('[登录后初始化] 获取订阅信息失败: $error');
    }

    if (!_isAuthGenerationActive(generation)) return false;
    state = state.copyWith(
      isAuthenticated: true,
      isInitialized: true,
      isLoading: true,
      email: userInfo?.email.isNotEmpty == true ? userInfo!.email : email,
      userInfo: userInfo,
      subscriptionInfo: subscriptionInfo,
    );

    // Login may complete immediately after a locale switch while an older
    // anonymous notice request is still in flight. The notice notifier queues
    // this forced refresh behind that request and fetches authenticated content
    // using the current locale before the home-page cache can be reused.
    unawaited(
      ref.read(noticeProvider.notifier).fetchNotices(),
    );

    final url = subscriptionInfo?.subscribeUrl ?? '';
    if (url.isEmpty) {
      _logger.warning('[登录后初始化] 订阅地址为空，无法加载节点');
      state = state.copyWith(isLoading: false);
      return true;
    }

    if (!await _waitForCoreReady(generation)) {
      _logger.warning('[登录后初始化] 内核等待超时，仍尝试导入本地可解析配置');
    }

    const delays = <Duration>[
      Duration.zero,
      Duration(seconds: 1),
      Duration(seconds: 2),
    ];
    var imported = false;
    for (var attempt = 0; attempt < delays.length; attempt++) {
      if (!_isAuthGenerationActive(generation)) return false;
      if (delays[attempt] != Duration.zero) {
        await Future<void>.delayed(delays[attempt]);
      }
      if (!_isAuthGenerationActive(generation)) return false;
      _logger.info('[登录后初始化] 导入订阅 ${attempt + 1}/${delays.length}');
      imported = await ref
          .read(profileImportProvider.notifier)
          .importSubscription(url, backgroundAccountSync: true);
      if (!_isAuthGenerationActive(generation)) return false;
      if (imported && _hasUsableNodes(ref.read(groupsProvider))) break;
      if (imported) {
        try {
          await globalState.appController.updateGroups();
        } catch (error) {
          _logger.warning('[登录后初始化] 刷新节点组失败: $error');
        }
        if (_hasUsableNodes(ref.read(groupsProvider))) break;
      }
      imported = false;
    }

    if (!imported) {
      _logger.warning('[登录后初始化] 节点加载失败，首页可手动重试');
    }
    if (_isAuthGenerationActive(generation)) {
      state = state.copyWith(isLoading: false);
    }
    return _isAuthGenerationActive(generation);
  }

  bool _hasUsableNodes(List<Group> groups) {
    return groups.any((group) => group.all.any((proxy) =>
        proxy.name != UsedProxy.DIRECT.name &&
        proxy.name != UsedProxy.REJECT.name));
  }

  void _startPostLoginSubscriptionImport(String? url, int generation) {
    if (url == null || url.isEmpty) {
      return;
    }
    final importKey = '$generation|$url';
    if (_automaticSubscriptionImportKey == importKey) {
      _logger.info('[自动刷新] 本次会话已启动同一订阅刷新，跳过重复请求');
      return;
    }
    _automaticSubscriptionImportKey = importKey;
    _logger.info('[自动刷新] 后台刷新订阅配置: ${SensitiveMasker.maskUrl(url)}');
    unawaited(Future<void>(() async {
      var succeeded = false;
      try {
        if (!_isAuthGenerationActive(generation)) {
          _logger.info('[自动刷新] 跳过：认证会话已变化');
          return;
        }
        // Restore cached nodes immediately, but do not treat an SDK/config
        // startup transition as an offline subscription download failure.
        await ref.read(initializationProvider.notifier).initialize();
        if (!_isAuthGenerationActive(generation) ||
            !ref.read(initializationProvider).isReady) {
          return;
        }
        if (!await _waitForCoreReady(generation)) {
          _logger.warning('[自动刷新] Clash 内核未就绪，本次保留旧订阅缓存');
          return;
        }
        // 给首屏动画和高优先级更新检查留出稳定窗口。旧订阅缓存已经由
        // 启动快照提供，延后联网刷新不会影响用户查看节点或套餐信息。
        await Future<void>.delayed(const Duration(milliseconds: 1200));
        if (!_isAuthGenerationActive(generation)) return;
        // 先恢复旧 Profile 供首屏使用，但不再因存在本地缓存而跳过刷新。
        if (await _restoreReusableLocalProfile(url, generation)) {
          _logger.info('[自动刷新] 已先恢复旧订阅缓存，继续后台检查新配置');
        }
        if (!_isAuthGenerationActive(generation)) return;
        succeeded = await ref
            .read(profileImportProvider.notifier)
            .importSubscription(url, backgroundAccountSync: true);
        _logger.info(
          '[自动刷新] 订阅配置更新${succeeded ? '成功' : '失败，继续使用旧缓存'}',
        );
      } catch (e, stackTrace) {
        _logger.warning('[自动刷新] 订阅更新异常，继续使用旧缓存: $e');
        _logger.debug('$stackTrace');
      } finally {
        // Deduplicate an in-flight/successful import, not a failed attempt.
        if (!succeeded && _automaticSubscriptionImportKey == importKey) {
          _automaticSubscriptionImportKey = null;
        }
      }
    }));
  }

  void retryAutomaticSubscriptionImport() {
    if (!state.isAuthenticated || !ref.read(initializationProvider).isReady) {
      return;
    }
    _startPostLoginSubscriptionImport(
      state.subscriptionInfo?.subscribeUrl,
      _authGeneration,
    );
  }

  Future<bool> _waitForCoreReady(int generation) async {
    if (globalState.coreStatusReadyNotifier.value) return true;
    const interval = Duration(milliseconds: 100);
    const maxAttempts = 450;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (!_isAuthGenerationActive(generation)) return false;
      await Future<void>.delayed(interval);
      if (globalState.coreStatusReadyNotifier.value) return true;
    }
    return false;
  }

  Future<bool> _restoreReusableLocalProfile(
      String subscriptionUrl, int generation) async {
    if (!_isAuthGenerationActive(generation)) return false;
    final profile = ref.read(currentProfileProvider);
    if (profile == null || profile.url != subscriptionUrl) return false;
    try {
      if (!await profile.check() || !_isAuthGenerationActive(generation)) {
        return false;
      }
      final content = await ProfileVault.instance.readText(profile.id);
      if (!_isAuthGenerationActive(generation) || content.isEmpty) {
        return false;
      }
      if (ref.read(groupsProvider).isEmpty) {
        await globalState.appController.loadGroupsFromLocalProfile(
          canApply: () => _isAuthGenerationActive(generation),
        );
      }
      return _isAuthGenerationActive(generation);
    } catch (error) {
      _logger.info('[本地节点恢复] 读取现有 Profile 失败: $error');
      return false;
    }
  }

  String _normalizeLoginError(String message) {
    // 账号禁用/封禁优先识别，输出统一 code 以便 LoginPage 精确映射
    if (_isAccountDisabledMessage(message)) {
      return '[ACCOUNT_DISABLED] $message';
    }
    // 优先按网关 error code 精确分流（格式: [CODE] message）
    final codeMatch = RegExp(r'^\[([A-Z_]+)\]\s*').firstMatch(message);
    if (codeMatch != null) {
      final code = codeMatch.group(1)!;
      final rest = message.substring(codeMatch.end);
      if (code == 'NETWORK_ERROR') {
        return '[NETWORK_ERROR]';
      }
      if (code == 'BACKEND_UNREACHABLE' ||
          code == 'BACKEND_UNAVAILABLE' ||
          code == 'BUSINESS_LOGIN_FAILED') {
        return '[CONFIG_LOAD_FAILED]';
      }
      if (code == 'CREDENTIALS_REQUIRED' || code == 'DEVICE_ID_REQUIRED') {
        return '[CREDENTIALS_ERROR]';
      }
      // 未知 code，去掉前缀展示原始消息
      return rest.isNotEmpty ? rest : '登录失败，请稍后重试';
    }

    // 降级：旧格式走文本匹配
    final lower = message.toLowerCase();
    final trimmed = message.trim();
    if (trimmed == '登录失败' ||
        trimmed == '登陆失败' ||
        lower.contains('invalid credentials') ||
        lower.contains('unauthorized') ||
        lower.contains('email or password')) {
      return BackendMessageMapper.map(
        message,
        context: BackendMessageContext.login,
        fallback: message,
      );
    }
    if (message.contains('DEVICE_LIMIT_EXCEEDED') ||
        lower.contains('device limit exceeded')) {
      return '设备数量已达上限，请移除旧设备或升级套餐';
    }
    return BackendMessageMapper.map(
      message,
      context: BackendMessageContext.login,
      fallback: message,
    );
  }

  bool _isAccountDisabledMessage(String message) {
    final lower = message.toLowerCase();
    return lower.contains('disabled') ||
        lower.contains('banned') ||
        lower.contains('suspended') ||
        lower.contains('frozen') ||
        message.contains('禁用') ||
        message.contains('封禁') ||
        message.contains('停用') ||
        message.contains('停止使用') ||
        message.contains('冻结');
  }

  Future<bool> register(String email, String password, String? inviteCode,
      String? emailCode) async {
    final generation = _authGeneration;
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      _logger.info('开始注册: ${SensitiveMasker.maskText(email)}');

      final success = await FCboardSDK.instance.auth.register(
        email,
        password,
        inviteCode: inviteCode,
        emailCode: emailCode,
      );
      if (!_isAuthGenerationActive(generation)) return false;

      if (success) {
        _logger.info('注册成功');
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: '注册失败',
        );
        return false;
      }
    } catch (e) {
      if (!_isAuthGenerationActive(generation)) return false;
      _logger.info('注册出错: $e');
      final errorMessage = BackendMessageMapper.mapError(
        e,
        context: BackendMessageContext.register,
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMessage,
      );
      return false;
    }
  }

  Future<bool> sendVerificationCode(String email) async {
    final generation = _authGeneration;
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      _logger.info('发送验证码到: ${SensitiveMasker.maskText(email)}');
      final success = await FCboardSDK.instance.auth.sendEmailVerifyCode(email);
      if (!_isAuthGenerationActive(generation)) return false;
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      if (!_isAuthGenerationActive(generation)) return false;
      _logger.info('发送验证码出错: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: BackendMessageMapper.mapError(
          e,
          context: BackendMessageContext.emailVerify,
        ),
      );
      return false;
    }
  }

  Future<bool> resetPassword(
      String email, String password, String emailCode) async {
    final generation = _authGeneration;
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      _logger.info('重置密码: ${SensitiveMasker.maskText(email)}');

      final success = await FCboardSDK.instance.auth.forgotPassword(
        email,
        emailCode,
        password,
      );
      if (!_isAuthGenerationActive(generation)) return false;

      if (success) {
        _logger.info('密码重置成功');
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: '密码重置失败',
        );
        return false;
      }
    } catch (e) {
      if (!_isAuthGenerationActive(generation)) return false;
      _logger.info('重置密码出错: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: BackendMessageMapper.mapError(
          e,
          context: BackendMessageContext.password,
        ),
      );
      return false;
    }
  }

  Future<void> refreshSubscriptionInfoAfterPayment() =>
      refreshSubscriptionInfo(importProfile: true, source: '支付成功');

  Future<void> refreshSubscriptionInfo({
    bool importProfile = true,
    String source = '手动刷新',
  }) async {
    final generation = _authGeneration;
    final existing = _accountRefreshFuture;
    final refresh = existing ?? _refreshAccountData();
    if (existing == null) {
      _accountRefreshFuture = refresh;
    }

    DomainSubscription? subscriptionData;
    try {
      subscriptionData = await refresh;
    } finally {
      if (identical(_accountRefreshFuture, refresh)) {
        _accountRefreshFuture = null;
      }
    }

    if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) return;
    if (importProfile && subscriptionData?.subscribeUrl.isNotEmpty == true) {
      _logger.info(
          '[$source] 开始导入订阅配置: ${SensitiveMasker.maskUrl(subscriptionData!.subscribeUrl)}');
      _logger.info('[$source] 使用强制刷新模式，跳过重复检测');
      ref.read(profileImportProvider.notifier).importSubscription(
            subscriptionData.subscribeUrl,
            backgroundAccountSync: true,
            forceRefresh: true,
          );
    } else if (importProfile) {
      _logger.info('[$source] 订阅链接为空，跳过导入');
    }
  }

  Future<DomainSubscription?> _refreshAccountData() async {
    if (!state.isAuthenticated) {
      return null;
    }
    final generation = _authGeneration;
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      _logger.info('刷新订阅信息...');

      DomainUser? userInfo = ref.read(userInfoProvider) ?? state.userInfo;
      DomainSubscription? subscriptionData =
          ref.read(subscriptionInfoProvider) ?? state.subscriptionInfo;

      clearGetUserInfoCache();
      clearGetSubscriptionCache();
      ref.invalidate(getUserInfoProvider);
      ref.invalidate(getSubscriptionProvider);

      // 两个 API 互不依赖，并行拉取缩短等待时间
      DomainUser? fetchedUser;
      SubscriptionModel? fetchedSub;
      await Future.wait([
        () async {
          try {
            final userModel = await ref.read(getUserInfoProvider.future);
            fetchedUser = _mapUser(userModel);
          } catch (e) {
            _logger.info('获取用户详细信息失败: $e');
          }
        }(),
        () async {
          try {
            fetchedSub = await ref.read(getSubscriptionProvider.future);
          } catch (e) {
            _logger.info('获取订阅信息失败: $e');
          }
        }(),
      ]);

      if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
        _logger.info('忽略已过期会话的账户刷新结果');
        return null;
      }

      if (fetchedUser != null) {
        userInfo = fetchedUser;
        if (!await _persistUser(userInfo!, generation)) return null;
        ref.read(userInfoProvider.notifier).state = userInfo;
      }
      if (fetchedSub != null) {
        subscriptionData =
            await _saveFetchedSubscription(fetchedSub!, generation);
        if (subscriptionData == null) return null;
      }

      state = state.copyWith(
        userInfo: userInfo,
        subscriptionInfo: subscriptionData,
        isLoading: false,
      );
      if (subscriptionData != null) {
        _logger.info('订阅信息已刷新');
      } else {
        _logger.info('订阅信息刷新完成，但未获取到有效订阅');
      }

      return subscriptionData;
    } catch (e) {
      _logger.info('刷新订阅信息出错: $e');
      if (_isAuthGenerationActive(generation) && state.isAuthenticated) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        );
      }
      return null;
    }
  }

  Future<DomainSubscription> fetchNewPeriodSubscription() async {
    final generation = _authGeneration;
    final subscription = await FCboardSDK.instance.subscription
        .getSubscription()
        .timeout(const Duration(seconds: 10));
    if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
      throw StateError('Account session changed');
    }
    return _mapSubscription(subscription);
  }

  /// 连接按钮专用的轻量订阅刷新。
  ///
  /// 只请求连接校验所需的订阅接口，并由调用方提供总等待上限；失败时保留
  /// 当前内存/本地缓存，交给连接前的本地校验继续处理。
  Future<bool> refreshSubscriptionForConnect(Duration timeout) async {
    if (!canCheckConnectionSubscription) return false;
    final generation = _authGeneration;
    final existing = _connectionSubscriptionRefresh;
    if (existing != null) {
      return existing.timeout(timeout, onTimeout: () => false);
    }
    final accountRefresh = _accountRefreshFuture;
    if (accountRefresh != null) {
      final refreshed =
          await accountRefresh.timeout(timeout, onTimeout: () => null);
      return _isAuthGenerationActive(generation) &&
          refreshed != null &&
          identical(refreshed, _verifiedSubscription);
    }
    final refresh = _fetchConnectionSubscription(timeout, generation);
    _connectionSubscriptionRefresh = refresh;
    try {
      return await refresh;
    } finally {
      if (identical(_connectionSubscriptionRefresh, refresh)) {
        _connectionSubscriptionRefresh = null;
      }
    }
  }

  Future<bool> _fetchConnectionSubscription(
      Duration timeout, int generation) async {
    try {
      clearGetSubscriptionCache();
      ref.invalidate(getSubscriptionProvider);
      final subscriptionModel =
          await ref.read(getSubscriptionProvider.future).timeout(timeout);
      if (!_isAuthGenerationActive(generation) || !state.isAuthenticated) {
        return false;
      }
      final subscriptionData =
          await _saveFetchedSubscription(subscriptionModel, generation);
      if (subscriptionData == null) return false;
      state = state.copyWith(subscriptionInfo: subscriptionData);
      ref.read(serviceConnectivityProvider.notifier).reportRequestSuccess();
      return true;
    } catch (error) {
      if (!_isAuthGenerationActive(generation)) return false;
      _logger.info('连接前刷新订阅失败，使用缓存继续校验: $error');
      ref
          .read(serviceConnectivityProvider.notifier)
          .reportRequestFailure(error);
      return false;
    }
  }

  Future<void> refreshUserInfo() =>
      refreshSubscriptionInfo(importProfile: false, source: '用户信息刷新');

  Future<bool> updateReminderSettings({
    bool? remindExpire,
    bool? remindTraffic,
  }) async {
    if (!state.isAuthenticated) {
      return false;
    }
    final generation = _authGeneration;
    final payload = <String, dynamic>{};
    if (remindExpire != null) {
      payload['remind_expire'] = remindExpire ? 1 : 0;
    }
    if (remindTraffic != null) {
      payload['remind_traffic'] = remindTraffic ? 1 : 0;
    }
    if (payload.isEmpty) {
      return false;
    }

    try {
      final success = await FCboardSDK.instance.user.updateUserInfo(payload);
      if (!_isAuthGenerationActive(generation)) return false;
      if (success) {
        await refreshUserInfo();
      }
      return success;
    } catch (e) {
      _logger.info('更新通知设置失败: $e');
      return false;
    }
  }

  Future<bool> updateAutoRenewal(bool enabled) async {
    if (!state.isAuthenticated) return false;
    final generation = _authGeneration;

    try {
      final success = await FCboardSDK.instance.user.updateUserInfo({
        'auto_renewal': enabled ? 1 : 0,
      });
      if (!_isAuthGenerationActive(generation)) return false;
      if (success) {
        final current = ref.read(userInfoProvider) ?? state.userInfo;
        if (current != null) {
          final updated = current.copyWith(
            metadata: {
              ...current.metadata,
              'autoRenewal': enabled,
            },
          );
          ref.read(userInfoProvider.notifier).state = updated;
          state = state.copyWith(userInfo: updated);
          if (!await _persistUser(updated, generation)) return false;
        }
        await refreshUserInfo();
      }
      return success;
    } catch (e) {
      _logger.info('更新自动续费设置失败: $e');
      return false;
    }
  }

  DomainSubscription _mergeSubscriptionWithCache(DomainSubscription current) {
    final cached = ref.read(subscriptionInfoProvider);
    final planId = current.planId > 0 ? current.planId : (cached?.planId ?? 0);
    final planName = (current.planName?.trim().isNotEmpty == true)
        ? current.planName
        : ((cached?.planName?.trim().isNotEmpty == true)
            ? cached?.planName
            : null);
    final expiredAt = current.expiredAt ?? cached?.expiredAt;
    final nextResetAt = current.nextResetAt ?? cached?.nextResetAt;
    final resetDay = _resolveResetDay(
      current: current,
      cached: cached,
      nextResetAt: nextResetAt,
    );
    final mergedMetadata = <String, dynamic>{
      ...?cached?.metadata,
      ...current.metadata,
    };
    if (resetDay != null && resetDay >= 0) {
      mergedMetadata['resetDay'] = resetDay;
    }
    return current.copyWith(
      planId: planId,
      planName: planName,
      transferLimit: current.transferLimit > 0
          ? current.transferLimit
          : (cached?.transferLimit ?? 0),
      expiredAt: expiredAt,
      nextResetAt: nextResetAt,
      speedLimit: current.speedLimit ?? cached?.speedLimit,
      deviceLimit: current.deviceLimit ?? cached?.deviceLimit,
      metadata: mergedMetadata,
    );
  }

  int? _resolveResetDay({
    required DomainSubscription current,
    required DomainSubscription? cached,
    required DateTime? nextResetAt,
  }) {
    final currentValue = current.metadata['resetDay'];
    if (currentValue is num) return currentValue.toInt();
    if (currentValue is String) {
      final parsed = int.tryParse(currentValue);
      if (parsed != null) return parsed;
    }
    final cachedValue = cached?.metadata['resetDay'];
    if (cachedValue is num) return cachedValue.toInt();
    if (cachedValue is String) {
      final parsed = int.tryParse(cachedValue);
      if (parsed != null) return parsed;
    }
    if (nextResetAt != null) {
      final days = nextResetAt.difference(DateTime.now()).inDays;
      return days < 0 ? 0 : days;
    }
    return null;
  }

  Future<void> logout({
    bool allowWhenServiceUnavailable = false,
    bool preserveSavedCredentials = true,
  }) {
    final pending = _logoutFuture;
    if (pending != null) return pending;
    final operation = _logout(
      allowWhenServiceUnavailable: allowWhenServiceUnavailable,
      preserveSavedCredentials: preserveSavedCredentials,
    );
    _logoutFuture = operation;
    void finish() {
      _logoutFuture = null;
      _sessionClosing = false;
    }

    operation.then<void>((_) => finish(),
        onError: (Object _, StackTrace __) => finish());
    return operation;
  }

  Future<void> _logout({
    bool allowWhenServiceUnavailable = false,
    bool preserveSavedCredentials = true,
  }) async {
    final connectivity = ref.read(serviceConnectivityProvider);
    if (!allowWhenServiceUnavailable && !connectivity.isOnline) {
      throw const LogoutProtectedException();
    }
    final routingAccount = ref.read(userInfoProvider)?.uuid ?? '';
    final routingProfile = ref.read(currentProfileProvider);
    if (routingAccount.isNotEmpty && routingProfile != null) {
      await AccountRoutingStore.save(
          routingAccount, routingProfile.overrideData.rule.addedRules);
    }
    _sessionClosing = true;
    _nextAuthGeneration();
    state = state.copyWith(isLoading: true, errorMessage: null);
    _logger.info('用户登出');
    final savedEmail = await _storageService.getSavedEmail();
    final savedPassword = await _storageService.getSavedPassword();
    final rememberPassword = await _storageService.getRememberPassword();
    // 1. 停止订阅守卫（停止自动刷新和过期检测）
    subscriptionGuardService.stopGuard();

    // 2. Wait for any subscription transaction (including rollback) before
    // disconnecting. Otherwise a late rollback can reconnect after logout.
    try {
      await ref.read(profileImportProvider.notifier).cancelImportAndWait();
      final controller = globalState.appController;
      if (ref.read(runTimeProvider) != null ||
          globalState.isStart ||
          controller.isCoreSwitching) {
        await controller.disconnectAfterPendingOperations();
      }
    } catch (e) {
      _logger.error('登出前未能完成断开，保留登录状态: $e');
      state = state.copyWith(isLoading: false);
      if (state.isAuthenticated && globalState.appState.runTime != null) {
        subscriptionGuardService.startGuard();
      }
      rethrow;
    }

    // 3. 清除 SDK Token 和存储层认证数据
    try {
      await _tokenWrites.run(() async {
        try {
          await FCboardSDK.instance.logout();
        } finally {
          // A failed remote logout must not keep an active local device token.
          await FCboardSDK.instance.clearToken();
        }
      });
    } catch (e) {
      _logger.warning('SDK 登出失败，继续清理本地状态: $e');
    }
    try {
      await _storageService.clearAuthData();
      if (!preserveSavedCredentials) {
        await _storageService.saveCredentials('', '', false);
      } else if (rememberPassword &&
          (savedEmail?.isNotEmpty == true ||
              savedPassword?.isNotEmpty == true)) {
        await _storageService.saveCredentials(
          savedEmail ?? '',
          savedPassword ?? '',
          true,
        );
      }
    } catch (e) {
      _logger.warning('清理认证存储失败，继续登出: $e');
    }
    // 客服访客按账号隔离。登出时释放当前会话，避免下一账号复用身份。
    try {
      await CustomerServiceHelper.disposeSupport();
      if (TgoWidget.isInitialized) await TgoWidget.dispose();
    } catch (e) {
      _logger.warning('清理 FastCat Support 客服会话失败: $e');
    }
    // 清除域名竞速缓存，确保重新登录时从 OSS 拉取最新域名
    try {
      await FCboardConfig.clearRacingCache();
    } catch (e) {
      _logger.warning('清除域名竞速缓存失败: $e');
    }

    // 4. 清除 Clash 内存中的节点和延迟数据，防止跨账户污染
    try {
      _logger.info('清除 Clash 内存数据（节点/延迟）');
      globalState.appState = globalState.appState.copyWith(
        groups: [],
        delayMap: {},
      );
      ref.read(groupsProvider.notifier).value = [];
      ref.read(delayDataSourceProvider.notifier).value = {};
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('cached_groups');
    } catch (e) {
      _logger.error('清除 Clash 内存数据失败: $e');
    }

    // 5. 清除用户信息和订阅信息 Provider
    try {
      ref.read(userInfoProvider.notifier).state = null;
      ref.read(subscriptionInfoProvider.notifier).state = null;
      ref.invalidate(noticeProvider);
      clearGetUserInfoCache();
      clearGetSubscriptionCache();
      clearGetPlansCache();
      clearGetOrdersCache();
      ref.invalidate(getUserInfoProvider);
      ref.invalidate(getSubscriptionProvider);
      ref.invalidate(getPlansProvider);
      ref.invalidate(getOrdersProvider);
      await ref.read(referralProgramProvider.notifier).clear();
    } catch (e) {
      _logger.warning('清理 Provider 缓存失败: $e');
    }

    // 6. 清理 Profile（删除订阅 URL + 重置 currentProfileId）
    try {
      _logger.info('清理 Profile 数据');
      final profiles = ref.read(profilesProvider);
      for (final profile in profiles) {
        if (profile.url.isNotEmpty) {
          ref.read(profilesProvider.notifier).updateProfile(
                profile.id,
                (p) => p.copyWith(
                    url: '',
                    overrideData: p.overrideData.copyWith(
                        rule: p.overrideData.rule.copyWith(addedRules: []))),
              );
        }
      }
    } catch (e) {
      _logger.error('清理 Profile 失败: $e');
    }

    // 7. 保存清理后的配置到磁盘
    try {
      await globalState.appController.savePreferences();
    } catch (e) {
      _logger.error('保存配置失败: $e');
    }

    state = const UserAuthState(
      isInitialized: true, // 登出后保持初始化状态，只重置认证信息
    );
    _cacheScope = null;
    _nextAuthGeneration();
    _logger.info('登出完成，所有账户数据已清除');
  }

  bool get isAuthenticated => state.isAuthenticated;
  String? get currentEmail => state.email;
}

final fcboardUserAuthProvider =
    NotifierProvider<FCboardUserAuthNotifier, UserAuthState>(
  FCboardUserAuthNotifier.new,
);
final fcboardUserProvider = fcboardUserAuthProvider;

extension UserInfoHelpers on WidgetRef {
  DomainUser? get userInfo => read(userInfoProvider);
  DomainSubscription? get subscriptionInfo => read(subscriptionInfoProvider);
  UserAuthState get userAuthState => read(fcboardUserAuthProvider);
  bool get isAuthenticated => read(fcboardUserAuthProvider).isAuthenticated;
}

DomainUser _mapUser(UserModel user) {
  return DomainUser(
    email: user.email,
    uuid: user.uuid,
    avatarUrl: user.avatarUrl,
    planId: user.planId,
    transferLimit: user.transferEnable.toInt(),
    uploadedBytes: 0,
    downloadedBytes: 0,
    balanceInCents: user.balance.toInt(),
    commissionBalanceInCents: user.commissionBalance.toInt(),
    expiredAt: user.expiredAt != null && user.expiredAt!.year > 1970
        ? user.expiredAt
        : null,
    lastLoginAt: user.lastLoginAt,
    createdAt: user.createdAt,
    banned: user.banned,
    remindExpire: user.remindExpire,
    remindTraffic: user.remindTraffic,
    discount: user.discount,
    commissionRate: user.commissionRate,
    telegramId: user.telegramId,
    ip: user.ip,
    ipRegion: user.ipRegion,
    ipIsp: user.ipIsp,
    metadata: {'autoRenewal': user.autoRenewal},
  );
}

DomainSubscription _mapSubscription(SubscriptionModel sub) {
  return DomainSubscription(
    subscribeUrl: sub.subscribeUrl ?? '',
    email: sub.email ?? '',
    uuid: sub.uuid ?? '',
    planId: sub.planId ?? 0,
    planName: sub.planName,
    token: sub.token,
    transferLimit: sub.transferEnable ?? 0,
    uploadedBytes: sub.u ?? 0,
    downloadedBytes: sub.d ?? 0,
    speedLimit: sub.speedLimit,
    deviceLimit: sub.deviceLimit,
    expiredAt: sub.expiredAt != null && sub.expiredAt!.year > 1970
        ? sub.expiredAt
        : null,
    nextResetAt: sub.nextResetAt,
    metadata: {
      if (sub.resetDay != null) 'resetDay': sub.resetDay,
      'allowNewPeriod': sub.allowNewPeriod,
      'newPeriod': sub.newPeriod,
      'lastSyncedAt': DateTime.now().toIso8601String(),
    },
  );
}
