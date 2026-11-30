import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/config.dart';
import 'package:fl_clash/fcboard/features/settings/utils/app_exclusion_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const active = AccessControl(enable: true, rejectList: ['a', 'b']);
  test('filters and ordering do not interrupt the tunnel', () {
    expect(
        appExclusionRulesChanged(
            active,
            active.copyWith(
                isFilterSystemApp: false, rejectList: ['b', 'a', 'a'])),
        isFalse);
  });
  test('inactive edits do not interrupt the tunnel', () {
    expect(
        appExclusionRulesChanged(
            const AccessControl(), const AccessControl(rejectList: ['a'])),
        isFalse);
  });
  test('active membership and enabling require a new tunnel', () {
    expect(appExclusionRulesChanged(active, active.copyWith(rejectList: ['a'])),
        isTrue);
    expect(appExclusionRulesChanged(active, active.copyWith(enable: false)),
        isTrue);
    expect(appExclusionRulesChanged(const AccessControl(), active), isTrue);
  });
  test('existing allowlist mode cannot silently turn into exclusion mode', () {
    expect(
        appExclusionRulesChanged(
            const AccessControl(
                enable: true,
                mode: AccessControlMode.acceptSelected,
                acceptList: ['a']),
            const AccessControl(enable: true, rejectList: ['a'])),
        isTrue);
  });
}
