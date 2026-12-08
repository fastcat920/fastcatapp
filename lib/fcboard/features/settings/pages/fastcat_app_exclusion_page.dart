import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:fl_clash/common/app_dialog.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import '../utils/app_exclusion_rules.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Select Android applications that should bypass the VPN.
class FastCatAppExclusionPage extends ConsumerStatefulWidget {
  const FastCatAppExclusionPage({super.key});

  @override
  ConsumerState<FastCatAppExclusionPage> createState() =>
      _FastCatAppExclusionPageState();
}

class _FastCatAppExclusionPageState
    extends ConsumerState<FastCatAppExclusionPage> {
  final _searchController = TextEditingController();
  late Set<String> _excluded;
  late Set<String> _initialExcluded;
  bool _enabled = false;
  bool _initialEnabled = false;
  bool _showSystemApps = false;
  bool _initialShowSystemApps = false;
  bool _loading = true;
  bool _saving = false;
  bool _refreshing = false;
  bool _loadFailed = false;
  bool _selectedOnly = false;
  bool _allowPop = false;
  bool _leaving = false;
  final Map<String, Future<ImageProvider?>> _iconFutures = {};

  @override
  void initState() {
    super.initState();
    final accessControl = ref.read(vpnSettingProvider).accessControl;
    _enabled = accessControl.enable &&
        accessControl.mode == AccessControlMode.rejectSelected;
    _showSystemApps = !accessControl.isFilterSystemApp;
    _initialShowSystemApps = _showSystemApps;
    _excluded = Set.of(accessControl.rejectList);
    _initialExcluded = Set.of(_excluded);
    _initialEnabled = _enabled;
    _loadPackages();
  }

  Future<void> _loadPackages({bool refresh = false}) async {
    if (_refreshing || _saving) return;
    setState(() {
      _refreshing = true;
      _loadFailed = false;
    });
    try {
      await globalState.appController
          .getPackages(refresh: refresh)
          .timeout(const Duration(seconds: 15));
      if (mounted) setState(() => _iconFutures.clear());
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _refreshing = false;
        });
      }
    }
  }

  Future<void> _refreshPackages() => _loadPackages(refresh: true);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasUnsavedChanges =>
      _enabled != _initialEnabled ||
      _showSystemApps != _initialShowSystemApps ||
      !_excluded.containsAll(_initialExcluded) ||
      !_initialExcluded.containsAll(_excluded);

  Future<bool> _confirmLeave() async {
    if (_saving) return false;
    if (!_hasUnsavedChanges) return true;
    final save = await _showUnsavedChangesDialog(context);
    if (save == true) return _save(close: false);
    return save == false;
  }

  Future<void> _handlePopAttempt() async {
    if (_leaving || _saving) return;
    _leaving = true;
    try {
      if (!await _confirmLeave() || !mounted) return;
      setState(() => _allowPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    } finally {
      _leaving = false;
    }
  }

  Future<bool?> _showUnsavedChangesDialog(BuildContext context) {
    final isChinese = Localizations.localeOf(context).languageCode == 'zh';
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AppDialogSurface(
        shape: XbUiDialog.shape(),
        backgroundColor: XbUiDialog.background(dialogContext),
        title: Text(
          isChinese ? '未保存的修改' : 'Unsaved changes',
        ),
        content:
            Text(isChinese ? '是否保存后返回？' : 'Save your changes before leaving?'),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: XbUiButton.outlinedNeutral(dialogContext),
            child: Text(isChinese ? '继续编辑' : 'Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(isChinese ? '不保存' : 'Discard'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: XbUiButton.filledPrimary(dialogContext),
            child: Text(isChinese ? '保存' : 'Save'),
          ),
        ],
      ),
    );
  }

  Future<bool> _save({bool close = true}) async {
    if (_saving || _refreshing || _loading || _loadFailed) return false;
    if (!_hasUnsavedChanges) return true;
    final isChinese = Localizations.localeOf(context).languageCode == 'zh';
    // Keep saved names even if Android returns an incomplete package list.
    final rejectList = _excluded
        .where((name) => name != globalState.packageInfo.packageName)
        .toList()
      ..sort();
    final previous = ref.read(vpnSettingProvider);
    final routingEdited = _enabled != _initialEnabled ||
        _excluded.length != _initialExcluded.length ||
        !_excluded.containsAll(_initialExcluded);
    var accessControl = previous.accessControl.copyWith(
      isFilterSystemApp: !_showSystemApps,
    );
    if (routingEdited) {
      accessControl = accessControl.copyWith(
        enable: _enabled && rejectList.isNotEmpty,
        mode: AccessControlMode.rejectSelected,
        rejectList: rejectList,
      );
    }
    final next = previous.copyWith(accessControl: accessControl);
    final rulesChanged =
        appExclusionRulesChanged(previous.accessControl, next.accessControl);
    final wasConnected = ref.read(runTimeProvider) != null;
    final reconnect = wasConnected && rulesChanged;
    setState(() => _saving = true);
    if (reconnect) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AppDialogSurface(
          shape: XbUiDialog.shape(),
          backgroundColor: XbUiDialog.background(dialogContext),
          title: Text(
            isChinese ? '重新连接以应用规则？' : 'Reconnect to apply rules?',
          ),
          content: Text(isChinese
              ? 'Android 需要短暂重建 VPN 隧道，当前连接会自动断开并重新连接。'
              : 'Android must briefly rebuild the VPN tunnel. The current connection will reconnect automatically.'),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(isChinese ? '取消' : 'Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: XbUiButton.filledPrimary(dialogContext),
              child: Text(isChinese ? '应用并重连' : 'Apply and reconnect'),
            ),
          ],
        ),
      );
      if (!mounted) return false;
      if (confirmed != true) {
        setState(() => _saving = false);
        return false;
      }
    }

    ref.read(vpnSettingProvider.notifier).updateState((_) => next);
    try {
      if (reconnect) {
        final stopped = await globalState.appController.updateStatus(false);
        if (!stopped) throw StateError('VPN stop failed');
      }
      if (reconnect) await globalState.appController.updateClashConfig();
      if (reconnect) {
        final started = await globalState.appController.updateStatus(true);
        if (!started) throw StateError('VPN restart failed');
      }
      _excluded = rejectList.toSet();
      _enabled = next.accessControl.enable &&
          next.accessControl.mode == AccessControlMode.rejectSelected;
      _initialExcluded = Set.of(_excluded);
      _initialEnabled = _enabled;
      _initialShowSystemApps = _showSystemApps;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(reconnect
                ? (isChinese ? '已应用并重新连接' : 'Applied and reconnected')
                : (!wasConnected && rulesChanged
                    ? (isChinese
                        ? '已保存，下次连接生效'
                        : 'Saved; applies on next connection')
                    : (isChinese ? '已保存' : 'Saved'))),
          ),
        );
      }
      if (mounted && close) {
        setState(() => _allowPop = true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(context).pop();
        });
      }
      return true;
    } catch (_) {
      ref.read(vpnSettingProvider.notifier).updateState((_) => previous);
      var restored = !reconnect;
      try {
        if (reconnect) await globalState.appController.updateClashConfig();
        if (reconnect) {
          final stopped = await globalState.appController.updateStatus(false);
          restored =
              stopped && await globalState.appController.updateStatus(true);
        }
      } catch (_) {
        restored = false;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(restored
                ? (isChinese
                    ? '应用失败，已恢复原设置'
                    : 'Could not apply. Previous settings restored.')
                : (isChinese
                    ? '已恢复原设置，但连接恢复失败，请重新连接'
                    : 'Settings restored, but reconnection failed. Please connect again.')),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isChinese = Localizations.localeOf(context).languageCode == 'zh';
    final accessControl = ref.watch(vpnSettingProvider).accessControl;
    final packages = ref
        .watch(packagesProvider)
        .where((item) =>
            item.packageName != globalState.packageInfo.packageName &&
            (_showSystemApps ||
                !item.system ||
                _excluded.contains(item.packageName)) &&
            (!accessControl.isFilterNonInternetApp ||
                item.internet ||
                _excluded.contains(item.packageName)))
        .toList();
    final missingKeyword = _searchController.text.trim().toLowerCase();
    final knownNames =
        ref.watch(packagesProvider).map((item) => item.packageName).toSet();
    final unlisted = _selectedOnly
        ? (_excluded
            .where((name) =>
                !knownNames.contains(name) &&
                (missingKeyword.isEmpty ||
                    name.toLowerCase().contains(missingKeyword)))
            .toList()
          ..sort())
        : <String>[];
    final routingEdited = _enabled != _initialEnabled ||
        _excluded.length != _initialExcluded.length ||
        !_excluded.containsAll(_initialExcluded);
    final reconnectOnSave = routingEdited &&
        ref.watch(runTimeProvider) != null &&
        appExclusionRulesChanged(
            accessControl,
            accessControl.copyWith(
              enable: _enabled && _excluded.isNotEmpty,
              mode: AccessControlMode.rejectSelected,
              rejectList: _excluded.toList(),
            ));
    final keyword = _searchController.text.trim().toLowerCase();
    final matched = keyword.isEmpty
        ? packages
        : packages
            .where((item) =>
                item.label.toLowerCase().contains(keyword) ||
                item.packageName.toLowerCase().contains(keyword))
            .toList();

    final visible = matched
        .where((item) => !_selectedOnly || _excluded.contains(item.packageName))
        .toList()
      ..sort((a, b) {
        final selected = (_excluded.contains(b.packageName) ? 1 : 0) -
            (_excluded.contains(a.packageName) ? 1 : 0);
        if (selected != 0) return selected;
        final label = a.label.toLowerCase().compareTo(b.label.toLowerCase());
        return label != 0 ? label : a.packageName.compareTo(b.packageName);
      });

    return PopScope(
      canPop: !_saving && (_allowPop || !_hasUnsavedChanges),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handlePopAttempt();
      },
      child: FastCatPageScaffold(
        backgroundColor: XbUiTokens.pageBackground(context),
        appBar: AppBar(
          title: Text(isChinese ? '应用排除' : 'App exclusion'),
          backgroundColor: XbUiTokens.pageBackground(context),
          surfaceTintColor: Colors.transparent,
          actions: [
            TextButton(
              onPressed: _loading ||
                      _saving ||
                      _refreshing ||
                      _loadFailed ||
                      !_hasUnsavedChanges
                  ? null
                  : _save,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(reconnectOnSave
                      ? (isChinese ? '应用并重连' : 'Apply and reconnect')
                      : (isChinese ? '保存' : 'Save')),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: _ExclusionCard(
                          child: SwitchListTile(
                            title: Text(
                                isChinese ? '启用应用排除' : 'Enable app exclusion'),
                            subtitle: Text(isChinese
                                ? (_enabled ? '选中的应用不经过 VPN' : '已关闭，选择将保留')
                                : (_enabled
                                    ? 'Selected apps bypass the VPN'
                                    : 'Off; your selection is kept')),
                            value: _enabled,
                            onChanged: _saving
                                ? null
                                : (value) => setState(() => _enabled = value),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: isChinese ? '搜索应用' : 'Search apps',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: keyword.isEmpty
                                ? null
                                : IconButton(
                                    tooltip:
                                        isChinese ? '清空搜索' : 'Clear search',
                                    icon: const Icon(Icons.clear),
                                    onPressed: () => setState(
                                        () => _searchController.clear()),
                                  ),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ChoiceChip(
                                  label: Text(isChinese ? '全部' : 'All'),
                                  selected: !_selectedOnly,
                                  onSelected: _saving
                                      ? null
                                      : (_) => setState(
                                          () => _selectedOnly = false)),
                              ChoiceChip(
                                  label: Text(isChinese
                                      ? '已选 ${_excluded.length}'
                                      : 'Selected ${_excluded.length}'),
                                  selected: _selectedOnly,
                                  onSelected: _saving
                                      ? null
                                      : (_) =>
                                          setState(() => _selectedOnly = true)),
                              FilterChip(
                                  label:
                                      Text(isChinese ? '系统应用' : 'System apps'),
                                  selected: _showSystemApps,
                                  onSelected: _saving
                                      ? null
                                      : (value) => setState(
                                          () => _showSystemApps = value)),
                            ]),
                      ),
                      if (_loadFailed)
                        ListTile(
                            title: Text(
                                isChinese ? '应用列表加载失败' : 'Could not load apps'),
                            trailing: TextButton(
                                onPressed:
                                    _refreshing ? null : _refreshPackages,
                                child: Text(isChinese ? '重试' : 'Retry'))),
                      if (_refreshing) const LinearProgressIndicator(),
                      if (!_loadFailed && visible.isEmpty && unlisted.isEmpty)
                        Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                                isChinese ? '没有符合条件的应用' : 'No matching apps')),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _refreshPackages,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                            itemCount: visible.length + unlisted.length,
                            itemBuilder: (context, index) {
                              if (index >= visible.length) {
                                final name = unlisted[index - visible.length];
                                return CheckboxListTile(
                                  key: ValueKey(name),
                                  value: true,
                                  title: Text(name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  subtitle: Text(isChinese
                                      ? '未在当前列表找到，规则仍保留'
                                      : 'Not in the current list; rule kept'),
                                  onChanged: _saving
                                      ? null
                                      : (_) => setState(
                                          () => _excluded.remove(name)),
                                );
                              }
                              final item = visible[index];
                              final selected =
                                  _excluded.contains(item.packageName);
                              return GestureDetector(
                                  key: ValueKey(item.packageName),
                                  onLongPress: () async {
                                    final copy = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AppDialogSurface(
                                        size: AppDialogSize.reading,
                                        title: Text(item.label),
                                        content:
                                            SelectableText(item.packageName),
                                        actions: [
                                          OutlinedButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: Text(
                                                  MaterialLocalizations.of(
                                                          context)
                                                      .closeButtonLabel)),
                                          FilledButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: Text(isChinese
                                                  ? '复制包名'
                                                  : 'Copy package name')),
                                        ],
                                      ),
                                    );
                                    if (copy != true) return;
                                    await Clipboard.setData(
                                        ClipboardData(text: item.packageName));
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(
                                              content: Text(isChinese
                                                  ? '已复制应用包名'
                                                  : 'Package name copied')));
                                    }
                                  },
                                  child: CheckboxListTile(
                                    secondary: _PackageIcon(
                                      image: _iconFutures.putIfAbsent(
                                        item.packageName,
                                        () =>
                                            app?.getPackageIcon(
                                                item.packageName) ??
                                            Future.value(null),
                                      ),
                                      enabled: _enabled,
                                    ),
                                    title: Text(item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    subtitle: Text(item.packageName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    value: selected,
                                    onChanged: _saving
                                        ? null
                                        : (value) => setState(() {
                                              if (value == true) {
                                                _excluded.add(item.packageName);
                                              } else {
                                                _excluded
                                                    .remove(item.packageName);
                                              }
                                            }),
                                  ));
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _PackageIcon extends StatelessWidget {
  const _PackageIcon({required this.image, required this.enabled});

  final Future<ImageProvider?> image;
  final bool enabled;

  static const _grayScale = ColorFilter.matrix(<double>[
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0.2126,
    0.7152,
    0.0722,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ]);

  @override
  Widget build(BuildContext context) => FutureBuilder<ImageProvider?>(
        future: image,
        builder: (context, snapshot) {
          final avatar = SizedBox(
            width: 42,
            height: 42,
            child: snapshot.data == null
                ? const Icon(Icons.android, size: 30)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image(image: snapshot.data!, fit: BoxFit.contain),
                  ),
          );
          if (enabled) {
            return avatar;
          }
          return ColorFiltered(colorFilter: _grayScale, child: avatar);
        },
      );
}

class _ExclusionCard extends StatelessWidget {
  const _ExclusionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
        shape: XbUiCardStyle.shape(context),
        color: XbUiCardStyle.background(context),
        elevation: XbUiCardStyle.elevation(context),
        shadowColor: XbUiCardStyle.shadowColor(context),
        margin: const EdgeInsets.only(bottom: 8),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
}
