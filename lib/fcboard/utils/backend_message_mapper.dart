import 'package:fl_clash/l10n/l10n.dart';
import 'package:intl/intl.dart';
import 'package:fl_clash/fcboard/core/exceptions/fcboard_exception.dart'
    as app_exceptions;
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart' as sdk;

enum BackendMessageContext {
  login,
  register,
  emailVerify,
  giftCard,
  withdraw,
  transfer,
  password,
  coupon,
  order,
  ticket,
  newPeriod,
  generic,
}

class BackendMessageMapper {
  const BackendMessageMapper._();

  static String mapError(
    Object? error, {
    BackendMessageContext context = BackendMessageContext.generic,
    String? fallback,
  }) {
    if (error is sdk.ApiException) {
      final l10n = AppLocalizations.current;
      switch (error.businessCode) {
        case 'NEW_PERIOD_NOT_ALLOWED':
          return l10n.fcboardNewPeriodNotAllowed;
        case 'NEW_PERIOD_INSUFFICIENT_DURATION':
          return l10n.fcboardNewPeriodInsufficientDuration;
        case 'NEW_PERIOD_PREVIEW_CHANGED':
          return Intl.getCurrentLocale().startsWith('zh')
              ? '套餐状态已变化，请刷新后重新确认。'
              : 'Your subscription changed. Refresh and confirm again.';
        case 'NEW_PERIOD_USAGE_TOO_LOW':
          return Intl.getCurrentLocale().startsWith('zh')
              ? '已使用至少 90% 的套餐流量后，才能开启下一周期。'
              : 'Use at least 90% of your plan data before starting the next period.';
        case 'WITHDRAWAL_BELOW_MINIMUM':
          final limit = error.parameters['limit']?.toString();
          return limit == null || limit.isEmpty
              ? l10n.backendErrorMinimumWithdrawalCommissionGeneric
              : l10n.backendErrorMinimumWithdrawalCommission(limit);
      }
    }
    return map(
      rawMessage(error),
      context: context,
      fallback: fallback,
    );
  }

  static String map(
    String? rawMessage, {
    BackendMessageContext context = BackendMessageContext.generic,
    String? fallback,
  }) {
    final raw = normalizeRaw(rawMessage);
    if (raw.isEmpty) {
      return fallback ?? _defaultFallback(context);
    }

    final mapped = _mapExact(raw) ??
        _mapPattern(raw, context) ??
        _mapChinesePattern(raw, context);
    if (mapped != null && mapped.isNotEmpty) {
      return mapped;
    }

    // 开启新周期属于强业务语境：未知的英文后端消息不直接暴露给中文用户，
    // 但保留后端已经返回的中文详情。
    if (context == BackendMessageContext.newPeriod &&
        !RegExp(r'[\u3400-\u9FFF]').hasMatch(raw)) {
      return fallback ?? _defaultFallback(context);
    }

    return raw;
  }

  static String rawMessage(Object? error) {
    if (error == null) return '';
    if (error is sdk.FCboardException) return error.message;
    if (error is app_exceptions.FCboardException) return error.message;
    return error.toString();
  }

  static String normalizeRaw(String? rawMessage) {
    var message = rawMessage?.trim() ?? '';
    if (message.isEmpty) return '';

    message = message.replaceFirst(RegExp(r'^Exception:\s*'), '');
    message = message.replaceFirst(RegExp(r'^Error:\s*'), '');
    message = message.replaceFirst(RegExp(r'^ApiException:\s*'), '');
    message = message.replaceFirst(RegExp(r'^NetworkException:\s*'), '');
    message = message.replaceFirst(RegExp(r'^AuthException:\s*'), '');
    message = message.replaceFirst(RegExp(r'^FCboardException:\s*'), '');
    message =
        message.replaceFirst(RegExp(r'^FCboardException\([^)]*\):\s*'), '');
    message = message.replaceFirst(RegExp(r'^FCboard\s+[^:：]+[:：]\s*'), '');
    message = message.replaceFirst(RegExp(r'（错误码:\s*\d+）$'), '');
    // 去除 SocketException / HttpException 里的 IP、端口、OS Error 详情
    message = message.replaceAll(RegExp(r',\s*address\s*=\s*\S+'), '');
    message = message.replaceAll(RegExp(r',\s*port\s*=\s*\d+'), '');
    message = message.replaceAll(RegExp(r'\s*\(OS Error:\s*[^)]+\)'), '');
    message = message.replaceAll(RegExp(r',\s*uri\s*=\s*\S+'), '');
    return message.trim();
  }

