import 'package:fl_clash/common/app_dialog.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/features/connectivity/providers/service_connectivity_provider.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/widgets/widgets.dart';

class LogoutDialog extends ConsumerStatefulWidget {
  const LogoutDialog({super.key});

  @override
  ConsumerState<LogoutDialog> createState() => _LogoutDialogState();
}

class _LogoutDialogState extends ConsumerState<LogoutDialog> {
  bool _isLoggingOut = false;
  late final bool _isProtectedAtOpen;

  @override
  void initState() {
    super.initState();
    // Keep this confirmation stable if connectivity changes while it is open
    // (including when logging out disconnects the proxy). A new dialog takes
    // a fresh snapshot; the auth provider still enforces its live safety check.
    _isProtectedAtOpen = !ref.read(serviceConnectivityProvider).isOnline;
  }

  @override
  Widget build(BuildContext context) {
    final isProtected = _isProtectedAtOpen;
    return AppDialogSurface(
      shape: XbUiDialog.shape(),
      backgroundColor: XbUiDialog.background(context),
      title: Text(
        isProtected
            ? appLocalizations.fcboardLogoutProtectedTitle
            : appLocalizations.fcboardLogoutConfirmTitle,
      ),
      content: Text(
        isProtected
            ? appLocalizations.fcboardLogoutProtectedContent
            : appLocalizations.fcboardLogoutConfirmContent,
      ),
      actions: [
        TVFocusable(
          autofocus: system.isTV,
          onPressed: _isLoggingOut ? null : () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(14),
          child: OutlinedButton(
            onPressed: _isLoggingOut ? null : () => Navigator.of(context).pop(),
            style: XbUiButton.outlinedNeutral(context).copyWith(
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            ),
            child: Text(appLocalizations.cancel),
          ),
        ),
        TVFocusable(
          borderRadius: BorderRadius.circular(14),
          onPressed: _isLoggingOut
              ? null
              : () async {
                  if (isProtected) {
                    final confirmed = await _confirmForcedLogout(context);
                    if (!confirmed || !context.mounted) return;
                  }
                  setState(() => _isLoggingOut = true);
                  final succeeded = await _performLogout(force: isProtected);
                  if (!context.mounted) return;
                  if (succeeded) {
                    Navigator.of(context).pop();
                    FCboardNotification.showSuccess(
                        appLocalizations.loggedOutSuccess);
                  } else {
                    setState(() => _isLoggingOut = false);
                  }
                },
          child: FilledButton(
            onPressed: _isLoggingOut
                ? null
                : () async {
                    if (isProtected) {
                      final confirmed = await _confirmForcedLogout(context);
                      if (!confirmed || !context.mounted) return;
                    }
                    setState(() => _isLoggingOut = true);
                    final succeeded = await _performLogout(force: isProtected);
                    if (!context.mounted) return;
                    if (succeeded) {
                      Navigator.of(context).pop();
                      FCboardNotification.showSuccess(
                          appLocalizations.loggedOutSuccess);
                    } else {
                      setState(() => _isLoggingOut = false);
                    }
                  },
            style:
                XbUiButton.filledDanger(context, busy: _isLoggingOut).copyWith(
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isLoggingOut) ...[
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  isProtected
                      ? appLocalizations.fcboardLogoutForceAction
                      : appLocalizations.exit,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<bool> _confirmForcedLogout(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AppDialogSurface(
            shape: XbUiDialog.shape(),
            backgroundColor: XbUiDialog.background(context),
            title: Text(
              appLocalizations.fcboardLogoutForceConfirmTitle,
            ),
            content: Text(appLocalizations.fcboardLogoutForceConfirmContent),
            actions: [
              TVFocusable(
                autofocus: system.isTV,
                onPressed: () => Navigator.of(context).pop(false),
                borderRadius: BorderRadius.circular(14),
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: XbUiButton.outlinedNeutral(context).copyWith(
                    overlayColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                  ),
                  child: Text(appLocalizations.cancel),
                ),
              ),
              TVFocusable(
                onPressed: () => Navigator.of(context).pop(true),
                borderRadius: BorderRadius.circular(14),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: XbUiButton.filledDanger(context).copyWith(
                    overlayColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                  ),
                  child: Text(appLocalizations.fcboardLogoutForceAction),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<bool> _performLogout({
    required bool force,
  }) async {
    try {
      await ref
          .read(fcboardUserProvider.notifier)
          .logout(allowWhenServiceUnavailable: force);
      return true;
    } catch (e) {
      if (!ref.read(fcboardUserProvider).isAuthenticated) {
        return true;
      }
      if (mounted) {
        FCboardNotification.showError(
            appLocalizations.logoutFailed(e.toString()));
      }
      return false;
    }
  }
}
