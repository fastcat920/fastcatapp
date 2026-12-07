import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_fcboard_sdk/src/core/http/http_service.dart';
import 'package:flutter_fcboard_sdk/src/panels/fcboard/apis/fcboard_order_api.dart';

class _Http extends Fake implements HttpService {
  final paths = <String>[];
  Map<String, dynamic> response = {};
  @override
  Future<Map<String, dynamic>> getRequest(String path,
      {Map<String, String>? headers}) async {
    paths.add(path);
    return response;
  }
}

void main() {
  test('orders opt in to server pagination and parse items with total',
      () async {
    final http = _Http()
      ..response = {
        'data': {
          'items': [
            {'trade_no': 'page-two-order', 'total_amount': 1000},
          ],
          'total': 65,
        },
      };
    final result =
        await FCboardOrderApi(http).fetchUserOrders(page: 2, pageSize: 10);
    expect(
        http.paths.single, '/user/order/fetch?paginate=1&page=2&pageSize=10');
    expect(result.total, 65);
    expect(result.data.single.tradeNo, 'page-two-order');
  });

  test('empty final page retains total and legacy array stays compatible',
      () async {
    final http = _Http()
      ..response = {
        'data': {'items': [], 'total': 65}
      };
    final api = FCboardOrderApi(http);
    final last = await api.fetchUserOrders(page: 8, pageSize: 10);
    expect(last.data, isEmpty);
    expect(last.total, 65);
    http.response = {
      'data': [
        {'trade_no': 'legacy-order'}
      ]
    };
    final legacy = await api.fetchUserOrders();
    expect(legacy.data.single.tradeNo, 'legacy-order');
  });
}