  static bool matchesGiftCardAlreadyUsed(String? rawMessage) {
    final raw = normalizeRaw(rawMessage);
    final lower = raw.toLowerCase();
    return raw.contains('已被') ||
        raw.contains('已使用') ||
        _containsAny(lower, const [
          'already used',
          'has already been used',
          'has been used',
          'used by this user',
        ]) ||
        RegExp(r'\bused\b').hasMatch(lower);
  }

  static bool matchesGiftCardNotFound(String? rawMessage) {
    final raw = normalizeRaw(rawMessage);
    final lower = raw.toLowerCase();
    return raw.contains('不存在') ||
        raw.contains('无效') ||
        _containsAny(lower, const [
          'does not exist',
          'not exist',
          'not found',
          'invalid',
        ]);
  }

  static bool matchesPendingOrderConflict(Object? error) {
    final raw = normalizeRaw(rawMessage(error));
    final lower = raw.toLowerCase();
    return raw.contains('待支付') ||
        raw.contains('待付款') ||
        raw.contains('未支付') ||
        raw.contains('未付款') ||
        raw.contains('未完成订单') ||
        raw.contains('存在订单') ||
        _containsAny(lower, const [
          'pending order',
          'unpaid order',
          'unpaid invoice',
          'outstanding order',
          'incomplete order',
          'order pending',
          'wait payment',
          'waiting for payment',
        ]);
  }

  static String? _mapExact(String raw) {
    final l10n = AppLocalizations.current;
    final normalized = raw.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

    final exact = <String, String Function(AppLocalizations)>{
      'incorrect email or password': (l10n) =>
          l10n.backendErrorIncorrectEmailOrPassword,
      'your account has been suspended': (l10n) =>
          l10n.backendErrorAccountSuspended,
      'email can not be empty': (l10n) => l10n.backendErrorEmailEmpty,
      'email format is incorrect': (l10n) =>
          l10n.backendErrorEmailFormatInvalid,
      'password can not be empty': (l10n) => l10n.backendErrorPasswordEmpty,
      'password must be greater than 8 digits': (l10n) =>
          l10n.backendErrorPasswordTooShort,
      'please enter the correct verification code': (l10n) =>
          l10n.backendErrorVerificationCodeInvalid,
      'verification code is incorrect': (l10n) =>
          l10n.backendErrorVerificationCodeInvalid,
      'invalid verification code': (l10n) =>
          l10n.backendErrorVerificationCodeInvalid,
      'invite code is invalid': (l10n) => l10n.backendErrorInviteCodeInvalid,
      'invite code does not exist': (l10n) =>
          l10n.backendErrorInviteCodeNotFound,
      'email already exists': (l10n) => l10n.backendErrorEmailExists,
      'giftcard cannot be empty': (l10n) => l10n.backendErrorGiftCardEmpty,
      'the user does not exist': (l10n) => l10n.backendErrorUserNotFound,
      'the gift card does not exist': (l10n) =>
          l10n.backendErrorGiftCardNotFound,
      'the gift card is not yet valid': (l10n) =>
          l10n.backendErrorGiftCardNotYetValid,
      'the gift card has expired': (l10n) => l10n.backendErrorGiftCardExpired,
      'the gift card usage limit has been reached': (l10n) =>
          l10n.backendErrorGiftCardLimitReached,
      'the gift card has already been used by this user': (l10n) =>
          l10n.backendErrorGiftCardAlreadyUsedByUser,
      'not suitable gift card type': (l10n) =>
          l10n.backendErrorGiftCardTypeNotSuitable,
      'unknown gift card type': (l10n) => l10n.backendErrorGiftCardTypeUnknown,
      'save failed': (l10n) => l10n.backendErrorSaveFailed,
      'the withdrawal method cannot be empty': (l10n) =>
          l10n.backendErrorWithdrawalMethodEmpty,
      'the withdrawal account cannot be empty': (l10n) =>
          l10n.backendErrorWithdrawalAccountEmpty,
      'user.ticket.withdraw.not_support_withdraw': (l10n) =>
          l10n.backendErrorWithdrawNotSupported,
      'unsupported withdrawal method': (l10n) =>
          l10n.backendErrorWithdrawalMethodUnsupported,
      'failed to open ticket': (l10n) => l10n.backendErrorFailedToOpenTicket,
      'insufficient commission balance': (l10n) =>
          l10n.backendErrorInsufficientCommissionBalance,
      'transfer failed': (l10n) => l10n.backendErrorTransferFailed,
      'the transfer amount cannot be empty': (l10n) =>
          l10n.backendErrorTransferAmountEmpty,
      'the transfer amount parameter is wrong': (l10n) =>
          l10n.backendErrorTransferAmountInvalid,
      'coupon cannot be empty': (l10n) => l10n.backendErrorCouponEmpty,
      'coupon is invalid': (l10n) => l10n.backendErrorCouponInvalid,
      'coupon does not exist': (l10n) => l10n.backendErrorCouponNotFound,
      'coupon has expired': (l10n) => l10n.backendErrorCouponExpired,
      'coupon limit exceeded': (l10n) => l10n.backendErrorCouponLimitExceeded,
      'order does not exist': (l10n) => l10n.backendErrorOrderNotFound,
      'order is not found': (l10n) => l10n.backendErrorOrderNotFound,
      'plan does not exist': (l10n) => l10n.backendErrorPlanNotFound,
      'ticket does not exist': (l10n) => l10n.backendErrorTicketNotFound,
      'ticket is closed': (l10n) => l10n.backendErrorTicketClosed,
      'old password is wrong': (l10n) => l10n.backendErrorOldPasswordWrong,
      'new password can not be empty': (l10n) =>
          l10n.backendErrorNewPasswordEmpty,
      'reset failed': (l10n) => l10n.backendErrorResetFailed,
      'the maximum number of invitations has been reached': (l10n) =>
          l10n.backendErrorInviteLimitReached,
      'creation limit reached': (l10n) => l10n.backendErrorInviteLimitReached,
      'maximum invites reached': (l10n) => l10n.backendErrorInviteLimitReached,
      'you do not have enough time to renew your subscription': (l10n) =>
          l10n.fcboardNewPeriodInsufficientDuration,
      'renewal is not allowed': (l10n) => l10n.fcboardNewPeriodNotAllowed,
    };

    return exact[normalized]?.call(l10n);
  }

