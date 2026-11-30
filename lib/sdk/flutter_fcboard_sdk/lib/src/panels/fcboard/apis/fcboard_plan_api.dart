import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/response_list_parser.dart';
import '../../fcboard/models/fcboard_plan_models.dart';

/// FCboard 套餐 API 实现
class FCboardPlanApi {
  final HttpService _httpService;

  FCboardPlanApi(this._httpService);

  Future<ApiResponse<List<Plan>>> fetchPlans() async {
    try {
      final result = await _httpService.getRequest('/user/plan/fetch');

      return ApiResponse(
        success: true,
        data: parseResponseMapList(
          result,
          listKeys: const ['data', 'plans', 'items', 'list', 'records'],
        ).map(Plan.fromJson).toList(),
        message: result['message'] as String?,
      );
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 获取套餐列表失败: $e');
    }
  }
}
