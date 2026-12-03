import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/utils/backend_message_mapper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GiftCardRedeemResult {
  const GiftCardRedeemResult({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

class GiftCardRedemptionRecord {
  const GiftCardRedemptionRecord({
    required this.id,
    required this.codeMasked,
    required this.type,
    required this.value,
    required this.redeemedAt,
    this.giftCardName,
    this.planName,
  });

  final int id;
  final String codeMasked;
  final int type;
  final num value;
  final int redeemedAt;
  final String? giftCardName;
  final String? planName;

  factory GiftCardRedemptionRecord.fromJson(Map<String, dynamic> json) {
    return GiftCardRedemptionRecord(
      id: (json['id'] as num?)?.toInt() ?? 0,
      codeMasked: json['code_masked']?.toString() ?? '',
      type: (json['type'] as num?)?.toInt() ?? 0,
      value: json['value'] as num? ?? 0,
      redeemedAt: (json['redeemed_at'] as num?)?.toInt() ?? 0,
      giftCardName: json['giftcard_name']?.toString(),
      planName: json['plan_name']?.toString(),
    );
  }
}

class GiftCardRedeemService {
  const GiftCardRedeemService._();

  static Future<GiftCardRedeemResult> redeem({
    required WidgetRef ref,
    required AppLocalizations l10n,
    required String code,
  }) async {
    try {
      final sdk = await ref.read(fcboardSdkProvider.future);
      final response = await sdk.httpService.postRequest(
        '/user/redeemgiftcard',
        {'giftcard': code},
      );
      final data = response['data'];
      final success = data != null && data != false;
      final apiMessage = response['message']?.toString();

      if (!success) {
        return GiftCardRedeemResult(
          success: false,
          message: _failureMessage(l10n, apiMessage),
        );
      }

      await ref.read(fcboardUserProvider.notifier).refreshSubscriptionInfo(
            importProfile: false,
          );
      return GiftCardRedeemResult(
        success: true,
        message: l10n.fcboardGiftCardRedeemSuccessRefreshed,
      );
    } catch (error) {
      return GiftCardRedeemResult(
        success: false,
        message: _failureMessage(l10n, BackendMessageMapper.rawMessage(error)),
      );
    }
  }

  static Future<List<GiftCardRedemptionRecord>> fetchRedemptions({
    required WidgetRef ref,
  }) async {
    final sdk = await ref.read(fcboardSdkProvider.future);
    final response =
        await sdk.httpService.getRequest('/user/giftcard/redemptions');
    final data = response['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => GiftCardRedemptionRecord.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList(growable: false);
  }

  static String _failureMessage(AppLocalizations l10n, String? rawMessage) {
    if (BackendMessageMapper.matchesGiftCardAlreadyUsed(rawMessage)) {
      return l10n.fcboardGiftCardAlreadyUsedByUser;
    }
    if (BackendMessageMapper.matchesGiftCardNotFound(rawMessage)) {
      return l10n.fcboardGiftCardNotFound;
    }

    final message = BackendMessageMapper.map(
      rawMessage,
      context: BackendMessageContext.giftCard,
      fallback: l10n.fcboardRedeemFailed,
    );
    if (message.isEmpty || message == l10n.fcboardRedeemFailed) {
      return l10n.fcboardRedeemFailed;
    }
    return l10n.fcboardRedeemFailedWithError(message);
  }
}