  static String? _mapPattern(String raw, BackendMessageContext context) {
    final l10n = AppLocalizations.current;
    final lower = raw.toLowerCase();

    // Laravel 的通用验证提示不代表邮箱错误。具体字段消息应由网络层
    // 从 errors 中提取；若后端未提供详情，则使用当前操作的通用失败提示。
    if (lower == 'the given data was invalid' ||
        lower == 'the given data was invalid.') {
      return _defaultFallback(context);
    }

    if (lower.contains('password') &&
        (_containsAny(lower, const [
          'greater than 8',
          'at least 8',
          'minimum 8',
          'too short',
        ]))) {
      return l10n.backendErrorPasswordTooShort;
    }

    // 网络相关异常统一映射为「无网络连接，请检查网络设置」
    if (lower.contains('socketexception') ||
        lower.contains('httpexception') ||
        lower.contains('network') && lower.contains('unreachable') ||
        lower.contains('no internet') ||
        lower.contains('no route to host') ||
        lower.contains('connection failed') ||
        lower.contains('connection refused') ||
        lower.contains('connection timed out') ||
        lower.contains('timed out') ||
        lower.contains('network is unreachable')) {
      return l10n.fcboardNoInternetConnection;
    }

    if (lower.contains('too many password errors')) {
      final minuteMatch = RegExp(r'after\s+(\d+)\s+minutes?').firstMatch(lower);
      final minute = minuteMatch?.group(1);
      return minute == null
          ? l10n.backendErrorTooManyPasswordErrorsGeneric
          : l10n.backendErrorTooManyPasswordErrors(minute);
    }

    if (lower.contains('mail has been sent') ||
        lower.contains('please wait') && lower.contains('try again')) {
      return l10n.backendErrorTooManyRequests;
    }

    if (context == BackendMessageContext.register ||
        context == BackendMessageContext.emailVerify) {
      if (lower.contains('email') &&
          lower.contains('already') &&
          (lower.contains('exist') || lower.contains('used'))) {
        return l10n.backendErrorEmailExists;
      }
      if (lower.contains('invite') &&
          lower.contains('code') &&
          (lower.contains('invalid') || lower.contains('incorrect'))) {
        return l10n.backendErrorInviteCodeInvalid;
      }
    }

    if (context == BackendMessageContext.giftCard ||
        lower.contains('gift card') ||
        lower.contains('giftcard')) {
      if (matchesGiftCardAlreadyUsed(raw)) {
        return l10n.backendErrorGiftCardAlreadyUsedByUser;
      }
      if (matchesGiftCardNotFound(raw)) {
        return l10n.backendErrorGiftCardNotFound;
      }
      if (lower.contains('expired')) {
        return l10n.backendErrorGiftCardExpired;
      }
      if (lower.contains('not yet valid')) {
        return l10n.backendErrorGiftCardNotYetValid;
      }
    }

    if (context == BackendMessageContext.withdraw ||
        lower.contains('withdraw')) {
      if (lower.contains('minimum withdrawal commission')) {
        final limit = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(raw)?.group(1);
        return limit == null
            ? l10n.backendErrorMinimumWithdrawalCommissionGeneric
            : l10n.backendErrorMinimumWithdrawalCommission(limit);
      }
      if (lower.contains('not_support_withdraw') ||
          lower.contains('not support withdraw')) {
        return l10n.backendErrorWithdrawNotSupported;
      }
    }

    if (context == BackendMessageContext.login) {
      if (_containsAny(lower, const [
        'incorrect email or password',
        'email or password',
        'invalid credentials',
        'unauthorized',
      ])) {
        return l10n.backendErrorIncorrectEmailOrPassword;
      }
      if (_containsAny(lower, const [
        'disabled',
        'banned',
        'suspended',
        'frozen',
      ])) {
        return l10n.backendErrorAccountSuspended;
      }
    }

    if (lower.contains('does not exist') || lower.contains('not found')) {
      switch (context) {
        case BackendMessageContext.coupon:
          return l10n.backendErrorCouponNotFound;
        case BackendMessageContext.order:
          return l10n.backendErrorOrderNotFound;
        case BackendMessageContext.ticket:
          return l10n.backendErrorTicketNotFound;
        case BackendMessageContext.giftCard:
          return l10n.backendErrorGiftCardNotFound;
        case BackendMessageContext.register:
        case BackendMessageContext.emailVerify:
        case BackendMessageContext.login:
        case BackendMessageContext.withdraw:
        case BackendMessageContext.transfer:
        case BackendMessageContext.password:
        case BackendMessageContext.newPeriod:
        case BackendMessageContext.generic:
          break;
      }
    }

    return null;
  }

