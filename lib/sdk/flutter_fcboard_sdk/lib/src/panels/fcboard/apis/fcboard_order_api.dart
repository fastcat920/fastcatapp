import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/response_list_parser.dart';
import '../../fcboard/models/fcboard_order_models.dart';

/// FCboard 订单 API 实现
class FCboardOrderApi {
  final HttpService _httpService;

  FCboardOrderApi(this._httpService);

  Future<OrderResponse> fetchUserOrders(
      {int page = 1, int pageSize = 30}) async {
    try {
      final params = '?paginate=1&page=$page&pageSize=$pageSize';
      final result = await _httpService.getRequest('/user/order/fetch$params');
      final response = _parseOrderResponse(result);
      if (response.data.isEmpty) {
        // ignore: avoid_print
        print(
          '[fastcat][FCboardOrderApi] fetchUserOrders: 解析后订单列表为空。'
          ' raw data 类型: ${result['data']?.runtimeType}',
        );
      }
      return response;
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 获取订单列表失败: $e');
    }
  }

  OrderResponse _parseOrderResponse(Map<String, dynamic> result) {
    final dataField = result['data'];
    final List<dynamic> rawOrders;
    int? total = (result['total'] as num?)?.toInt();

    if (dataField is List) {
      rawOrders = dataField;
    } else if (dataField is Map<String, dynamic>) {
      final nestedData = dataField['data'];
      final nestedOrders = dataField['orders'];
      rawOrders = nestedData is List
          ? nestedData
          : nestedOrders is List
              ? nestedOrders
              : dataField.values
                  .whereType<List>()
                  .expand((list) => list)
                  .toList();
      total ??= (dataField['total'] as num?)?.toInt();
    } else {
      // ── 兜底：data 不是 List/Map，尝试从其他 key 提取 ──
      final altKeys = ['orders', 'list', 'items'];
      rawOrders = altKeys.map((k) => result[k]).whereType<List>().firstOrNull ??
          const [];

      // ignore: avoid_print
      print(
        '[fastcat][FCboardOrderApi] _parseOrderResponse: data 字段类型异常'
        ' (${dataField.runtimeType})，'
        'rawOrders 从 altKeys 提取: ${rawOrders.length} 条。'
        ' result keys: ${result.keys}',
      );
    }

    final orders = <Order>[];
    for (final item in rawOrders) {
      if (item is! Map) continue;
      try {
        orders.add(Order.fromJson(
          item.map((key, value) => MapEntry(key.toString(), value)),
        ));
      } catch (e) {
        // ignore: avoid_print
        print('[fastcat][FCboardOrderApi] _parseOrderResponse: 跳过解析失败的订单'
            ' (${e.runtimeType}: ${e.toString().substring(0, 200.clamp(0, e.toString().length))})');
      }
    }

    return OrderResponse(data: orders, total: total);
  }

  Future<Order> getOrderDetails(String tradeNo) async {
    try {
      final result = await _httpService.getRequest(
        '/user/order/detail?trade_no=$tradeNo',
      );

      return Order.fromJson(result['data'] as Map<String, dynamic>);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 获取订单详情失败: $e');
    }
  }

  Future<ApiResponse<dynamic>> cancelOrder(String tradeNo) async {
    try {
      final result = await _httpService.postRequest(
        '/user/order/cancel',
        {'trade_no': tradeNo},
      );

      return ApiResponse.fromJson(result, null);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 取消订单失败: $e');
    }
  }

  Future<ApiResponse<String>> createOrder({
    required int planId,
    required String period,
    String? couponCode,
    int? depositAmount,
  }) async {
    try {
      final data = {
        'plan_id': planId,
        'period': period,
        if (couponCode != null && couponCode.isNotEmpty)
          'coupon_code': couponCode,
        if (depositAmount != null) 'deposit_amount': depositAmount,
      };

      final result = await _httpService.postRequest('/user/order/save', data);

      final tradeNo = result['data'] as String?;
      return ApiResponse(
        success: tradeNo != null,
        data: tradeNo,
        message: result['message'],
      );
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 创建订单失败: $e');
    }
  }

  Future<ApiResponse<List<PaymentMethod>>> getPaymentMethods() async {
    try {
      final result =
          await _httpService.getRequest('/user/order/getPaymentMethod');

      return ApiResponse(
        success: true,
        data: parseResponseMapList(
          result,
          listKeys: const [
            'data',
            'payment_methods',
            'methods',
            'items',
            'list'
          ],
        ).map(PaymentMethod.fromJson).toList(),
        message: result['message'] as String?,
      );
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 获取支付方式失败: $e');
    }
  }

  Future<CheckoutResult> submitPayment({
    required String tradeNo,
    required String method,
  }) async {
    try {
      final result = await _httpService.postRequest(
        '/user/order/checkout',
        {
          'trade_no': tradeNo,
          'method': method,
        },
      );

      // 兼容嵌套 data 和扁平两种返回格式
      final dynamic resultData = result['data'];
      if (resultData is Map<String, dynamic>) {
        return CheckoutResult(
          type: resultData['type'] as int? ?? 0,
          data: resultData['data'],
        );
      }
      final typeValue = result['type'] as int? ?? 0;
      return CheckoutResult(
        type: typeValue,
        data: resultData,
      );
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 提交支付失败: $e');
    }
  }
}
