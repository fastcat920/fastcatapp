import '../../api/interfaces/order_api.dart';
import '../../api/models/order_model.dart';
import '../../api/models/payment_model.dart';
import '../../api/models/coupon_model.dart';
import '../../panels/fcboard/apis/fcboard_order_api.dart';
import '../../panels/fcboard/apis/fcboard_coupon_api.dart';
import '../../panels/fcboard/models/fcboard_order_models.dart';
import '../../panels/fcboard/models/fcboard_coupon_models.dart'; // Reusing FCboard models if compatible, or FCboard models

/// Maps the shared FCboard order payload without dropping FCboard's locked
/// pricing fields. Kept outside the adapter so the mapping can be regression
/// tested independently from HTTP.
OrderModel mapFCboardOrder(Order order) {
  return OrderModel(
    planId: order.planId,
    tradeNo: order.tradeNo,
    totalAmount: order.totalAmount,
    balanceAmount: order.balanceAmount,
    handlingAmount: order.handlingAmount,
    paymentId: order.paymentId,
    surplusAmount: order.surplusAmount,
    refundAmount: order.refundAmount,
    depositAmount: order.depositAmount,
    depositBonusAmount: order.depositBonusAmount,
    depositCreditedAmount: order.depositCreditedAmount,
    depositSource: order.depositSource,
    commissionBalance: order.commissionBalance,
    actualCommissionBalance: order.actualCommissionBalance,
    period: order.period,
    status: order.status,
    createdAt: order.createdAt,
    couponPrice: order.couponPrice,
    couponCode: order.couponCode,
    discountAmount: order.discountAmount,
    flashSaleDiscountAmount: order.flashSaleDiscountAmount,
    couponDiscountAmount: order.couponDiscountAmount,
    orderPlan: order.orderPlan != null
        ? OrderPlanModel(
            id: order.orderPlan!.id,
            name: order.orderPlan!.name,
            onetimePrice: order.orderPlan!.onetimePrice,
            content: order.orderPlan!.content,
          )
        : null,
  );
}

class FCboardOrderAdapter implements OrderApi {
  final FCboardOrderApi _api;
  final FCboardCouponApi _couponApi;

  FCboardOrderAdapter(this._api, this._couponApi);

  @override
  Future<List<OrderModel>> getOrders({int page = 1, int pageSize = 30}) async {
    final allOrders = <Order>[];
    var currentPage = page;
    while (true) {
      final response =
          await _api.fetchUserOrders(page: currentPage, pageSize: pageSize);
      final data = response.data;
      if (data.isEmpty) break;
      allOrders.addAll(data);
      if (data.length < pageSize) break;
      currentPage++;
    }
    return allOrders.map(mapFCboardOrder).toList();
  }

  @override
  Future<OrdersPageResult> getOrdersPage(
      {required int page, int pageSize = 30}) async {
    final response = await _api.fetchUserOrders(page: page, pageSize: pageSize);
    final orders = response.data.map(mapFCboardOrder).toList();
    return OrdersPageResult(
        orders: orders, total: response.total ?? orders.length);
  }

  @override
  Future<String> createOrder(int planId, String period,
      {String? couponCode, int? depositAmount}) async {
    final response = await _api.createOrder(
      planId: planId,
      period: period,
      couponCode: couponCode,
      depositAmount: depositAmount,
    );
    if (response.data == null) {
      throw Exception('Order creation failed: no data returned');
    }
    return response.data!;
  }

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods(String tradeNo) async {
    // FCboard API returns all payment methods, tradeNo is not used in this specific API call
    final response = await _api.getPaymentMethods();
    if (response.data == null) return [];
    return response.data!.map(_mapPaymentMethod).toList();
  }

  @override
  Future<PaymentResultModel> checkoutOrder(
      String tradeNo, String method) async {
    final response = await _api.submitPayment(tradeNo: tradeNo, method: method);

    if (response.type == -1) {
      // 免费/余额支付成功
      return PaymentResultModel.success(message: 'Payment successful');
    } else if (response.type == 0 || response.type == 1) {
      // 二维码 / URL 跳转支付
      final url = response.data;
      if (url is String && url.isNotEmpty) {
        return PaymentResultModel.redirect(url: url);
      }
      return PaymentResultModel.failed(
          message: 'Payment redirect URL is empty or invalid');
    } else if (response.type == 2) {
      // 即时完成（Stripe 扣款）
      return PaymentResultModel.success(message: 'Payment successful');
    } else {
      return PaymentResultModel.failed(
          message: 'Unknown payment result type: ${response.type}');
    }
  }

  @override
  Future<bool> cancelOrder(String tradeNo) async {
    final response = await _api.cancelOrder(tradeNo);
    return response.data ==
        null; // Assuming null data means success for void return
  }

  Future<PaymentMethodModel?> getOrderPaymentMethod(String tradeNo) async {
    // FCboardOrderApi doesn't have getOrderPaymentMethod.
    // It has getPaymentMethods() which returns all methods.
    return null;
  }

  @override
  Future<OrderModel> getOrder(String tradeNo) async {
    final order = await _api.getOrderDetails(tradeNo);
    return mapFCboardOrder(order);
  }

  PaymentMethodModel _mapPaymentMethod(PaymentMethod method) {
    return PaymentMethodModel(
      id: method.id,
      name: method.name,
      paymentMethod: method.name, // Fallback to name
      icon: method.icon,
      isAvailable: method.isAvailable,
      config: method.config,
    );
  }

  @override
  Future<CouponModel?> checkCoupon(String code, int planId) async {
    try {
      final response = await _couponApi.checkCoupon(code, planId);
      if (response.data == null) return null;
      return _mapCoupon(response.data!);
    } catch (e) {
      return null;
    }
  }

  CouponModel _mapCoupon(CouponData coupon) {
    return CouponModel(
      id: coupon.id,
      name: coupon.name,
      code: coupon.code,
      type: coupon.type,
      value: coupon.value,
      limitUse: coupon.limitUse,
      limitUseWithUser: coupon.limitUseWithUser,
      limitPlanIds: coupon.limitPlanIds,
      limitPeriod: coupon.limitPeriod,
      startedAt: coupon.startedAt,
      endedAt: coupon.endedAt,
      show: coupon.show,
      createdAt: coupon.createdAt,
      updatedAt: coupon.updatedAt,
    );
  }
}
