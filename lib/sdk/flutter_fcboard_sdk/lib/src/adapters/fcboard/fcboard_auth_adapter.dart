import '../../api/interfaces/auth_api.dart';
import '../../panels/fcboard/apis/fcboard_login_api.dart';
import '../../panels/fcboard/apis/fcboard_register_api.dart';
import '../../panels/fcboard/apis/fcboard_reset_password_api.dart';
import '../../panels/fcboard/apis/fcboard_send_email_code_api.dart';

class FCboardAuthAdapter implements AuthApi {
  final FCboardLoginApi _loginApi;
  final FCboardRegisterApi _registerApi;
  final FCboardSendEmailCodeApi _emailCodeApi;
  final FCboardResetPasswordApi _resetPasswordApi;

  FCboardAuthAdapter(
    this._loginApi,
    this._registerApi,
    this._emailCodeApi,
    this._resetPasswordApi,
  );

  @override
  Future<String?> login(
    String email,
    String password, {
    Map<String, dynamic>? deviceInfo,
  }) async {
    final response = await _loginApi.login(
      email,
      password,
      deviceInfo: deviceInfo,
    );
    // FCboard uses 'auth_data', FCboard uses 'token' — try both
    return response.authData ?? response.token;
  }

  @override
  Future<bool> register(String email, String password,
      {String? emailCode, String? inviteCode}) async {
    // 注意: register API 签名是 (email, password, inviteCode, emailCode)
    final response =
        await _registerApi.register(email, password, inviteCode, emailCode);
    final data = response.data as Map<String, dynamic>?;
    return data != null && data.containsKey('token');
  }

  @override
  Future<bool> logout() async {
    return true;
  }

  @override
  Future<bool> sendEmailVerifyCode(String email) async {
    final result = await _emailCodeApi.sendEmailCode(email);
    return result.success;
  }

  @override
  Future<bool> forgotPassword(
      String email, String code, String newPassword) async {
    final response = await _resetPasswordApi.resetPassword(
      email: email,
      password: newPassword,
      emailCode: code,
    );
    return response.success;
  }
}
