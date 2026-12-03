// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'fcboard_user_info_models.freezed.dart';
part 'fcboard_user_info_models.g.dart';

DateTime? _fromUnixTimestamp(int? timestamp) => timestamp != null
    ? DateTime.fromMillisecondsSinceEpoch(timestamp * 1000)
    : null;
int? _toUnixTimestamp(DateTime? date) => date?.millisecondsSinceEpoch == null
    ? null
    : date!.millisecondsSinceEpoch ~/ 1000;

bool _intToBool(dynamic value) {
  if (value is bool) {
    return value;
  }
  if (value is int) {
    return value == 1;
  }
  return false; // Default or handle error
}

int _boolToInt(bool value) => value ? 1 : 0;

// Helper functions for telegram_id conversion
String? _telegramIdFromJson(dynamic value) {
  if (value == null) return null;
  if (value is String) return value;
  if (value is int) return value.toString();
  return value.toString();
}

dynamic _telegramIdToJson(String? value) => value;

Object? _readUserIP(Map source, String key) =>
    source[key] ??
    source['ip'] ??
    source['last_ip'] ??
    source['last_login_ip'] ??
    source['login_ip'];

Object? _readUserIPRegion(Map source, String key) =>
    source[key] ??
    source['ip_region'] ??
    source['last_ip_region'] ??
    source['ip_location'] ??
    source['location'] ??
    source['region'];

Object? _readUserIPISP(Map source, String key) =>
    source[key] ??
    source['ip_isp'] ??
    source['last_ip_isp'] ??
    source['isp'] ??
    source['operator'];

@freezed
class UserInfo with _$UserInfo {
  const factory UserInfo({
    required String email,
    @JsonKey(name: 'transfer_enable') @Default(0) double transferEnable,
    @JsonKey(
        name: 'last_login_at',
        fromJson: _fromUnixTimestamp,
        toJson: _toUnixTimestamp)
    DateTime? lastLoginAt,
    @JsonKey(
        name: 'created_at',
        fromJson: _fromUnixTimestamp,
        toJson: _toUnixTimestamp)
    DateTime? createdAt,
    @JsonKey(fromJson: _intToBool, toJson: _boolToInt)
    @Default(false)
    bool banned,
    @JsonKey(name: 'remind_expire', fromJson: _intToBool, toJson: _boolToInt)
    @Default(true)
    bool remindExpire,
    @JsonKey(name: 'remind_traffic', fromJson: _intToBool, toJson: _boolToInt)
    @Default(true)
    bool remindTraffic,
    @JsonKey(name: 'auto_renewal', fromJson: _intToBool, toJson: _boolToInt)
    @Default(false)
    bool autoRenewal,
    @JsonKey(
        name: 'expired_at',
        fromJson: _fromUnixTimestamp,
        toJson: _toUnixTimestamp)
    DateTime? expiredAt,
    @Default(0) double balance,
    @JsonKey(name: 'commission_balance') @Default(0) double commissionBalance,
    @JsonKey(name: 'plan_id') int? planId,
    double? discount,
    @JsonKey(name: 'commission_rate') double? commissionRate,
    @JsonKey(
        name: 'telegram_id',
        fromJson: _telegramIdFromJson,
        toJson: _telegramIdToJson)
    String? telegramId,
    @Default('') String uuid,
    @JsonKey(name: 'avatar_url') @Default('') String avatarUrl,
    @JsonKey(name: 'ip', readValue: _readUserIP) @Default('') String ip,
    @JsonKey(name: 'ip_region', readValue: _readUserIPRegion)
    @Default('')
    String ipRegion,
    @JsonKey(name: 'ip_isp', readValue: _readUserIPISP)
    @Default('')
    String ipIsp,
  }) = _UserInfo;

  const UserInfo._();

  factory UserInfo.fromJson(Map<String, dynamic> json) =>
      _$UserInfoFromJson(json);

  double get balanceInYuan => balance / 100;
  double get commissionBalanceInYuan => commissionBalance / 100;
}
