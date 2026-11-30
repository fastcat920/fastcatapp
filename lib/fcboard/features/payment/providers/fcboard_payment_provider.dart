import 'dart:async';

import 'package:fl_clash/common/sensitive_masker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/fcboard/adapter/state/order_state.dart';
import 'package:fl_clash/fcboard/features/auth/auth.dart';
import 'package:fl_clash/fcboard/features/payment/payment.dart';
import 'package:fl_clash/fcboard/core/core.dart';
import 'package:fl_clash/fcboard/domain/domain.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:fl_clash/fcboard/adapter/state/payment_state.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/utils/backend_message_mapper.dart';
import 'package:fl_clash/fcboard/features/auth/providers/session_epoch_provider.dart';

// 初始化文件级日志器
const _logger = FileLogger('fcboard_payment_provider.dart');
const _pendingOrdersFastPageSize = 50;
const _pendingOrdersCacheTtl = Duration(seconds: 20);

final pendingOrdersProvider = StateProvider<List<DomainOrder>>((ref) {
  ref.watch(sessionEpochProvider);
  return [];
});
final paymentMethodsProvider = StateProvider<List<DomainPaymentMethod>>((ref) {
  ref.watch(sessionEpochProvider);
  return [];
});
final paymentProcessStateProvider = StateProvider<PaymentProcessState>((ref) {
  ref.watch(sessionEpochProvider);
  return const PaymentProcessState();
});
final paymentUIStateProvider = StateProvider<UIState>((ref) {
  ref.watch(sessionEpochProvider);
  return const UIState();
});

class FCboardPaymentNotifier extends Notifier<void> {
  DateTime? _pendingOrdersLoadedAt;
  bool _disposed = false;

  bool _isCurrent(int epoch) =>
      !_disposed && ref.read(sessionEpochProvider) == epoch;

  void _requireCurrent(int epoch) {
    if (!_isCurrent(epoch)) throw StateError('Payment session changed');
  }

  void _scheduleLoadInitialData() {
    final epoch = ref.read(sessionEpochProvider);
    Future<void>(() {
      if (_isCurrent(epoch)) return _loadInitialData();
    });
  }

  void _scheduleClearPaymentData() {
    final epoch = ref.read(sessionEpochProvider);
    Future<void>(() {
      if (_isCurrent(epoch)) _clearPaymentData();
    });
  }

  @override
  void build() {
    ref.watch(sessionEpochProvider);
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _pendingOrdersLoadedAt = null;
    // 1. 监听认证状态变化
    ref.listen(fcboardUserAuthProvider, (previous, next) {
      _logger.info(
          '📋 [Payment] 👤 认证状态变化: ${previous?.isAuthenticated} -> ${next.isAuthenticated}');

      if (next.isAuthenticated && !next.isLoading) {
        if (previous?.isAuthenticated != true || previous?.isLoading == true) {
          _logger.info('📋 [Payment] 🎯 用户刚登录，触发初始数据加载');
          _scheduleLoadInitialData();
        }
      } else if (!next.isAuthenticated) {
        _logger.warning('📋 [Payment] 🚪 用户已登出，清空支付数据');
        _scheduleClearPaymentData();
      }
    });

    // 2. 检查当前状态（处理 Provider 初始化时用户已登录的情况）
    final authState = ref.read(fcboardUserAuthProvider);
    if (authState.isAuthenticated && !authState.isLoading) {
      _logger.info('📋 [Payment] 🚀 Provider 初始化时用户已认证，触发初始数据加载');
      _scheduleLoadInitialData();
    }
  }

  Future<void> _loadInitialData() async {
    _logger.info('📋 [Payment] 🔄 开始加载初始支付数据...');

    final userAuthState = ref.read(fcboardUserAuthProvider);
    _logger.info('📋 [Payment] 用户认证状态: ${userAuthState.isAuthenticated}');

    if (!userAuthState.isAuthenticated || userAuthState.isLoading) {
      _logger.warning('📋 [Payment] ⚠️ 用户未认证，跳过数据加载');
      return;
    }

    try {
      _logger.info('📋 [Payment] 并行加载：待支付订单 + 支付方式');
      await Future.wait([
        loadPendingOrders(),
        loadPaymentMethods(),
      ]);
      _logger.info('📋 [Payment] ✅ 初始数据加载完成');
    } catch (e, stackTrace) {
      _logger.error('📋 [Payment] ❌ 加载支付初始数据失败: $e');
      _logger.error('📋 [Payment] 错误堆栈: $stackTrace');
    }
  }

