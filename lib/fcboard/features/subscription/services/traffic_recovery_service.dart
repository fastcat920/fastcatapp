import 'package:fl_clash/fcboard/features/auth/providers/session_epoch_provider.dart';
import 'package:fl_clash/common/app_dialog.dart';
import 'package:fl_clash/widgets/tv_focusable.dart';
import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/fcboard/domain/domain.dart';
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:fl_clash/fcboard/features/subscription/services/reset_traffic_order_flow.dart';
import 'package:fl_clash/fcboard/utils/backend_message_mapper.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

DomainSubscription? _effectiveSubscription(WidgetRef ref,
        [DomainSubscription? subscription]) =>
    subscription ??
    ref.read(subscriptionInfoProvider) ??
    ref.read(fcboardUserProvider).subscriptionInfo;

bool isNewPeriodEnabled(WidgetRef ref,
        {DomainSubscription? subscriptionInfo}) =>
    _effectiveSubscription(ref, subscriptionInfo)?.showNewPeriodAction == true;

bool canOfferTrafficRecovery(WidgetRef ref,
    {DomainSubscription? subscriptionInfo}) {
  final subscription = _effectiveSubscription(ref, subscriptionInfo);
  return subscription?.allowNewPeriod != true ||
      subscription?.showNewPeriodAction == true;
}

String _periodPreviewText(Map<String, dynamic> preview) {
  final chinese = Intl.getCurrentLocale().startsWith('zh');
  final minutes = ((preview['deduct_seconds'] as int) + 59) ~/ 60;
  final days = minutes ~/ 1440;
  final hours = (minutes % 1440) ~/ 60;
  final remainder = minutes % 60;
  final expiry = DateFormat.yMMMd().add_jm().format(
        DateTime.fromMillisecondsSinceEpoch(
            (preview['new_expires_at'] as int) * 1000),
      );
  return chinese
      ? '预计扣除 $days 天 $hours 小时 $remainder 分钟。开启后预计到期时间为 $expiry。'
      : 'Estimated deduction: ${days}d ${hours}h ${remainder}m. Estimated new expiry: $expiry.';
}

Future<void> showTrafficRecoveryDialog({
  required BuildContext context,
  required WidgetRef ref,
  int? planId,
  DomainPlan? plan,
  DomainSubscription? subscriptionInfo,
}) async {
  if (isNewPeriodEnabled(ref, subscriptionInfo: subscriptionInfo)) {
    await showNewPeriodDialog(
        context: context, ref: ref, subscriptionInfo: subscriptionInfo);
    return;
  }
  // Eligibility can change after the TV dialog was displayed. Never fall back
  // to a paid reset order on TV when the new-period permission disappears.
  if (system.isTV ||
      _effectiveSubscription(ref, subscriptionInfo)?.allowNewPeriod == true) {
    FCboardNotification.showError(
      AppLocalizations.of(context).fcboardNewPeriodNotAllowed,
    );
    return;
  }
  await showResetTrafficOrderDialog(
    context: context,
    ref: ref,
    planId: planId,
    plan: plan,
  );
}

String? _periodDenial(Object? quote, AppLocalizations l10n) {
  if (quote is! Map || quote['eligible'] != false) return null;
  final message = quote['message'];
  if (message is String && message.trim().isNotEmpty) return message.trim();
  return switch (quote['reason']) {
    'NEW_PERIOD_INSUFFICIENT_DURATION' => l10n.fcboardNewPeriodInsufficientDuration,
    'NEW_PERIOD_NOT_ALLOWED' => l10n.fcboardNewPeriodNotAllowed,
    'NEW_PERIOD_USAGE_TOO_LOW' => Intl.getCurrentLocale().startsWith('zh')
        ? '已使用至少 90% 的套餐流量后，才能开启下一周期。'
        : 'Use at least 90% of your plan data before starting the next period.',
    _ => null,
  };
}

