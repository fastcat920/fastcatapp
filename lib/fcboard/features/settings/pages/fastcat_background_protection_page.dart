import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'dart:async';
import 'package:fl_clash/common/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';

/// Power-policy checks are advisory: Android exposes no reliable OEM auto-start
/// grant, so we never label vendor protection as enabled based on navigation.
class FastCatBackgroundProtectionPage extends StatefulWidget {
  const FastCatBackgroundProtectionPage({super.key});

  @override
  State<FastCatBackgroundProtectionPage> createState() =>
      _FastCatBackgroundProtectionPageState();
}

class _FastCatBackgroundProtectionPageState
    extends State<FastCatBackgroundProtectionPage> with WidgetsBindingObserver {
  static const _channel = MethodChannel('app');
  Map<String, dynamic>? _status;
  bool _unavailable = false;
  bool _opening = false;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh({bool notify = false}) async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    var success = false;
    try {
      final status = await _channel
          .invokeMapMethod<String, dynamic>(
            'getBackgroundProtection',
          )
          .timeout(const Duration(seconds: 5));
      if (!mounted) return;
      setState(() {
        _status = status;
        _unavailable = status == null;
      });
      success = status != null;
    } on PlatformException {
      if (mounted) {
        setState(() {
          _status = null;
          _unavailable = true;
        });
      }
    } on MissingPluginException {
      if (mounted) {
        setState(() {
          _status = null;
          _unavailable = true;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _status = null;
          _unavailable = true;
        });
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
    if (notify && mounted) {
      final zh = Localizations.localeOf(context).languageCode == 'zh';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: Text(success
                ? (zh ? '状态已更新' : 'Status updated')
                : (zh
                    ? '检查失败，请重试'
                    : 'Unable to check status. Please try again.'))));
    }
  }

  Future<void> _open(String target) async {
    if (_opening) return;
    setState(() => _opening = true);
    var opened = false;
    try {
      final response = await _channel.invokeMapMethod<String, dynamic>(
        'openBackgroundProtectionSettings',
        {'target': target},
      ).timeout(const Duration(seconds: 5));
      opened = response?['opened'] == true;
      if (mounted && opened && response?['route'] == 'app_details') {
        final zh = Localizations.localeOf(context).languageCode == 'zh';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content:
                Text(zh ? '请在应用信息中找到对应设置。' : 'Find this option in App info.')));
      }
    } on PlatformException {
      opened = false;
    } on MissingPluginException {
      opened = false;
    } on TimeoutException {
      opened = false;
    }
    if (!mounted) return;
    setState(() => _opening = false);
    if (!opened) {
      final zh = Localizations.localeOf(context).languageCode == 'zh';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(zh
            ? '无法打开，请在系统设置中手动查找'
            : 'Open this option manually in system settings.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    final brandName = localizedAppNameForLocale(
        Localizations.localeOf(context).toLanguageTag());
    final status = _status;
    final manufacturer =
        (status?['manufacturer'] as String? ?? '').toLowerCase();
    final family = status?['vendorFamily'] as String? ?? manufacturer;
    final unavailable = zh ? '无法检查' : 'Unable to check';
    String check(String key, String yes, String no) =>
        status?[key] is! bool || _unavailable
            ? unavailable
            : status![key] == true
                ? yes
                : no;
    final notificationText = status == null || _unavailable
        ? unavailable
        : status['appNotificationsEnabled'] == false
            ? (zh ? '未开启' : 'Off')
            : status['notificationChannelExists'] == false
                ? (zh ? '连接后检查' : 'Check after connecting')
                : check('notificationsEnabled', zh ? '已开启' : 'On',
                    zh ? '未开启' : 'Off');
    final batteryText = status == null || _unavailable
        ? unavailable
        : status['backgroundRestricted'] == true
            ? (zh ? '受限制' : 'Restricted')
            : check('batteryExempt', zh ? '已允许' : 'Allowed',
                zh ? '受限制' : 'Restricted');
    return FastCatPageScaffold(
      backgroundColor: XbUiTokens.pageBackground(context),
      appBar: AppBar(
        title: Text(zh ? '连接保护' : 'Connection protection'),
        actions: [
          IconButton(
            tooltip: zh ? '刷新状态' : 'Refresh status',
            onPressed: _refreshing ? null : () => _refresh(notify: true),
            icon: _refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(zh
              ? '减少锁屏或切换应用后的意外断连。'
              : 'Reduce unexpected disconnects when locked or in the background.'),
          const SizedBox(height: 16),
          Card(
            shape: XbUiCardStyle.shape(context),
            color: XbUiCardStyle.background(context),
            elevation: XbUiCardStyle.elevation(context),
            shadowColor: XbUiCardStyle.shadowColor(context),
            child: Column(children: [
              _tile(
                  Icons.notifications_outlined,
                  zh ? '连接通知' : 'Connection notification',
                  notificationText,
                  'notifications'),
              _tile(Icons.battery_saver_outlined,
                  zh ? '后台运行' : 'Background activity', batteryText, 'battery'),
              _tile(
                  Icons.settings_applications_outlined,
                  zh ? '自启动' : 'Autostart',
                  zh ? '需手动设置' : 'Set manually',
                  'startup'),
            ]),
          ),
          const SizedBox(height: 12),
          ExpansionTile(
            title: Text(zh ? '设置帮助' : 'Setup help'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_vendorGuide(family, brandName, zh)),
              const SizedBox(height: 12),
              Text(zh
                  ? '如仍断连，可在最近任务中锁定$brandName（如系统支持）。'
                  : 'If disconnects continue, lock $brandName in recent apps if supported.'),
              const SizedBox(height: 12),
              Text(zh
                  ? '“已允许”仅表示系统电池优化已放行。自启动及厂商后台设置需手动确认。'
                  : 'Allowed refers to system battery optimization only. Verify autostart and vendor restrictions manually.'),
            ],
          ),
          const SizedBox(height: 16),
          Text(
              zh
                  ? '强行停止应用后，需要重新打开并连接。'
                  : 'After a force stop, reopen the app and connect again.',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  String _vendorGuide(String family, String app, bool zh) {
    switch (family) {
      case 'xiaomi':
      case 'redmi':
      case 'poco':
        return zh
            ? '开启$app后台自启动，省电策略选择“无限制”。'
            : 'Allow autostart for $app and set battery use to No restrictions.';
      case 'honor':
      case 'huawei':
        return zh
            ? '进入启动管理，找到 $app，关闭自动管理并允许自启动、关联启动和后台活动。'
            : 'In launch management, find $app, disable automatic management, and allow auto-launch, secondary launch and background activity.';
      case 'oppo':
      case 'oneplus':
      case 'realme':
        return zh
            ? '允许$app自启动、关联启动和后台活动。'
            : 'Allow autostart, secondary launch and background activity for $app.';
      case 'vivo':
      case 'iqoo':
        return zh
            ? '允许$app自启动和后台运行。'
            : 'Allow autostart and background activity for $app.';
      case 'samsung':
        return zh
            ? '在 $app 的电池设置中允许后台运行，并检查是否被加入休眠或深度休眠应用。可将其加入不休眠应用。'
            : 'Allow background use for $app. Check Sleeping and Deep sleeping apps, and use Never sleeping apps if available.';
      default:
        return zh
            ? '在应用设置中找到 $app，允许后台运行；如有自启动开关，请一并检查。'
            : 'Find $app in app settings, allow background activity, and check any autostart option. These settings cannot be verified automatically.';
    }
  }

  Widget _tile(IconData icon, String title, String subtitle, String target) =>
      ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: _opening ? null : () => _open(target),
      );
}
