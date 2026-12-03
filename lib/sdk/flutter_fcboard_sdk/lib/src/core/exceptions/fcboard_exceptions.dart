/// FCboard SDK基础异常类
abstract class FCboardException implements Exception {
  final String message;
  final int? code;

  FCboardException(this.message, [this.code]);

  @override
  String toString() => code != null ? '$message（错误码: $code）' : message;
}

/// 网络异常
class NetworkException extends FCboardException {
  NetworkException(super.message, [super.code]);
}

/// 认证异常
class AuthException extends FCboardException {
  AuthException(super.message, [super.code]);
}

/// API异常
class ApiException extends FCboardException {
  final String? businessCode;
  final Map<String, dynamic> parameters;

  ApiException(super.message, [super.code])
      : businessCode = null,
        parameters = const {};

  ApiException.business(
      super.message, super.code, this.businessCode, this.parameters);
}

/// 配置异常
class ConfigException extends FCboardException {
  ConfigException(super.message, [super.code]);
}

/// 参数异常
class ParameterException extends FCboardException {
  ParameterException(super.message, [super.code]);
}

/// 证书验证异常
class CertificateException extends FCboardException {
  CertificateException(super.message, [super.code]);
} 