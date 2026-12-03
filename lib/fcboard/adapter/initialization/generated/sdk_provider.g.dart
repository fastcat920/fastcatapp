// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../sdk_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$fcboardSdkHash() => r'9cbbd73f4d49ddac2c9c0e5c2b79ad8e527d8cad';

/// FCboard SDK Provider
///
/// 负责SDK的初始化和生命周期管理
/// - 使用 InitializationProvider 已选定的可用域名（逐个尝试后确定）
/// - 自动加载HTTP配置
/// - 缓存SDK实例
///
/// 注意：不要直接调用此 Provider，应该通过 InitializationProvider.initialize() 触发初始化
///
/// Copied from [fcboardSdk].
@ProviderFor(fcboardSdk)
final fcboardSdkProvider = FutureProvider<FCboardSDK>.internal(
  fcboardSdk,
  name: r'fcboardSdkProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$fcboardSdkHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FcboardSdkRef = FutureProviderRef<FCboardSDK>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
