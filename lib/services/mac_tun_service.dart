import 'dart:async';

import 'package:fl_clash/common/single_flight.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'desktop_tun.dart';

class MacTunService {
  static const _channel = MethodChannel('fastcat/mac_core');
  final Future<Map?> Function() _readState;
  final Future<String?> Function(String) _lookup;
  final Duration _timeout;
  final Duration _interval;
  final _authorization = SingleFlight<bool>();
  // Keep the last route even after the core releases its adapter. The system
  // can still return the old interface during teardown.
  (String, String)? _lastRoute;

  MacTunService({
    Future<Map?> Function() readState = readDesktopTunState,
    Future<String?> Function(String) lookup = macRouteInterface,
    Duration timeout = const Duration(seconds: 3),
    Duration interval = const Duration(milliseconds: 100),
  })  : _readState = readState,
        _lookup = lookup,
        _timeout = timeout,
        _interval = interval;

  Future<bool> _available() async =>
      await _channel.invokeMethod<bool>('available') == true;

  Future<bool> prepare({
    required bool explicit,
    bool resumeAfterApproval = true,
  }) {
    if (!explicit) return _available();
    if (!resumeAfterApproval) {
      return _requestAuthorization('authorizeForRepair');
    }
    return _authorization.run(() async {
      if (await _available()) return true;
      return _requestAuthorization('authorize');
    });
  }

  Future<bool> _requestAuthorization(String method) async =>
      await _channel.invokeMethod<bool>(method, Intl.getCurrentLocale()) ==
      true;

  /// Roll back just the TUN setting; the existing core and system proxy
  /// continue serving connections during an interactive switch.
  Future<void> switchRoute({
    required bool enabled,
    required bool previous,
    required Future<void> Function(bool) apply,
    required Future<void> Function() verifyProxy,
    required void Function(bool) publishState,
  }) async {
    Future<void> applyAndVerify(bool target) async {
      await apply(target);
      await confirm(enabled: target);
      await verifyProxy();
      publishState(target);
    }

    try {
      await applyAndVerify(enabled);
    } catch (error) {
      try {
        await applyAndVerify(previous);
      } catch (rollbackError) {
        var active = false;
        try {
          active = await inspect() == DesktopTunRoute.selected;
        } on Exception {/* The effective route could not be verified. */}
        publishState(active);
        final chinese = Intl.getCurrentLocale().startsWith('zh');
        throw StateError(chinese
            ? 'TUN 切换失败：$error。恢复原配置失败：$rollbackError'
            : 'TUN switch failed: $error. Could not restore the previous configuration: $rollbackError');
      }
      rethrow;
    }
  }

  Future<void> prepareForConnection() async {
    if (await _channel.invokeMethod<bool>(
            'prepareForConnection', Intl.getCurrentLocale()) !=
        true) {
      throw StateError('FastCat VPN migration was not acknowledged');
    }
  }

  bool get hasObservedTun => _lastRoute != null;

  Future<T?> _sample<T>(Future<T?> value, Duration remaining) async {
    try {
      return await value.timeout(remaining);
    } on TimeoutException {
      return null;
    }
  }

  Future<void> confirm({required bool enabled}) async {
    final clock = Stopwatch()..start();
    (String, String)? previous;
    String? observed;
    while (clock.elapsed < _timeout) {
      final state = await _sample(_readState(), _timeout - clock.elapsed);
      final up = state?['up'];
      final device = state?['device'];
      final target = state?['routeProbe'];
      if (up == true &&
          device is String &&
          device.isNotEmpty &&
          target is String &&
          target.isNotEmpty) {
        _lastRoute = (device, target);
      }
      final last = _lastRoute;
      final remaining = _timeout - clock.elapsed;
      if (remaining <= Duration.zero) break;
      observed =
          last == null ? null : await _sample(_lookup(last.$2), remaining);
      final matches = enabled
          ? up == true &&
              last != null &&
              last.$1 == device &&
              last.$2 == target &&
              observed == device
          : up == false &&
              device == '' &&
              (last == null || (observed != null && observed != last.$1));
      final sample = last ?? ('', '');
      if (matches && previous == sample && clock.elapsed <= _timeout) {
        if (!enabled) _lastRoute = null;
        return;
      }
      previous = matches ? sample : null;
      final left = _timeout - clock.elapsed;
      if (left <= Duration.zero) break;
      await Future<void>.delayed(left < _interval ? left : _interval);
    }
    final chinese = Intl.getCurrentLocale().startsWith('zh');
    final info = [
      if (_lastRoute != null) _lastRoute!.$2,
      if (observed != null) observed
    ].join(' → ');
    throw StateError(chinese
        ? '${enabled ? "未确认 TUN 路由生效" : "未确认 TUN 路由已释放"}${info.isEmpty ? "" : "（$info）"}'
        : 'Could not confirm TUN route ${enabled ? "activation" : "release"}${info.isEmpty ? "" : " ($info)"}');
  }

  // Check the same destination when reporting a failed or interrupted disable.
  Future<DesktopTunRoute> inspect() async {
    final state = await _readState();
    if (state == null) return DesktopTunRoute.unknown;
    final up = state['up'] == true;
    final device = up ? state['device'] : _lastRoute?.$1;
    final target = up ? state['routeProbe'] : _lastRoute?.$2;
    if (!up && _lastRoute == null) return DesktopTunRoute.adapterDown;
    if (device is! String ||
        device.isEmpty ||
        target is! String ||
        target.isEmpty) {
      return DesktopTunRoute.unknown;
    }
    final actual = await _lookup(target);
    if (actual == null) return DesktopTunRoute.unknown;
    if (actual == device) {
      return up ? DesktopTunRoute.selected : DesktopTunRoute.lingering;
    }
    return up ? DesktopTunRoute.other : DesktopTunRoute.adapterDown;
  }
}

final macTunService = MacTunService();
