import 'package:fl_clash/common/app_dialog.dart';
import 'package:fl_clash/widgets/tv_focusable.dart';
import 'dart:async';

import 'package:fl_clash/fcboard/adapter/state/order_state.dart';
import 'package:fl_clash/fcboard/domain/domain.dart';
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/features/payment/pages/order_detail_page.dart';
import 'package:fl_clash/fcboard/features/payment/providers/fcboard_payment_provider.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:fl_clash/fcboard/features/subscription/providers/fcboard_subscription_provider.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/l10n/l10n.dart';

bool _isCreatingResetTrafficOrder = false;

Future<void> showResetTrafficOrderDialog({
  required BuildContext context,
  required WidgetRef ref,
  int? planId,
  DomainPlan? plan,
}) async {
  final l10n = AppLocalizations.of(context);
  final resolvedPlanId = _normalizePlanId(plan?.id) ??
      _normalizePlanId(planId) ??
      _normalizePlanId(ref.read(subscriptionInfoProvider)?.planId) ??
      _normalizePlanId(ref.read(userInfoProvider)?.planId) ??
      _normalizePlanId(ref.read(fcboardUserProvider).subscriptionInfo?.planId);

  if (resolvedPlanId == null) {
    FCboardNotification.showError(l10n.fcboardPlanNotFound);
    return;
  }

  if (!context.mounted || _isCreatingResetTrafficOrder) return;
  _isCreatingResetTrafficOrder = true;
  try {
    final orderPage = await _ResetTrafficConfirmDialog.show(
      context,
      onConfirm: () async {
        // 用户确认后才允许 createOrder 清理待支付订单并创建新订单。
        final tradeNoFuture = _createResetTrafficOrder(
          ref: ref,
          planId: resolvedPlanId,
        );
        final planFuture = _resolveResetTrafficPlan(
          ref: ref,
          planId: resolvedPlanId,
          plan: plan,
        );
        final orderPage = await _buildResetTrafficOrderPage(
          ref: ref,
          tradeNoFuture: tradeNoFuture,
          planFuture: planFuture,
        );
        if (orderPage == null) {
          final errorMessage = ref.read(paymentUIStateProvider).errorMessage;
          throw _ResetTrafficOrderException(
            errorMessage ?? l10n.fcboardOrderCreationFailed,
          );
        }
        return orderPage;
      },
    );
    if (orderPage == null) return;

    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => orderPage,
      ),
    );
  } finally {
    _isCreatingResetTrafficOrder = false;
  }
}

Future<String?> _createResetTrafficOrder({
  required WidgetRef ref,
  required int planId,
}) {
  return ref.read(fcboardPaymentProvider.notifier).createOrder(
        planId: planId,
        period: 'reset_price',
      );
}

Future<DomainPlan?> _resolveResetTrafficPlan({
  required WidgetRef ref,
  required int planId,
  required DomainPlan? plan,
}) async {
  if (plan != null) return plan;
  var plans = ref.read(fcboardSubscriptionProvider);
  if (plans.isEmpty) {
    await ref.read(fcboardSubscriptionProvider.notifier).ensurePlansLoaded();
    plans = ref.read(fcboardSubscriptionProvider);
  }
  final matched = plans.where((item) => item.id == planId).firstOrNull;
  if (matched != null) return matched;

  // 兜底：可见套餐列表可能过滤掉当前套餐，按 planId 直拉详情拿 resetPrice。
  return await ref
      .read(fcboardSubscriptionProvider.notifier)
      .loadPlanById(planId);
}

Future<OrderDetailPage?> _buildResetTrafficOrderPage({
  required WidgetRef ref,
  required Future<String?> tradeNoFuture,
  required Future<DomainPlan?> planFuture,
}) async {
  final tradeNo = await tradeNoFuture;
  if (tradeNo == null || tradeNo.isEmpty) return null;
  unawaited(ref.read(getOrderProvider(tradeNo).future).catchError((_) => null));
  final plan = await planFuture;
  return OrderDetailPage(
    tradeNo: tradeNo,
    plan: plan,
    period: 'reset_price',
    originalPrice: plan?.resetPrice,
    finalPrice: plan?.resetPrice,
    optimistic: true,
  );
}

int? _normalizePlanId(int? planId) =>
    planId != null && planId > 0 ? planId : null;

class _ResetTrafficConfirmDialog extends StatefulWidget {
  const _ResetTrafficConfirmDialog({required this.onConfirm});

  final Future<OrderDetailPage> Function() onConfirm;

  static Future<OrderDetailPage?> show(
    BuildContext context, {
    required Future<OrderDetailPage> Function() onConfirm,
  }) {
    return showDialog<OrderDetailPage>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ResetTrafficConfirmDialog(onConfirm: onConfirm),
    );
  }

  @override
  State<_ResetTrafficConfirmDialog> createState() =>
      _ResetTrafficConfirmDialogState();
}

class _ResetTrafficConfirmDialogState
    extends State<_ResetTrafficConfirmDialog> {
  bool _isCreating = false;
  String? _errorMessage;

  Future<void> _confirm() async {
    if (_isCreating) return;
    setState(() {
      _isCreating = true;
      _errorMessage = null;
    });

    try {
      final orderPage = await widget.onConfirm();
      if (!mounted) return;
      Navigator.of(context).pop(orderPage);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isCreating = false;
        _errorMessage = error is _ResetTrafficOrderException
            ? error.message
            : AppLocalizations.of(context).fcboardOrderCreationFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_isCreating,
      child: AppDialogSurface(
        shape: XbUiDialog.shape(),
        backgroundColor: XbUiDialog.background(context),
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: XbUiStatusColor.pendingByTheme(theme).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.restart_alt,
            color: XbUiStatusColor.pendingByTheme(theme),
            size: 32,
          ),
        ),
        title: Text(
          l10n.fcboardConfirmResetTraffic,
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.fcboardResetTrafficConfirmContent,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: _isCreating ? null : () => Navigator.of(context).pop(),
            style: XbUiButton.outlinedNeutral(context).copyWith(
              foregroundColor: WidgetStatePropertyAll(
                theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
            ),
            child: Text(l10n.cancel),
          ).withTvFocus(autofocus: true),
          FilledButton(
            onPressed: _isCreating ? null : _confirm,
            style: XbUiButton.filledPrimary(
              context,
              busy: _isCreating,
            ),
            child: Text(
              _isCreating
                  ? l10n.fcboardCreatingOrder
                  : l10n.fcboardResetTraffic,
            ),
          ).withTvFocus(),
        ],
      ),
    );
  }
}

class _ResetTrafficOrderException implements Exception {
  const _ResetTrafficOrderException(this.message);

  final String message;
}
