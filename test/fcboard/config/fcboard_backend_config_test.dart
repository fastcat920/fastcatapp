import 'package:fl_clash/fcboard/config/parsers/configuration_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final parser = ConfigurationParser();
  const endpoint = 'https://fcboard.example.com';

  test('remote domains load without a panel type and ignore an old type', () {
    for (final remote in [
      {
        'domains': [endpoint],
        'api_prefix': '/api/v1'
      },
      {
        'domains': [endpoint],
        'panel_type': 'v2board',
        'api_prefix': '/api/v1'
      },
    ]) {
      final normalized = parser.extractConfigFromRemoteResult(remote)!;
      expect(normalized['api_prefix'], '/api/v1');
      expect(normalized, isNot(contains('panel_type')));
      final config = parser.parseFromJson(normalized);
      expect(config.firstPanelUrl, endpoint);
      expect(config.toJson()['panels'], contains('fcboard'));
    }
  });

  test('legacy signed route lists are still read with FCboard priority', () {
    Map<String, String> route(String url) => {'url': url, 'description': url};
    final config = parser.parseFromJson({
      'panelType': 'xboard',
      'panels': {
        'xboard': [route('https://old.example.com')],
        'v2board': [route(endpoint)],
      },
    });
    expect(config.firstPanelUrl, endpoint);
    expect(config.panels.entries, hasLength(1));
  });
}
