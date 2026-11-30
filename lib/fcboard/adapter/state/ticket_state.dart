import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';

part 'generated/ticket_state.g.dart';

/// 工单状态管理

/// 获取工单列表
@riverpod
Future<List<TicketModel>> getTickets(Ref ref) async {
  final sdk = await ref.watch(fcboardSdkProvider.future);
  return await sdk.ticket.getTickets();
}

/// 获取单个工单
@riverpod
Future<TicketDetailModel> getTicket(Ref ref, int id) async {
  final sdk = await ref.watch(fcboardSdkProvider.future);
  return await sdk.ticket.getTicket(id);
}
