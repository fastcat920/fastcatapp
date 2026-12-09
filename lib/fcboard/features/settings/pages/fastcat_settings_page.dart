import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/tv_page_frame.dart';
import 'package:fl_clash/widgets/tv_back_button.dart';
import 'dart:io';
import 'package:fl_clash/fcboard/features/update_check/providers/update_check_provider.dart';
import 'package:fl_clash/widgets/tv_focusable.dart';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/fcboard/features/about/pages/fastcat_about_page.dart';
import 'package:fl_clash/fcboard/features/diagnostics/pages/diagnostics_center_page.dart';
import 'package:fl_clash/fcboard/features/settings/pages/fastcat_auto_start_settings_page.dart';
import 'package:fl_clash/fcboard/features/settings/pages/fastcat_background_protection_page.dart';
import 'package:fl_clash/fcboard/features/settings/pages/fastcat_app_exclusion_page.dart';
import 'package:fl_clash/fcboard/features/settings/pages/fastcat_custom_routing_page.dart';
import 'package:fl_clash/fcboard/features/settings/pages/fastcat_dns_settings_page.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/xb_dialog.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/xb_menu_trailing.dart';
import 'package:fl_clash/fcboard/features/streaming_check/pages/streaming_check_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FastCatSettingsPage extends ConsumerWidget {
  const FastCatSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final appSetting = ref.watch(appSettingProvider);
    final theme = ref.watch(themeSettingProvider);
    final zh = Localizations.localeOf(context).languageCode == 'zh';

    if (system.isTV && Platform.isAndroid) {
      final hasUpdate = ref.watch(updateCheckProvider).hasUpdate;
      return FastCatPageScaffold(
        appBar: AppBar(
            leadingWidth: system.isTV ? 68 : null,
            leading: system.isTV ? const TVBackButton() : null,
            title: Text(zh ? '工具设置' : 'Tools & settings')),
        body: TVPageFrame(
            child: FocusTraversalGroup(
                child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _header(context, l10n.application),
            _SettingsCard(children: [
              _navigationTile(context,
                  icon: Icons.language_outlined,
                  title: l10n.language,
                  value: _languageLabel(appSetting.locale, l10n),
                  onTap: () => _chooseLanguage(context, ref)),
              _navigationTile(context,
                  icon: Icons.brightness_6_outlined,
                  title: l10n.theme,
                  value: _themeLabel(theme.themeMode, l10n),
                  onTap: () => _chooseTheme(context, ref, theme.themeMode)),
              _autoConnectTile(context, ref, appSetting.autoRun),
            ]),
            _header(context, l10n.network),
            _SettingsCard(children: [
              _navigationTile(context,
                  icon: Icons.route_outlined,
                  title: zh ? '自定义分流' : 'Custom routing',
                  onTap: () =>
                      _open(context, const FastCatCustomRoutingPage())),
              _navigationTile(context,
                  icon: Icons.live_tv_outlined,
                  title: zh ? '流媒体检测' : 'Streaming check',
                  onTap: () => _open(context, const StreamingCheckPage())),
            ]),
            _header(context, l10n.other),
            _SettingsCard(children: [
              _navigationTile(context,
                  icon: Icons.info_outline,
                  title: l10n.about,
                  badge: hasUpdate,
                  onTap: () => _open(context, const FastCatAboutPage())),
            ]),
          ]),
        ))),
      );
    }
    return FastCatPageScaffold(
      backgroundColor: XbUiTokens.pageBackground(context),
      appBar: AppBar(
        title: Text(l10n.settings),
        backgroundColor: XbUiTokens.pageBackground(context),
        surfaceTintColor: Colors.transparent,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final useFullLandscapeWidth =
              !system.isDesktop && constraints.maxWidth > constraints.maxHeight;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: useFullLandscapeWidth ? double.infinity : 760,
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _header(context, l10n.application),
                  _SettingsCard(
                    children: [
                      _navigationTile(
                        context,
                        icon: Icons.language_outlined,
                        title: l10n.language,
                        value: _languageLabel(appSetting.locale, l10n),
                        onTap: () => _chooseLanguage(context, ref),
                      ),
                      _navigationTile(
                        context,
                        icon: Icons.brightness_6_outlined,
                        title: l10n.theme,
                        value: _themeLabel(theme.themeMode, l10n),
                        onTap: () =>
                            _chooseTheme(context, ref, theme.themeMode),
                      ),
                      if (Platform.isAndroid)
                        _navigationTile(
                          context,
                          icon: Icons.shield_outlined,
                          title: zh ? '连接保护' : 'Connection protection',
                          onTap: () => _open(
                              context, const FastCatBackgroundProtectionPage()),
                        ),
                      if (Platform.isAndroid)
                        _autoConnectTile(context, ref, appSetting.autoRun)
                      else if (system.isDesktop) ...[
                        SwitchListTile(
                          secondary: const _SettingsIcon(
                              icon: Icons.power_settings_new_outlined),
                          title: Text(l10n.autoLaunch),
                          value: appSetting.autoLaunch,
                          onChanged: (value) => ref
                              .read(appSettingProvider.notifier)
                              .updateState(
                                  (state) => state.copyWith(autoLaunch: value)),
                        ),
                        SwitchListTile(
                          secondary: const _SettingsIcon(
                              icon: Icons.play_circle_outline),
                          title: Text(zh ? '启动自运行' : 'Auto-run on startup'),
                          value: appSetting.autoRun,
                          onChanged: (value) => ref
                              .read(appSettingProvider.notifier)
                              .updateState(
                                  (state) => state.copyWith(autoRun: value)),
                        ),
                      ] else
                        _navigationTile(
                          context,
                          icon: Icons.power_settings_new_outlined,
                          title: l10n.fcboardStartup,
                          onTap: () => _open(
                              context, const FastCatAutoStartSettingsPage()),
                        ),
                    ],
                  ),
                  _header(context, l10n.network),
                  _SettingsCard(
                    children: [
                      _navigationTile(
                        context,
                        icon: Icons.dns_outlined,
                        title: l10n.overrideDns,
                        onTap: () =>
                            _open(context, const FastCatDnsSettingsPage()),
                      ),
                      if (Platform.isAndroid)
                        _navigationTile(
                          context,
                          icon: Icons.app_blocking_outlined,
                          title: zh ? '应用排除' : 'App exclusion',
                          onTap: () =>
                              _open(context, const FastCatAppExclusionPage()),
                        ),
                      _navigationTile(
                        context,
                        icon: Icons.route_outlined,
                        title: zh ? '自定义分流' : 'Custom routing',
                        onTap: () =>
                            _open(context, const FastCatCustomRoutingPage()),
                      ),
                      _navigationTile(
                        context,
                        icon: Icons.monitor_heart_outlined,
                        title: l10n.fcboardDiagnosticsCenter,
                        onTap: () =>
                            _open(context, const DiagnosticsCenterPage()),
                      ),
                      _navigationTile(
                        context,
                        icon: Icons.live_tv_outlined,
                        title: l10n.fcboardStreamingCheck,
                        onTap: () => _open(context, const StreamingCheckPage()),
                      ),
                    ],
                  ),
                  _header(context, l10n.other),
                  _SettingsCard(
                    children: [
                      _navigationTile(
                        context,
                        icon: Icons.info_outline,
                        title: l10n.about,
                        onTap: () => _open(context, const FastCatAboutPage()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Widget _header(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
        child: Text(
          text,
          style: XbUiText.cardTitle(context).copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );

  Widget _autoConnectTile(BuildContext context, WidgetRef ref, bool enabled) {
    void setEnabled(bool value) => ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(autoRun: value));
    final tile = SwitchListTile(
      secondary: const _SettingsIcon(icon: Icons.power_settings_new_outlined),
      title: Text(Localizations.localeOf(context).languageCode == 'zh'
          ? '启动自连接'
          : 'Auto-connect on startup'),
      value: enabled,
      onChanged: setEnabled,
    );
    if (!system.isTV) return tile;
    return TVFocusable(
      borderRadius: BorderRadius.circular(20),
      onPressed: () => setEnabled(!enabled),
      child: tile,
    );
  }

  Widget _navigationTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? value,
    bool badge = false,
    required VoidCallback onTap,
  }) =>
      TVFocusable(
          borderRadius: BorderRadius.circular(20),
          onPressed: onTap,
          child: XbPointerCursor(
            child: ListTile(
              leading: Badge(
                  isLabelVisible: badge, child: _SettingsIcon(icon: icon)),
              title: Text(title),
              trailing: XbMenuTrailing(value: value),
              onTap: onTap,
            ),
          ));

  String _languageLabel(String? locale, AppLocalizations l10n) {
    return switch (locale) {
      'zh_CN' || 'zh' => '简体中文',
      'en' => 'English',
      _ => l10n.system,
    };
  }

  String _themeLabel(ThemeMode mode, AppLocalizations l10n) => switch (mode) {
        ThemeMode.system => l10n.auto,
        ThemeMode.light => l10n.light,
        ThemeMode.dark => l10n.dark,
      };

  Future<void> _chooseLanguage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(appSettingProvider).locale ?? '';
    final value = await showDialog<String>(
      context: context,
      builder: (_) => XbChoiceDialog<String>(
        title: l10n.language,
        options: const ['', 'zh_CN', 'en'],
        selected: current,
        labelBuilder: (value) => switch (value) {
          '' => l10n.system,
          'zh_CN' => '简体中文',
          _ => 'English',
        },
      ),
    );
    if (value == null) return;
    ref.read(appSettingProvider.notifier).updateState(
          (state) => state.copyWith(locale: value.isEmpty ? null : value),
        );
  }

  Future<void> _chooseTheme(
    BuildContext context,
    WidgetRef ref,
    ThemeMode current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final value = await showDialog<ThemeMode>(
      context: context,
      builder: (_) => XbChoiceDialog<ThemeMode>(
        title: l10n.theme,
        options: ThemeMode.values,
        selected: current,
        labelBuilder: (mode) => _themeLabel(mode, l10n),
      ),
    );
    if (value == null) return;
    ref.read(themeSettingProvider.notifier).updateState(
          (state) => state.copyWith(themeMode: value),
        );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: XbUiCardStyle.elevation(context),
      shadowColor: XbUiCardStyle.shadowColor(context),
      color: XbUiCardStyle.background(context),
      shape: XbUiCardStyle.shape(context),
      clipBehavior: system.isTV ? Clip.none : Clip.antiAlias,
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            TVFocusGroupRow(
                index: index, count: children.length, child: children[index]),
            if (index != children.length - 1)
              Divider(
                height: 1,
                indent: 68,
                color: Theme.of(context)
                    .colorScheme
                    .outlineVariant
                    .withValues(alpha: 0.55),
              ),
          ],
        ],
      ),
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: 22,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }
}
