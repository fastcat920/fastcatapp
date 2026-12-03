import '../../../core/http/http_service.dart';
import '../../../core/exceptions/fcboard_exceptions.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/response_list_parser.dart';
import '../models/invite_info.dart';
import '../../fcboard/models/fcboard_invite_models.dart' show CommissionDetail;

/// FCboard 邀请 API 实现
class FCboardInviteApi {
  final HttpService _httpService;

  FCboardInviteApi(this._httpService);

  Future<ApiResponse<InviteInfo>> getInviteInfo() async {
    try {
      final result = await _httpService.getRequest('/user/invite/fetch');
      final dynamic data = result['data'];

      final InviteInfo inviteInfo;
      if (data is Map<String, dynamic>) {
        // 新版 FCboard：{codes: [...], stat: {...} 或 stat: [n, n, n, n]}
        final statData = data['stat'];
        final Map<String, dynamic> adaptedData;
        if (statData is List) {
          // 旧版 FCboard stat 是数组
          // [register_count, commission_balance, pending_balance, commission_rate, available_commission]
          adaptedData = Map<String, dynamic>.from(data);
          adaptedData['stat'] = {
            'register_count': statData.isNotEmpty ? statData[0] : 0,
            'commission_balance': statData.length > 1 ? statData[1] : 0,
            'commission_pending_balance': statData.length > 2 ? statData[2] : 0,
            'commission_rate': statData.length > 3 ? statData[3] : 0,
            'available_commission': statData.length > 4 ? statData[4] : null,
          };
        } else if (statData is Map<String, dynamic>) {
          adaptedData = Map<String, dynamic>.from(data);
          final adaptedStat = Map<String, dynamic>.from(statData);
          adaptedStat['available_commission'] ??=
              adaptedStat['availableCommission'] ??
                  adaptedStat['available_balance'] ??
                  adaptedStat['availableBalance'];
          adaptedData['stat'] = adaptedStat;
        } else {
          adaptedData = data;
        }
        inviteInfo = InviteInfo.fromJson(adaptedData);
      } else if (data is List) {
        // 旧版 FCboard：data 直接是 codes 数组
        inviteInfo = InviteInfo(
          codes: data
              .map((e) => InviteCode.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      } else {
        inviteInfo = const InviteInfo();
      }

      return ApiResponse(success: true, data: inviteInfo);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 获取邀请信息失败: $e');
    }
  }

  Future<ApiResponse<InviteCode>> generateInviteCode() async {
    try {
      // FCboard /user/invite/save 只支持 GET
      await _httpService.getRequest('/user/invite/save');
      // 生成后重新获取邀请信息拿到新码
      final inviteInfoResult = await getInviteInfo();
      final codes = inviteInfoResult.data?.codes ?? [];
      if (codes.isEmpty) {
        throw ApiException('No invite code found after generation');
      }
      return ApiResponse(success: true, data: codes.first);
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 生成邀请码失败: $e');
    }
  }

  Future<ApiResponse<List<CommissionDetail>>> fetchCommissionDetails({
    required int current,
    required int pageSize,
  }) async {
    try {
      final result = await _httpService.getRequest(
        '/user/invite/details?current=$current&page_size=$pageSize',
      );
      return ApiResponse(
        success: true,
        data: parseResponseMapList(
          result,
          listKeys: const ['data', 'details', 'items', 'list', 'records'],
        ).map(CommissionDetail.fromJson).toList(),
        message: result['message'] as String?,
      );
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 获取佣金详情失败: $e');
    }
  }

  Future<String> generateInviteLink(String baseUrl) async {
    try {
      final inviteInfo = await getInviteInfo();
      final codes = inviteInfo.data?.codes ?? [];
      if (codes.isEmpty) {
        throw ApiException('没有可用的邀请码');
      }
      return '$baseUrl/#/register?code=${codes.first.code ?? ''}';
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 生成邀请链接失败: $e');
    }
  }

  Future<ApiResponse<bool>> withdrawCommission({
    // FCboard/FCboard expects integer cents, not yuan.
    required int amount,
    required String method,
    required String account,
  }) async {
    try {
      final response = await _httpService.postRequest('/user/ticket/withdraw', {
        'withdraw_amount': amount,
        'withdraw_method': method,
        'withdraw_account': account,
      });

      final success = response['data'] == true || response['success'] == true;
      if (!success) {
        throw ApiException(response['message']?.toString() ?? 'FCboard 提现失败');
      }
      return ApiResponse(
        success: success,
        data: success,
        message: response['message'] as String?,
      );
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 提现失败: $e');
    }
  }

  Future<ApiResponse<bool>> transferCommissionToBalance({
    required int amount,
  }) async {
    try {
      final response = await _httpService.postRequest('/user/transfer', {
        'transfer_amount': amount,
      });

      final success = response['data'] == true || response['success'] == true;
      if (!success) {
        throw ApiException(response['message']?.toString() ?? 'FCboard 划转佣金失败');
      }
      return ApiResponse(
        success: success,
        data: success,
        message: response['message'] as String?,
      );
    } catch (e) {
      if (e is FCboardException) rethrow;
      throw ApiException('FCboard 划转佣金失败: $e');
    }
  }
}
