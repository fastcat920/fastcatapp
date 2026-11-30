import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/infrastructure/cache/api_request_cache.dart';
import 'package:fl_clash/fcboard/features/auth/providers/session_epoch_provider.dart';

part 'generated/subscription_state.g.dart';

/// 订阅状态管理

/// 获取订阅信息
@Riverpod(keepAlive: true)
Future<SubscriptionModel> getSubscription(Ref ref) async {
  final epoch = ref.watch(sessionEpochProvider);
  var active = true;
  ref.onDispose(() => active = false);
  final sdk = await ref.watch(fcboardSdkProvider.future);
  if (!active || ref.read(sessionEpochProvider) != epoch) {
    throw StateError('Account session changed');
  }
  final value = await ApiRequestCache.get<SubscriptionModel>(
    'fcboard:subscription:$epoch',
    ttl: const Duration(minutes: 1),
    fetch: sdk.subscription.getSubscription,
  );
  if (!active || ref.read(sessionEpochProvider) != epoch) {
    throw StateError('Account session changed');
  }
  return value;
}

/// 获取订阅链接
@Riverpod(keepAlive: true)
Future<String> getSubscribeUrl(Ref ref) async {
  final epoch = ref.watch(sessionEpochProvider);
  var active = true;
  ref.onDispose(() => active = false);
  final sdk = await ref.watch(fcboardSdkProvider.future);
  if (!active || ref.read(sessionEpochProvider) != epoch) {
    throw StateError('Account session changed');
  }
  final value = await ApiRequestCache.get<String>(
    'fcboard:subscribe_url:$epoch',
    ttl: const Duration(minutes: 5),
    fetch: sdk.subscription.getSubscribeUrl,
  );
  if (!active || ref.read(sessionEpochProvider) != epoch) {
    throw StateError('Account session changed');
  }
  return value;
}

void clearGetSubscriptionCache() {
  ApiRequestCache.invalidatePrefix('fcboard:subscription');
}

void clearGetSubscribeUrlCache() {
  ApiRequestCache.invalidatePrefix('fcboard:subscribe_url');
}
