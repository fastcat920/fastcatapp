import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/response_list_parser.dart';
import '../../fcboard/models/fcboard_notice_models.dart';

/// FCboard 公告 API 实现
class FCboardNoticeApi {
  final HttpService _httpService;

  FCboardNoticeApi(this._httpService);

  Future<ApiResponse<List<Notice>>> fetchNotices() async {
    try {
      final result = await _httpService.getRequest('/user/notice/fetch');
      return ApiResponse(
        success: true,
        data: parseResponseMapList(
          result,
          listKeys: const ['data', 'notices', 'items', 'list', 'records'],
        ).map(Notice.fromJson).toList(),
        message: result['message'] as String?,
      );
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 获取公告列表失败: $e');
    }
  }
}
