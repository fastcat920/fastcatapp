import 'dart:io';
import 'package:fl_clash/services/macos_dns_lease.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/widgets/input.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class System {
  static System? _instance;
  late final _dnsLease = MacosDnsLease(
    currentService: getMacOSDefaultServiceName,
    read: _readMacOSDns,
    write: (service, servers) async {
      final result = await Process.run('networksetup', [
        '-setdnsservers',
        service,
        if (servers.isEmpty) 'Empty' else ...servers,
      ]);
      return result.exitCode == 0;
    },
  );

  /// Cached TV detection result (set once during init).
  bool _isTV = false;
  bool get isTV => _isTV;

  System._internal();

  factory System() {
    _instance ??= System._internal();
    return _instance!;
  }

  /// Detect Android TV at startup. Call once during app init.
  Future<void> detectTV() async {
    if (Platform.isAndroid) {
      _isTV = await app?.isTV() ?? false;
    }
  }

  @visibleForTesting
  void setTVForTesting(bool value) {
    _isTV = value;
  }

  bool get isDesktop =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  Future<int> get version async {
    final deviceInfo = await DeviceInfoPlugin().deviceInfo;
    return switch (Platform.operatingSystem) {
      "macos" => (deviceInfo as MacOsDeviceInfo).majorVersion,
      "android" => (deviceInfo as AndroidDeviceInfo).version.sdkInt,
      "windows" => (deviceInfo as WindowsDeviceInfo).majorVersion,
      "ios" => int.tryParse(
              (deviceInfo as IosDeviceInfo).systemVersion.split('.').first) ??
          0,
      String() => 0
    };
  }

  Future<bool> checkIsAdmin() async {
    final corePath = appPath.corePath;
    if (Platform.isWindows) {
      final result = await windows?.checkService();
      return result == WindowsHelperServiceStatus.running;
    } else if (Platform.isMacOS) {
      final result = await Process.run('stat', ['-f', '%Su:%Sg %Sp', corePath]);
      final output = result.stdout.trim();
      if (output.startsWith('root:admin') && output.contains('rws')) {
        return true;
      }
      return false;
    } else if (Platform.isLinux) {
      final getcap = ['/usr/sbin/getcap', '/sbin/getcap']
          .where((path) => File(path).existsSync())
          .firstOrNull;
      if (getcap != null) {
        final caps = await Process.run(getcap, [corePath]);
        final spec =
            caps.stdout.toString().trim().split(RegExp(r'\s+')).last.split('=');
        if (caps.exitCode == 0 &&
            spec.length == 2 &&
            spec.first.split(',').contains('cap_net_admin') &&
            spec.last.contains('e') &&
            spec.last.contains('p')) {
          return true;
        }
      }
      final result = await Process.run('stat', ['-c', '%U:%G %A', corePath]);
      final output = result.stdout.trim();
      if (output.startsWith('root:') && output.contains('rws')) {
        return true;
      }
      return false;
    }
    return true;
  }

  Future<AuthorizeCode> authorizeCore() async {
    if (Platform.isAndroid || Platform.isIOS) {
      return AuthorizeCode.error;
    }
    final corePath = appPath.corePath;
    final isAdmin = await checkIsAdmin();
    if (isAdmin) {
      return AuthorizeCode.none;
    }

    if (Platform.isWindows) {
      final result = await windows?.registerService();
      if (result == true) {
        return AuthorizeCode.success;
      }
      return AuthorizeCode.error;
    }

    if (Platform.isMacOS) {
      const script = '''
on run argv
  set coreFile to quoted form of (item 1 of argv)
  do shell script "/usr/sbin/chown root:admin " & coreFile & " && /bin/chmod 4755 " & coreFile with administrator privileges
end run
''';
      final result =
          await Process.run('/usr/bin/osascript', ['-e', script, corePath]);
      if (result.exitCode != 0) {
        return AuthorizeCode.error;
      }
      return AuthorizeCode.success;
    } else if (Platform.isLinux) {
      final setcap = ['/usr/sbin/setcap', '/sbin/setcap']
          .where((path) => File(path).existsSync())
          .firstOrNull;
      if (setcap == null) return AuthorizeCode.error;
      final password = await globalState.showCommonDialog<String>(
        child: InputDialog(
          title: appLocalizations.pleaseInputAdminPassword,
          obscureText: true,
          keyboardType: TextInputType.visiblePassword,
          value: '',
        ),
      );
      if (password == null || password.isEmpty) return AuthorizeCode.error;
      final process = await Process.start('/usr/bin/sudo', [
        '-S',
        '-p',
        '',
        '--',
        setcap,
        'cap_net_admin,cap_net_raw=ep',
        corePath
      ]);
      final drained = Future.wait(
          [process.stdout.drain<void>(), process.stderr.drain<void>()]);
      try {
        process.stdin.writeln(password);
        await process.stdin.close();
      } on IOException {
        // sudo can exit before reading stdin.
      }
      await drained;
      if (await process.exitCode != 0) return AuthorizeCode.error;
      return AuthorizeCode.success;
    }
    return AuthorizeCode.error;
  }

  Future<String?> getMacOSDefaultServiceName() async {
    if (!Platform.isMacOS) {
      return null;
    }
    final result = await Process.run('route', ['-n', 'get', 'default']);
    if (result.exitCode != 0) return null;
    final device = RegExp(r'interface:\s*(\S+)')
        .firstMatch(result.stdout.toString())
        ?.group(1);
    if (device == null) return null;
    final services =
        await Process.run('networksetup', ['-listnetworkserviceorder']);
    if (services.exitCode != 0) return null;
    return macosServiceForDevice(services.stdout.toString(), device);
  }

  Future<List<String>?> _readMacOSDns(String service) async {
    final result =
        await Process.run('networksetup', ['-getdnsservers', service]);
    if (result.exitCode != 0) return null;
    final output = result.stdout.toString().trim();
    if (output.startsWith("There aren't any DNS Servers set on")) return [];
    final servers = output
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (servers.any((s) => InternetAddress.tryParse(s) == null)) return null;
    return servers;
  }

  Future<bool> setMacOSDns(bool restore) async {
    if (!Platform.isMacOS) return true;
    try {
      return await (restore ? _dnsLease.restore() : _dnsLease.apply());
    } catch (error) {
      commonPrint.log('[DNS] settings operation failed: $error');
      return false;
    }
  }

  back() async {
    await app?.moveTaskToBack();
    await window?.hide();
  }

  exit() async {
    if (Platform.isAndroid || Platform.isIOS) {
      await SystemNavigator.pop();
    }
    await window?.close();
  }
}

final system = System();
