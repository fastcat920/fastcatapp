import 'package:fl_clash/common/common.dart' show system;
import 'package:fl_clash/fcboard/features/subscription/pages/fcboard_home_page.dart';
import 'package:fl_clash/fcboard/features/subscription/pages/subscription_page.dart';
import 'package:fl_clash/fcboard/features/payment/pages/plans.dart';
import 'package:fl_clash/fcboard/features/invite/pages/invite_page.dart';
import 'package:fl_clash/fcboard/features/mine/pages/mine_page.dart';
import 'package:fl_clash/fcboard/features/mine/pages/account_info_page.dart';
import 'package:fl_clash/fcboard/features/mine/pages/device_page.dart';
import 'package:fl_clash/fcboard/features/mine/pages/gift_card_page.dart';
import 'package:fl_clash/fcboard/features/mine/pages/order_page.dart';
import 'package:fl_clash/fcboard/features/mine/pages/coupon_wallet_page.dart';
import 'package:fl_clash/fcboard/features/mine/pages/balance_records_page.dart';
import 'package:fl_clash/fcboard/features/auth/pages/login_page.dart';
import 'package:fl_clash/fcboard/features/logs/pages/fastcat_logs_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'shell_layout.dart';

/// FCboard 路由定义
/// 使用 go_router 实现类型安全的声明式路由
///
/// 分支布局（StatefulShellRoute）：
///   Branch 0: /        — 首页（桌面 idx 0，移动 idx 0）
///   Branch 1: /plans   — 套餐（桌面 idx 1，移动 idx 1），子路由 /plans/coupons
///   Branch 2: /invite  — 邀请（idx 2）
///   Branch 3: /mine    — 我的（idx 3），子路由 /mine/gift-card
///   Branch 4: /logs    — 日志旧路由，仅手机和桌面可用

final List<RouteBase> routes = [
  // StatefulShellRoute - 包含导航栏的主框架，保持各分支状态
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) {
      return AdaptiveShellLayout(child: navigationShell);
    },
    branches: [
      // Branch 0: 首页
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FCboardHomePage(),
            ),
          ),
        ],
      ),

      // Branch 1: 套餐列表
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/plans',
            name: 'plans',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PlansView(),
            ),
            routes: [
              GoRoute(
                path: 'coupons',
                name: 'coupons',
                pageBuilder: (context, state) => const MaterialPage(
                  child: CouponWalletPage(),
                ),
              ),
            ],
          ),
        ],
      ),

      // Branch 2: 邀请（桌面端"邀请"导航项）
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/invite',
            name: 'invite',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: InvitePage(),
            ),
          ),
        ],
      ),

      // Branch 3: 我的（个人中心）
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/mine',
            name: 'mine',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MinePage(),
            ),
            routes: [
              GoRoute(
                path: 'account',
                name: 'account',
                pageBuilder: (context, state) => const MaterialPage(
                  child: AccountInfoPage(),
                ),
              ),
              GoRoute(
                path: 'invite',
                name: 'mine_invite',
                pageBuilder: (context, state) => const MaterialPage(
                  child: InvitePage(),
                ),
              ),
              GoRoute(
                path: 'subscription',
                name: 'mine_subscription',
                pageBuilder: (context, state) => const MaterialPage(
                  child: SubscriptionPage(),
                ),
              ),
              GoRoute(
                path: 'orders',
                name: 'orders',
                pageBuilder: (context, state) => const MaterialPage(
                  child: OrderPage(),
                ),
              ),
              GoRoute(
                path: 'devices',
                name: 'devices',
                pageBuilder: (context, state) => const MaterialPage(
                  child: DeviceManagementPage(),
                ),
              ),
              GoRoute(
                path: 'gift-card',
                name: 'gift_card',
                pageBuilder: (context, state) => const MaterialPage(
                  child: GiftCardPage(),
                ),
              ),
              GoRoute(
                path: 'balance-records',
                name: 'balance_records',
                pageBuilder: (context, state) => const MaterialPage(
                  child: BalanceRecordsPage(),
                ),
              ),
            ],
          ),
        ],
      ),

      // Branch 4: 日志旧路由，入口现位于工具设置。
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: '/logs',
            name: 'logs',
            redirect: (context, state) => system.isTV ? '/' : null,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FastCatLogsPage(),
            ),
          ),
        ],
      ),
    ],
  ),

  // 订阅详情页面
  GoRoute(
    path: '/subscription',
    name: 'subscription',
    pageBuilder: (context, state) => const MaterialPage(
      child: SubscriptionPage(),
    ),
  ),

  // 登录页面
  GoRoute(
    path: '/login',
    name: 'login',
    pageBuilder: (context, state) => const MaterialPage(
      child: LoginPage(),
    ),
  ),
];

/// 不带过渡动画的 Page
class NoTransitionPage<T> extends Page<T> {
  const NoTransitionPage({
    required this.child,
    super.key,
    super.name,
  });

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) {
    return PageRouteBuilder<T>(
      settings: this,
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }
}
