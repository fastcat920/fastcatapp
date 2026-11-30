import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/infrastructure/cache/api_request_cache.dart';

part 'generated/plan_state.g.dart';

/// 套餐状态管理

/// 获取套餐列表
@riverpod
Future<List<PlanModel>> getPlans(Ref ref) async {
  final sdk = await ref.watch(fcboardSdkProvider.future);
  return ApiRequestCache.get<List<PlanModel>>(
    'fcboard:plans',
    ttl: const Duration(minutes: 10),
    fetch: sdk.plan.getPlans,
  );
}

/// 获取单个套餐
@riverpod
Future<PlanModel?> getPlan(Ref ref, int id) async {
  final sdk = await ref.watch(fcboardSdkProvider.future);
  return ApiRequestCache.get<PlanModel?>(
    'fcboard:plan:$id',
    ttl: const Duration(minutes: 10),
    fetch: () => sdk.plan.getPlan(id),
  );
}

void clearGetPlansCache() {
  ApiRequestCache.invalidate('fcboard:plans');
}

void clearGetPlanCache(int id) {
  ApiRequestCache.invalidate('fcboard:plan:$id');
}

void clearAllGetPlanCaches() {
  ApiRequestCache.invalidatePrefix('fcboard:plan:');
}