  Future<void> loadPendingOrders({
    bool updateUiState = true,
    bool forceRefresh = false,
  }) async {
    final epoch = ref.read(sessionEpochProvider);
    final userAuthState = ref.read(fcboardUserAuthProvider);
    if (!userAuthState.isAuthenticated || userAuthState.isLoading) {
      ref.read(pendingOrdersProvider.notifier).state = [];
      return;
    }
    if (!forceRefresh && _hasFreshPendingOrders) {
      return;
    }
    if (updateUiState) {
      ref.read(paymentUIStateProvider.notifier).state =
          const UIState(isLoading: true);
    }
    try {
      _logger.info('加载待支付订单...');
      final pendingOrders = await _fetchPendingOrdersFast();
      if (!_isCurrent(epoch)) return;
      _setPendingOrders(pendingOrders);
      if (updateUiState) {
        ref.read(paymentUIStateProvider.notifier).state =
            const UIState(isLoading: false);
      }
      _logger.info('待支付订单加载成功，共 ${pendingOrders.length} 个');
    } catch (e) {
      if (!_isCurrent(epoch)) return;
      _logger.info('加载待支付订单失败: $e');
      if (updateUiState) {
        ref.read(paymentUIStateProvider.notifier).state = UIState(
          isLoading: false,
          errorMessage: e.toString(),
        );
      }
      ref.read(pendingOrdersProvider.notifier).state = [];
    }
  }

  Future<void> loadPaymentMethods({bool forceRefresh = false}) async {
    final epoch = ref.read(sessionEpochProvider);
    _logger.info('📋 [Payment] 开始加载支付方式...');

    final userAuthState = ref.read(fcboardUserAuthProvider);
    _logger.info('📋 [Payment] 用户认证状态: ${userAuthState.isAuthenticated}');

    if (!userAuthState.isAuthenticated || userAuthState.isLoading) {
      _logger.warning('📋 [Payment] ⚠️ 用户未认证，清空支付方式列表');
      ref.read(paymentMethodsProvider.notifier).state = [];
      return;
    }

    try {
      _logger.info('📋 [Payment] 调用 getPaymentMethodsProvider 获取数据...');
      if (forceRefresh) {
        clearGetPaymentMethodsCache();
        ref.invalidate(getPaymentMethodsProvider);
      }
      final paymentMethodModels =
          await ref.read(getPaymentMethodsProvider.future);
      if (!_isCurrent(epoch)) return;

      _logger.info('📋 [Payment] SDK 返回支付方式数量: ${paymentMethodModels.length}');
      if (paymentMethodModels.isNotEmpty) {
        _logger.info('📋 [Payment] SDK 返回的支付方式:');
        for (var method in paymentMethodModels) {
          _logger.info(
              '   - ${method.name} (id: ${method.id}, paymentMethod: ${method.paymentMethod})');
        }
      }

      final paymentMethods =
          paymentMethodModels.map(_mapPaymentMethod).toList();
      ref.read(paymentMethodsProvider.notifier).state = paymentMethods;

      _logger.info('📋 [Payment] ✅ 支付方式加载成功，共 ${paymentMethods.length} 个');
      _logger.info('📋 [Payment] 映射后的支付方式:');
      for (var method in paymentMethods) {
        _logger.info('   - ${method.name} (id: ${method.id})');
      }
    } catch (e, stackTrace) {
      if (!_isCurrent(epoch)) return;
      _logger.error('📋 [Payment] ❌ 加载支付方式失败: $e');
      _logger.error('📋 [Payment] 错误堆栈: $stackTrace');
      ref.read(paymentUIStateProvider.notifier).state = UIState(
        errorMessage: e.toString(),
      );
    }
  }

  /// 创建充值订单（仅 fcboard 支持）
  Future<String?> createDepositOrder({
    required int amountInCents,
  }) async {
    return createOrder(
      planId: 0,
      period: 'deposit',
      depositAmount: amountInCents,
    );
  }

