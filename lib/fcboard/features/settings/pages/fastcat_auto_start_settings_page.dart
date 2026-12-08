import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:fl_clash/widgets/tv_focusable.dart';
import 'package:fl_clash/widgets/tv_back_button.dart';
import 'package:fl_clash/common/common.dart' show system;
import 'package:fl_clash/fcboard/features/shared/widgets/tv_page_frame.dart';
import 'dart:io';

import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FastCatAutoStartSettingsPage extends ConsumerWidget {
  const FastCatAutoStartSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final appSetting = ref.watch(appSettingProvider);
    final supportsBootLaunch =
        Platform.isWindows || Platform.isLinux || Platform.isMacOS;

    return FastCatPageScaffold(
      backgroundColor: XbUiTokens.pageBackground(context),
      appBar: AppBar(
        leadingWidth: system.isTV ? 68 : null,
        leading: system.isTV ? const TVBackButton() : null,
        title: Text(l10n.fcboardStartup),
        backgroundColor: XbUiTokens.pageBackground(context),
        surfaceTintColor: Colors.transparent,
      ),
      body: TVPageFrame(
          child: Center(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxWidth: system.isTV ? double.infinity : 760),
          child: ListView(
            padding: system.isTV
                ? EdgeInsets.zero
                : const EdgeInsets.fromLTRB(16, 26, 16, 32),
            children: [
              Card(
                margin: EdgeInsets.zero,
                elevation: XbUiCardStyle.elevation(context),
                shadowColor: XbUiCardStyle.shadowColor(context),
                color: XbUiCardStyle.background(context),
                shape: XbUiCardStyle.shape(context),
                clipBehavior: system.isTV ? Clip.none : Clip.antiAlias,
                child: Column(
                  children: [
                    _focusSwitch(
                        SwitchListTile(
                          secondary: const _StartupIcon(Icons.power_outlined),
                          title: Text(l10n.autoLaunch),
                          subtitle: Text(
                            supportsBootLaunch
                                ? l10n.autoLaunchDesc
                                : (_isChinese(context)
                                    ? '当前平台暂不支持开机启动'
                                    : 'Not supported on this platform'),
                          ),
                          value: supportsBootLaunch && appSetting.autoLaunch,
                          onChanged: supportsBootLaunch
                              ? (value) => ref
                                  .read(appSettingProvider.notifier)
                                  .updateState(
                                    (state) =>
                                        state.copyWith(autoLaunch: value),
                                  )
                              : null,
                        ),
                        index: 0),
                    Divider(
                      height: 1,
                      indent: 68,
                      color: Theme.of(context)
                          .colorScheme
                          .outlineVariant
                          .withValues(alpha: 0.55),
                    ),
                    _focusSwitch(
                        SwitchListTile(
                          secondary:
                              const _StartupIcon(Icons.play_circle_outline),
                          title: Text(l10n.autoRun),
                          subtitle: Text(l10n.fcboardAutoRunDescription),
                          value: appSetting.autoRun,
                          onChanged: (value) =>
                              ref.read(appSettingProvider.notifier).updateState(
                                    (state) => state.copyWith(autoRun: value),
                                  ),
                        ),
                        index: 1),
                  ],
                ),
              ),
            ],
          ),
        ),
      )),
    );
  }

  Widget _focusSwitch(SwitchListTile tile, {required int index}) {
    if (!system.isTV) return tile;
    return TVFocusGroupRow(
        index: index,
        count: 2,
        child: TVFocusable(
          borderRadius: BorderRadius.circular(20),
          onPressed: tile.onChanged == null
              ? null
              : () => tile.onChanged!(!tile.value),
          child: tile,
        ));
  }

  static bool _isChinese(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'zh';
}

class _StartupIcon extends StatelessWidget {
  const _StartupIcon(this.icon);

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
