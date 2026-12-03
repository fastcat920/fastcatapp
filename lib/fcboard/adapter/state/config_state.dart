import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';

part 'generated/config_state.g.dart';

/// 配置状态管理

/// 获取配置
@riverpod
Future<ConfigModel> getConfig(Ref ref) async {
  final sdk = await ref.watch(fcboardSdkProvider.future);
  return await sdk.config.getConfig();
}
