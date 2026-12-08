import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/fcboard/features/auth/utils/customer_service_helper.dart';
import 'package:fl_clash/fcboard/features/invite/providers/referral_program_provider.dart';
import 'package:fl_clash/fcboard/widgets/navigation/desktop_navigation_rail.dart';
import 'package:fl_clash/fcboard/widgets/navigation/mobile_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'adaptive_navigation_frame.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// 适配性的 Shell 布局
/// 桌面端：侧边栏（主页/套餐/邀请/我的）+ 内容区
/// 移动端：底部导航栏（主页/套餐/邀请/我的）+ 内容区
class AdaptiveShellLayout extends ConsumerStatefulWidget {
  final StatefulNavigationShell child;

  const AdaptiveShellLayout({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<AdaptiveShellLayout> createState() =>
      _AdaptiveShellLayoutState();
}

class _AdaptiveShellLayoutState extends ConsumerState<AdaptiveShellLayout> {
  @override
  void initState() {
    super.initState();
    // 主框架出现后立即预取等级数据，用户进入邀请或个人中心时可直接展示。
    Future<void>(() => ref.read(referralProgramProvider.notifier).refresh());
    ref.listenManual(
      appSettingProvider.select((s) => s.logCapture),
      (prev, next) {
        if (prev == true && next == false) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final location = GoRouterState.of(context).uri.path;
            if (location.startsWith('/logs')) {
              context.go('/');
            }
          });
        }
      },
    );
  }

  void _onDestinationSelected(BuildContext context, int index, bool isDesktop) {
    if (isDesktop) {
      // 桌面端索引动态调整：
      // Home(0) Plans(1) Invite(2) Mine(3)
      const inviteIdx = 2;
      const mineIdx = 3;

      if (index == 0) {
        context.go('/');
      } else if (index == 1) {
        context.go('/plans');
      } else if (index == inviteIdx) {
        context.go('/invite');
      } else if (index == mineIdx) {
        context.go('/mine');
      }
    } else {
      // 移动端：主页(0) 套餐(1) 邀请(2) 我的(3)
      switch (index) {
        case 0:
          context.go('/');
          break;
        case 1:
          context.go('/plans');
          break;
        case 2:
          context.go('/invite');
          break;
        case 3:
          context.go('/mine');
          break;
      }
    }
  }

  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/plans')) return 1;
    if (location.startsWith('/invite')) return 2;
    if (location.startsWith('/mine') || location == '/logs') return 3;
    return 0;
  }

  Future<void> _handleSystemBack(BuildContext context) async {
    if (CustomerServiceHelper.hideEmbeddedCustomerServiceIfVisible()) return;
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }
    await globalState.appController.handleBackOrExit();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _handleSystemBack(context);
      },
      child: AdaptiveNavigationFrame(
        hideNavigation: system.isTV,
        bottomOnly: AndroidHandheldLayout.enabled,
        extendBody: AndroidHandheldLayout.enabled &&
            const {'/', '/plans', '/invite', '/mine'}
                .contains(GoRouterState.of(context).uri.path),
        sideNavigation: DesktopNavigationRail(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) =>
              _onDestinationSelected(context, index, true),
        ),
        bottomNavigation: MobileNavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) =>
              _onDestinationSelected(context, index, false),
        ),
        child: FocusTraversalGroup(child: widget.child),
      ),
    );
  }
}