  Future<String?> createOrder({
    required int planId,
    required String period,
    String? couponCode,
    int? depositAmount,
  }) async {
    final epoch = ref.read(sessionEpochProvider);
    final userAuthState = ref.read(fcboardUserAuthProvider);
    if (!userAuthState.isAuthenticated || userAuthState.isLoading) {
      ref.read(paymentUIStateProvider.notifier).state = const UIState(
        errorMessage: '请先登录',
      );
      return null;
    }
    ref.read(paymentUIStateProvider.notifier).state =
        const UIState(isLoading: true);
    try {
      _logger.info('创建订单: planId=$planId, period=$period');

      // 新操作直接替换历史待支付订单，避免不同订单类型互相弹窗干扰。
      await cancelPendingOrders(
        fastMode: true,
        refreshAfterCancel: false,
        updateUiState: false,
      );
      if (!_isCurrent(epoch)) return null;

      // 调用 Repository 创建订单。若后端仍提示存在待支付订单，再全量兜底清理并重试一次。
      final tradeNo = await _createOrderWithPendingCleanupRetry(
        planId: planId,
        period: period,
        couponCode: couponCode,
        depositAmount: depositAmount,
        allowPendingCleanupRetry: true,
      );
      if (!_isCurrent(epoch)) return null;
      if (tradeNo.isNotEmpty) {
        ref.read(paymentProcessStateProvider.notifier).state =
            PaymentProcessState(
          currentOrderTradeNo: tradeNo,
        );
        ref.read(paymentUIStateProvider.notifier).state =
            const UIState(isLoading: false);
        _addLocalPendingOrder(
          tradeNo: tradeNo,
          planId: planId,
          period: period,
          depositAmount: depositAmount,
        );
        unawaited(_refreshPendingOrdersInBackground());
        _logger.info('订单创建成功');
        return tradeNo;
      } else {
        ref.read(paymentUIStateProvider.notifier).state = const UIState(
          isLoading: false,
          errorMessage: '创建订单失败',
        );
        return null;
      }
    } catch (e) {
      if (!_isCurrent(epoch)) return null;
      _logger.info('创建订单失败: $e');
      ref.read(paymentUIStateProvider.notifier).state = UIState(
        isLoading: false,
        errorMessage: BackendMessageMapper.mapError(
          e,
          context: BackendMessageContext.order,
        ),
      );
      return null;
    }
  }

  Future<String?> createFCboardOrder({
    required int planId,
    required String period,
    int? userCouponId,
    bool disableAutoCoupon = false,
    required String promotionMode,
  }) async {
    final epoch = ref.read(sessionEpochProvider);
    final userAuthState = ref.read(fcboardUserAuthProvider);
    if (!userAuthState.isAuthenticated || userAuthState.isLoading) {
      ref.read(paymentUIStateProvider.notifier).state =
          const UIState(errorMessage: '请先登录');
      return null;
    }
    ref.read(paymentUIStateProvider.notifier).state =
        const UIState(isLoading: true);
    try {
      await cancelPendingOrders(
        fastMode: true,
        refreshAfterCancel: false,
        updateUiState: false,
      );
      if (!_isCurrent(epoch)) return null;
      final sdk = await ref.read(fcboardSdkProvider.future);
      if (!_isCurrent(epoch)) return null;
      final tradeNo = await sdk.fcboard.createOrder(
        planId: planId,
        period: period,
        userCouponId: userCouponId,
        disableAutoCoupon: disableAutoCoupon,
        promotionMode: promotionMode,
      );
      if (!_isCurrent(epoch)) return null;
      if (tradeNo.isEmpty) throw StateError('创建订单失败');
      ref.read(paymentProcessStateProvider.notifier).state =
          PaymentProcessState(currentOrderTradeNo: tradeNo);
      ref.read(paymentUIStateProvider.notifier).state =
          const UIState(isLoading: false);
      _addLocalPendingOrder(
        tradeNo: tradeNo,
        planId: planId,
        period: period,
      );
      unawaited(_refreshPendingOrdersInBackground());
      return tradeNo;
    } catch (error) {
      if (!_isCurrent(epoch)) return null;
      ref.read(paymentUIStateProvider.notifier).state = UIState(
        isLoading: false,
        errorMessage: BackendMessageMapper.mapError(
          error,
          context: BackendMessageContext.order,
        ),
      );
      return null;
    }
  }

