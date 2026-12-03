import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../../core/models/api_response.dart';

/// FCboard 重置密码 API 实现
class FCboardResetPasswordApi {
  final HttpService _httpService;

  FCboardResetPasswordApi(this._httpService);

  Future<ApiResponse> resetPassword({
    required String email,
    required String password,
    required String emailCode,
  }) async {
    try {
      final result = await _httpService.postRequest(
        '/passport/auth/forget',
        {
          'email': email,
          'password': password,
          'email_code': emailCode,
        },
      );
      
      return ApiResponse.fromJson(result, null);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 重置密码失败: $e');
    }
  }
}