bool _isStartingNewPeriod = false;

Future<void> showNewPeriodDialog({
  required BuildContext context,
  required WidgetRef ref,
  DomainSubscription? subscriptionInfo,
}) async {
  if (_isStartingNewPeriod || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  _isStartingNewPeriod = true;
  try {
    final epoch = ref.read(sessionEpochProvider);
    late final DomainSubscription subscription;
    try {
      subscription = await ref.read(fcboardUserProvider.notifier)
          .fetchNewPeriodSubscription();
    } catch (_) {
      if (!context.mounted || ref.read(sessionEpochProvider) != epoch) return;
      final previous = _effectiveSubscription(ref)?.metadata['newPeriod'];
      final reason = _periodDenial(previous, l10n);
      final chinese = Localizations.localeOf(context).languageCode == 'zh';
      FCboardNotification.showError(reason == null
          ? (chinese ? '暂时无法核对套餐资格，请重试。' : 'Could not check your plan. Please try again.')
          : (chinese ? '未能刷新。上次检查：$reason' : 'Could not refresh. Last check: $reason'));
      return;
    }
    if (!context.mounted || ref.read(sessionEpochProvider) != epoch) return;
    final preview = subscription.newPeriodPreview;
    if (preview == null || !subscription.allowNewPeriod) {
      FCboardNotification.showError(
          _periodDenial(subscription.metadata['newPeriod'], l10n) ??
              l10n.fcboardNewPeriodNotAllowed);
      return;
    }
    final baseline = _NewPeriodSnapshot.capture(subscription);
    final succeeded = await _NewPeriodConfirmDialog.show(
      context,
      previewText: _periodPreviewText(preview),
      onSubmit: () => _startNewPeriod(ref, l10n, baseline, preview),
      onCheckResult: () => _checkNewPeriodResult(ref, baseline),
    );
    if (succeeded == true && context.mounted) {
      FCboardNotification.showSuccess(l10n.fcboardNewPeriodSuccess);
    }
  } finally {
    _isStartingNewPeriod = false;
  }
}

Future<_NewPeriodAttemptResult> _startNewPeriod(
  WidgetRef ref,
  AppLocalizations l10n,
  _NewPeriodSnapshot before,
  Map<String, dynamic> preview,
) async {
  try {
    await FCboardSDK.instance.httpService.postRequest('/user/newPeriod', {
      'operation_id': const Uuid().v4(),
      'preview_reset_at': preview['reset_at'],
      'preview_expires_at': preview['current_expires_at'],
    }).timeout(const Duration(seconds: 15));
    await ref
        .read(fcboardUserProvider.notifier)
        .refreshSubscriptionInfo(importProfile: true);
    return const _NewPeriodAttemptResult.success();
  } catch (error) {
    if (!_isUncertainNewPeriodError(error)) {
      final previewChanged = error is ApiException &&
          error.businessCode == 'NEW_PERIOD_PREVIEW_CHANGED';
      if (previewChanged) {
        try {
          await ref
              .read(fcboardUserProvider.notifier)
              .refreshSubscriptionInfo(importProfile: false);
        } catch (_) {
          // Keep the validation message if refreshing is temporarily unavailable.
        }
      }
      return _NewPeriodAttemptResult.failure(
        BackendMessageMapper.mapError(
          error,
          context: BackendMessageContext.newPeriod,
          fallback: l10n.fcboardNewPeriodFailed,
        ),
        requiresNewConfirmation: previewChanged,
      );
    }

    // 超时或断线时后端可能已经执行成功，先核对订阅，禁止直接重复提交。
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final advanced = await _refreshAndDetectNewPeriod(ref, before);
    return advanced
        ? const _NewPeriodAttemptResult.success()
        : const _NewPeriodAttemptResult.uncertain();
  }
}

Future<_NewPeriodAttemptResult> _checkNewPeriodResult(
  WidgetRef ref,
  _NewPeriodSnapshot before,
) async {
  final advanced = await _refreshAndDetectNewPeriod(ref, before);
  return advanced
      ? const _NewPeriodAttemptResult.success()
      : const _NewPeriodAttemptResult.uncertain();
}

Future<bool> _refreshAndDetectNewPeriod(
  WidgetRef ref,
  _NewPeriodSnapshot before,
) async {
  await ref
      .read(fcboardUserProvider.notifier)
      .refreshSubscriptionInfo(importProfile: true);
  final after = _NewPeriodSnapshot.capture(
    ref.read(subscriptionInfoProvider) ??
        ref.read(fcboardUserProvider).subscriptionInfo,
  );
  return after.hasAdvancedFrom(before);
}

bool _isUncertainNewPeriodError(Object error) {
  if (error is TimeoutException || error is NetworkException) return true;
  final message = BackendMessageMapper.rawMessage(error).toLowerCase();
  return message.contains('timeout') ||
      message.contains('timed out') ||
      message.contains('connection reset') ||
      message.contains('connection closed') ||
      message.contains('broken pipe') ||
      message.contains('socket');
}

class _NewPeriodSnapshot {
  const _NewPeriodSnapshot({
    required this.totalUsedBytes,
    required this.expiredAt,
    required this.nextResetAt,
    required this.resetDay,
  });

  factory _NewPeriodSnapshot.capture(DomainSubscription? subscription) {
    return _NewPeriodSnapshot(
      totalUsedBytes: subscription?.totalUsedBytes,
      expiredAt: subscription?.expiredAt,
      nextResetAt: subscription?.nextResetAt,
      resetDay: subscription?.metadata['resetDay']?.toString(),
    );
  }

  final int? totalUsedBytes;
  final DateTime? expiredAt;
  final DateTime? nextResetAt;
  final String? resetDay;

  bool hasAdvancedFrom(_NewPeriodSnapshot before) {
    if (totalUsedBytes != null &&
        before.totalUsedBytes != null &&
        totalUsedBytes! < before.totalUsedBytes!) {
      return true;
    }
    return expiredAt != before.expiredAt ||
        nextResetAt != before.nextResetAt ||
        resetDay != before.resetDay;
  }
}

enum _NewPeriodAttemptStatus { success, uncertain, failure }

class _NewPeriodAttemptResult {
  const _NewPeriodAttemptResult._(this.status,
      [this.message, this.requiresNewConfirmation = false]);

  const _NewPeriodAttemptResult.success()
      : this._(_NewPeriodAttemptStatus.success);
  const _NewPeriodAttemptResult.uncertain()
      : this._(_NewPeriodAttemptStatus.uncertain);
  const _NewPeriodAttemptResult.failure(String message,
      {bool requiresNewConfirmation = false})
      : this._(
            _NewPeriodAttemptStatus.failure, message, requiresNewConfirmation);

  final _NewPeriodAttemptStatus status;
  final String? message;
  final bool requiresNewConfirmation;
}

class _NewPeriodConfirmDialog extends StatefulWidget {
  const _NewPeriodConfirmDialog({
    required this.previewText,
    required this.onSubmit,
    required this.onCheckResult,
  });

  final String previewText;
  final Future<_NewPeriodAttemptResult> Function() onSubmit;
  final Future<_NewPeriodAttemptResult> Function() onCheckResult;

  static Future<bool?> show(
    BuildContext context, {
    required String previewText,
    required Future<_NewPeriodAttemptResult> Function() onSubmit,
    required Future<_NewPeriodAttemptResult> Function() onCheckResult,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _NewPeriodConfirmDialog(
        previewText: previewText,
        onSubmit: onSubmit,
        onCheckResult: onCheckResult,
      ),
    );
  }

  @override
  State<_NewPeriodConfirmDialog> createState() =>
      _NewPeriodConfirmDialogState();
}

enum _NewPeriodDialogState { confirmation, submitting, uncertain, failure }

class _NewPeriodConfirmDialogState extends State<_NewPeriodConfirmDialog> {
  _NewPeriodDialogState _state = _NewPeriodDialogState.confirmation;
  String? _errorMessage;
  bool _checkingResult = false;
  bool _requiresNewConfirmation = false;

  bool get _isBusy => _state == _NewPeriodDialogState.submitting;

  Future<void> _run({required bool checkOnly}) async {
    if (_isBusy) return;
    setState(() {
      _state = _NewPeriodDialogState.submitting;
      _errorMessage = null;
      _checkingResult = checkOnly;
    });

    final result =
        await (checkOnly ? widget.onCheckResult() : widget.onSubmit());
    if (!mounted) return;
    switch (result.status) {
      case _NewPeriodAttemptStatus.success:
        Navigator.of(context).pop(true);
      case _NewPeriodAttemptStatus.uncertain:
        setState(() => _state = _NewPeriodDialogState.uncertain);
      case _NewPeriodAttemptStatus.failure:
        setState(() {
          _state = _NewPeriodDialogState.failure;
          _errorMessage = result.message;
          _requiresNewConfirmation = result.requiresNewConfirmation;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final actionColor = XbUiStatusColor.pendingByTheme(theme);
    final isUncertain = _state == _NewPeriodDialogState.uncertain;
    final isFailure = _state == _NewPeriodDialogState.failure;
    return PopScope(
      canPop: !_isBusy,
      child: AppDialogSurface(
        shape: XbUiDialog.shape(),
        backgroundColor: XbUiDialog.background(context),
        icon: _isBusy
            ? Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: actionColor,
                  ),
                ),
              )
            : Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (isFailure ? theme.colorScheme.error : actionColor)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isFailure
                      ? Icons.error_outline
                      : isUncertain
                          ? Icons.help_outline
                          : Icons.restart_alt,
                  color: isFailure ? theme.colorScheme.error : actionColor,
                  size: 32,
                ),
              ),
        title: Text(
          _isBusy
              ? (_checkingResult
                  ? l10n.fcboardNewPeriodCheckingResult
                  : l10n.fcboardNewPeriodStarting)
              : isUncertain
                  ? l10n.fcboardNewPeriodResultUncertainTitle
                  : isFailure
                      ? l10n.fcboardNewPeriodFailed
                      : l10n.fcboardConfirmNewPeriod,
          textAlign: TextAlign.center,
        ),
        content: Text(
          isUncertain
              ? l10n.fcboardNewPeriodResultUncertainContent
              : isFailure
                  ? (_errorMessage ?? l10n.fcboardNewPeriodFailed)
                  : '${widget.previewText}\n\n${l10n.fcboardNewPeriodConfirmContent}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isFailure
                ? theme.colorScheme.error
                : theme.colorScheme.onSurface.withValues(alpha: 0.8),
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          OutlinedButton(
            onPressed: _isBusy ? null : () => Navigator.of(context).pop(false),
            style: XbUiButton.outlinedNeutral(context).copyWith(
              foregroundColor: WidgetStatePropertyAll(
                theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
            ),
            child: Text(l10n.cancel),
          ).withTvFocus(autofocus: true),
          if (!_requiresNewConfirmation)
            FilledButton(
              onPressed: _isBusy ? null : () => _run(checkOnly: isUncertain),
              style: XbUiButton.filledPrimary(
                context,
                busy: _isBusy,
              ),
              child: Text(
                _isBusy
                    ? (_checkingResult
                        ? l10n.fcboardChecking
                        : l10n.fcboardProcessing)
                    : isUncertain
                        ? l10n.fcboardCheckStatus
                        : isFailure
                            ? l10n.fcboardRetry
                            : l10n.fcboardStartNewPeriod,
              ),
            ).withTvFocus(),
        ],
      ),
    );
  }
}
