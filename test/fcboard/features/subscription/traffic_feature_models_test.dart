import 'package:fl_clash/fcboard/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';

void main() {
  group('FCboard traffic feature fields', () {
    test('parses allow_new_period integer values', () {
      expect(
        SubscriptionModel.fromJson(const {'allow_new_period': 1})
            .allowNewPeriod,
        isTrue,
      );
      expect(
        SubscriptionModel.fromJson(const {}).allowNewPeriod,
        isFalse,
      );
    });

    test('period preview enables a 90% subscription and rejects stale quotes',
        () {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final wire = SubscriptionModel.fromJson({
        'allow_new_period': 1,
        'new_period': {
          'eligible': true,
          'reset_at': now + 3600,
          'current_expires_at': now + 2678400,
          'new_expires_at': now + 2674800,
          'deduct_seconds': 3600,
        },
      });
      final preview = wire.newPeriod!;
      DomainSubscription subscription(Map<String, dynamic> quote) =>
          DomainSubscription(
            subscribeUrl: '',
            email: '',
            uuid: '',
            planId: 1,
            transferLimit: 100,
            uploadedBytes: 90,
            downloadedBytes: 0,
            metadata: {
              'allowNewPeriod': wire.allowNewPeriod,
              'newPeriod': quote
            },
          );
      final denied = subscription({...preview, 'eligible': false});
      expect(denied.showNewPeriodAction, isTrue);
      expect(denied.copyWith(uploadedBytes: 89).showNewPeriodAction, isFalse);
      expect(denied.copyWith(transferLimit: 0).showNewPeriodAction, isFalse);
      expect(denied.copyWith(metadata: {}).showNewPeriodAction, isFalse);
      expect(subscription(preview).newPeriodPreview, preview);
      expect(subscription({...preview, 'eligible': false}).newPeriodPreview,
          isNull);
      expect(subscription({...preview, 'reset_at': now - 1}).newPeriodPreview,
          isNull);
    });

    test('parses auto_renewal integer values', () {
      expect(
        UserModel.fromJson(const {
          'email': 'user@example.com',
          'auto_renewal': 1,
        }).autoRenewal,
        isTrue,
      );
      expect(
        UserModel.fromJson(const {'email': 'user@example.com'}).autoRenewal,
        isFalse,
      );
    });

    test('domain metadata exposes both feature switches', () {
      final user = DomainUser(
        email: 'user@example.com',
        uuid: 'uuid',
        avatarUrl: '',
        transferLimit: 0,
        uploadedBytes: 0,
        downloadedBytes: 0,
        balanceInCents: 0,
        commissionBalanceInCents: 0,
        metadata: const {'autoRenewal': true},
      );
      final subscription = DomainSubscription(
        subscribeUrl: '',
        email: 'user@example.com',
        uuid: 'uuid',
        planId: 1,
        transferLimit: 100,
        uploadedBytes: 100,
        downloadedBytes: 0,
        metadata: const {'allowNewPeriod': true},
      );

      expect(user.autoRenewal, isTrue);
      expect(subscription.allowNewPeriod, isTrue);
    });
  });
}
