import 'package:fl_clash/common/app_dialog.dart';
import 'package:fl_clash/fcboard/features/auth/auth.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart' show ConfigModel;
import 'package:fl_clash/common/common.dart';
import 'package:flutter/material.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/fcboard/features/shared/shared.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/legal_footer.dart';
import 'package:fl_clash/fcboard/services/services.dart';
import 'package:fl_clash/fcboard/utils/backend_message_mapper.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_clash/fcboard/features/auth/widgets/auth_tv_layout.dart';
import 'package:fl_clash/widgets/widgets.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});
  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _inviteCodeController = TextEditingController();
  final _emailCodeController = TextEditingController();
  bool _isRegistering = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isSendingEmailCode = false;
  bool _hasAcceptedLegalTerms = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _inviteCodeController.dispose();
    _emailCodeController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_hasAcceptedLegalTerms) {
      final chinese = Localizations.localeOf(context).languageCode == 'zh';
      FCboardNotification.showError(
        chinese
            ? '请先阅读并同意隐私政策和服务条款'
            : 'Please read and agree to the Privacy Policy and Terms of Service.',
      );
      return;
    }

    // 获取配置
    final configAsync = ref.read(configProvider);
    final config = configAsync.value;
    final isInviteForce = config?.isInviteForce ?? false;
    final isEmailVerify = config?.isEmailVerify ?? false;

    // 检查邮请码是否必填
    if (isInviteForce && _inviteCodeController.text.trim().isEmpty) {
      _showInviteCodeDialog();
      return;
    }

    // 检查邮箱验证码是否必填
    if (isEmailVerify && _emailCodeController.text.trim().isEmpty) {
      FCboardNotification.showError(
          appLocalizations.pleaseEnterEmailVerificationCode);
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isRegistering = true;
      });
      try {
        final success = await ref.read(fcboardUserProvider.notifier).register(
              _emailController.text,
              _passwordController.text,
              _inviteCodeController.text.trim().isNotEmpty
                  ? _inviteCodeController.text
                  : null,
              isEmailVerify && _emailCodeController.text.trim().isNotEmpty
                  ? _emailCodeController.text
                  : null,
            );

        if (!success) {
          final message = ref.read(fcboardUserProvider).errorMessage ??
              appLocalizations.fcboardRegisterFailed;
          FCboardNotification.showError(message);
          return;
        }

        if (mounted) {
          final storageService = ref.read(storageServiceProvider);
          await storageService.saveCredentials(
            _emailController.text,
            '',
            false,
          );
          if (mounted) {
            FCboardNotification.showSuccess(
                appLocalizations.fcboardRegisterSuccess);
          }
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) {
              context.pop();
            }
          });
        }
      } catch (e) {
        if (mounted) {
          final errorMessage = BackendMessageMapper.mapError(
            e,
            context: BackendMessageContext.register,
          );

          FCboardNotification.showError(errorMessage);
        }
      } finally {
        if (mounted) {
          setState(() {
            _isRegistering = false;
          });
        }
      }
    }
  }

  Future<void> _sendEmailCode() async {
    if (_emailController.text.isEmpty) {
      FCboardNotification.showError(appLocalizations.pleaseEnterEmailAddress);
      return;
    }

    if (!_emailController.text.contains('@')) {
      FCboardNotification.showError(
          appLocalizations.pleaseEnterValidEmailAddress);
      return;
    }

    setState(() {
      _isSendingEmailCode = true;
    });

    try {
      final success = await ref
          .read(fcboardUserProvider.notifier)
          .sendVerificationCode(_emailController.text);
      if (!success) {
        final message = ref.read(fcboardUserProvider).errorMessage ??
            appLocalizations.sendCodeFailed;
        throw Exception(message);
      }

      if (mounted) {
        FCboardNotification.showSuccess(
            appLocalizations.verificationCodeSentCheckEmail);
      }
    } catch (e) {
      if (mounted) {
        FCboardNotification.showError(
          appLocalizations.sendVerificationCodeFailed(
            BackendMessageMapper.mapError(
              e,
              context: BackendMessageContext.emailVerify,
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSendingEmailCode = false;
        });
      }
    }
  }

  void _showInviteCodeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AppDialogSurface(
          title: Text(appLocalizations.inviteCodeRequired),
          content: Text(appLocalizations.inviteCodeRequiredMessage),
          actions: [
            FilledButton(
              onPressed: () {
                context.pop();
              },
              child: Text(appLocalizations.iUnderstand),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final configAsync = ref.watch(configProvider);

    // 处理异步加载状态
    final page = configAsync.when(
      loading: () => Scaffold(
        backgroundColor: colorScheme.brightness == Brightness.dark
            ? colorScheme.surface
            : const Color(0xFFFAFBFD),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => _buildPage(context, colorScheme, null),
      data: (config) => _buildPage(context, colorScheme, config),
    );
    return AuthTvLayout.apply(context, page);
  }

  Widget _buildPage(
      BuildContext context, ColorScheme colorScheme, ConfigModel? config) {
    final isTv = system.isTV;
    final fieldGap = isTv ? AuthTvLayout.compactGap : 20.0;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: colorScheme.brightness == Brightness.dark
          ? colorScheme.surface
          : const Color(0xFFFAFBFD),
      body: XBContainer(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(isTv ? 10 : 16),
              child: Row(
                children: [
                  TVFocusable(
                    borderRadius: BorderRadius.circular(
                      isTv ? AuthTvLayout.controlRadius : 14,
                    ),
                    onPressed: () => context.pop(),
                    child: IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back),
                      style: IconButton.styleFrom(
                        backgroundColor: colorScheme.surfaceContainerLow,
                        shape: isTv
                            ? RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  isTv ? AuthTvLayout.controlRadius : 14,
                                ),
                              )
                            : null,
                      ).copyWith(
                        overlayColor: const WidgetStatePropertyAll(
                          Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: isTv ? 12 : 16),
                  Flexible(
                      child: Text(
                    appLocalizations.createAccount,
                    style: (isTv
                            ? Theme.of(context).textTheme.titleLarge
                            : Theme.of(context).textTheme.headlineMedium)
                        ?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: XbFontWeight.bold,
                    ),
                  )),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(
                  horizontal: isTv ? AuthTvLayout.horizontalPadding : 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isTv ? AuthTvLayout.contentMaxWidth : 400,
                    ),
                    child: AutofillGroup(child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            appLocalizations.fillInfoToRegister,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                          ),
                          SizedBox(height: isTv ? 14 : 24),
                          XBInputField(
                            controller: _emailController,
                            autofillHint: AutofillHints.email,
                            textInputAction: TextInputAction.next,
                            labelText: appLocalizations.emailAddress,
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return appLocalizations.pleaseEnterEmailAddress;
                              }
                              if (!value.contains('@')) {
                                return appLocalizations
                                    .pleaseEnterValidEmailAddress;
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: fieldGap),
                          XBInputField(
                            controller: _passwordController,
                            autofillHint: AutofillHints.newPassword,
                            textInputAction: TextInputAction.next,
                            labelText: appLocalizations.password,
                            hintText: appLocalizations
                                .pleaseEnterAtLeast8CharsPassword,
                            prefixIcon: Icons.lock_outlined,
                            keyboardType: TextInputType.visiblePassword,
                            obscureText: !_isPasswordVisible,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return appLocalizations.pleaseEnterPassword;
                              }
                              if (value.length < 8) {
                                return appLocalizations.passwordMin8Chars;
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: fieldGap),
                          XBInputField(
                            controller: _confirmPasswordController,
                            autofillHint: AutofillHints.newPassword,
                            textInputAction: TextInputAction.next,
                            labelText: appLocalizations.confirmNewPassword,
                            prefixIcon: Icons.lock_outlined,
                            keyboardType: TextInputType.visiblePassword,
                            obscureText: !_isConfirmPasswordVisible,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isConfirmPasswordVisible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isConfirmPasswordVisible =
                                      !_isConfirmPasswordVisible;
                                });
                              },
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return appLocalizations.pleaseConfirmPassword;
                              }
                              if (value != _passwordController.text) {
                                return appLocalizations.passwordsDoNotMatch;
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: fieldGap),
                          // 根据配置决定是否显示邮箱验证码字段
                          if (config?.isEmailVerify == true)
                            LayoutBuilder(builder: (context, constraints) {
                              final separateButton = constraints.maxWidth <
                                  260 *
                                      MediaQuery.textScalerOf(context)
                                          .scale(16) /
                                      16;
                              final button = _isSendingEmailCode
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : TextButton(
                                      onPressed: _sendEmailCode,
                                      child: Text(appLocalizations
                                          .sendVerificationCode),
                                    );
                              return Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    XBInputField(
                                      controller: _emailCodeController,
                                      autofillHint: AutofillHints.oneTimeCode,
                                      textInputAction: TextInputAction.next,
                                      labelText: appLocalizations
                                          .emailVerificationCode,
                                      prefixIcon: Icons.verified_user_outlined,
                                      suffixIcon:
                                          separateButton ? null : button,
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return appLocalizations
                                              .pleaseEnterEmailVerificationCode;
                                        }
                                        if (!RegExp(r'^[0-9]{6}$')
                                            .hasMatch(value)) {
                                          return appLocalizations
                                              .verificationCode6Digits;
                                        }
                                        return null;
                                      },
                                    ),
                                    if (separateButton) button,
                                    SizedBox(height: fieldGap),
                                  ]);
                            }),
                          // 邀请码：始终显示，根据配置改变标签（必填 vs 可选）
                          XBInputField(
                            controller: _inviteCodeController,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) { if (!_isRegistering && _hasAcceptedLegalTerms) _register(); },
                            labelText: (config?.isInviteForce ?? false)
                                ? '${appLocalizations.fcboardInviteCode} *'
                                : appLocalizations.inviteCodeOptional,
                            hintText: appLocalizations.pleaseEnterInviteCode,
                            prefixIcon: Icons.card_giftcard_outlined,
                            enabled: true,
                          ),
                          SizedBox(height: isTv ? 10 : 16),
                          FastCatLegalAgreement(
                            value: _hasAcceptedLegalTerms,
                            onChanged: (value) {
                              setState(() => _hasAcceptedLegalTerms = value);
                            },
                          ),
                          SizedBox(height: isTv ? 10 : 16),
                          TVFocusable(
                            borderRadius: BorderRadius.circular(
                              isTv ? AuthTvLayout.controlRadius : 14,
                            ),
                            onPressed: _isRegistering || !_hasAcceptedLegalTerms
                                ? null
                                : _register,
                            child: SizedBox(
                              width: double.infinity,
                              height: isTv ? AuthTvLayout.buttonHeight : 48,
                              child: _isRegistering
                                  ? FilledButton(
                                      onPressed: null,
                                      style: XbUiButton.filledPrimary(
                                        context,
                                        busy: true,
                                      ),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colorScheme.onPrimary,
                                        ),
                                      ),
                                    )
                                  : FilledButton(
                                      onPressed: _hasAcceptedLegalTerms
                                          ? _register
                                          : null,
                                      style: FilledButton.styleFrom(
                                        backgroundColor: colorScheme.primary,
                                        foregroundColor: colorScheme.onPrimary,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            isTv
                                                ? AuthTvLayout.controlRadius
                                                : 14,
                                          ),
                                        ),
                                      ).copyWith(
                                        overlayColor:
                                            const WidgetStatePropertyAll(
                                          Colors.transparent,
                                        ),
                                      ),
                                      child: Text(
                                        appLocalizations.registerAccount,
                                        style: TextStyle(
                                          fontSize: isTv ? 15 : 16,
                                          fontWeight: XbFontWeight.semibold,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          SizedBox(height: isTv ? 12 : 24),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                appLocalizations.alreadyHaveAccount,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              TVFocusable(
                                borderRadius: BorderRadius.circular(10),
                                onPressed: () => context.pop(),
                                child: TextButton(
                                  style: const ButtonStyle(
                                    overlayColor: WidgetStatePropertyAll(
                                      Colors.transparent,
                                    ),
                                  ),
                                  onPressed: () => context.pop(),
                                  child: Text(
                                    appLocalizations.loginNow,
                                    style: TextStyle(
                                      color: colorScheme.primary,
                                      fontWeight: XbFontWeight.semibold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: isTv ? 12 : 24),
                        ],
                      ),
                    )),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
