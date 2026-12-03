import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:flutter_fcboard_sdk/src/panels/fcboard/models/plan.dart'
    as wire;
import 'package:flutter_fcboard_sdk/src/panels/fcboard/models/fcboard_plan_models.dart'
    as shared;

void main() {
  const base = <String, dynamic>{
    'id': 1,
    'group_id': 1,
    'transfer_enable': 100,
    'name': 'Plan',
    'show': 1,
    'renew': 1,
  };

  test('all plan models tolerate the legacy empty flash-sale list', () {
    final json = <String, dynamic>{
      ...base,
      'active_flash_sales': <dynamic>[],
    };

    expect(wire.Plan.fromJson(json).activeFlashSales, isEmpty);
    expect(shared.Plan.fromJson(json).activeFlashSales, isEmpty);
    expect(PlanModel.fromJson(json).activeFlashSales, isEmpty);
  });

  test('all plan models preserve keyed flash-sale objects', () {
    final json = <String, dynamic>{
      ...base,
      'active_flash_sales': {
        'month_price': {'final_amount': 1500},
      },
    };

    expect(
        wire.Plan.fromJson(json).activeFlashSales, contains('month_price'));
    expect(
        shared.Plan.fromJson(json).activeFlashSales, contains('month_price'));
    expect(PlanModel.fromJson(json).activeFlashSales, contains('month_price'));
  });
}
