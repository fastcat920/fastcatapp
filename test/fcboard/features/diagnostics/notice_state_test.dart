import 'package:fl_clash/fcboard/features/notice/providers/notice_provider.dart';
import 'package:fl_clash/fcboard/core/content_locale.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an acknowledged popup can be cleared without losing other state', () {
    const state = NoticeState(popupNoticeId: 7);
    expect(state.copyWith(isLoading: true).popupNoticeId, 7);
    expect(state.copyWith(popupNoticeId: null).popupNoticeId, isNull);
  });
  test('panel locale uses the same fallback as the application', () {
    expect(fcboardContentLocale('zh-Hant'), 'zh-CN');
    expect(fcboardContentLocale('en_GB'), 'en-US');
    expect(fcboardContentLocale('ja_JP'), 'en-US');
  });
}
