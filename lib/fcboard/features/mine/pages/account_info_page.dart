import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/tv_page_frame.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/widgets/tv_back_button.dart';
import 'package:fl_clash/widgets/tv_focusable.dart';
import 'package:fl_clash/fcboard/features/subscription/widgets/tv_subscription_info_card.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/fcboard/features/auth/auth.dart';
import 'package:fl_clash/fcboard/features/invite/dialogs/logout_dialog.dart';
import 'package:fl_clash/fcboard/features/mine/widgets/change_password_sheet.dart';
import 'package:fl_clash/fcboard/features/mine/widgets/change_email_sheet.dart';
import 'package:fl_clash/fcboard/features/mine/widgets/account_deletion_sheet.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:flutter/material.dart';
import 'package:fl_clash/fcboard/features/shared/shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AccountInfoPage extends ConsumerStatefulWidget {
  const AccountInfoPage({super.key});

  @override
  ConsumerState<AccountInfoPage> createState() => _AccountInfoPageState();
}

class _AccountInfoPageState extends ConsumerState<AccountInfoPage> {
  bool _refreshingTvPlan = false;
  bool _updatingExpire = false;
  bool _updatingTraffic = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(fcboardUserProvider).isAuthenticated) {
        if (ref.read(userInfoProvider) == null) {
          ref.read(fcboardUserProvider.notifier).refreshUserInfo();
        }
        if (ref.read(subscriptionInfoProvider) == null) {
          ref.read(fcboardUserProvider.notifier).refreshSubscriptionInfo();
        }
      }
    });
  }

  Future<void> _toggleReminder({
    required bool remindExpire,
    required bool value,
  }) async {
    if (remindExpire ? _updatingExpire : _updatingTraffic) return;
    setState(() {
      if (remindExpire) {
        _updatingExpire = true;
      } else {
        _updatingTraffic = true;
      }
    });
    try {
      final success =
          await ref.read(fcboardUserProvider.notifier).updateReminderSettings(
                remindExpire: remindExpire ? value : null,
                remindTraffic: remindExpire ? null : value,
              );
      if (mounted && !success) {
        FCboardNotification.showError(
            Localizations.localeOf(context).languageCode == 'zh'
                ? '更新通知设置失败'
                : 'Could not update notification settings');
      }
    } finally {
      if (mounted) {
        setState(() {
          if (remindExpire) {
            _updatingExpire = false;
          } else {
            _updatingTraffic = false;
          }
        });
      }
    }
  }

  Widget _buildCard({
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      margin: system.isTV ? EdgeInsets.zero : null,
      elevation: isDark ? 0 : 1,
      shadowColor: isDark ? null : Colors.black.withValues(alpha: 0.08),
      color: isDark ? null : Colors.white,
      shape: XbUiCardStyle.shape(context),
      child: child,
    );
  }

  Future<void> _showAccountDeletionFlow(String email) async {
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    final confirmed = await XbConfirmDialog.show(
      context,
      title: chinese ? '确认进入注销流程？' : 'Start account deletion?',
      message: chinese
          ? '注销账号会使所有设备退出登录，并立即停止套餐与订阅。'
          : 'Deleting your account signs out all devices and stops subscriptions immediately.',
      confirmLabel: chinese ? '继续' : 'Continue',
      tone: XbDialogTone.danger,
      icon: Icons.delete_forever_outlined,
    );
    if (confirmed && mounted) {
      await showAccountDeletionSheet(context, ref, email);
    }
  }

  Future<void> _refreshTvPlan() async {
    if (_refreshingTvPlan) return;
    setState(() => _refreshingTvPlan = true);
    try {
      await ref
          .read(fcboardUserProvider.notifier)
          .refreshSubscriptionInfo(importProfile: false, source: 'TV 账号套餐卡片');
    } finally {
      if (mounted) setState(() => _refreshingTvPlan = false);
    }
  }

  Widget _buildTvAccount(String email) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    void logout() => showDialog<void>(
        context: context, builder: (_) => const LogoutDialog());
    return FastCatPageScaffold(
      backgroundColor: XbUiTokens.pageBackground(context),
      appBar: AppBar(
          leadingWidth: 68,
          leading: const TVBackButton(),
          title: Text(l10n.fcboardAccountInfo)),
      body: TVPageFrame(
          child: SingleChildScrollView(
              padding: EdgeInsets.zero,
              child: Center(
                  child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: double.infinity),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildCard(
                                child: ListTile(
                                    leading: Icon(Icons.email_outlined,
                                        color: theme.colorScheme.primary),
                                    title: Text(l10n.fcboardEmail),
                                    subtitle: Text(email.isEmpty
                                        ? l10n.fcboardEmailUnavailable
                                        : email))),
                            const SizedBox(height: 12),
                            Padding(
                                padding: EdgeInsets.zero,
                                child: TVFocusable(
                                    key: const Key('tv-account-plan-refresh'),
                                    borderRadius: BorderRadius.circular(20),
                                    onPressed: _refreshTvPlan,
                                    child: ExcludeFocus(
                                        child: TVSubscriptionInfoCard(
                                            isSyncing: _refreshingTvPlan)))),
                            const SizedBox(height: 24),
                            _buildCard(
                                child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: TVFocusable(
                                        onPressed: logout,
                                        child: FilledButton.icon(
                                            onPressed: logout,
                                            icon: const Icon(
                                                Icons.logout_outlined),
                                            label: Text(l10n.fcboardLogout),
                                            style: FilledButton.styleFrom(
                                                backgroundColor: dark
                                                    ? theme.colorScheme
                                                        .surfaceContainerHighest
                                                    : const Color(0xFFE8EDF3),
                                                foregroundColor: dark
                                                    ? theme
                                                        .colorScheme.onSurface
                                                    : const Color(0xFF344054),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 14),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            14))))))),
                            const SizedBox(height: 28),
                            _DangerZone(
                                onDelete: () =>
                                    _showAccountDeletionFlow(email)),
                          ]))))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final userInfo = ref.watch(userInfoProvider);
    final userState = ref.watch(fcboardUserProvider);
    final subscriptionInfo = ref.watch(subscriptionInfoProvider);
    final email =
        userInfo?.email ?? userState.email ?? subscriptionInfo?.email ?? '';
    final isDark = theme.brightness == Brightness.dark;
    if (system.isTV) {
      final tvEmail = [
            userState.email,
            userInfo?.email,
            subscriptionInfo?.email
          ]
              .whereType<String>()
              .map((value) => value.trim())
              .where((value) => value.isNotEmpty)
              .firstOrNull ??
          '';
      return _buildTvAccount(tvEmail);
    }

    return FastCatPageScaffold(
      backgroundColor: isDark ? null : XbUiTokens.pageBackgroundLight,
      appBar: AppBar(
        title: Text(l10n.fcboardAccountInfo),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        children: [
          _buildCard(
            child: ListTile(
              leading:
                  Icon(Icons.email_outlined, color: theme.colorScheme.primary),
              title: Text(l10n.fcboardEmail),
              subtitle:
                  Text(email.isEmpty ? l10n.fcboardEmailUnavailable : email),
            ),
          ),
          const SizedBox(height: 12),
          _buildCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  secondary: Icon(Icons.event_available_outlined,
                      color: theme.colorScheme.primary),
                  title: Text(l10n.fcboardPlanExpiryReminder),
                  value: userInfo?.remindExpire ?? true,
                  onChanged: _updatingExpire
                      ? null
                      : (value) => _toggleReminder(
                            remindExpire: true,
                            value: value,
                          ),
                ),
                Divider(
                  height: 1,
                  indent: 56,
                  endIndent: 16,
                  color: isDark ? null : XbUiTokens.dividerLight,
                ),
                SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  secondary: Icon(Icons.data_usage_outlined,
                      color: theme.colorScheme.primary),
                  title: Text(l10n.fcboardTrafficReminder),
                  value: userInfo?.remindTraffic ?? true,
                  onChanged: _updatingTraffic
                      ? null
                      : (value) => _toggleReminder(
                            remindExpire: false,
                            value: value,
                          ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildCard(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.alternate_email_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    Localizations.localeOf(context).languageCode == 'zh'
                        ? '修改邮箱'
                        : 'Change email',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showChangeEmailSheet(context, ref, email),
                ),
                Divider(
                  height: 1,
                  indent: 56,
                  endIndent: 16,
                  color: isDark ? null : XbUiTokens.dividerLight,
                ),
                ListTile(
                  leading: Icon(
                    Icons.lock_outline,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(l10n.fcboardChangePassword),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showChangePasswordSheet(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const LogoutDialog(),
                ),
                icon: const Icon(Icons.logout_outlined),
                label: Text(l10n.fcboardLogout),
                style: FilledButton.styleFrom(
                  backgroundColor: isDark
                      ? theme.colorScheme.surfaceContainerHighest
                      : const Color(0xFFE8EDF3),
                  foregroundColor: isDark
                      ? theme.colorScheme.onSurface
                      : const Color(0xFF344054),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          _DangerZone(
            onDelete: () => _showAccountDeletionFlow(email),
          ),
        ],
      ),
    );
  }
}

class _DangerZone extends StatelessWidget {
  const _DangerZone({required this.onDelete});

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chinese = Localizations.localeOf(context).languageCode == 'zh';
    final error = theme.colorScheme.error;
    return Center(
      child: TVFocusable(
          onPressed: onDelete,
          child: TextButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_forever_outlined, size: 18),
            label: Text(chinese ? '注销账号' : 'Delete account'),
            style: TextButton.styleFrom(
              foregroundColor: error,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          )),
    );
  }
}
