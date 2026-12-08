import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:fl_clash/common/app_dialog.dart';
import '../widgets/home_brand_title.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/tv_page_frame.dart';
import 'package:fl_clash/fcboard/features/mine/pages/account_info_page.dart';
import 'package:fl_clash/fcboard/features/subscription/widgets/tv_subscription_info_card.dart';
import 'package:fl_clash/widgets/tv_version_link.dart';
import 'dart:io';
import 'package:fl_clash/fcboard/features/settings/pages/fastcat_settings_page.dart';
import 'package:fl_clash/fcboard/features/about/pages/fastcat_about_page.dart';
import 'package:fl_clash/fcboard/features/update_check/providers/update_check_provider.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart' as fl_models;
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/services/core_switch_status.dart';
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/features/auth/models/session_termination.dart';
import 'package:fl_clash/fcboard/features/settings/widgets/fastcat_tun_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_clash/l10n/l10n.dart';

import 'package:fl_clash/fcboard/features/shared/shared.dart';
import 'package:fl_clash/fcboard/features/shared/utils/notice_content.dart';
import 'package:fl_clash/fcboard/features/notice/notice.dart';
import 'package:fl_clash/fcboard/features/latency/services/auto_latency_service.dart';
import 'package:fl_clash/fcboard/features/subscription/services/subscription_status_checker.dart';
import 'package:fl_clash/fcboard/features/subscription/services/subscription_guard_service.dart';
import 'package:fl_clash/fcboard/features/subscription/utils/home_layout.dart';
import 'package:fl_clash/fcboard/features/profile/providers/profile_import_provider.dart';
import 'package:fl_clash/fcboard/features/connectivity/connectivity.dart';
import 'package:fl_clash/fcboard/config/fcboard_config.dart';
import 'package:fl_clash/fcboard/config/utils/website_url_resolver.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:fl_clash/plugins/service.dart';
import 'package:fl_clash/widgets/widgets.dart';
import '../widgets/subscription_usage_card.dart';
import '../widgets/mobile_home_layout.dart';
import '../widgets/fcboard_connect_button.dart';
import 'package:fl_clash/fcboard/features/payment/widgets/coupon_entry_button.dart';

part '../widgets/home_panels.dart';

class FCboardHomePage extends ConsumerStatefulWidget {
  const FCboardHomePage({super.key});
  @override
  ConsumerState<FCboardHomePage> createState() => _FCboardHomePageState();
}

