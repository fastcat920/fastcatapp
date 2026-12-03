import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../fcboard/models/fcboard_config_models.dart';

/// FCboard 配置 API 实现
class FCboardConfigApi {
  final HttpService _httpService;

  FCboardConfigApi(this._httpService);

  Future<ConfigData> getConfig() async {
    try {
      // FCboard 也使用 guest 接口获取配置
      final result = await _httpService.getRequest('/guest/comm/config');
      return ConfigData.fromJson(result['data'] as Map<String, dynamic>);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 获取配置失败: $e');
    }
  }
}
