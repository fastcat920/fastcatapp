import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/infrastructure/cache/api_request_cache.dart';
import 'package:fl_clash/fcboard/features/auth/providers/session_epoch_provider.dart';

part 'generated/user_state.g.dart';

/// 用户状态管理

/// 获取用户信息
@Riverpod(keepAlive: true)
Future<UserModel> getUserInfo(Ref ref) async {
  final epoch = ref.watch(sessionEpochProvider);
  var active = true;
  ref.onDispose(() => active = false);
  final sdk = await ref.watch(fcboardSdkProvider.future);
  if (!active || ref.read(sessionEpochProvider) != epoch) {
    throw StateError('Account session changed');
  }
  final value = await ApiRequestCache.get<UserModel>(
    'fcboard:user_info:$epoch',
    ttl: const Duration(minutes: 2),
    fetch: sdk.user.getUserInfo,
  );
  if (!active || ref.read(sessionEpochProvider) != epoch) {
    throw StateError('Account session changed');
  }
  return value;
}

void clearGetUserInfoCache() {
  ApiRequestCache.invalidatePrefix('fcboard:user_info');
}
