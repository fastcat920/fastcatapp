import 'dart:convert';
import 'dart:io';
import 'package:fl_clash/fcboard/config/fcboard_config.dart';
import 'package:fl_clash/fcboard/config/parsers/configuration_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'retired remote switches are excluded; product menus have fixed availability',
      () {
    final normalized = ConfigurationParser().extractConfigFromRemoteResult({
      'domains': ['https://panel.example.com'],
      'features': {
        'join_group_enabled': true,
        'traffic_details_enabled': false
      },
      'latency': {'display_discount_percent': 90},
      'ticket': {'imgbb_api_key': 'obsolete'},
    })!;
    expect(normalized.containsKey('features'), false);
    expect(normalized['latency'], {'display_discount_percent': 90});
    expect(normalized.containsKey('ticket'), false);
    expect(FCboardConfig.isJoinGroupEnabled, false);
    expect(FCboardConfig.isTicketsEnabled, false);
    expect(FCboardConfig.isTrafficDetailsEnabled, true);
    expect(FCboardConfig.isKnowledgeBaseEnabled, true);
    expect(FCboardConfig.isGiftCardEnabled, true);
    expect(FCboardConfig.isOrdersEnabled, true);
    expect(FCboardConfig.isDevicesEnabled, true);
    expect(FCboardConfig.isBalanceEnabled, true);
  });

  test('latency display settings accept numeric mode and discount', () {
    final normalized = ConfigurationParser().extractConfigFromRemoteResult({
      'domains': ['https://panel.example.com'],
      'latency': {
        'display_number': true,
        'display_discount_percent': 20,
      },
    })!;
    expect(normalized['latency'], {
      'display_number': true,
      'display_discount_percent': 20,
    });
  });
  test(
      'complete OSS template has independent modern configuration for every client',
      () {
    final json = jsonDecode(
        File('docs/updating/remote-config-plaintext.example.json')
            .readAsStringSync()) as Map<String, dynamic>;
    for (final key in ['features', 'ticket']) {
      expect(json.containsKey(key), false);
    }
    expect(json['latency'], {
      'display_number': false,
      'display_discount_percent': 0,
    });
    expect((json['contact'] as Map).containsKey('crisp_website_id'), false);
    final update =
        UpdateRichConfig.fromJson(Map<String, dynamic>.from(json['update']));
    expect(update.platforms.keys.toSet(),
        {'android', 'ios', 'tvos', 'windows', 'macos', 'linux'});
    expect(update.toJson().containsKey('latest'), false);
    expect(
        update.platformInfo('windows')!.artifacts.keys.toSet(), {'universal'});
    expect(update.platformInfo('linux')!.artifacts.keys.toSet(),
        {'x64_deb', 'x64_rpm'});
    final descriptions = <String>{};
    for (final platform in update.platforms.keys) {
      final info = update.platformInfo(platform)!;
      expect(info.changelog.keys.toSet(), {'zh_CN', 'en_US'});
      descriptions.add(update.localizedChangelog(platform, 'en'));
    }
    expect(descriptions.length, 6);
  });
}