  static String? _mapChinesePattern(
    String raw,
    BackendMessageContext context,
  ) {
    final l10n = AppLocalizations.current;
    if (raw.contains('密码') &&
        RegExp(r'(大于|至少|不少于|不能少于|不能小于)\s*8').hasMatch(raw)) {
      return l10n.backendErrorPasswordTooShort;
    }
    if (context == BackendMessageContext.giftCard) {
      if (raw.contains('已使用') || raw.contains('已被')) {
        return l10n.backendErrorGiftCardAlreadyUsedByUser;
      }
      if (raw.contains('不存在') || raw.contains('无效')) {
        return l10n.backendErrorGiftCardNotFound;
      }
    }
    if (context == BackendMessageContext.withdraw) {
      if (raw.contains('可提现金额不足') || raw.contains('佣金余额不足')) {
        return l10n.backendErrorInsufficientCommissionBalance;
      }
      if (raw.contains('不支持提现')) {
        return l10n.backendErrorWithdrawNotSupported;
      }
    }
    if (context == BackendMessageContext.register) {
      if (raw.contains('邮箱已存在') || raw.contains('邮箱已注册')) {
        return l10n.backendErrorEmailExists;
      }
      if (raw.contains('邀请码') && raw.contains('无效')) {
        return l10n.backendErrorInviteCodeInvalid;
      }
    }
    if (raw.contains('创建数量上限') || raw.contains('已达到创建上限')) {
      return l10n.backendErrorInviteLimitReached;
    }
    return null;
  }

  static bool _containsAny(String haystack, List<String> needles) {
    return needles.any(haystack.contains);
  }

  static String _defaultFallback(BackendMessageContext context) {
    final l10n = AppLocalizations.current;
    switch (context) {
      case BackendMessageContext.login:
        return l10n.backendFallbackLoginFailed;
      case BackendMessageContext.register:
        return l10n.backendFallbackRegisterFailed;
      case BackendMessageContext.emailVerify:
        return l10n.backendFallbackEmailVerifyFailed;
      case BackendMessageContext.giftCard:
        return l10n.fcboardRedeemFailed;
      case BackendMessageContext.withdraw:
        return l10n.withdrawSubmissionFailed;
      case BackendMessageContext.transfer:
        return l10n.backendFallbackTransferFailed;
      case BackendMessageContext.password:
        return l10n.backendFallbackPasswordFailed;
      case BackendMessageContext.coupon:
        return l10n.backendFallbackCouponFailed;
      case BackendMessageContext.order:
        return l10n.backendFallbackOrderFailed;
      case BackendMessageContext.ticket:
        return l10n.backendFallbackTicketFailed;
      case BackendMessageContext.newPeriod:
        return l10n.fcboardNewPeriodFailed;
      case BackendMessageContext.generic:
        return l10n.backendFallbackOperationFailed;
    }
  }
}
