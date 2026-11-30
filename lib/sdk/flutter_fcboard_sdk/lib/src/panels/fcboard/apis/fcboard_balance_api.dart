import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../fcboard/models/fcboard_balance_models.dart';

/// FCboard 余额 API 实现
class FCboardBalanceApi {
  final HttpService _httpService;

  FCboardBalanceApi(this._httpService);

  Future<TransferResult> transferCommission(int amount) async {
    try {
      final result = await _httpService.postRequest(
        '/user/transfer',
        {'transfer_amount': amount},
      );
      return TransferResult.fromJson(result);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 划转佣金失败: $e');
    }
  }

  Future<WithdrawResult> withdrawFunds(String withdrawMethod, String withdrawAccount) async {
    try {
      final result = await _httpService.postRequest(
        '/user/ticket/withdraw',
        {
          'withdraw_method': withdrawMethod,
          'withdraw_account': withdrawAccount,
        },
      );
      return WithdrawResult.fromJson(result);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 提现失败: $e');
    }
  }
}
