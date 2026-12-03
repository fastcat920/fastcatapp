import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../fcboard/models/fcboard_subscription_models.dart';

/// FCboard 订阅 API 实现
class FCboardSubscriptionApi {
  final HttpService _httpService;

  FCboardSubscriptionApi(this._httpService);

  Future<SubscriptionInfo> getSubscriptionInfo() async {
    try {
      final result = await _httpService.getRequest('/user/getSubscribe');
      return SubscriptionInfo.fromJson(result['data'] as Map<String, dynamic>);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 获取订阅信息失败: $e');
    }
  }
}