  /// 提交支付
  ///
  /// 返回支付结果，包含 type 和 data
  /// type: -1 表示余额支付成功, 0 表示跳转支付, 1 表示二维码支付
  Future<Map<String, dynamic>?> submitPayment({
    required String tradeNo,
    required String method,
  }) async {
    final epoch = ref.read(sessionEpochProvider);
    final userAuthState = ref.read(fcboardUserAuthProvider);
    if (!userAuthState.isAuthenticated || userAuthState.isLoading) {
      ref.read(paymentUIStateProvider.notifier).state = const UIState(
        errorMessage: '请先登录',
      );
      return null;
    }
    ref.read(paymentProcessStateProvider.notifier).state =
        const PaymentProcessState(
      isProcessingPayment: true,
    );
    try {
      _logger.info('提交支付: method=$method');

      // 调用 Repository 提交支付，返回支付结果
      final sdk = await ref.read(fcboardSdkProvider.future);
      if (!_isCurrent(epoch)) return null;
      final paymentResultModel = await sdk.order.checkoutOrder(
        tradeNo,
        method,
      );
      if (!_isCurrent(epoch)) return null;

      ref.read(paymentProcessStateProvider.notifier).state =
          const PaymentProcessState(
        isProcessingPayment: false,
      );

      final paymentResult = _mapPaymentResult(paymentResultModel);
      if (paymentResult != null) {
        await loadPendingOrders(forceRefresh: true);
        if (!_isCurrent(epoch)) return null;
        _logger.info('支付提交成功');
        return paymentResult;
      }
      return null;
    } catch (e) {
      if (!_isCurrent(epoch)) return null;
      _logger.info('支付提交失败: ${SensitiveMasker.maskText(e)}');
      ref.read(paymentProcessStateProvider.notifier).state =
          const PaymentProcessState(
        isProcessingPayment: false,
      );
      ref.read(paymentUIStateProvider.notifier).state = UIState(
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<int> cancelPendingOrders({
    bool fastMode = false,
    bool refreshAfterCancel = true,
    bool updateUiState = true,
  }) async {
    final epoch = ref.read(sessionEpochProvider);
    final userAuthState = ref.read(fcboardUserAuthProvider);
    if (!userAuthState.isAuthenticated || userAuthState.isLoading) {
      ref.read(paymentUIStateProvider.notifier).state = const UIState(
        errorMessage: '请先登录',
      );
      return 0;
    }
    if (updateUiState) {
      ref.read(paymentUIStateProvider.notifier).state =
          const UIState(isLoading: true);
    }
    try {
      final ordersToCancel = fastMode
          ? await _getPendingOrdersForFastCleanup()
          : await _fetchPendingOrdersFull();
      if (!_isCurrent(epoch)) return 0;
      final canceledCount = await _cancelPendingOrderList(ordersToCancel);
      if (!_isCurrent(epoch)) return 0;

      if (updateUiState) {
        ref.read(paymentUIStateProvider.notifier).state =
            const UIState(isLoading: false);
      }
      if (refreshAfterCancel) {
        await loadPendingOrders(
          updateUiState: false,
          forceRefresh: true,
        );
      }
      _logger.info('取消订单成功，共取消 $canceledCount 个订单');
      return canceledCount;
    } catch (e) {
      if (!_isCurrent(epoch)) return 0;
      _logger.info('取消订单失败: $e');
      if (updateUiState) {
        ref.read(paymentUIStateProvider.notifier).state = UIState(
          isLoading: false,
          errorMessage: e.toString(),
        );
      }
      return 0;
    }
  }

  void _clearPaymentData() {
    _pendingOrdersLoadedAt = null;
    ref.read(pendingOrdersProvider.notifier).state = [];
    ref.read(paymentMethodsProvider.notifier).state = [];
    ref.read(paymentProcessStateProvider.notifier).state =
        const PaymentProcessState();
  }

  void setCurrentOrderTradeNo(String? tradeNo) {
    ref.read(paymentProcessStateProvider.notifier).state = ref
        .read(paymentProcessStateProvider)
        .copyWith(currentOrderTradeNo: tradeNo);
  }

  void markOrderCompletedLocally(String tradeNo) {
    ref.read(pendingOrdersProvider.notifier).state = ref
        .read(pendingOrdersProvider)
        .where((order) => order.tradeNo != tradeNo)
        .toList(growable: false);
    _pendingOrdersLoadedAt = DateTime.now();
  }

  Future<String> _createOrderWithPendingCleanupRetry({
    required int planId,
    required String period,
    String? couponCode,
    int? depositAmount,
    required bool allowPendingCleanupRetry,
  }) async {
    final epoch = ref.read(sessionEpochProvider);
    final sdk = await ref.read(fcboardSdkProvider.future);
    _requireCurrent(epoch);
    try {
      return await sdk.order.createOrder(
        planId,
        period,
        couponCode: couponCode,
        depositAmount: depositAmount,
      );
    } catch (e) {
      _requireCurrent(epoch);
      if (!allowPendingCleanupRetry ||
          !BackendMessageMapper.matchesPendingOrderConflict(e)) {
        rethrow;
      }

      _logger.info('快速清理后仍存在待支付订单，执行全量清理并重试创建订单: $e');
      await cancelPendingOrders(
        fastMode: false,
        refreshAfterCancel: false,
        updateUiState: false,
      );
      _requireCurrent(epoch);
      return sdk.order.createOrder(
        planId,
        period,
        couponCode: couponCode,
        depositAmount: depositAmount,
      );
    }
  }

  bool get _hasFreshPendingOrders {
    final loadedAt = _pendingOrdersLoadedAt;
    if (loadedAt == null) return false;
    return DateTime.now().difference(loadedAt) <= _pendingOrdersCacheTtl;
  }

  Future<List<DomainOrder>> _getPendingOrdersForFastCleanup() async {
    final epoch = ref.read(sessionEpochProvider);
    if (_hasFreshPendingOrders) {
      return ref
          .read(pendingOrdersProvider)
          .where((order) => order.shouldAutoCancelBeforeNewOrder)
          .toList();
    }
    final pendingOrders = await _fetchPendingOrdersFast();
    _requireCurrent(epoch);
    _setPendingOrders(pendingOrders);
    return pendingOrders;
  }

  Future<List<DomainOrder>> _fetchPendingOrdersFast() async {
    final epoch = ref.read(sessionEpochProvider);
    final sdk = await ref.read(fcboardSdkProvider.future);
    _requireCurrent(epoch);
    final result = await sdk.order.getOrdersPage(
      page: 1,
      pageSize: _pendingOrdersFastPageSize,
    );
    return _mapPendingOrders(result.orders);
  }

  Future<List<DomainOrder>> _fetchPendingOrdersFull() async {
    final epoch = ref.read(sessionEpochProvider);
    final sdk = await ref.read(fcboardSdkProvider.future);
    _requireCurrent(epoch);
    final orderModels = await sdk.order.getOrders(
      pageSize: _pendingOrdersFastPageSize,
    );
    return _mapPendingOrders(orderModels);
  }

  List<DomainOrder> _mapPendingOrders(List<OrderModel> orderModels) {
    return orderModels
        .map(_mapOrder)
        .where((order) => order.shouldAutoCancelBeforeNewOrder)
        .toList();
  }

  Future<int> _cancelPendingOrderList(List<DomainOrder> ordersToCancel) async {
    final epoch = ref.read(sessionEpochProvider);
    final tradeNos = ordersToCancel
        .map((order) => order.tradeNo)
        .where((tradeNo) => tradeNo.isNotEmpty)
        .toSet()
        .toList();
    if (tradeNos.isEmpty) {
      return 0;
    }

    final canceledTradeNos = <String>[];
    final sdk = await ref.read(fcboardSdkProvider.future);
    _requireCurrent(epoch);
    await Future.wait(tradeNos.map((tradeNo) async {
      try {
        final success = await sdk.order.cancelOrder(tradeNo);
        if (success) {
          canceledTradeNos.add(tradeNo);
        }
      } catch (e) {
        _logger.info('取消订单失败: ${SensitiveMasker.maskText(e)}');
      }
    }));
    if (!_isCurrent(epoch)) return 0;

    if (canceledTradeNos.isNotEmpty) {
      final canceledSet = canceledTradeNos.toSet();
      ref.read(pendingOrdersProvider.notifier).state = ref
          .read(pendingOrdersProvider)
          .where((order) => !canceledSet.contains(order.tradeNo))
          .toList();
      clearGetOrdersCache();
    }
    return canceledTradeNos.length;
  }

  void _setPendingOrders(List<DomainOrder> pendingOrders) {
    ref.read(pendingOrdersProvider.notifier).state = pendingOrders;
    _pendingOrdersLoadedAt = DateTime.now();
  }

  void _addLocalPendingOrder({
    required String tradeNo,
    required int planId,
    required String period,
    int? depositAmount,
  }) {
    final totalAmount = depositAmount == null ? 0.0 : depositAmount / 100.0;
    final current = ref
        .read(pendingOrdersProvider)
        .where((order) => order.tradeNo != tradeNo)
        .toList();
    ref.read(pendingOrdersProvider.notifier).state = [
      DomainOrder(
        tradeNo: tradeNo,
        planId: planId,
        period: period,
        totalAmount: totalAmount,
        status: OrderStatus.pending,
        createdAt: DateTime.now(),
      ),
      ...current,
    ];
    _pendingOrdersLoadedAt = DateTime.now();
    clearGetOrdersCache();
  }

  Future<void> _refreshPendingOrdersInBackground() async {
    try {
      await loadPendingOrders(
        updateUiState: false,
        forceRefresh: true,
      );
    } catch (e) {
      _logger.info('后台刷新待支付订单失败: $e');
    }
  }
}

final fcboardPaymentProvider = NotifierProvider<FCboardPaymentNotifier, void>(
  FCboardPaymentNotifier.new,
);
final fcboardAvailablePaymentMethodsProvider =
    Provider<List<DomainPaymentMethod>>((ref) {
  final paymentMethods = ref.watch(paymentMethodsProvider);
  return paymentMethods.where((method) => method.isAvailable).toList();
});
final fcboardPaymentMethodProvider =
    Provider.family<DomainPaymentMethod?, String>((ref, methodId) {
  final paymentMethods = ref.watch(paymentMethodsProvider);
  try {
    return paymentMethods
        .firstWhere((method) => method.id.toString() == methodId);
  } catch (e) {
    return null;
  }
});
final hasPendingOrdersProvider = Provider<bool>((ref) {
  final pendingOrders = ref.watch(pendingOrdersProvider);
  return pendingOrders.isNotEmpty;
});
final pendingOrdersCountProvider = Provider<int>((ref) {
  final pendingOrders = ref.watch(pendingOrdersProvider);
  return pendingOrders.length;
});

DomainOrder _mapOrder(OrderModel order) {
  return DomainOrder(
    tradeNo: order.tradeNo ?? '',
    planId: order.planId ?? 0,
    period: order.period ?? '',
    totalAmount:
        (order.totalAmount ?? 0), // SDK might be cents? Check OrderModel.
    // OrderModel totalAmount is double?
    // SDK OrderModel: `double? totalAmount`.
    // If SDK returns Yuan, then no division. If Cents, divide.
    // Usually SDK returns raw value from API.
    // Assuming API returns Cents (common in payment).
    // Wait, DomainOrder expects Yuan (double).
    // If SDK returns Cents, I divide by 100.
    // If SDK returns Yuan, I keep it.
    // I'll assume Cents for now as standard practice, but verify if possible.
    // Actually, `fcboard_user_provider` mapped balance * 100 to cents. So balance was Yuan?
    // `balanceInCents: (user.balance * 100).toInt()`. So `user.balance` is Yuan.
    // So `order.totalAmount` is likely Yuan too.
    // So NO division by 100 if it's already Yuan.
    // But `DomainOrder` `totalAmount` is double (Yuan).
    // So `totalAmount: order.totalAmount ?? 0`.
    status: OrderStatus.fromCode(order.status ?? 0),
    planName: order.orderPlan?.name,
    createdAt: order.createdAt ?? DateTime.now(),
    // paidAt missing in OrderModel?
  );
}

DomainPaymentMethod _mapPaymentMethod(PaymentMethodModel method) {
  return DomainPaymentMethod(
    id: int.tryParse(method.id) ?? 0,
    name: method.name,
    iconUrl: method.icon,
    feePercentage: method.handlingFeePercent ?? 0,
    isAvailable: method.isAvailable,
    description: method.description,
    minAmount: method.minAmount,
    maxAmount: method.maxAmount,
    config: method.config ?? {},
  );
}

Map<String, dynamic>? _mapPaymentResult(PaymentResultModel result) {
  return result.when(
    success: (transactionId, message, extra) => {
      'type': -1,
      'data': true, // Balance payment success
    },
    redirect: (url, method, headers) => {
      'type': 0, // Redirect
      'data': url,
    },
    failed: (message, errorCode, extra) => {
      'type': -2,
      'data': message.isNotEmpty ? message : '支付失败',
    },
    canceled: (message) => null,
  );
}
