import 'dart:io';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FastCatTunToggle extends ConsumerStatefulWidget {
  const FastCatTunToggle({super.key, this.onChanged});

  final VoidCallback? onChanged;

  @override
  ConsumerState<FastCatTunToggle> createState() => _FastCatTunToggleState();
}

class _FastCatTunToggleState extends ConsumerState<FastCatTunToggle> {
  bool _authorizing = false;

  Future<void> _authorize() async {
    if (_authorizing) return;
    setState(() => _authorizing = true);
    final controller = globalState.appController;
    try {
      controller.resetTunAdminDenied();
      await controller.updateClashConfig();
    } catch (error) {
      globalState.showNotifier(error.toString());
    } finally {
      if (mounted) setState(() => _authorizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enabled =
        ref.watch(patchClashConfigProvider.select((state) => state.tun.enable));
    final needsAuthorization =
        enabled && ref.watch(desktopTunNeedsAuthorizationProvider);
    final connected =
        ref.watch(proxyStateProvider.select((state) => state.isStart));
    final applied = ref.watch(realTunEnableProvider) && connected;
    final switchOn = Platform.isMacOS && connected ? applied : enabled;
    final busy = _authorizing ||
        (Platform.isMacOS && ref.watch(macTunSwitchingProvider));
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SwitchListTile(
        title: Text(l10n.tun),
        subtitle: Text(l10n.tunDesc),
        value: switchOn,
        onChanged: busy
            ? null
            : (value) async {
                final updated =
                    await globalState.appController.updateTun(value);
                if (mounted && updated) widget.onChanged?.call();
              },
      ),
      if (needsAuthorization && (!Platform.isMacOS || !connected))
        TextButton(
            onPressed: busy
                ? null
                : Platform.isMacOS
                    ? () => globalState.appController.updateTun(true)
                    : _authorize,
            child: Text(l10n.desktopTunAuthorize)),
    ]);
  }
}
