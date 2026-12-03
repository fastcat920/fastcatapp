import 'package:fl_clash/common/app_dialog.dart';
import 'package:flutter/material.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/fcboard/features/invite/providers/invite_provider.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/tv_deferred_input.dart';
import 'package:fl_clash/fcboard/utils/backend_message_mapper.dart';
import 'package:fl_clash/fcboard/features/invite/utils/withdraw_amount.dart';

class WithdrawDialog extends ConsumerStatefulWidget {
  const WithdrawDialog({super.key});

  @override
  ConsumerState<WithdrawDialog> createState() => _WithdrawDialogState();
}

class _WithdrawDialogState extends ConsumerState<WithdrawDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  bool _isWithdrawing = false;
  bool _isSuccess = false;

  String? _selectedMethod;

  @override
  void dispose() {
    _amountController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inviteState = ref.watch(inviteProvider);
    final double availableAmount =
        inviteState.availableCommission; // 已经是元，不需要再除以100
    final withdrawMethods = inviteState.withdrawMethods;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppDialogSurface(
      size: AppDialogSize.form,
      scrollable: true,
      shape: XbUiDialog.shape(),
      backgroundColor: XbUiDialog.background(context),
      title: Text(
        appLocalizations.withdrawCommission,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _isSuccess
                  ? const Icon(
                      Icons.check_circle,
                      size: 48,
                      color: Colors.green,
                      key: ValueKey('success'),
                    )
                  : _isWithdrawing
                      ? const SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            key: ValueKey('loading'),
                          ),
                        )
                      : Icon(
                          Icons.account_balance_wallet,
                          size: 48,
                          color: theme.colorScheme.primary,
                          key: ValueKey('wallet'),
                        ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _isSuccess
                  ? Text(
                      appLocalizations.withdrawRequestSubmitted,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: XbFontWeight.bold,
                        color: Colors.green,
                      ),
                      key: const ValueKey('success-text'),
                    )
                  : _isWithdrawing
                      ? Text(
                          appLocalizations.fcboardSubmitting,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: XbFontWeight.bold,
                          ),
                          key: const ValueKey('loading-text'),
                        )
                      : Text(
                          appLocalizations.withdrawableAmount(
                              inviteState.formattedAvailableCommission),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: XbFontWeight.bold,
                          ),
                          key: const ValueKey('balance-text'),
                        ),
            ),
            const SizedBox(height: 16),
            if (!_isWithdrawing && !_isSuccess) ...[
              TVDeferredInput(
                borderRadius: BorderRadius.circular(14),
                builder:
                    (context, focusNode, readOnly, showCursor, beginEditing) =>
                        TextFormField(
                  key: const ValueKey('withdraw-amount'),
                  controller: _amountController,
                  focusNode: focusNode,
                  readOnly: readOnly,
                  showCursor: showCursor,
                  onTap: beginEditing,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (value) {
                    final cents = parseWithdrawAmountInCents(value ?? '');
                    if (cents == null) {
                      return appLocalizations.fcboardInvalidWithdrawAmount;
                    }
                    if (cents > (availableAmount * 100).round()) {
                      return appLocalizations.fcboardWithdrawAmountExceeded(
                          inviteState.formattedAvailableCommission);
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: appLocalizations.fcboardWithdrawAmount,
                    hintText:
                        Localizations.localeOf(context).languageCode == 'zh'
                            ? appLocalizations.fcboardEnterWithdrawAmount
                            : null,
                    prefixIcon: const Icon(Icons.payments_outlined),
                    prefixText: '${inviteState.currencySymbol} ',
                    errorMaxLines: 3,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                          color: isDark
                              ? theme.colorScheme.outline
                              : XbUiTokens.cardBorderLight),
                    ),
                    filled: true,
                    fillColor: isDark ? null : XbUiTokens.inputFillLight,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                // Keep value for CI's Flutter 3.27 SDK.
                // ignore: deprecated_member_use
                value: _selectedMethod,
                decoration: InputDecoration(
                  labelText: appLocalizations.withdrawMethod,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark
                          ? theme.colorScheme.outline
                          : XbUiTokens.cardBorderLight,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: isDark
                          ? theme.colorScheme.outline
                          : XbUiTokens.cardBorderLight,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  filled: true,
                  fillColor: isDark ? null : XbUiTokens.inputFillLight,
                  prefixIcon: const Icon(Icons.payment),
                ),
                items: withdrawMethods.map((String method) {
                  return DropdownMenuItem<String>(
                    value: method,
                    child: Text(switch (method) {
                      '支付宝' || 'Alipay' => appLocalizations.withdrawAlipay,
                      '微信' || '微信支付' => appLocalizations.withdrawWechat,
                      'Paypal' => 'PayPal',
                      _ => method,
                    }),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedMethod = newValue;
                  });
                },
                hint: Text(appLocalizations.pleaseSelectWithdrawMethod),
              ),
              const SizedBox(height: 12),
              TVDeferredInput(
                borderRadius: BorderRadius.circular(14),
                builder:
                    (context, focusNode, readOnly, showCursor, beginEditing) =>
                        TextField(
                  focusNode: focusNode,
                  readOnly: readOnly,
                  showCursor: showCursor,
                  onTap: beginEditing,
                  controller: _accountController,
                  key: const ValueKey('withdraw-account'),
                  decoration: InputDecoration(
                    labelText: appLocalizations.withdrawAccount,
                    hintText: appLocalizations.pleaseEnterWithdrawAccount,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: isDark
                            ? theme.colorScheme.outline
                            : XbUiTokens.cardBorderLight,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: isDark
                            ? theme.colorScheme.outline
                            : XbUiTokens.cardBorderLight,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    filled: true,
                    fillColor: isDark ? null : XbUiTokens.inputFillLight,
                    prefixIcon: const Icon(Icons.account_box),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                appLocalizations.withdrawSubmissionNote,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (!_isSuccess) ...[
          OutlinedButton(
            onPressed: _isWithdrawing ? null : () => Navigator.of(context).pop(),
            style: XbUiButton.outlinedNeutral(context),
            child: Text(appLocalizations.cancel),
          ),
          FilledButton(
            onPressed: _isWithdrawing ? null : _performWithdraw,
            style: XbUiButton.filledPrimary(context, busy: _isWithdrawing),
            child: Text(_isWithdrawing ? appLocalizations.fcboardProcessing : appLocalizations.withdraw),
          ),
        ],
      ],
    );
  }

  Future<void> _performWithdraw() async {
    if (_isWithdrawing || _isSuccess) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amountInCents = parseWithdrawAmountInCents(_amountController.text)!;
    if (_selectedMethod == null || _selectedMethod!.isEmpty) {
      if (mounted) {
        FCboardNotification.showError(
            appLocalizations.pleaseSelectWithdrawMethod);
      }
      return;
    }

    final account = _accountController.text.trim();
    if (account.isEmpty) {
      if (mounted) {
        FCboardNotification.showError(
            appLocalizations.pleaseEnterWithdrawAccount);
      }
      return;
    }

    setState(() {
      _isWithdrawing = true;
    });

    try {
      final result = await ref.read(inviteProvider.notifier).withdrawCommission(
            amountInCents: amountInCents,
            withdrawMethod: _selectedMethod!,
            withdrawAccount: account,
          );

      if (mounted) {
        setState(() {
          _isWithdrawing = false;
          _isSuccess = result;
        });

        if (result) {
          // 成功后显示动画，然后自动关闭
          await Future.delayed(const Duration(milliseconds: 1500));
          if (mounted && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
            // 关闭后显示提示
            Future.microtask(() {
              if (mounted) {
                FCboardNotification.showSuccess(
                    appLocalizations.withdrawRequestSubmittedWaitReview);
              }
            });
          }
        } else {
          final errorMessage = ref.read(inviteProvider).errorMessage;
          FCboardNotification.showError(
            errorMessage?.isNotEmpty == true
                ? errorMessage!
                : appLocalizations.withdrawSubmissionFailed,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isWithdrawing = false;
          _isSuccess = false;
        });
        FCboardNotification.showError(
          appLocalizations.withdrawSubmissionFailedWithError(
            BackendMessageMapper.mapError(
              e,
              context: BackendMessageContext.withdraw,
            ),
          ),
        );
      }
    }
  }
}
