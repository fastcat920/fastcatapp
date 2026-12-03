// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'fcboard_order_models.freezed.dart';
part 'fcboard_order_models.g.dart';

// Helper functions for DateTime to Unix timestamp conversion
int? _toUnixTimestamp(DateTime? date) => date?.millisecondsSinceEpoch == null
    ? null
    : date!.millisecondsSinceEpoch ~/ 1000;
DateTime? _fromUnixTimestamp(int? timestamp) => timestamp != null
    ? DateTime.fromMillisecondsSinceEpoch(timestamp * 1000)
    : null;

@freezed
class Order with _$Order {
  const factory Order({
    @JsonKey(name: 'plan_id') int? planId,
    @JsonKey(name: 'trade_no') String? tradeNo,
    @JsonKey(name: 'total_amount') double? totalAmount,
    @JsonKey(name: 'balance_amount') double? balanceAmount,
    @JsonKey(name: 'handling_amount') double? handlingAmount,
    @JsonKey(
      name: 'payment_id',
      fromJson: _nullableIdFromJson,
      toJson: _nullableIdToJson,
    )
    String? paymentId,
    @JsonKey(name: 'surplus_amount') double? surplusAmount,
    @JsonKey(name: 'refund_amount') double? refundAmount,
    @JsonKey(name: 'deposit_amount') double? depositAmount,
    @JsonKey(name: 'bounus') double? depositBonusAmount,
    @JsonKey(name: 'get_amount') double? depositCreditedAmount,
    @JsonKey(name: 'deposit_source') String? depositSource,
    @JsonKey(name: 'commission_balance') double? commissionBalance,
    @JsonKey(name: 'actual_commission_balance') double? actualCommissionBalance,
    String? period,
    int? status,
    @JsonKey(
        name: 'created_at',
        fromJson: _fromUnixTimestamp,
        toJson: _toUnixTimestamp)
    DateTime? createdAt,
    @JsonKey(name: 'plan') OrderPlan? orderPlan,
    @JsonKey(name: 'coupon_price') double? couponPrice,
    @JsonKey(name: 'coupon_code') String? couponCode,
    @JsonKey(name: 'discount_amount') double? discountAmount,
    @JsonKey(name: 'flash_sale_discount_amount')
    double? flashSaleDiscountAmount,
    @JsonKey(name: 'coupon_discount_amount') double? couponDiscountAmount,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}

@freezed
class OrderPlan with _$OrderPlan {
  const factory OrderPlan({
    required int id,
    required String name,
    @JsonKey(name: 'onetime_price') double? onetimePrice,
    String? content,
  }) = _OrderPlan;

  factory OrderPlan.fromJson(Map<String, dynamic> json) =>
      _$OrderPlanFromJson(json);
}

@freezed
class CreateOrderRequest with _$CreateOrderRequest {
  const factory CreateOrderRequest({
    @JsonKey(name: 'plan_id') required int planId,
    required String period,
    @JsonKey(name: 'coupon_code') String? couponCode,
  }) = _CreateOrderRequest;

  factory CreateOrderRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateOrderRequestFromJson(json);
}

@freezed
class SubmitOrderRequest with _$SubmitOrderRequest {
  const factory SubmitOrderRequest({
    @JsonKey(name: 'trade_no') required String tradeNo,
    required String method,
  }) = _SubmitOrderRequest;

  factory SubmitOrderRequest.fromJson(Map<String, dynamic> json) =>
      _$SubmitOrderRequestFromJson(json);
}

@freezed
class PaymentMethod with _$PaymentMethod {
  const factory PaymentMethod({
    @JsonKey(fromJson: _idFromJson, toJson: _idToJson)
    required String id, // Custom fromJson/toJson for id
    required String name,
    String? icon,
    @JsonKey(name: 'handling_fee_fixed') double? handlingFeeFixed,
    @JsonKey(name: 'handling_fee_percent') double? handlingFeePercent,
    // The endpoint already returns enabled methods; older servers omit this flag.
    @JsonKey(name: 'is_available', defaultValue: true)
    required bool isAvailable,
    Map<String, dynamic>? config,
  }) = _PaymentMethod;

  factory PaymentMethod.fromJson(Map<String, dynamic> json) =>
      _$PaymentMethodFromJson(json);
}

// Helper for PaymentMethod id conversion
String _idFromJson(dynamic value) {
  if (value is int) {
    return value.toString();
  } else if (value is String) {
    return value;
  }
  return ''; // Default or handle error
}

dynamic _idToJson(String value) =>
    value; // No special conversion needed for toJson

String? _nullableIdFromJson(dynamic value) {
  if (value == null) return null;
  final id = value.toString().trim();
  return id.isEmpty ? null : id;
}

dynamic _nullableIdToJson(String? value) => value;

@freezed
class OrderPaymentInfoResponse with _$OrderPaymentInfoResponse {
  const factory OrderPaymentInfoResponse({
    @JsonKey(name: 'payment_methods')
    required List<PaymentMethod> paymentMethods,
    @JsonKey(name: 'trade_no') required String tradeNo,
  }) = _OrderPaymentInfoResponse;

  factory OrderPaymentInfoResponse.fromJson(Map<String, dynamic> json) =>
      _$OrderPaymentInfoResponseFromJson(json);
}

@freezed
class OrderResponse with _$OrderResponse {
  const factory OrderResponse({
    required List<Order>
        data, // Renamed from orders to data to match ApiResponse
    int? total,
  }) = _OrderResponse;

  factory OrderResponse.fromJson(Map<String, dynamic> json) =>
      _$OrderResponseFromJson(json);
}

/// 支付提交结果
class CheckoutResult {
  final int type;
  final dynamic data; // 可以是 bool (免费订单) 或 String (付费订单)

  CheckoutResult({
    required this.type,
    required this.data,
  });

  factory CheckoutResult.fromJson(Map<String, dynamic> json) {
    return CheckoutResult(
      type: json['type'] as int,
      data: json['data'], // 保持动态类型
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'data': data,
    };
  }
}