class _FCboardHomePageState extends ConsumerState<FCboardHomePage>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  bool _hasInitialized = false;
  bool _hasCheckedSubscriptionStatus = false;
  bool _hasTriggeredLatencyTest = false;
  bool _deferredStartupTasksReady = false;
  bool _isTokenExpiredDialogVisible = false;
  bool _isCheckingWebsite = false;
  bool _isRefreshingSubscriptionInfo = false;
  Timer? _noticeStartupTimer;
  Timer? _latencyStartupTimer;
  Timer? _latencyBatchTimer;
  Timer? _vpnHealthSyncTimer;

  @override
  bool get wantKeepAlive => true; // 保持页面状态，防止重建

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_hasInitialized) return;
      _hasInitialized = true;
      if (Platform.isAndroid) {
        unawaited(_synchronizeVpnStatus());
      }
      final userState = ref.read(fcboardUserProvider);
      if (userState.isAuthenticated) {
        // 等待订阅导入完成后再检查订阅状态
        _waitForSubscriptionImportThenCheck();
      }
      _scheduleDeferredStartupTasks();
    });
    ref.listenManual(fcboardUserProvider, (previous, next) {
      if (next.isAuthenticated && isSessionTerminationCode(next.errorMessage)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showTokenExpiredDialog(next.errorMessage!);
        });
      }
      // 注意：登录后订阅下载的 HTTP 重试已在 SubscriptionDownloader 层处理，
      // 无需在此额外重试。
    });

    // 监听订阅导入完成事件
    ref.listenManual(profileImportProvider, (previous, next) {
      // 从导入中变为完成（成功或失败）
      if (previous?.isImporting == true &&
          !next.isImporting &&
          !_hasCheckedSubscriptionStatus) {
        _hasCheckedSubscriptionStatus = true;
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            subscriptionStatusChecker.checkSubscriptionStatusOnStartup(
                context, ref);
          }
        });
      }
    });

    ref.listenManual(groupsProvider, (previous, next) {
      if (next.isNotEmpty) {
        _startSelectedNodeLatencyTestWhenReady();
      }
    });

    // 初始化订阅守护服务
    subscriptionGuardService.initialize(ref);
    // 如果启动时已经在连接状态，启动守护
    if (ref.read(runTimeProvider) != null) {
      subscriptionGuardService.startGuard();
    }

    // 监听订阅信息变化：通知守护服务重新评估
    ref.listenManual(subscriptionInfoProvider, (previous, next) {
      if (next == null) return;
      subscriptionGuardService.onSubscriptionInfoChanged();
    });

    // 监听用户信息变化：捕获账号封禁
    ref.listenManual(userInfoProvider, (previous, next) {
      if (next == null) return;
      subscriptionGuardService.onSubscriptionInfoChanged();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && Platform.isAndroid) {
      unawaited(_synchronizeVpnStatus());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _vpnHealthSyncTimer?.cancel();
    }
  }

  Future<void> _synchronizeVpnStatus() async {
    final expectedRunning = ref.read(runTimeProvider) != null;
    if (!expectedRunning) return;
    final recoveringMessage =
        AppLocalizations.of(context).fcboardServiceRecovering;
    final connectionState =
        await service?.getVpnConnectionState() ?? 'disconnected';
    if (!mounted) return;
    if (connectionState == 'recovering' || connectionState == 'degraded') {
      globalState.updateCoreSwitchStatus(
        CoreSwitchStage.coreConnecting,
        message: recoveringMessage,
      );
      _vpnHealthSyncTimer?.cancel();
      _vpnHealthSyncTimer = Timer(
        const Duration(seconds: 5),
        () => unawaited(_synchronizeVpnStatus()),
      );
      return;
    }
    _vpnHealthSyncTimer?.cancel();
    final running = await service?.isVpnActuallyRunning() ?? false;
    if (!mounted) return;
    if (running &&
        globalState.coreSwitchStatusNotifier.value.message ==
            recoveringMessage) {
      globalState.updateCoreSwitchStatus(CoreSwitchStage.connected);
    }
    if (!running && mounted && ref.read(runTimeProvider) != null) {
      // The native VPN service was reclaimed or disconnected while the TV
      // app was backgrounded. Clear stale UI state so the user can reconnect.
      globalState.updateCoreSwitchStatus(CoreSwitchStage.failed);
      globalState.startTime = null;
      globalState.stopUpdateTasks();
      ref.read(runTimeProvider.notifier).value = null;
    }
  }

  /// 更新检查和核心状态恢复属于首屏高优先级任务。公告及全节点延迟检测
  /// 分批启动，避免它们与连接按钮的初始化动画争抢 UI isolate 和网络资源。
  void _scheduleDeferredStartupTasks() {
    _noticeStartupTimer?.cancel();
    _latencyStartupTimer?.cancel();
    _noticeStartupTimer = Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      ref.read(noticeProvider.notifier).fetchNotices();
    });
    // Test the selected node first so the home page gets useful feedback
    // quickly. The more expensive all-node batch follows after the UI settles.
    _latencyStartupTimer = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      _deferredStartupTasksReady = true;
      autoLatencyService.initialize(ref);
      _startSelectedNodeLatencyTestWhenReady();
      _latencyBatchTimer?.cancel();
      _latencyBatchTimer = Timer(const Duration(seconds: 5), () {
        if (!mounted) return;
        _startLatencyTestWhenReady();
      });
    });
  }

  void _startSelectedNodeLatencyTestWhenReady() {
    if (!_deferredStartupTasksReady || ref.read(groupsProvider).isEmpty) return;
    unawaited(autoLatencyService.testCurrentNode());
  }

  void _startLatencyTestWhenReady() {
    if (!_deferredStartupTasksReady || _hasTriggeredLatencyTest) return;
    if (ref.read(groupsProvider).isEmpty) return;
    _hasTriggeredLatencyTest = true;
    autoLatencyService.testCurrentGroupNodes(maxNodes: 999);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _noticeStartupTimer?.cancel();
    _latencyStartupTimer?.cancel();
    _latencyBatchTimer?.cancel();
    _vpnHealthSyncTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // 必须调用，配合 AutomaticKeepAliveClientMixin

    // TV/投影仪虽然常是横屏，但首页按紧凑遥控器布局处理。
    final isDesktop =
        Platform.isLinux || Platform.isWindows || Platform.isMacOS;
    final isTvHome = system.isTV;
    final insets = AndroidHandheldLayout.rootScrollInsets(context);
    final mediaSize = MediaQuery.sizeOf(context);
    final isCompactMobileHome =
        isTvHome || (!isDesktop && mediaSize.height < 640);

    final bool showDesktopAppBar = isDesktop && !isCompactMobileHome;
    final bool showMobileAppBar =
        AndroidHandheldLayout.enabled || !(isDesktop || isCompactMobileHome);
    if (isTvHome) {
      return FastCatPageScaffold(
        appBar: _buildTvAppBar(context),
        body: _buildTvHomeBody(),
      );
    }
    return FastCatPageScaffold(
      rootPage: true,
      backgroundColor: AndroidHandheldLayout.enabled
          ? XbUiTokens.pageBackground(context)
          : null,
      appBar: showDesktopAppBar
          ? AppBar(
              automaticallyImplyLeading: false,
              titleSpacing: 16,
              title: const _HomeBrandHeader(),
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? Theme.of(context).colorScheme.surface
                  : Colors.white,
              elevation: 0,
              scrolledUnderElevation: 0,
              systemOverlayStyle: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    Theme.of(context).brightness == Brightness.dark
                        ? Brightness.light
                        : Brightness.dark,
                statusBarBrightness:
                    Theme.of(context).brightness == Brightness.dark
                        ? Brightness.dark
                        : Brightness.light,
              ),
              actions: [
                const CouponEntryButton(
                  showOnlyWhenAvailable: true,
                  endSpacing: 8,
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton.icon(
                    style: XbUiButton.textChipPrimary(context),
                    icon: _isCheckingWebsite
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          )
                        : Icon(Icons.language_outlined,
                            size: 18,
                            color: Theme.of(context).colorScheme.primary),
                    label: Text(
                      _isCheckingWebsite
                          ? AppLocalizations.of(context).checking
                          : AppLocalizations.of(context).officialWebsite,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    onPressed: _isCheckingWebsite
                        ? null
                        : () => _openOfficialWebsite(context),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: IconButton(
                    icon: Icon(
                      Icons.menu_open,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    tooltip: 'TUN',
                    onPressed: () => _showVpnSheet(context),
                  ),
                ),
              ],
            )
          : showMobileAppBar
              ? AppBar(
                  automaticallyImplyLeading: false,
                  titleSpacing: 16,
                  title: const _HomeBrandHeader(),
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                          ? Theme.of(context).colorScheme.surface
                          : Colors.white,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  systemOverlayStyle: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness:
                        Theme.of(context).brightness == Brightness.dark
                            ? Brightness.light
                            : Brightness.dark,
                    statusBarBrightness:
                        Theme.of(context).brightness == Brightness.dark
                            ? Brightness.dark
                            : Brightness.light,
                  ),
                  actions: [
                    const CouponEntryButton(
                      showOnlyWhenAvailable: true,
                      endSpacing: 8,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: TextButton.icon(
                        style: XbUiButton.textChipPrimary(context),
                        icon: _isCheckingWebsite
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              )
                            : Icon(Icons.language_outlined,
                                size: 18,
                                color: Theme.of(context).colorScheme.primary),
                        label: Text(
                          _isCheckingWebsite
                              ? AppLocalizations.of(context).checking
                              : AppLocalizations.of(context).officialWebsite,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        onPressed: _isCheckingWebsite
                            ? null
                            : () => _openOfficialWebsite(context),
                      ),
                    ),
                  ],
                )
              : null,
      body: Consumer(
        builder: (_, ref, __) {
          const horizontalPadding = 16.0;

          return Container(
            color: Theme.of(context).brightness == Brightness.dark
                ? Theme.of(context).colorScheme.surface
                : const Color(0xFFFAFBFD),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (!isDesktop && !isTvHome) {
                  final textScale =
                      MediaQuery.textScalerOf(context).scale(14) / 14;
                  final compact = shouldUseCompactHomeLayout(context) ||
                      constraints.maxHeight - insets.vertical < 560 ||
                      textScale > 1.3;
                  // Android can scroll on short screens. Keep the full notice
                  // and plan card even when the connection controls shrink.
                  final compactNotice = compact && !AndroidHandheldLayout.enabled;
                  final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
                  final buttonSize = compact ? 144.0 : (tablet ? 168.0 : 151.2);
                  final statusHeight = 40.0 * textScale.clamp(1.0, 2.0);
                  final modeHeight = 48.0 * textScale.clamp(1.0, 2.0);
                  return MobileHomeLayout(
                    scrollInsets: insets,
                    information: _buildTopInfoSection(compact: compactNotice),
                    informationHeight: compactNotice
                        ? 72.0 * textScale.clamp(1.0, 2.0)
                        : 148.0 * textScale.clamp(1.0, 2.0),
                    connectionHeight:
                        buttonSize + 24 + statusHeight + 20 + modeHeight,
                    nodeHeight: 64.0 * textScale.clamp(1.0, 2.0),
                    nodeSelector: const NodeSelectorBar(),
                    connection: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox.square(
                          dimension: buttonSize,
                          child: FCboardConnectButton(
                              isFloating: false, outerSize: buttonSize),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                            height: statusHeight,
                            child: _buildStatusText(height: statusHeight)),
                        const SizedBox(height: 20),
                        SizedBox(
                            height: modeHeight,
                            child: FCboardOutboundMode(
                              height: 44.0 * textScale.clamp(1.0, 2.0),
                              maxWidth: 230.0 * textScale.clamp(1.0, 2.0),
                            )),
                      ],
                    ),
                  );
                }

                // 桌面端：响应式最大宽度
                const contentMaxWidth = double.infinity;

                final compactMode = shouldUseCompactHomeLayout(context) ||
                    (!isDesktop && constraints.maxHeight < 560);
                final topInfoSlotHeight = isDesktop
                    ? 136.0
                    : compactMode
                        ? 72.0
                        : 148.0;
                final isLandscapeHome =
                    constraints.maxWidth > constraints.maxHeight;
                final isPortraitHome =
                    constraints.maxHeight >= constraints.maxWidth;
                // Keep announcements reachable on small screens, using a
                // compact row instead of hiding the entire information slot.
                final topInfoTopGap = 12.0;
                final shouldCompactConnectButton =
                    compactMode || isLandscapeHome;
                final connectButtonScale =
                    shouldCompactConnectButton ? 0.9 : 1.0;
                final connectButtonSize = 151.2 * connectButtonScale;
                final buttonSlotHeight = 168.0 * connectButtonScale;
                const connectionStatusGap = 5.0;
                const statusRowHeight = 40.0;
                const outboundModeHeight = 48.0;
                const nodeSelectorHeight = 56.0;
                const sectionGap = 4.0;
                final nodeBottomInset = compactMode
                    ? (isLandscapeHome ? 24.0 : 22.0)
                    : (isPortraitHome ? 8.0 : 18.0);
                final headerHeight = isDesktop && !compactMode ? 42.0 : 0.0;
                final topInfoHeight =
                    topInfoSlotHeight + topInfoTopGap + (isDesktop ? 8.0 : 0.0);
                final minBottomGap = compactMode ? 16.0 : 28.0;
                final fixedHeight = headerHeight +
                    topInfoHeight +
                    buttonSlotHeight +
                    connectionStatusGap +
                    statusRowHeight +
                    outboundModeHeight +
                    nodeSelectorHeight +
                    nodeBottomInset +
                    12.0 +
                    minBottomGap;
                final availableGap =
                    (constraints.maxHeight - fixedHeight).clamp(0.0, 240.0);
                final minTopGapForLowerHalf = (constraints.maxHeight * 0.5 -
                        headerHeight -
                        topInfoHeight -
                        buttonSlotHeight / 2)
                    .clamp(0.0, availableGap);
                final targetTopGap = availableGap * (compactMode ? 0.28 : 0.36);
                final adaptiveTopGap = (targetTopGap < minTopGapForLowerHalf
                        ? minTopGapForLowerHalf
                        : targetTopGap) +
                    (isDesktop ? 20.0 : 0.0);
                final adaptiveBottomGap =
                    minBottomGap + (availableGap - adaptiveTopGap);

                // 纯 Flex 布局：优先保留连接按钮、模式切换和线路选择。
                final content = Stack(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: contentMaxWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
// Desktop header is now rendered in the AppBar (stays fixed on scroll).
                            // ── 未连接显示公告，已连接显示套餐信息。空间不足时隐藏，优先保留主操作区。 ──
                            if (isDesktop)
                              Padding(
                                padding: EdgeInsets.only(
                                    left: horizontalPadding,
                                    right: horizontalPadding,
                                    top: topInfoTopGap),
                                child: SizedBox(
                                  height: topInfoSlotHeight,
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: _buildTopInfoSection(
                                        compact: compactMode),
                                  ),
                                ),
                              )
                            else
                              Padding(
                                padding: EdgeInsets.only(
                                  left: horizontalPadding,
                                  right: horizontalPadding,
                                  top: topInfoTopGap,
                                ),
                                child: SizedBox(
                                  height: topInfoSlotHeight,
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: _buildTopInfoSection(
                                        compact: compactMode),
                                  ),
                                ),
                              ),
                            // ── 主操作区按可用高度自适应，按钮中心不高于屏幕中线 ──
                            SizedBox(height: adaptiveTopGap),
                            // ── 连接按钮（仅圆圈，Flexible 自动缩放）──
                            SizedBox(
                              height: buttonSlotHeight,
                              child: Center(
                                child: SizedBox(
                                  width: connectButtonSize,
                                  height: connectButtonSize,
                                  child: FCboardConnectButton(
                                    isFloating: false,
                                    outerSize: connectButtonSize,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: connectionStatusGap),
                            // ── 状态文字（独立于按钮，固定高度不被 Flex 压缩）──
                            _buildConnectionStatusRow(),
                            // ── 模式选择：在状态文字和底部节点选择之间居中 ──
                            SizedBox(height: adaptiveBottomGap / 2),
                            const SizedBox(
                              height: outboundModeHeight,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: horizontalPadding),
                                child: FCboardOutboundMode(),
                              ),
                            ),
                            SizedBox(height: adaptiveBottomGap / 2),
                            // ── 节点选择器保持在下方；TV 在右侧保留账号入口 ──
                            const SizedBox(height: sectionGap),
                            SizedBox(
                              height: nodeSelectorHeight,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: horizontalPadding),
                                child: isTvHome
                                    ? Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          const Expanded(
                                            child: NodeSelectorBar(),
                                          ),
                                          const SizedBox(width: 12),
                                          SizedBox(
                                            width: 144,
                                            child:
                                                _buildTvAccountButton(context),
                                          ),
                                        ],
                                      )
                                    : const NodeSelectorBar(),
                              ),
                            ),
                            SizedBox(height: nodeBottomInset),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: content,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildTvAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final radius = BorderRadius.circular(14);

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      titleSpacing: 25,
      title: const _HomeBrandHeader(),
      backgroundColor: XbUiTokens.pageBackground(context),
      elevation: 0,
      scrolledUnderElevation: 0,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 25),
          child: TVFocusable(
            borderRadius: radius,
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FastCatSettingsPage())),
            child: ExcludeFocus(
              child: TextButton.icon(
                style: XbUiButton.textChipPrimary(context).copyWith(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                ),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const FastCatSettingsPage())),
                icon: Icon(
                  Icons.settings_outlined,
                  size: 20,
                  color: colorScheme.primary,
                ),
                label: Badge(
                  isLabelVisible: ref.watch(updateCheckProvider).hasUpdate,
                  child: Text(
                      Localizations.localeOf(context).languageCode == 'zh'
                          ? '工具设置'
                          : 'Tools & settings',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: XbFontWeight.semibold,
                      )),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTvHomeBody() {
    return Container(
      color: XbUiTokens.pageBackground(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isShort = constraints.maxHeight < 620;
          final topInfoHeight = isShort ? 124.0 : 148.0;
          final horizontalPadding =
              TVPageFrame.horizontalInset(constraints.maxWidth);
          final connectButtonSize = isShort ? 150.0 : 188.0;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              19,
              horizontalPadding,
              23,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: topInfoHeight,
                  child: _buildTvTopInfoSection(),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _buildTvConnectionPanel(connectButtonSize),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        flex: 6,
                        child: _buildTvControlPanel(
                          isShort: isShort,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTvConnectionPanel(double connectButtonSize) {
    return Container(
      decoration: _tvCardDecoration(context),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Center(
              child: SizedBox.square(
                dimension: connectButtonSize,
                child: FCboardConnectButton(
                  isFloating: false,
                  outerSize: connectButtonSize,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          _buildConnectionStatusRow(),
        ],
      ),
    );
  }

  Widget _buildTvControlPanel({
    required bool isShort,
  }) {
    final modeHeight = isShort ? 96.0 : 116.0;
    final nodeHeight = isShort ? 62.0 : 72.0;
    final accountHeight = isShort ? 70.0 : 82.0;
    const versionLineHeight = 20.0;
    final l10n = AppLocalizations.of(context);
    final chinese = Localizations.localeOf(context).languageCode == 'zh';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: modeHeight,
          child: _buildTvModeCard(),
        ),
        const Spacer(),
        SizedBox(
          height: nodeHeight,
          child: const NodeSelectorBar(),
        ),
        const Spacer(),
        SizedBox(
          height: accountHeight,
          child: _buildTvAccountCard(),
        ),
        const Spacer(),
        SizedBox(
          height: versionLineHeight,
          child: TVVersionLink(
            label:
                '${l10n.fcboardCurrentVersion}${chinese ? '：' : ': '}V${globalState.packageInfo.version}',
            hasUpdate: ref.watch(updateCheckProvider).hasUpdate,
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FastCatAboutPage())),
          ),
        ),
      ],
    );
  }

  Widget _buildTvTopInfoSection() {
    final radius = BorderRadius.circular(XbUiTokens.radiusCard);
    final isRunning =
        ref.watch(runTimeProvider.select((state) => state != null));
    if (!isRunning) {
      return const _HomeNoticeCard();
    }
    return TVFocusable(
      borderRadius: radius,
      onPressed: _refreshHomeSubscriptionInfo,
      child: ExcludeFocus(child: _buildUsageSection()),
    );
  }

  Future<void> _refreshHomeSubscriptionInfo() async {
    if (_isRefreshingSubscriptionInfo) return;
    setState(() => _isRefreshingSubscriptionInfo = true);
    try {
      await ref.read(fcboardUserProvider.notifier).refreshSubscriptionInfo(
            importProfile: false,
            source: '首页套餐卡片',
          );
    } catch (_) {
      if (mounted) {
        FCboardNotification.showError(
            Localizations.localeOf(context).languageCode == 'zh'
                ? '套餐信息刷新失败，请稍后重试'
                : 'Could not refresh plan information. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isRefreshingSubscriptionInfo = false);
    }
  }

  Widget _buildTvModeCard() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      decoration: _tvCardDecoration(context),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.alt_route, size: 20, color: colorScheme.primary),
              const SizedBox(width: 9),
              Text(
                AppLocalizations.of(context).fcboardProxyMode,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: XbFontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Expanded(
            child: FCboardOutboundMode(
              maxWidth: double.infinity,
              height: 44,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTvAccountCard() {
    return Consumer(
      builder: (context, ref, _) {
        final authState = ref.watch(fcboardUserProvider);
        final userInfo = ref.watch(userInfoProvider);
        final subscriptionInfo = ref.watch(subscriptionInfoProvider);
        final email = authState.email?.trim().isNotEmpty == true
            ? authState.email!
            : userInfo?.email.trim().isNotEmpty == true
                ? userInfo!.email
                : subscriptionInfo?.email.trim().isNotEmpty == true
                    ? subscriptionInfo!.email
                    : AppLocalizations.of(context).account;
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final l10n = AppLocalizations.of(context);
        final radius = BorderRadius.circular(XbUiTokens.radiusCard);
        void openAccount() => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AccountInfoPage()));

        return Semantics(
          button: true,
          label: '${l10n.fcboardAccountInfo}，$email',
          child: TVFocusable(
            borderRadius: radius,
            onPressed: openAccount,
            child: ExcludeFocus(
              child: Container(
                decoration: _tvCardDecoration(context),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_outline,
                        size: 24,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.fcboardAccountInfo,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: XbFontWeight.semibold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right,
                        color: colorScheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _tvCardDecoration(BuildContext context) {
    return BoxDecoration(
      color: XbUiCardStyle.background(context),
      borderRadius: BorderRadius.circular(XbUiTokens.radiusCard),
      border: Border.all(color: XbUiTokens.cardBorder(context)),
      boxShadow: XbUiCardStyle.shadowColor(context) == null
          ? null
          : [
              BoxShadow(
                color: XbUiCardStyle.shadowColor(context)!,
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
    );
  }

  Widget _buildTvAccountButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(14);
    void openAccount() => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AccountInfoPage()));

    return TVFocusable(
      borderRadius: radius,
      onPressed: openAccount,
      child: ExcludeFocus(
        child: OutlinedButton.icon(
          style: XbUiButton.outlinedNeutral(context).copyWith(
            foregroundColor:
                WidgetStatePropertyAll(colorScheme.onSurfaceVariant),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: radius),
            ),
          ),
          onPressed: openAccount,
          icon: const Icon(Icons.person_outline, size: 18),
          label: Text(l10n.fcboardAccountInfo),
        ),
      ),
    );
  }

  void _showVpnSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    Timer? closeTimer;
    showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.only(top: kToolbarHeight + 8, right: 8),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            color: isDark
                ? Theme.of(context).colorScheme.surfaceContainer
                : Colors.white,
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: 260,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FastCatTunToggle(
                    onChanged: () {
                      closeTimer?.cancel();
                      closeTimer = Timer(const Duration(milliseconds: 500), () {
                        if (context.mounted &&
                            rootNavigator.mounted &&
                            ModalRoute.of(context)?.isCurrent == true) {
                          rootNavigator.pop();
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).whenComplete(() => closeTimer?.cancel());
  }

  Future<void> _openOfficialWebsite(BuildContext context) async {
    final l10n = AppLocalizations.of(context);

    setState(() => _isCheckingWebsite = true);

    final success = await WebsiteUrlResolver.openWithFallback(
      primaryUrls: FCboardConfig.websiteUrls,
      fallbackLocalUrl: () => ConfigFileLoaderHelper.getFallbackWebsiteUrl(),
      fallbackApiUrl: () async {
        try {
          final sdk = await ref.read(fcboardSdkProvider.future);
          final resp = await sdk.httpService.getRequest('/guest/comm/config');
          final data = resp['data'] as Map<String, dynamic>?;
          return data?['app_url'] as String? ?? '';
        } catch (_) {
          return '';
        }
      },
    );

    setState(() => _isCheckingWebsite = false);

    if (!success && mounted) {
      FCboardNotification.showError(l10n.cannotGetWebUrl);
    }
  }

  Widget _buildTopInfoSection({bool compact = false}) {
    return Consumer(
      builder: (context, ref, _) {
        final isRunning = ref.watch(runTimeProvider.select((s) => s != null));
        return compact
            ? const _HomeNoticeCard(compact: true)
            : isRunning
                ? Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(XbUiTokens.radiusCard),
                      onTap: _refreshHomeSubscriptionInfo,
                      child: _buildUsageSection(),
                    ),
                  )
                : const _HomeNoticeCard();
      },
    );
  }

  Widget _buildUsageSection() {
    if (system.isTV) {
      return TVSubscriptionInfoCard(
        isSyncing: _isRefreshingSubscriptionInfo,
        contentAlignment: MainAxisAlignment.center,
      );
    }
    return Consumer(
      builder: (context, ref, child) {
        final isDesktop =
            Platform.isLinux || Platform.isWindows || Platform.isMacOS;
        final userInfo = ref.watch(userInfoProvider);
        final subscriptionInfo = ref.watch(subscriptionInfoProvider);
        final currentProfile = ref.watch(currentProfileProvider);

        // Use profile's Subscription-Userinfo headers when available.
        // Fall back to FCboard API data (subscriptionInfo) when the Mihomo profile
        // doesn't include Subscription-Userinfo response headers, or when the
        // profile hasn't been imported yet. Only synthesize if the user has an
        // active plan (planId > 0) to avoid showing valid status for no-plan users.
        fl_models.SubscriptionInfo? profileSubscriptionInfo =
            currentProfile?.subscriptionInfo;
        if (profileSubscriptionInfo == null &&
            subscriptionInfo != null &&
            subscriptionInfo.planId > 0) {
          profileSubscriptionInfo = fl_models.SubscriptionInfo(
            upload: subscriptionInfo.uploadedBytes,
            download: subscriptionInfo.downloadedBytes,
            total: subscriptionInfo.transferLimit,
            expire: subscriptionInfo.expiredAt != null
                ? subscriptionInfo.expiredAt!.millisecondsSinceEpoch ~/ 1000
                : 0,
          );
        }

        return SubscriptionUsageCard(
          subscriptionInfo: subscriptionInfo,
          userInfo: userInfo,
          profileSubscriptionInfo: profileSubscriptionInfo,
          showActions: false,
          usePlainBackground: true,
          prefixUsedTraffic: true,
          fixedHeight: isDesktop ? 136 : 148,
          contentAlignment: MainAxisAlignment.center,
          isSyncing: _isRefreshingSubscriptionInfo,
        );
      },
    );
  }

  Widget _buildConnectionStatusRow() {
    return SizedBox(
      height: 40,
      child: Center(
        child: _buildStatusText(),
      ),
    );
  }

  Widget _buildStatusText({double height = 38}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      child: ValueListenableBuilder<bool>(
        valueListenable: globalState.coreStatusReadyNotifier,
        builder: (context, isCoreStatusReady, _) {
          if (!isCoreStatusReady) {
            return ValueListenableBuilder<bool>(
              valueListenable: globalState.coreStatusRecoveringNotifier,
              builder: (context, isRecovering, _) => Center(
                child: Text(
                  isRecovering
                      ? AppLocalizations.of(context).fcboardServiceRecovering
                      : AppLocalizations.of(context).fcboardInitializing,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: XbFontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            );
          }
          return Consumer(
            builder: (_, ref, __) {
              final runTime = ref.watch(runTimeProvider);
              final isRunning = runTime != null;

              if (!isRunning) {
                return Center(
                  child: Text(
                    AppLocalizations.of(context).notConnected,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          // fontSize inherited from titleSmall
                          fontWeight: XbFontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                );
              }

              return Center(
                child: Text(
                  AppLocalizations.of(context).connected,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        // fontSize inherited from titleSmall
                        fontWeight: XbFontWeight.bold,
                        color: isDark
                            ? Colors.green.shade300
                            : Colors.green.shade700,
                      ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 等待订阅导入完成后再检查订阅状态（备用方案）
  /// 如果3秒后还没有触发导入完成监听器，则主动检查
  void _waitForSubscriptionImportThenCheck() async {
    await Future.delayed(const Duration(seconds: 3));

    // 如果已经通过监听器检查过了，就不再检查
    if (_hasCheckedSubscriptionStatus) {
      return;
    }

    _hasCheckedSubscriptionStatus = true;
    if (mounted) {
      subscriptionStatusChecker.checkSubscriptionStatusOnStartup(context, ref);
    }
  }

  void _showTokenExpiredDialog(String failureCode) {
    if (!mounted) return;
    if (_isTokenExpiredDialogVisible) return;
    if (!ref.read(fcboardUserProvider).isAuthenticated) {
      ref.read(fcboardUserProvider.notifier).clearTokenExpiredError();
      return;
    }
    _isTokenExpiredDialogVisible = true;
    // 保存外层页面 context 的 navigator 和 router，弹窗 pop 后弹窗 context 已失效
    final outerContext = context;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Consumer(
        builder: (context, dialogRef, _) {
          final latestCode = dialogRef.watch(
                fcboardUserProvider.select((state) => state.errorMessage),
              ) ??
              failureCode;
          final appLocalizations = AppLocalizations.of(context);
          final (dialogTitle, dialogContent) = switch (latestCode) {
            SessionTerminationCode.deviceKickedByNewLogin => (
                appLocalizations.fcboardDeviceKickedTitle,
                appLocalizations.fcboardDeviceKickedContent,
              ),
            SessionTerminationCode.deviceRevoked => (
                appLocalizations.fcboardDeviceSessionRevokedTitle,
                appLocalizations.fcboardDeviceSessionRevokedContent,
              ),
            _ => (
                appLocalizations.fcboardTokenExpiredTitle,
                appLocalizations.fcboardTokenExpiredContent,
              ),
          };
          return PopScope(
            canPop: false,
            child: _TokenExpiredDialog(
              title: dialogTitle,
              content: dialogContent,
              actionLabel: appLocalizations.fcboardRelogin,
              onRelogin: () async {
                final userNotifier =
                    dialogRef.read(fcboardUserProvider.notifier);
                await userNotifier.handleTokenExpired();
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext, rootNavigator: true).pop();
                }
                if (outerContext.mounted) {
                  GoRouter.of(outerContext).go('/login');
                }
              },
            ),
          );
        },
      ),
    ).whenComplete(() {
      _isTokenExpiredDialogVisible = false;
      if (mounted) {
        ref.read(fcboardUserProvider.notifier).clearTokenExpiredError();
      }
    });
  }
}
