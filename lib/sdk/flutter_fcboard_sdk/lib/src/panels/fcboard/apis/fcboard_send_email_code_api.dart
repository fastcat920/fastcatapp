import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../fcboard/models/fcboard_send_email_code_models.dart';

/// FCboard 发送邮箱验证码 API 实现
class FCboardSendEmailCodeApi {
  final HttpService _httpService;

  FCboardSendEmailCodeApi(this._httpService);

  Future<SendEmailCodeResult> sendEmailCode(String email) async {
    try {
      final result = await _httpService.postRequest(
        '/passport/comm/sendEmailVerify',
        {'email': email},
      );
      
      return SendEmailCodeResult.fromJson(result);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 发送邮箱验证码失败: $e');
    }
  }
}
