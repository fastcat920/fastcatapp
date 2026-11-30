import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/infrastructure/cache/api_request_cache.dart';
import 'package:fl_clash/fcboard/features/auth/providers/session_epoch_provider.dart';

part 'generated/payment_state.g.dart';

/// 支付状态管理

/// 获取支付方式列表
@riverpod
Future<List<PaymentMethodModel>> getPaymentMethods(Ref ref) async {
  // Imperative callers await .future without a widget subscription. Keep the
  // request alive until it completes; session invalidation still cancels it.
  final requestLease = ref.keepAlive();
  try {
    final epoch = ref.watch(sessionEpochProvider);
    var active = true;
    ref.onDispose(() => active = false);
    final sdk = await ref.watch(fcboardSdkProvider.future);
    if (!active || ref.read(sessionEpochProvider) != epoch) return [];
    final methods = await ApiRequestCache.get<List<PaymentMethodModel>>(
      'fcboard:payment_methods:$epoch',
      ttl: const Duration(minutes: 10),
      fetch: sdk.payment.getPaymentMethods,
    );
    if (!active || ref.read(sessionEpochProvider) != epoch) return [];
    return methods;
  } finally {
    requestLease.close();
  }
}

void clearGetPaymentMethodsCache() {
  ApiRequestCache.invalidatePrefix('fcboard:payment_methods:');
}
