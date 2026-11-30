import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../../core/models/api_response.dart';
import '../../fcboard/models/fcboard_coupon_models.dart';

/// FCboard 优惠券 API 实现
class FCboardCouponApi {
  final HttpService _httpService;

  FCboardCouponApi(this._httpService);

  Future<ApiResponse<CouponData>> checkCoupon(String code, int planId) async {
    try {
      final result = await _httpService.postRequest(
        '/user/coupon/check',
        {
          'code': code,
          'plan_id': planId,
        },
      );
      final coupon = CouponData.fromJson(result['data'] as Map<String, dynamic>);
      return ApiResponse(success: true, data: coupon);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 检查优惠券失败: $e');
    }
  }
}
