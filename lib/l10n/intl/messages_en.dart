// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(limit) => "The minimum withdrawal commission is ${limit}";

  static String m1(minute) =>
      "Too many password errors, please try again after ${minute} minutes";

  static String m2(rate) => "Current commission rate: ${rate}%";

  static String m3(label) =>
      "Are you sure you want to delete the selected ${label}?";

  static String m4(label) =>
      "Are you sure you want to delete the current ${label}?";

  static String m5(label) => "${label} cannot be empty";

  static String m6(label) => "Current ${label} already exists";

  static String m7(amount) => "¥${amount}";

  static String m8(index) => "Business API ${index}";

  static String m9(count, limit) => "${count} active · Limit ${limit}";

  static String m10(count) => "${count} devices";

  static String m11(date) => "Expired on ${date}";

  static String m12(date) => "Valid until ${date}";

  static String m13(date, days) => "Expires on ${date}, ${days} days remaining";

  static String m14(index) => "Gateway API ${index}";

  static String m15(count) => "${count} candidates";

  static String m16(amount) => "Account balance ¥${amount}";

  static String m17(name, days) => "${name} (${days} days)";

  static String m18(days) => "Plan (${days} days)";

  static String m19(amount) => "${amount} GB plan traffic";

  static String m20(days) => "${days} day subscription duration";

  static String m21(message) => "Subscription import: ${message}";

  static String m22(count) => "${count} nodes";

  static String m23(time) => "Expires in ${time}";

  static String m24(time) =>
      "Login QR code. Expires in ${time}. Press Select to refresh it.";

  static String m25(error) => "Redeem failed: ${error}";

  static String m26(days) => "Used traffic will reset in ${days} days";

  static String m27(time) => "Running time: ${time}";

  static String m28(healthy, total) => "${healthy}/${total} available";

  static String m29(index) => "Backup ${index}";

  static String m30(seconds) => "Retry check in ${seconds}s";

  static String m31(latency) => "${latency}ms";

  static String m32(current, required) => "Recovery ${current}/${required}";

  static String m33(amount) => "Withdrawal amount cannot exceed ${amount}";

  static String m34(error) => "Sign out failed: ${error}";

  static String m35(amount) => "Available to transfer: ${amount}";

  static String m36(label) => "No ${label} at the moment";

  static String m37(label) => "${label} must be a number";

  static String m38(statusCode) => "Failed to get messages: ${statusCode}";

  static String m39(error) => "Failed to select images: ${error}";

  static String m40(method) => "Unsupported HTTP method: ${method}";

  static String m41(error) => "Upload failed: ${error}";

  static String m42(amount) => "Order amount: ${amount}";

  static String m43(orderNo) => "Order: ${orderNo}";

  static String m44(page) => "Page ${page}";

  static String m45(label) => "${label} must be between 1024 and 49151";

  static String m46(e) => "Registration failed: ${e}";

  static String m47(count) => "${count} items have been selected";

  static String m48(e) => "Failed to send verification code: ${e}";

  static String m49(date) =>
      "Plan expired on ${date}, please renew to continue using";

  static String m50(days) =>
      "Plan will expire in ${days} days, please renew in time";

  static String m51(days) => "Subscription will expire in ${days} days";

  static String m52(count) => "Total ${count} records";

  static String m53(amount) => "Transfer amount cannot exceed ${amount}";

  static String m54(error) => "Transfer failed: ${error}";

  static String m55(amount) =>
      "Transfer success! Transferred ${amount} to wallet";

  static String m56(version) => "Current version: ${version}";

  static String m57(version) => "Force update: ${version}";

  static String m58(version) => "New version found: ${version}";

  static String m59(statusCode) =>
      "Server returned error status code ${statusCode}";

  static String m60(label) => "${label} must be a url";

  static String m61(email) =>
      "Verification code has been sent to ${email}, please check and enter the verification code and new password";

  static String m62(error) => "Submission failed: ${error}";

  static String m63(amount) => "Withdrawable amount: ${amount}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "accessControl": MessageLookupByLibrary.simpleMessage("AccessControl"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Only allow selected app to enter VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "Configure application access proxy",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "The selected application will be excluded from VPN",
    ),
    "account": MessageLookupByLibrary.simpleMessage("Account"),
    "action": MessageLookupByLibrary.simpleMessage("Action"),
    "action_mode": MessageLookupByLibrary.simpleMessage("Switch mode"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "action_start": MessageLookupByLibrary.simpleMessage("Start/Stop"),
    "action_tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "action_view": MessageLookupByLibrary.simpleMessage("Show/Hide"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addRule": MessageLookupByLibrary.simpleMessage("Add rule"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage(
      "Attach on the original rules",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressHelp": MessageLookupByLibrary.simpleMessage(
      "WebDAV server address",
    ),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid WebDAV address",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage(
      "Admin auto launch",
    ),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Boot up by using admin mode",
    ),
    "ago": MessageLookupByLibrary.simpleMessage(" Ago"),
    "agree": MessageLookupByLibrary.simpleMessage("Agree"),
    "allApps": MessageLookupByLibrary.simpleMessage("All apps"),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Allow applications to bypass VPN",
    ),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Some apps can bypass VPN when turned on",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("AllowLan"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Allow access proxy through the LAN",
    ),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Already have an account?",
    ),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "App access control",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage(
      "Processing app related settings",
    ),
    "application": MessageLookupByLibrary.simpleMessage("Application"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "Modify application related settings",
    ),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Auto check updates",
    ),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Auto check for updates when the app starts",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Auto close connections",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Auto close connections after change node",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Start on Boot"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Follow the system self startup",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("AutoRun"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Auto run when the application is opened",
    ),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Auto set system DNS",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Auto update"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Auto update interval (minutes)",
    ),
    "availableCommission": MessageLookupByLibrary.simpleMessage(
      "Commission balance",
    ),
    "backToLogin": MessageLookupByLibrary.simpleMessage("Back to Login"),
    "backendErrorAccountSuspended": MessageLookupByLibrary.simpleMessage(
      "This account has been suspended",
    ),
    "backendErrorCouponEmpty": MessageLookupByLibrary.simpleMessage(
      "Coupon cannot be empty",
    ),
    "backendErrorCouponExpired": MessageLookupByLibrary.simpleMessage(
      "Coupon has expired",
    ),
    "backendErrorCouponInvalid": MessageLookupByLibrary.simpleMessage(
      "Coupon is invalid",
    ),
    "backendErrorCouponLimitExceeded": MessageLookupByLibrary.simpleMessage(
      "Coupon usage limit has been reached",
    ),
    "backendErrorCouponNotFound": MessageLookupByLibrary.simpleMessage(
      "Coupon does not exist",
    ),
    "backendErrorEmailEmpty": MessageLookupByLibrary.simpleMessage(
      "Email cannot be empty",
    ),
    "backendErrorEmailExists": MessageLookupByLibrary.simpleMessage(
      "This email is already registered",
    ),
    "backendErrorEmailFormatInvalid": MessageLookupByLibrary.simpleMessage(
      "Email format is incorrect",
    ),
    "backendErrorFailedToOpenTicket": MessageLookupByLibrary.simpleMessage(
      "Failed to create withdrawal ticket",
    ),
    "backendErrorGiftCardAlreadyUsedByUser":
        MessageLookupByLibrary.simpleMessage(
          "This gift card has already been used by this user",
        ),
    "backendErrorGiftCardEmpty": MessageLookupByLibrary.simpleMessage(
      "Gift card cannot be empty",
    ),
    "backendErrorGiftCardExpired": MessageLookupByLibrary.simpleMessage(
      "This gift card has expired",
    ),
    "backendErrorGiftCardLimitReached": MessageLookupByLibrary.simpleMessage(
      "This gift card has reached its usage limit",
    ),
    "backendErrorGiftCardNotFound": MessageLookupByLibrary.simpleMessage(
      "This gift card does not exist",
    ),
    "backendErrorGiftCardNotYetValid": MessageLookupByLibrary.simpleMessage(
      "This gift card is not yet valid",
    ),
    "backendErrorGiftCardTypeNotSuitable": MessageLookupByLibrary.simpleMessage(
      "This gift card type is not applicable",
    ),
    "backendErrorGiftCardTypeUnknown": MessageLookupByLibrary.simpleMessage(
      "Unknown gift card type",
    ),
    "backendErrorIncorrectEmailOrPassword":
        MessageLookupByLibrary.simpleMessage("Incorrect email or password"),
    "backendErrorInsufficientCommissionBalance":
        MessageLookupByLibrary.simpleMessage("Insufficient commission balance"),
    "backendErrorInviteCodeInvalid": MessageLookupByLibrary.simpleMessage(
      "Invite code is invalid",
    ),
    "backendErrorInviteCodeNotFound": MessageLookupByLibrary.simpleMessage(
      "Invite code does not exist",
    ),
    "backendErrorInviteLimitReached": MessageLookupByLibrary.simpleMessage(
      "Maximum number of invites reached",
    ),
    "backendErrorMinimumWithdrawalCommission": m0,
    "backendErrorMinimumWithdrawalCommissionGeneric":
        MessageLookupByLibrary.simpleMessage(
          "The minimum withdrawal commission has not been reached",
        ),
    "backendErrorNewPasswordEmpty": MessageLookupByLibrary.simpleMessage(
      "New password cannot be empty",
    ),
    "backendErrorOldPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "Old password is incorrect",
    ),
    "backendErrorOrderNotFound": MessageLookupByLibrary.simpleMessage(
      "Order does not exist",
    ),
    "backendErrorPasswordEmpty": MessageLookupByLibrary.simpleMessage(
      "Password cannot be empty",
    ),
    "backendErrorPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "Password must be longer than 8 characters",
    ),
    "backendErrorPlanNotFound": MessageLookupByLibrary.simpleMessage(
      "Plan does not exist",
    ),
    "backendErrorResetFailed": MessageLookupByLibrary.simpleMessage(
      "Reset failed, please try again later",
    ),
    "backendErrorSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Save failed, please try again later",
    ),
    "backendErrorTicketClosed": MessageLookupByLibrary.simpleMessage(
      "Ticket is closed",
    ),
    "backendErrorTicketNotFound": MessageLookupByLibrary.simpleMessage(
      "Ticket does not exist",
    ),
    "backendErrorTooManyPasswordErrors": m1,
    "backendErrorTooManyPasswordErrorsGeneric":
        MessageLookupByLibrary.simpleMessage(
          "Too many password errors, please try again later",
        ),
    "backendErrorTooManyRequests": MessageLookupByLibrary.simpleMessage(
      "Too many requests, please try again later",
    ),
    "backendErrorTransferAmountEmpty": MessageLookupByLibrary.simpleMessage(
      "Transfer amount cannot be empty",
    ),
    "backendErrorTransferAmountInvalid": MessageLookupByLibrary.simpleMessage(
      "Transfer amount parameter is invalid",
    ),
    "backendErrorTransferFailed": MessageLookupByLibrary.simpleMessage(
      "Transfer failed",
    ),
    "backendErrorUserNotFound": MessageLookupByLibrary.simpleMessage(
      "User does not exist",
    ),
    "backendErrorVerificationCodeInvalid": MessageLookupByLibrary.simpleMessage(
      "Verification code is incorrect",
    ),
    "backendErrorWithdrawNotSupported": MessageLookupByLibrary.simpleMessage(
      "Withdrawal is currently not supported",
    ),
    "backendErrorWithdrawalAccountEmpty": MessageLookupByLibrary.simpleMessage(
      "Withdrawal account cannot be empty",
    ),
    "backendErrorWithdrawalMethodEmpty": MessageLookupByLibrary.simpleMessage(
      "Withdrawal method cannot be empty",
    ),
    "backendErrorWithdrawalMethodUnsupported":
        MessageLookupByLibrary.simpleMessage("Unsupported withdrawal method"),
    "backendFallbackCouponFailed": MessageLookupByLibrary.simpleMessage(
      "Coupon check failed",
    ),
    "backendFallbackEmailVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to send verification code",
    ),
    "backendFallbackLoginFailed": MessageLookupByLibrary.simpleMessage(
      "Login failed",
    ),
    "backendFallbackOperationFailed": MessageLookupByLibrary.simpleMessage(
      "Operation failed",
    ),
    "backendFallbackOrderFailed": MessageLookupByLibrary.simpleMessage(
      "Order operation failed",
    ),
    "backendFallbackPasswordFailed": MessageLookupByLibrary.simpleMessage(
      "Password operation failed",
    ),
    "backendFallbackRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "Register failed",
    ),
    "backendFallbackTicketFailed": MessageLookupByLibrary.simpleMessage(
      "Ticket operation failed",
    ),
    "backendFallbackTransferFailed": MessageLookupByLibrary.simpleMessage(
      "Transfer failed",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Backup"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage(
      "Backup and Recovery",
    ),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Sync data via WebDAV or file",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("Backup success"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("Basic configuration"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage(
      "Modify the basic configuration globally",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("Bind"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Blacklist mode"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Bypass domain"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Only takes effect when the system proxy is enabled",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "The cache is corrupt. Do you want to clear it?",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Cancel filter system app",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage(
      "Cancel select all",
    ),
    "cannotGetWebUrl": MessageLookupByLibrary.simpleMessage(
      "Cannot get web URL, please contact support",
    ),
    "cannotOpenBrowser": MessageLookupByLibrary.simpleMessage(
      "Cannot open browser, please visit web manually",
    ),
    "checkError": MessageLookupByLibrary.simpleMessage("Check error"),
    "checkNetwork": MessageLookupByLibrary.simpleMessage(
      "Please check network and retry",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Check for updates"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "The current application is already the latest version",
    ),
    "checking": MessageLookupByLibrary.simpleMessage("Checking..."),
    "clearCacheAndRestart": MessageLookupByLibrary.simpleMessage(
      "Clear cache and restart",
    ),
    "clearData": MessageLookupByLibrary.simpleMessage("Clear Data"),
    "clearLogs": MessageLookupByLibrary.simpleMessage("Clear logs"),
    "clearLogsConfirm": MessageLookupByLibrary.simpleMessage(
      "Clear the current logs and request records? This action cannot be undone.",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("Export clipboard"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("Clipboard import"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "color": MessageLookupByLibrary.simpleMessage("Color"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("Color schemes"),
    "columns": MessageLookupByLibrary.simpleMessage("Columns"),
    "commissionHistory": MessageLookupByLibrary.simpleMessage(
      "Commission History",
    ),
    "commissionRate": MessageLookupByLibrary.simpleMessage("Rate"),
    "commissionSettled": MessageLookupByLibrary.simpleMessage(
      "Commission settled after friend subscription",
    ),
    "compatible": MessageLookupByLibrary.simpleMessage("Compatibility mode"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "Opening it will lose part of its application ability and gain the support of full amount of Clash.",
    ),
    "complete": MessageLookupByLibrary.simpleMessage("Complete"),
    "completeWithdrawal": MessageLookupByLibrary.simpleMessage(
      "Web version provides complete withdrawal features",
    ),
    "configurationError": MessageLookupByLibrary.simpleMessage(
      "Application configuration error, please contact support",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmLogout": MessageLookupByLibrary.simpleMessage("Confirm sign out"),
    "confirmNewPassword": MessageLookupByLibrary.simpleMessage(
      "Confirm password",
    ),
    "confirmTransfer": MessageLookupByLibrary.simpleMessage("Confirm Transfer"),
    "connected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "View current connections data",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivity："),
    "contactMe": MessageLookupByLibrary.simpleMessage("Contact me"),
    "contactSupport": MessageLookupByLibrary.simpleMessage("Support"),
    "content": MessageLookupByLibrary.simpleMessage("Content"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("Content"),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "Copied to clipboard",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copy"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copying environment variables",
    ),
    "copyInviteLink": MessageLookupByLibrary.simpleMessage("Copy Link"),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copy link"),
    "copyLogs": MessageLookupByLibrary.simpleMessage("Copy logs"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copy success"),
    "core": MessageLookupByLibrary.simpleMessage("Core"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("Core info"),
    "country": MessageLookupByLibrary.simpleMessage("Country"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Crash test"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "createAccount": MessageLookupByLibrary.simpleMessage("Create Account"),
    "credentialsSaved": MessageLookupByLibrary.simpleMessage(
      "Credentials saved",
    ),
    "currentCommissionRate": m2,
    "customerServiceLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Customer service page failed to load, please try again later",
    ),
    "customerServiceLoadingSlow": MessageLookupByLibrary.simpleMessage(
      "Customer service page is loading slowly, please wait...",
    ),
    "cut": MessageLookupByLibrary.simpleMessage("Cut"),
    "dark": MessageLookupByLibrary.simpleMessage("Dark"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Dashboard"),
    "days": MessageLookupByLibrary.simpleMessage("Days"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "Default nameserver",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "For resolving DNS server",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("Sort by default"),
    "defaultText": MessageLookupByLibrary.simpleMessage("Default"),
    "delay": MessageLookupByLibrary.simpleMessage("Delay"),
    "delaySort": MessageLookupByLibrary.simpleMessage("Sort by delay"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage(
      "A multi-platform proxy client based on ClashMeta",
    ),
    "desktopTunAuthorize": MessageLookupByLibrary.simpleMessage(
      "Authorize TUN",
    ),
    "desktopTunAuthorizeHint": MessageLookupByLibrary.simpleMessage(
      "Open the TUN switch on the home screen and select “Authorize TUN”.",
    ),
    "desktopTunRouteOther": MessageLookupByLibrary.simpleMessage(
      "The test route uses another interface",
    ),
    "desktopTunRouteSelected": MessageLookupByLibrary.simpleMessage(
      "The test route uses the TUN interface",
    ),
    "desktopTunRouteUnknown": MessageLookupByLibrary.simpleMessage(
      "Could not verify the test route",
    ),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Relying on third-party api is for reference only",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Developer mode"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Developer mode is enabled.",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Important Notice"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "This software is currently in public beta. If you receive update reminders, please update promptly. Older versions may cause service instability or inability to use.",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "Discover the new version",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage(
      "Discovery a new version",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage(
      "Update DNS related settings",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS mode"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage(
      "Do you want to pass",
    ),
    "domain": MessageLookupByLibrary.simpleMessage("Domain"),
    "domainStatusAvailable": MessageLookupByLibrary.simpleMessage(
      "Service Available",
    ),
    "domainStatusChecking": MessageLookupByLibrary.simpleMessage("Checking..."),
    "domainStatusUnavailable": MessageLookupByLibrary.simpleMessage(
      "Service Unavailable",
    ),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "edit": MessageLookupByLibrary.simpleMessage("Edit"),
    "emailAddress": MessageLookupByLibrary.simpleMessage("Email Address"),
    "emailVerificationCode": MessageLookupByLibrary.simpleMessage("Email code"),
    "emptyTip": m5,
    "en": MessageLookupByLibrary.simpleMessage("English"),
    "enableOverride": MessageLookupByLibrary.simpleMessage("Enable override"),
    "enterEmailForReset": MessageLookupByLibrary.simpleMessage(
      "Please enter your email address and we will send a verification code to your email",
    ),
    "enterTransferAmount": MessageLookupByLibrary.simpleMessage(
      "Enter transfer amount",
    ),
    "enterTransferAmountError": MessageLookupByLibrary.simpleMessage(
      "Please enter transfer amount",
    ),
    "entries": MessageLookupByLibrary.simpleMessage(" entries"),
    "exclude": MessageLookupByLibrary.simpleMessage("Hidden from recent tasks"),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "When the app is in the background, the app is hidden from the recent task",
    ),
    "existsTip": m6,
    "exit": MessageLookupByLibrary.simpleMessage("Exit"),
    "expand": MessageLookupByLibrary.simpleMessage("Standard"),
    "expirationTime": MessageLookupByLibrary.simpleMessage("Expiration time"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Export file"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Export logs"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Export Success"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Expressive"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "ExternalController",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Once enabled, the Clash kernel can be controlled on port 9090",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("External link"),
    "externalResources": MessageLookupByLibrary.simpleMessage(
      "External resources",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fakeip filter"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fakeip range"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Generally use offshore DNS",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback filter"),
    "fcboard": MessageLookupByLibrary.simpleMessage("Home"),
    "fcboard24HourCustomerService": MessageLookupByLibrary.simpleMessage(
      "24-hour customer service support",
    ),
    "fcboardAccountBalance": MessageLookupByLibrary.simpleMessage("Balance"),
    "fcboardAccountBanned": MessageLookupByLibrary.simpleMessage(
      "Account banned",
    ),
    "fcboardAccountBannedDetail": MessageLookupByLibrary.simpleMessage(
      "This account has been banned. Please contact support.",
    ),
    "fcboardAccountInfo": MessageLookupByLibrary.simpleMessage("My Account"),
    "fcboardAccountLogin": MessageLookupByLibrary.simpleMessage(
      "Account Login",
    ),
    "fcboardAccountManagement": MessageLookupByLibrary.simpleMessage(
      "Account management",
    ),
    "fcboardActualPaidAmount": MessageLookupByLibrary.simpleMessage(
      "Payable amount",
    ),
    "fcboardAddLinkToConfig": MessageLookupByLibrary.simpleMessage(
      "Add this subscription link to your configuration",
    ),
    "fcboardAddingToConfigList": MessageLookupByLibrary.simpleMessage(
      "Adding to configuration list",
    ),
    "fcboardAfterPurchasingPlan": MessageLookupByLibrary.simpleMessage(
      "After purchasing a plan, you will enjoy:",
    ),
    "fcboardApiUrlNotConfigured": MessageLookupByLibrary.simpleMessage(
      "API URL not configured",
    ),
    "fcboardAutoCheckEvery5Seconds": MessageLookupByLibrary.simpleMessage(
      "System checks every 5 seconds, will redirect automatically after payment",
    ),
    "fcboardAutoDetectPaymentStatus": MessageLookupByLibrary.simpleMessage(
      "Auto-detect payment status",
    ),
    "fcboardAutoOpeningPaymentPage": MessageLookupByLibrary.simpleMessage(
      "Auto-opening payment page, please return to app after payment",
    ),
    "fcboardAutoRenewal": MessageLookupByLibrary.simpleMessage("Auto-renew"),
    "fcboardAutoRenewalDescription": MessageLookupByLibrary.simpleMessage(
      "Your balance will be used to renew the plan before it expires. Keep enough balance available.",
    ),
    "fcboardAutoRenewalDisabled": MessageLookupByLibrary.simpleMessage(
      "Auto renewal disabled",
    ),
    "fcboardAutoRenewalEnabled": MessageLookupByLibrary.simpleMessage(
      "Auto renewal enabled",
    ),
    "fcboardAutoRenewalNoPlan": MessageLookupByLibrary.simpleMessage(
      "Purchase a plan to enable auto renewal.",
    ),
    "fcboardAutoRenewalUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Could not update auto renewal. Try again later.",
    ),
    "fcboardAutoRunDescription": MessageLookupByLibrary.simpleMessage(
      "Connect to the proxy automatically when the app opens",
    ),
    "fcboardAutoTesting": MessageLookupByLibrary.simpleMessage("Auto testing"),
    "fcboardBack": MessageLookupByLibrary.simpleMessage("Back"),
    "fcboardBalancePay": MessageLookupByLibrary.simpleMessage(
      "Pay with balance",
    ),
    "fcboardBalanceWithAmount": m7,
    "fcboardBrowserNotOpenedTip": MessageLookupByLibrary.simpleMessage(
      "If browser doesn\'t open automatically, click \\\"Reopen\\\" or copy link manually",
    ),
    "fcboardBusinessApiLabel": m8,
    "fcboardBuyMoreTrafficOrUpgrade": MessageLookupByLibrary.simpleMessage(
      "Please buy more traffic or upgrade plan",
    ),
    "fcboardBuyNow": MessageLookupByLibrary.simpleMessage("Buy Now"),
    "fcboardBuyPlan": MessageLookupByLibrary.simpleMessage("Buy plan"),
    "fcboardBuyoutPlan": MessageLookupByLibrary.simpleMessage("Buyout plan"),
    "fcboardCameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Camera access is disabled. Allow FastCat to use the camera in system settings, then retry.",
    ),
    "fcboardCameraSettingsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Unable to open settings. Enable camera access in system settings.",
    ),
    "fcboardCameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "Camera unavailable. Check your device and retry.",
    ),
    "fcboardCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "fcboardCancelOrder": MessageLookupByLibrary.simpleMessage("Cancel order"),
    "fcboardCancelPayment": MessageLookupByLibrary.simpleMessage(
      "Cancel payment",
    ),
    "fcboardCanceling": MessageLookupByLibrary.simpleMessage("Canceling..."),
    "fcboardChangePassword": MessageLookupByLibrary.simpleMessage(
      "Change password",
    ),
    "fcboardCheckOrders": MessageLookupByLibrary.simpleMessage("View orders"),
    "fcboardCheckPaymentFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to check payment status",
    ),
    "fcboardCheckPaymentStatus": MessageLookupByLibrary.simpleMessage(
      "Check payment status",
    ),
    "fcboardCheckStatus": MessageLookupByLibrary.simpleMessage("Check status"),
    "fcboardChecking": MessageLookupByLibrary.simpleMessage("Checking"),
    "fcboardCheckingCachedSubscription": MessageLookupByLibrary.simpleMessage(
      "Offline mode: checking cached subscription",
    ),
    "fcboardCheckingSubscription": MessageLookupByLibrary.simpleMessage(
      "Checking subscription",
    ),
    "fcboardCleaningOldConfig": MessageLookupByLibrary.simpleMessage(
      "Cleaning old configuration",
    ),
    "fcboardClearError": MessageLookupByLibrary.simpleMessage("Clear error"),
    "fcboardClickToCopy": MessageLookupByLibrary.simpleMessage("Click to copy"),
    "fcboardClickToSetupNodes": MessageLookupByLibrary.simpleMessage(
      "Click to setup nodes",
    ),
    "fcboardCloseTicket": MessageLookupByLibrary.simpleMessage("Close ticket"),
    "fcboardCloseTicketConfirm": MessageLookupByLibrary.simpleMessage(
      "Close this ticket? You will not be able to reply after it is closed.",
    ),
    "fcboardCommissionConfirmed": MessageLookupByLibrary.simpleMessage(
      "Confirmed",
    ),
    "fcboardCommissionIssuing": MessageLookupByLibrary.simpleMessage("Issuing"),
    "fcboardCommissionOffsetAmount": MessageLookupByLibrary.simpleMessage(
      "Commission deduction",
    ),
    "fcboardCompletePaymentInBrowser": MessageLookupByLibrary.simpleMessage(
      "2. Please complete payment in your browser",
    ),
    "fcboardConfigDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "Configuration file download failed. Please check that your plan is active and valid.",
    ),
    "fcboardConfigFormatError": MessageLookupByLibrary.simpleMessage(
      "Configuration format error, please contact service provider",
    ),
    "fcboardConfigSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Configuration save failed, please check storage space",
    ),
    "fcboardConfigurationError": MessageLookupByLibrary.simpleMessage(
      "Configuration error",
    ),
    "fcboardConfirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "fcboardConfirmAction": MessageLookupByLibrary.simpleMessage("Confirm"),
    "fcboardConfirmChange": MessageLookupByLibrary.simpleMessage(
      "Confirm change",
    ),
    "fcboardConfirmClose": MessageLookupByLibrary.simpleMessage("Close"),
    "fcboardConfirmNewPeriod": MessageLookupByLibrary.simpleMessage(
      "Start the next traffic period?",
    ),
    "fcboardConfirmPassword": MessageLookupByLibrary.simpleMessage(
      "Confirm Password",
    ),
    "fcboardConfirmPurchase": MessageLookupByLibrary.simpleMessage(
      "Confirm purchase",
    ),
    "fcboardConfirmRenewPlan": MessageLookupByLibrary.simpleMessage(
      "Confirm renewal",
    ),
    "fcboardConfirmResetTraffic": MessageLookupByLibrary.simpleMessage(
      "Confirm traffic reset",
    ),
    "fcboardCongratulationsSubscriptionActivated":
        MessageLookupByLibrary.simpleMessage(
          "Congratulations! Your subscription has been successfully purchased and activated",
        ),
    "fcboardConnectGlobalQualityNodes": MessageLookupByLibrary.simpleMessage(
      "Connect to global quality nodes",
    ),
    "fcboardConnecting": MessageLookupByLibrary.simpleMessage("Connecting"),
    "fcboardConnectionHealth": MessageLookupByLibrary.simpleMessage(
      "Connection Health",
    ),
    "fcboardConnectionHealthSubtitle": MessageLookupByLibrary.simpleMessage(
      "Check server, subscription, node, and device status",
    ),
    "fcboardConnectionTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection timeout, please check network connection",
    ),
    "fcboardContactCustomerService": MessageLookupByLibrary.simpleMessage(
      "Contact Customer Service",
    ),
    "fcboardCopyDiagnosticBundle": MessageLookupByLibrary.simpleMessage(
      "Copy diagnostics",
    ),
    "fcboardCopyFailed": MessageLookupByLibrary.simpleMessage("Copy failed"),
    "fcboardCopyInviteCode": MessageLookupByLibrary.simpleMessage("Copy code"),
    "fcboardCopyInviteLink": MessageLookupByLibrary.simpleMessage("Copy Link"),
    "fcboardCopyLink": MessageLookupByLibrary.simpleMessage("Copy Link"),
    "fcboardCopyPaymentLink": MessageLookupByLibrary.simpleMessage("Copy Link"),
    "fcboardCopySubscriptionLinkAbove": MessageLookupByLibrary.simpleMessage(
      "Copy the subscription link above",
    ),
    "fcboardCoreDisconnectFailed": MessageLookupByLibrary.simpleMessage(
      "Disconnect failed",
    ),
    "fcboardCoreRestoring": MessageLookupByLibrary.simpleMessage(
      "Restoring system VPN",
    ),
    "fcboardCoreStageCheckingHelper": MessageLookupByLibrary.simpleMessage(
      "Checking helper",
    ),
    "fcboardCoreStageConnected": MessageLookupByLibrary.simpleMessage(
      "Connected",
    ),
    "fcboardCoreStageCoreConnecting": MessageLookupByLibrary.simpleMessage(
      "Reconnecting core",
    ),
    "fcboardCoreStageFailed": MessageLookupByLibrary.simpleMessage(
      "Connection failed",
    ),
    "fcboardCoreStageHelperReady": MessageLookupByLibrary.simpleMessage(
      "Helper reused",
    ),
    "fcboardCoreStageStartingService": MessageLookupByLibrary.simpleMessage(
      "Starting service",
    ),
    "fcboardCoreStageStopping": MessageLookupByLibrary.simpleMessage(
      "Disconnecting",
    ),
    "fcboardCoreStageTunApplying": MessageLookupByLibrary.simpleMessage(
      "Applying TUN",
    ),
    "fcboardCoreVerifying": MessageLookupByLibrary.simpleMessage(
      "Verifying core connection",
    ),
    "fcboardCouponExpired": MessageLookupByLibrary.simpleMessage(
      "Coupon expired",
    ),
    "fcboardCouponNotYetActive": MessageLookupByLibrary.simpleMessage(
      "Coupon not yet active",
    ),
    "fcboardCouponOptional": MessageLookupByLibrary.simpleMessage(
      "Coupon (optional)",
    ),
    "fcboardCreateTicket": MessageLookupByLibrary.simpleMessage(
      "Create ticket",
    ),
    "fcboardCreateTicketHint": MessageLookupByLibrary.simpleMessage(
      "Create a ticket to contact support.",
    ),
    "fcboardCreatedAt": MessageLookupByLibrary.simpleMessage("Created at"),
    "fcboardCreatingOrder": MessageLookupByLibrary.simpleMessage(
      "Creating order",
    ),
    "fcboardCreatingOrderPleaseWait": MessageLookupByLibrary.simpleMessage(
      "We are creating a new order for you, please wait",
    ),
    "fcboardCreditedAmount": MessageLookupByLibrary.simpleMessage(
      "Amount credited",
    ),
    "fcboardCurrentBalance": MessageLookupByLibrary.simpleMessage(
      "Current balance",
    ),
    "fcboardCurrentBusinessApi": MessageLookupByLibrary.simpleMessage(
      "Current business API",
    ),
    "fcboardCurrentDomain": MessageLookupByLibrary.simpleMessage(
      "Current domain",
    ),
    "fcboardCurrentGateway": MessageLookupByLibrary.simpleMessage(
      "Current gateway",
    ),
    "fcboardCurrentNode": MessageLookupByLibrary.simpleMessage("Current node"),
    "fcboardCurrentPassword": MessageLookupByLibrary.simpleMessage(
      "Current password",
    ),
    "fcboardCurrentPlanBased": MessageLookupByLibrary.simpleMessage(
      "Based on current plan",
    ),
    "fcboardCurrentVersion": MessageLookupByLibrary.simpleMessage(
      "Current version",
    ),
    "fcboardCustomRechargeAmount": MessageLookupByLibrary.simpleMessage(
      "Custom recharge amount",
    ),
    "fcboardCustomerServiceLoadTimeout": MessageLookupByLibrary.simpleMessage(
      "Loading timed out. Check your network and try again.",
    ),
    "fcboardCustomerServiceNotConfigured": MessageLookupByLibrary.simpleMessage(
      "Online support is not configured",
    ),
    "fcboardDays": MessageLookupByLibrary.simpleMessage("days"),
    "fcboardDeductedBalance": MessageLookupByLibrary.simpleMessage(
      "Deducted balance",
    ),
    "fcboardDeductibleBalance": MessageLookupByLibrary.simpleMessage(
      "Available balance",
    ),
    "fcboardDeductibleDuringPayment": MessageLookupByLibrary.simpleMessage(
      "Deductible during payment",
    ),
    "fcboardDeviceAutoOfflineHint": MessageLookupByLibrary.simpleMessage(
      "Devices offline for more than 30 days will be automatically removed.",
    ),
    "fcboardDeviceCurrentDeviceLabel": MessageLookupByLibrary.simpleMessage(
      "Current device",
    ),
    "fcboardDeviceExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "fcboardDeviceGatewayRelogin": MessageLookupByLibrary.simpleMessage(
      "Your device session has changed. Please sign in again.",
    ),
    "fcboardDeviceHealth": MessageLookupByLibrary.simpleMessage(
      "Device status",
    ),
    "fcboardDeviceHistory": MessageLookupByLibrary.simpleMessage("History"),
    "fcboardDeviceHistoryHint": MessageLookupByLibrary.simpleMessage(
      "Only removal records within 90 days are kept. Older records will be automatically cleaned up.",
    ),
    "fcboardDeviceKickedContent": MessageLookupByLibrary.simpleMessage(
      "This account signed in on another device, so this device has been disconnected. Sign in again or manage your devices to continue.",
    ),
    "fcboardDeviceKickedTitle": MessageLookupByLibrary.simpleMessage(
      "Device Signed Out",
    ),
    "fcboardDeviceLabelId": MessageLookupByLibrary.simpleMessage("Device ID"),
    "fcboardDeviceLabelLastIp": MessageLookupByLibrary.simpleMessage("Last IP"),
    "fcboardDeviceLabelLastOnline": MessageLookupByLibrary.simpleMessage(
      "Last online",
    ),
    "fcboardDeviceLabelOsVersion": MessageLookupByLibrary.simpleMessage(
      "OS Version",
    ),
    "fcboardDeviceLabelRegion": MessageLookupByLibrary.simpleMessage(
      "Location",
    ),
    "fcboardDeviceLabelRevokedAt": MessageLookupByLibrary.simpleMessage(
      "Revoked at",
    ),
    "fcboardDeviceLabelRevokedBy": MessageLookupByLibrary.simpleMessage(
      "Revoked by",
    ),
    "fcboardDeviceManagement": MessageLookupByLibrary.simpleMessage(
      "Device Management",
    ),
    "fcboardDeviceNoRecords": MessageLookupByLibrary.simpleMessage(
      "No device records",
    ),
    "fcboardDeviceNoRecordsHint": MessageLookupByLibrary.simpleMessage(
      "Devices you\'ve signed in with will appear here for easy management.",
    ),
    "fcboardDeviceOffline": MessageLookupByLibrary.simpleMessage("Offline"),
    "fcboardDeviceOnline": MessageLookupByLibrary.simpleMessage("Online"),
    "fcboardDeviceRemoveCurrentConfirm": MessageLookupByLibrary.simpleMessage(
      "This is your current device. Removing it will log you out immediately.",
    ),
    "fcboardDeviceRemoveTitle": MessageLookupByLibrary.simpleMessage(
      "Remove device",
    ),
    "fcboardDeviceRemoved": MessageLookupByLibrary.simpleMessage(
      "Device removed",
    ),
    "fcboardDeviceRevoked": MessageLookupByLibrary.simpleMessage("Removed"),
    "fcboardDeviceSessionRevokedContent": MessageLookupByLibrary.simpleMessage(
      "This device\'s login access was removed and its connection was stopped. Sign in again to continue.",
    ),
    "fcboardDeviceSessionRevokedTitle": MessageLookupByLibrary.simpleMessage(
      "Device Removed",
    ),
    "fcboardDeviceSummary": m9,
    "fcboardDeviceUnit": m10,
    "fcboardDeviceUnknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "fcboardDeviceUnknownVersion": MessageLookupByLibrary.simpleMessage(
      "Unknown version",
    ),
    "fcboardDeviceUnlimited": MessageLookupByLibrary.simpleMessage("Unlimited"),
    "fcboardDiagnosticBundleCopied": MessageLookupByLibrary.simpleMessage(
      "Diagnostics copied",
    ),
    "fcboardDiagnosticBusinessServices": MessageLookupByLibrary.simpleMessage(
      "Business services",
    ),
    "fcboardDiagnosticHealthyAccount": MessageLookupByLibrary.simpleMessage(
      "Account and subscription are available",
    ),
    "fcboardDiagnosticHealthyCore": MessageLookupByLibrary.simpleMessage(
      "Proxy core is running",
    ),
    "fcboardDiagnosticHealthyGateway": MessageLookupByLibrary.simpleMessage(
      "Current business gateway is available",
    ),
    "fcboardDiagnosticHealthyHeartbeat": MessageLookupByLibrary.simpleMessage(
      "Device heartbeat succeeded",
    ),
    "fcboardDiagnosticHealthyItems": MessageLookupByLibrary.simpleMessage(
      "Healthy items",
    ),
    "fcboardDiagnosticHealthyNodes": MessageLookupByLibrary.simpleMessage(
      "Available proxy nodes",
    ),
    "fcboardDiagnosticHealthyProxy": MessageLookupByLibrary.simpleMessage(
      "System proxy is running on port",
    ),
    "fcboardDiagnosticIssueCore": MessageLookupByLibrary.simpleMessage(
      "Proxy core is not running",
    ),
    "fcboardDiagnosticIssueGateway": MessageLookupByLibrary.simpleMessage(
      "No available business gateway",
    ),
    "fcboardDiagnosticIssueNodes": MessageLookupByLibrary.simpleMessage(
      "No available proxy nodes",
    ),
    "fcboardDiagnosticIssueProxy": MessageLookupByLibrary.simpleMessage(
      "System proxy is enabled but not running",
    ),
    "fcboardDiagnosticLatestNetwork": MessageLookupByLibrary.simpleMessage(
      "Latest network connectivity check",
    ),
    "fcboardDiagnosticNetworkConnectivity":
        MessageLookupByLibrary.simpleMessage("Network connectivity"),
    "fcboardDiagnosticNetworkNotRun": MessageLookupByLibrary.simpleMessage(
      "Network connectivity diagnostics have not been run",
    ),
    "fcboardDiagnosticNetworkSnapshotTime":
        MessageLookupByLibrary.simpleMessage("Checked at"),
    "fcboardDiagnosticNoticeGateways": MessageLookupByLibrary.simpleMessage(
      "Unverified backup gateways",
    ),
    "fcboardDiagnosticNoticeTun": MessageLookupByLibrary.simpleMessage(
      "TUN is configured but is not currently active; traffic is using another proxy mode",
    ),
    "fcboardDiagnosticNotices": MessageLookupByLibrary.simpleMessage(
      "Items requiring attention",
    ),
    "fcboardDiagnosticOverall": MessageLookupByLibrary.simpleMessage(
      "Overall status",
    ),
    "fcboardDiagnosticOverallAbnormal": MessageLookupByLibrary.simpleMessage(
      "Issues detected",
    ),
    "fcboardDiagnosticOverallAttention": MessageLookupByLibrary.simpleMessage(
      "Generally healthy, with items requiring attention",
    ),
    "fcboardDiagnosticOverallHealthy": MessageLookupByLibrary.simpleMessage(
      "Healthy",
    ),
    "fcboardDiagnosticOverallServiceHealthy": MessageLookupByLibrary.simpleMessage(
      "Services and system proxy are healthy; network connectivity has not been verified",
    ),
    "fcboardDiagnosticPlatform": MessageLookupByLibrary.simpleMessage(
      "Platform",
    ),
    "fcboardDiagnosticProblems": MessageLookupByLibrary.simpleMessage(
      "Problems",
    ),
    "fcboardDiagnosticProxyAndSystem": MessageLookupByLibrary.simpleMessage(
      "Proxy and system",
    ),
    "fcboardDiagnosticServiceStatus": MessageLookupByLibrary.simpleMessage(
      "Service status",
    ),
    "fcboardDiagnosticSuggestion": MessageLookupByLibrary.simpleMessage(
      "Suggestion",
    ),
    "fcboardDiagnosticSuggestionNetwork": MessageLookupByLibrary.simpleMessage(
      "Check Wi-Fi, Ethernet, or system network settings first, then rerun diagnostics after connectivity is restored.",
    ),
    "fcboardDiagnosticSuggestionNode": MessageLookupByLibrary.simpleMessage(
      "The local network is available, but the current node route is unhealthy. Switch nodes and rerun diagnostics.",
    ),
    "fcboardDiagnosticSuggestionNone": MessageLookupByLibrary.simpleMessage(
      "The current connection is working normally; no action is required.",
    ),
    "fcboardDiagnosticSuggestionRepair": MessageLookupByLibrary.simpleMessage(
      "Refresh status or use one-click repair, then rerun network diagnostics and copy the report.",
    ),
    "fcboardDiagnosticSuggestionRunNetwork": MessageLookupByLibrary.simpleMessage(
      "Services and system proxy settings are healthy. Run network diagnostics to verify the node endpoint, TLS, and proxy route.",
    ),
    "fcboardDiagnosticSuggestionTun": MessageLookupByLibrary.simpleMessage(
      "The connection is usable. Enable TUN only if some apps cannot use the system proxy.",
    ),
    "fcboardDiagnosticSummaryTitle": MessageLookupByLibrary.simpleMessage(
      "FastCat diagnostic report",
    ),
    "fcboardDiagnosticsCenter": MessageLookupByLibrary.simpleMessage(
      "Diagnostics center",
    ),
    "fcboardDiagnosticsCenterSubtitle": MessageLookupByLibrary.simpleMessage(
      "Check service status, proxy configuration, and network connectivity",
    ),
    "fcboardDisconnecting": MessageLookupByLibrary.simpleMessage(
      "Disconnecting",
    ),
    "fcboardDiscountAmount": MessageLookupByLibrary.simpleMessage(
      "Discount amount",
    ),
    "fcboardDiscounted": MessageLookupByLibrary.simpleMessage("Discounted"),
    "fcboardDiscountedPrice": MessageLookupByLibrary.simpleMessage(
      "Discounted price",
    ),
    "fcboardDocImageUnavailable": MessageLookupByLibrary.simpleMessage(
      "Tutorial image unavailable. Follow the text instructions or contact support.",
    ),
    "fcboardDocsCenter": MessageLookupByLibrary.simpleMessage("User guide"),
    "fcboardDownloadingConfig": MessageLookupByLibrary.simpleMessage(
      "Downloading configuration file",
    ),
    "fcboardEmail": MessageLookupByLibrary.simpleMessage("Email"),
    "fcboardEmailUnavailable": MessageLookupByLibrary.simpleMessage(
      "Email unavailable",
    ),
    "fcboardEnableTun": MessageLookupByLibrary.simpleMessage("Enable TUN"),
    "fcboardEnjoyFastNetworkExperience": MessageLookupByLibrary.simpleMessage(
      "Enjoy fast network experience",
    ),
    "fcboardEnterAmount": MessageLookupByLibrary.simpleMessage("Enter amount"),
    "fcboardEnterCouponCode": MessageLookupByLibrary.simpleMessage(
      "Enter coupon code",
    ),
    "fcboardEnterGiftCardCode": MessageLookupByLibrary.simpleMessage(
      "Enter gift card code",
    ),
    "fcboardEnterGiftCardCodeHint": MessageLookupByLibrary.simpleMessage(
      "Enter gift card redemption code",
    ),
    "fcboardEnterWithdrawAmount": MessageLookupByLibrary.simpleMessage(
      "Amount",
    ),
    "fcboardExcellent": MessageLookupByLibrary.simpleMessage("Excellent"),
    "fcboardExpiredOnDate": m11,
    "fcboardExpiresOnDate": m12,
    "fcboardExpiresOnWithDays": m13,
    "fcboardExpiryTime": MessageLookupByLibrary.simpleMessage("Expiry time"),
    "fcboardFailedToCheckPaymentStatus": MessageLookupByLibrary.simpleMessage(
      "Failed to check payment status",
    ),
    "fcboardFailedToGetSubscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "Failed to get subscription information",
    ),
    "fcboardFailedToOpenPaymentLink": MessageLookupByLibrary.simpleMessage(
      "Failed to open payment link",
    ),
    "fcboardFailedToOpenPaymentPage": MessageLookupByLibrary.simpleMessage(
      "Failed to open payment page",
    ),
    "fcboardFair": MessageLookupByLibrary.simpleMessage("Fair"),
    "fcboardForceUpdate": MessageLookupByLibrary.simpleMessage("Force update"),
    "fcboardForgotPassword": MessageLookupByLibrary.simpleMessage(
      "Forgot Password",
    ),
    "fcboardGatewayApiLabel": m14,
    "fcboardGatewayCandidateCount": m15,
    "fcboardGatewayStatus": MessageLookupByLibrary.simpleMessage(
      "Gateway status",
    ),
    "fcboardGatewayUnavailable": MessageLookupByLibrary.simpleMessage(
      "Service gateway unavailable. Please try again later.",
    ),
    "fcboardGetGroupLinkFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to get group link",
    ),
    "fcboardGettingIP": MessageLookupByLibrary.simpleMessage("Getting..."),
    "fcboardGiftCardAlreadyUsedByUser": MessageLookupByLibrary.simpleMessage(
      "Redeem failed: this gift card has already been used by this user",
    ),
    "fcboardGiftCardBalanceValue": m16,
    "fcboardGiftCardCode": MessageLookupByLibrary.simpleMessage(
      "Gift card code",
    ),
    "fcboardGiftCardCodeLabel": MessageLookupByLibrary.simpleMessage(
      "Gift Card Code",
    ),
    "fcboardGiftCardNotFound": MessageLookupByLibrary.simpleMessage(
      "Redeem failed: this gift card does not exist",
    ),
    "fcboardGiftCardPlanDuration": m17,
    "fcboardGiftCardPlanDurationFallback": m18,
    "fcboardGiftCardPlanTraffic": m19,
    "fcboardGiftCardRedeem": MessageLookupByLibrary.simpleMessage(
      "Redeem gift card",
    ),
    "fcboardGiftCardRedeemSuccessRefreshed":
        MessageLookupByLibrary.simpleMessage(
          "Redeem successful: user information has been refreshed automatically",
        ),
    "fcboardGiftCardRedeemTitle": MessageLookupByLibrary.simpleMessage(
      "Gift Card Redeem",
    ),
    "fcboardGiftCardRedemptionRecords": MessageLookupByLibrary.simpleMessage(
      "Redemption history",
    ),
    "fcboardGiftCardRedemptionsLoadFailed":
        MessageLookupByLibrary.simpleMessage(
          "Failed to load redemption history",
        ),
    "fcboardGiftCardResetPlanTraffic": MessageLookupByLibrary.simpleMessage(
      "Reset plan traffic",
    ),
    "fcboardGiftCardSubscriptionDuration": m20,
    "fcboardGiftCardUsageGuideItem1": MessageLookupByLibrary.simpleMessage(
      "1. Gift cards can be redeemed for account balance, traffic, subscription duration, and more.",
    ),
    "fcboardGiftCardUsageGuideItem2": MessageLookupByLibrary.simpleMessage(
      "2. Gift cards can only be used with this account.",
    ),
    "fcboardGiftCardUsageGuideItem3": MessageLookupByLibrary.simpleMessage(
      "3. Redemptions cannot be reversed.",
    ),
    "fcboardGlobalNodes": MessageLookupByLibrary.simpleMessage("Global nodes"),
    "fcboardGlobalProxy": MessageLookupByLibrary.simpleMessage("Global proxy"),
    "fcboardGood": MessageLookupByLibrary.simpleMessage("Good"),
    "fcboardGotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "fcboardGroup": MessageLookupByLibrary.simpleMessage("Group"),
    "fcboardGroupLinkNotConfigured": MessageLookupByLibrary.simpleMessage(
      "Group link not configured",
    ),
    "fcboardHalfYearlyPayment": MessageLookupByLibrary.simpleMessage(
      "Half-yearly",
    ),
    "fcboardHandleLater": MessageLookupByLibrary.simpleMessage("Handle later"),
    "fcboardHandlingFee": MessageLookupByLibrary.simpleMessage(
      "Processing fee",
    ),
    "fcboardHealthCoreRunning": MessageLookupByLibrary.simpleMessage("Running"),
    "fcboardHealthDisabled": MessageLookupByLibrary.simpleMessage("Disabled"),
    "fcboardHealthDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "fcboardHealthDnsCustom": MessageLookupByLibrary.simpleMessage(
      "Using custom DNS",
    ),
    "fcboardHealthDnsDefault": MessageLookupByLibrary.simpleMessage(
      "Using default DNS",
    ),
    "fcboardHealthEnabled": MessageLookupByLibrary.simpleMessage("Enabled"),
    "fcboardHealthHelper": MessageLookupByLibrary.simpleMessage("Helper"),
    "fcboardHealthHelperAvailable": MessageLookupByLibrary.simpleMessage(
      "Available",
    ),
    "fcboardHealthHelperCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Check failed",
    ),
    "fcboardHealthHelperChecking": MessageLookupByLibrary.simpleMessage(
      "Checking",
    ),
    "fcboardHealthHelperNoResponse": MessageLookupByLibrary.simpleMessage(
      "Helper HTTP is not responding",
    ),
    "fcboardHealthHelperNotRequired": MessageLookupByLibrary.simpleMessage(
      "Windows helper is not required on this platform",
    ),
    "fcboardHealthHelperUnavailable": MessageLookupByLibrary.simpleMessage(
      "Unavailable",
    ),
    "fcboardHealthLastEvent": MessageLookupByLibrary.simpleMessage(
      "Latest event",
    ),
    "fcboardHealthSubscriptionImport": m21,
    "fcboardHealthTunApplied": MessageLookupByLibrary.simpleMessage("Applied"),
    "fcboardHealthTunPending": MessageLookupByLibrary.simpleMessage(
      "Waiting to apply",
    ),
    "fcboardHealthy": MessageLookupByLibrary.simpleMessage("Healthy"),
    "fcboardHigh": MessageLookupByLibrary.simpleMessage("High"),
    "fcboardHighSpeedNetwork": MessageLookupByLibrary.simpleMessage(
      "High-speed network",
    ),
    "fcboardHome": MessageLookupByLibrary.simpleMessage("Home"),
    "fcboardImageUploadUnavailable": MessageLookupByLibrary.simpleMessage(
      "Image upload is not configured. Contact support.",
    ),
    "fcboardImportCancelled": MessageLookupByLibrary.simpleMessage(
      "Import cancelled",
    ),
    "fcboardImportFailed": MessageLookupByLibrary.simpleMessage(
      "Import failed",
    ),
    "fcboardImportSuccess": MessageLookupByLibrary.simpleMessage(
      "Import successful",
    ),
    "fcboardImportingSubscription": MessageLookupByLibrary.simpleMessage(
      "Importing subscription",
    ),
    "fcboardInitConnecting": MessageLookupByLibrary.simpleMessage(
      "Connecting to server…",
    ),
    "fcboardInitFailed": MessageLookupByLibrary.simpleMessage(
      "Initialization failed",
    ),
    "fcboardInitFetchingConfig": MessageLookupByLibrary.simpleMessage(
      "Fetching configuration…",
    ),
    "fcboardInitInitializing": MessageLookupByLibrary.simpleMessage(
      "Initializing…",
    ),
    "fcboardInitPreparing": MessageLookupByLibrary.simpleMessage("Preparing…"),
    "fcboardInitReady": MessageLookupByLibrary.simpleMessage("Ready"),
    "fcboardInitializing": MessageLookupByLibrary.simpleMessage("Initializing"),
    "fcboardInsufficientBalance": MessageLookupByLibrary.simpleMessage(
      "Insufficient balance",
    ),
    "fcboardInvalidCredentials": MessageLookupByLibrary.simpleMessage(
      "Invalid username or password",
    ),
    "fcboardInvalidOrExpiredCoupon": MessageLookupByLibrary.simpleMessage(
      "Invalid or expired coupon code",
    ),
    "fcboardInvalidResponseFormat": MessageLookupByLibrary.simpleMessage(
      "Invalid response format from server",
    ),
    "fcboardInvalidWithdrawAmount": MessageLookupByLibrary.simpleMessage(
      "Enter an amount greater than 0 with up to two decimal places",
    ),
    "fcboardInviteCode": MessageLookupByLibrary.simpleMessage("Invite Code"),
    "fcboardJoinGroup": MessageLookupByLibrary.simpleMessage("Join Group"),
    "fcboardKeepSubscriptionLinkSafe": MessageLookupByLibrary.simpleMessage(
      "Please keep your subscription link safe and don\'t share with others",
    ),
    "fcboardLatencyTestFailed": MessageLookupByLibrary.simpleMessage(
      "Latency test failed",
    ),
    "fcboardLater": MessageLookupByLibrary.simpleMessage("Later"),
    "fcboardLoadFailedCheckNetwork": MessageLookupByLibrary.simpleMessage(
      "Failed to load. Check your network.",
    ),
    "fcboardLoadingConfiguration": MessageLookupByLibrary.simpleMessage(
      "Loading configuration...",
    ),
    "fcboardLoadingFailed": MessageLookupByLibrary.simpleMessage(
      "Loading failed",
    ),
    "fcboardLoadingPaymentPage": MessageLookupByLibrary.simpleMessage(
      "Loading payment page",
    ),
    "fcboardLocalIP": MessageLookupByLibrary.simpleMessage("Local IP"),
    "fcboardLoggedIn": MessageLookupByLibrary.simpleMessage("Logged In"),
    "fcboardLoggingIn": MessageLookupByLibrary.simpleMessage("Logging in..."),
    "fcboardLogin": MessageLookupByLibrary.simpleMessage("Login"),
    "fcboardLoginErrorConfigLoad": MessageLookupByLibrary.simpleMessage(
      "Configuration load failed, please try again later",
    ),
    "fcboardLoginErrorCredentials": MessageLookupByLibrary.simpleMessage(
      "Invalid credentials, please check your account and password",
    ),
    "fcboardLoginErrorDeviceLimit": MessageLookupByLibrary.simpleMessage(
      "Device limit reached. Release an offline device first.",
    ),
    "fcboardLoginErrorLimited": MessageLookupByLibrary.simpleMessage(
      "Too many login attempts. Please try again later.",
    ),
    "fcboardLoginErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "Service is temporarily unavailable, please try again later.",
    ),
    "fcboardLoginExpired": MessageLookupByLibrary.simpleMessage(
      "Login expired, please login again",
    ),
    "fcboardLoginFailed": MessageLookupByLibrary.simpleMessage("Login failed"),
    "fcboardLoginSuccess": MessageLookupByLibrary.simpleMessage(
      "Login successful",
    ),
    "fcboardLoginToViewSubscription": MessageLookupByLibrary.simpleMessage(
      "Please login to view subscription usage",
    ),
    "fcboardLogout": MessageLookupByLibrary.simpleMessage("Sign out"),
    "fcboardLogoutConfirmContent": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to sign out? You will need to sign in again.",
    ),
    "fcboardLogoutConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm sign out",
    ),
    "fcboardLogoutFailed": MessageLookupByLibrary.simpleMessage(
      "Sign out failed",
    ),
    "fcboardLogoutForceAction": MessageLookupByLibrary.simpleMessage(
      "Sign out anyway",
    ),
    "fcboardLogoutForceConfirmContent": MessageLookupByLibrary.simpleMessage(
      "Forced sign-out clears the local session and node cache. You may be unable to sign in again until the service recovers. Continue?",
    ),
    "fcboardLogoutForceConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm forced sign-out",
    ),
    "fcboardLogoutProtectedContent": MessageLookupByLibrary.simpleMessage(
      "The service connection is currently unstable. Signing out may prevent you from signing in again for a while. Keep this session until the service recovers.",
    ),
    "fcboardLogoutProtectedTitle": MessageLookupByLibrary.simpleMessage(
      "Sign-in protection is active",
    ),
    "fcboardLogoutSuccess": MessageLookupByLibrary.simpleMessage("Signed out"),
    "fcboardLow": MessageLookupByLibrary.simpleMessage("Low"),
    "fcboardManageDevices": MessageLookupByLibrary.simpleMessage(
      "Manage devices",
    ),
    "fcboardMaybeLater": MessageLookupByLibrary.simpleMessage("Maybe later"),
    "fcboardMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "fcboardMine": MessageLookupByLibrary.simpleMessage("Mine"),
    "fcboardMissingRequiredField": MessageLookupByLibrary.simpleMessage(
      "Missing required field",
    ),
    "fcboardModeNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "This node is unavailable in the requested mode. Select another node and try again.",
    ),
    "fcboardMonthlyPayment": MessageLookupByLibrary.simpleMessage("Monthly"),
    "fcboardMonthlyRenewal": MessageLookupByLibrary.simpleMessage(
      "Monthly renewal",
    ),
    "fcboardMustUpdate": MessageLookupByLibrary.simpleMessage("Must update"),
    "fcboardMyServices": MessageLookupByLibrary.simpleMessage("My services"),
    "fcboardMyTickets": MessageLookupByLibrary.simpleMessage("My tickets"),
    "fcboardMyWallet": MessageLookupByLibrary.simpleMessage("My wallet"),
    "fcboardNeedsAttention": MessageLookupByLibrary.simpleMessage(
      "Needs attention",
    ),
    "fcboardNetworkConnectionFailed": MessageLookupByLibrary.simpleMessage(
      "Network connection failed, please check network settings",
    ),
    "fcboardNetworkDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Network diagnostics",
    ),
    "fcboardNetworkDiagnosticsConclusion": MessageLookupByLibrary.simpleMessage(
      "Diagnostic conclusion",
    ),
    "fcboardNetworkDiagnosticsConclusionConfiguration":
        MessageLookupByLibrary.simpleMessage(
          "The proxy configuration has not been applied, or the selected node is missing from the core. Reload the subscription or configuration first; this does not indicate a local network or node DNS failure.",
        ),
    "fcboardNetworkDiagnosticsConclusionCoreUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "No usable core diagnostic result was obtained. Check the core and configuration, then retry; this alone does not indicate a local network failure.",
        ),
    "fcboardNetworkDiagnosticsConclusionDisconnectedDns":
        MessageLookupByLibrary.simpleMessage(
          "VPN is not connected, and the basic network DNS result is abnormal. Fix the local network or DNS before diagnosing the node route.",
        ),
    "fcboardNetworkDiagnosticsConclusionDisconnectedHealthy":
        MessageLookupByLibrary.simpleMessage(
          "VPN is not connected. The basic network is working normally; connect VPN to diagnose the node route.",
        ),
    "fcboardNetworkDiagnosticsConclusionDisconnectedNetwork":
        MessageLookupByLibrary.simpleMessage(
          "VPN is not connected, and the basic network appears abnormal or unreachable.",
        ),
    "fcboardNetworkDiagnosticsConclusionDns":
        MessageLookupByLibrary.simpleMessage(
          "DNS results are abnormal. Check DNS settings or the current network.",
        ),
    "fcboardNetworkDiagnosticsConclusionHealthy":
        MessageLookupByLibrary.simpleMessage(
          "DNS and network routes are working normally.",
        ),
    "fcboardNetworkDiagnosticsConclusionNetwork":
        MessageLookupByLibrary.simpleMessage(
          "The local network appears abnormal or unreachable.",
        ),
    "fcboardNetworkDiagnosticsConclusionNoNetwork":
        MessageLookupByLibrary.simpleMessage(
          "This device has no usable network connection. The proxy core is running, but the local network or internet is unreachable. Check Wi-Fi, Ethernet, or system network settings.",
        ),
    "fcboardNetworkDiagnosticsConclusionNodeDns":
        MessageLookupByLibrary.simpleMessage(
          "The selected node domain could not be resolved on the current network.",
        ),
    "fcboardNetworkDiagnosticsConclusionNodeUnknown":
        MessageLookupByLibrary.simpleMessage(
          "VPN is connected, but the current node could not be identified.",
        ),
    "fcboardNetworkDiagnosticsConclusionProtocol":
        MessageLookupByLibrary.simpleMessage(
          "The node endpoint is reachable, but the proxy protocol handshake failed. Check transport and authentication parameters.",
        ),
    "fcboardNetworkDiagnosticsConclusionProxy":
        MessageLookupByLibrary.simpleMessage(
          "The proxy node or proxy route is unavailable.",
        ),
    "fcboardNetworkDiagnosticsConclusionProxyWorking":
        MessageLookupByLibrary.simpleMessage(
          "The proxy route is working normally. Some direct targets are restricted on the current network, which does not affect proxy use.",
        ),
    "fcboardNetworkDiagnosticsConclusionRouteUncertain":
        MessageLookupByLibrary.simpleMessage(
          "Both the device baseline and node checks failed, but VPN/TUN may affect system routing. The results cannot distinguish a local network issue from a proxy issue. Check the core, configuration, and TUN state first.",
        ),
    "fcboardNetworkDiagnosticsConclusionTcp": MessageLookupByLibrary.simpleMessage(
      "The device HTTPS baseline is reachable, but the selected node TCP endpoint timed out. The endpoint may be unreachable or restricted by the current network.",
    ),
    "fcboardNetworkDiagnosticsConclusionTcpRefused":
        MessageLookupByLibrary.simpleMessage(
          "The selected node endpoint refused the TCP connection. Check the server process and listening port.",
        ),
    "fcboardNetworkDiagnosticsConclusionTls": MessageLookupByLibrary.simpleMessage(
      "TCP connectivity succeeded, but the node TLS handshake failed. Check SNI, certificates, or network TLS filtering.",
    ),
    "fcboardNetworkDiagnosticsConclusionUdp": MessageLookupByLibrary.simpleMessage(
      "The UDP-based node timed out while the device HTTPS baseline is reachable. UDP may be unavailable or restricted on the current network.",
    ),
    "fcboardNetworkDiagnosticsConnectFirst":
        MessageLookupByLibrary.simpleMessage(
          "Connect the VPN before running network diagnostics.",
        ),
    "fcboardNetworkDiagnosticsConnected": MessageLookupByLibrary.simpleMessage(
      "Connected",
    ),
    "fcboardNetworkDiagnosticsCopied": MessageLookupByLibrary.simpleMessage(
      "Diagnostics report copied",
    ),
    "fcboardNetworkDiagnosticsCopyReport": MessageLookupByLibrary.simpleMessage(
      "Copy report",
    ),
    "fcboardNetworkDiagnosticsCoreUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "No usable layered core diagnostic result was obtained. Unperformed checks are skipped; device HTTPS results are shown separately.",
        ),
    "fcboardNetworkDiagnosticsDescription": MessageLookupByLibrary.simpleMessage(
      "DNS checks use the system resolver. Node diagnostics then check the actual endpoint DNS, TCP or UDP transport, proxy handshake, and HTTP reachability.",
    ),
    "fcboardNetworkDiagnosticsDeviceHttp": MessageLookupByLibrary.simpleMessage(
      "Device HTTP 204",
    ),
    "fcboardNetworkDiagnosticsDirectHttps":
        MessageLookupByLibrary.simpleMessage(
          "Device HTTPS (independent of core test API)",
        ),
    "fcboardNetworkDiagnosticsDisconnected":
        MessageLookupByLibrary.simpleMessage("Disconnected"),
    "fcboardNetworkDiagnosticsDisconnectedInvalidated":
        MessageLookupByLibrary.simpleMessage(
          "The VPN disconnected. Network diagnostics stopped and the current results were cleared.",
        ),
    "fcboardNetworkDiagnosticsDns": MessageLookupByLibrary.simpleMessage(
      "DNS resolution",
    ),
    "fcboardNetworkDiagnosticsDomain": MessageLookupByLibrary.simpleMessage(
      "Domain",
    ),
    "fcboardNetworkDiagnosticsDownloadAverageSpeed":
        MessageLookupByLibrary.simpleMessage("Average download speed"),
    "fcboardNetworkDiagnosticsDownloadCancel":
        MessageLookupByLibrary.simpleMessage("Stop speed test"),
    "fcboardNetworkDiagnosticsDownloadCancelled":
        MessageLookupByLibrary.simpleMessage("Speed test stopped"),
    "fcboardNetworkDiagnosticsDownloadFailed":
        MessageLookupByLibrary.simpleMessage(
          "Could not measure download speed",
        ),
    "fcboardNetworkDiagnosticsDownloadNoNode":
        MessageLookupByLibrary.simpleMessage(
          "Skipped · No eligible proxy node",
        ),
    "fcboardNetworkDiagnosticsDownloadRunning":
        MessageLookupByLibrary.simpleMessage("Measuring download speed…"),
    "fcboardNetworkDiagnosticsDownloadSampleTime":
        MessageLookupByLibrary.simpleMessage("Sample duration"),
    "fcboardNetworkDiagnosticsDownloadSecondsUnit":
        MessageLookupByLibrary.simpleMessage("s"),
    "fcboardNetworkDiagnosticsDownloadShort":
        MessageLookupByLibrary.simpleMessage("Short sample"),
    "fcboardNetworkDiagnosticsDownloadSpeed":
        MessageLookupByLibrary.simpleMessage("Download speed test"),
    "fcboardNetworkDiagnosticsDownloadTotalBytes":
        MessageLookupByLibrary.simpleMessage("Total downloaded"),
    "fcboardNetworkDiagnosticsDownloadTrafficNote":
        MessageLookupByLibrary.simpleMessage(
          "Diagnostics include a download speed test through the current node and may use up to 100 MB of data in 10 seconds.",
        ),
    "fcboardNetworkDiagnosticsEmptyResult":
        MessageLookupByLibrary.simpleMessage("Empty result"),
    "fcboardNetworkDiagnosticsEndpointUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "Node endpoint information is unavailable",
        ),
    "fcboardNetworkDiagnosticsExpectedFakeIp":
        MessageLookupByLibrary.simpleMessage("Expected fake-IP result"),
    "fcboardNetworkDiagnosticsHttpFailed": MessageLookupByLibrary.simpleMessage(
      "The proxy connected, but the HTTP test failed",
    ),
    "fcboardNetworkDiagnosticsHttps": MessageLookupByLibrary.simpleMessage(
      "HTTPS reachability",
    ),
    "fcboardNetworkDiagnosticsIpConnectivity":
        MessageLookupByLibrary.simpleMessage(
          "Device IPv4 / IPv6 (system routing)",
        ),
    "fcboardNetworkDiagnosticsLocalProxy": MessageLookupByLibrary.simpleMessage(
      "Actual proxy route (via local proxy port)",
    ),
    "fcboardNetworkDiagnosticsLocalProxyFailed":
        MessageLookupByLibrary.simpleMessage(
          "The selected node passed, but the actual local proxy route failed. Check the active proxy group selection and try again.",
        ),
    "fcboardNetworkDiagnosticsNativeRouteNote":
        MessageLookupByLibrary.simpleMessage(
          "Tested via system routing. VPN may affect the result.",
        ),
    "fcboardNetworkDiagnosticsNetworkEthernet":
        MessageLookupByLibrary.simpleMessage("Ethernet"),
    "fcboardNetworkDiagnosticsNetworkMobile":
        MessageLookupByLibrary.simpleMessage("Mobile network"),
    "fcboardNetworkDiagnosticsNetworkNone":
        MessageLookupByLibrary.simpleMessage("No network"),
    "fcboardNetworkDiagnosticsNetworkOther":
        MessageLookupByLibrary.simpleMessage("Other network"),
    "fcboardNetworkDiagnosticsNetworkType":
        MessageLookupByLibrary.simpleMessage("Network type"),
    "fcboardNetworkDiagnosticsNode": MessageLookupByLibrary.simpleMessage(
      "Current node",
    ),
    "fcboardNetworkDiagnosticsNodeDns": MessageLookupByLibrary.simpleMessage(
      "Node DNS",
    ),
    "fcboardNetworkDiagnosticsNodeDnsFailed":
        MessageLookupByLibrary.simpleMessage("Node domain resolution failed"),
    "fcboardNetworkDiagnosticsNodeDnsSuccess":
        MessageLookupByLibrary.simpleMessage(
          "Node domain resolved successfully",
        ),
    "fcboardNetworkDiagnosticsNodeEndpoint":
        MessageLookupByLibrary.simpleMessage("Node endpoint"),
    "fcboardNetworkDiagnosticsNodeHandshake":
        MessageLookupByLibrary.simpleMessage("TLS / proxy handshake / HTTP"),
    "fcboardNetworkDiagnosticsNodeHttpSuccess":
        MessageLookupByLibrary.simpleMessage(
          "Node handshake and HTTP test succeeded",
        ),
    "fcboardNetworkDiagnosticsNodeLayers": MessageLookupByLibrary.simpleMessage(
      "Node connection layers",
    ),
    "fcboardNetworkDiagnosticsNodeTcp": MessageLookupByLibrary.simpleMessage(
      "TCP port",
    ),
    "fcboardNetworkDiagnosticsNodeTls": MessageLookupByLibrary.simpleMessage(
      "TLS handshake",
    ),
    "fcboardNetworkDiagnosticsProtocolFailed": MessageLookupByLibrary.simpleMessage(
      "The node endpoint is reachable, but the proxy protocol handshake failed",
    ),
    "fcboardNetworkDiagnosticsProxyHttps": MessageLookupByLibrary.simpleMessage(
      "Node proxy HTTPS (international reference)",
    ),
    "fcboardNetworkDiagnosticsReachable": MessageLookupByLibrary.simpleMessage(
      "Reachable",
    ),
    "fcboardNetworkDiagnosticsReportTitle":
        MessageLookupByLibrary.simpleMessage(
          "FastCat network diagnostics report",
        ),
    "fcboardNetworkDiagnosticsRunning": MessageLookupByLibrary.simpleMessage(
      "Diagnosing...",
    ),
    "fcboardNetworkDiagnosticsRunningTime":
        MessageLookupByLibrary.simpleMessage("Running time"),
    "fcboardNetworkDiagnosticsSkippedPrerequisite":
        MessageLookupByLibrary.simpleMessage(
          "Prerequisite unavailable; this check was not performed",
        ),
    "fcboardNetworkDiagnosticsStart": MessageLookupByLibrary.simpleMessage(
      "Start diagnostics",
    ),
    "fcboardNetworkDiagnosticsSubtitle": MessageLookupByLibrary.simpleMessage(
      "Check VPN status, DNS resolution, and HTTPS reachability",
    ),
    "fcboardNetworkDiagnosticsSuspiciousAddress":
        MessageLookupByLibrary.simpleMessage(
          "Possible DNS pollution: private or reserved address",
        ),
    "fcboardNetworkDiagnosticsTargetBaidu":
        MessageLookupByLibrary.simpleMessage("Baidu"),
    "fcboardNetworkDiagnosticsTargetHuawei204":
        MessageLookupByLibrary.simpleMessage("Huawei 204"),
    "fcboardNetworkDiagnosticsTargetVivo204":
        MessageLookupByLibrary.simpleMessage("vivo 204"),
    "fcboardNetworkDiagnosticsTargetXiaomi204":
        MessageLookupByLibrary.simpleMessage("Xiaomi 204"),
    "fcboardNetworkDiagnosticsTcpRefused": MessageLookupByLibrary.simpleMessage(
      "TCP connection was refused; the server port may not be listening",
    ),
    "fcboardNetworkDiagnosticsTcpSkippedUdp":
        MessageLookupByLibrary.simpleMessage(
          "UDP-based node; TCP port check is not applicable",
        ),
    "fcboardNetworkDiagnosticsTcpSuccess": MessageLookupByLibrary.simpleMessage(
      "TCP connection succeeded",
    ),
    "fcboardNetworkDiagnosticsTcpTimeout": MessageLookupByLibrary.simpleMessage(
      "TCP connection timed out; the endpoint may be unreachable or restricted by this network",
    ),
    "fcboardNetworkDiagnosticsTcpUnreachable":
        MessageLookupByLibrary.simpleMessage("No route to the node endpoint"),
    "fcboardNetworkDiagnosticsTestDomain": MessageLookupByLibrary.simpleMessage(
      "Test domain",
    ),
    "fcboardNetworkDiagnosticsTime": MessageLookupByLibrary.simpleMessage(
      "Time",
    ),
    "fcboardNetworkDiagnosticsTimeout": MessageLookupByLibrary.simpleMessage(
      "Timed out",
    ),
    "fcboardNetworkDiagnosticsTlsFailed": MessageLookupByLibrary.simpleMessage(
      "TCP succeeded, but the TLS handshake failed",
    ),
    "fcboardNetworkDiagnosticsUdpFailed": MessageLookupByLibrary.simpleMessage(
      "The UDP node test timed out; UDP may be unavailable or restricted on this network",
    ),
    "fcboardNetworkDiagnosticsUnavailable":
        MessageLookupByLibrary.simpleMessage("Not available"),
    "fcboardNetworkDiagnosticsUnreachable":
        MessageLookupByLibrary.simpleMessage("Unreachable"),
    "fcboardNetworkDiagnosticsViaNode": MessageLookupByLibrary.simpleMessage(
      "Via current node",
    ),
    "fcboardNetworkDiagnosticsVpnRequired": MessageLookupByLibrary.simpleMessage(
      "VPN is not connected. Node DNS, port, TLS, and proxy-route diagnostics were skipped.",
    ),
    "fcboardNetworkDiagnosticsVpnStatus": MessageLookupByLibrary.simpleMessage(
      "VPN status",
    ),
    "fcboardNewPeriodCheckingResult": MessageLookupByLibrary.simpleMessage(
      "Checking the operation result",
    ),
    "fcboardNewPeriodConfirmContent": MessageLookupByLibrary.simpleMessage(
      "This resets used traffic and deducts the remaining duration of the current traffic period from your plan. This action cannot be undone. Continue?",
    ),
    "fcboardNewPeriodFailed": MessageLookupByLibrary.simpleMessage(
      "Could not start a new traffic period. Try again later.",
    ),
    "fcboardNewPeriodInsufficientDuration": MessageLookupByLibrary.simpleMessage(
      "Your plan does not have enough remaining time to start a new traffic period.",
    ),
    "fcboardNewPeriodNotAllowed": MessageLookupByLibrary.simpleMessage(
      "This plan does not allow starting a new traffic period.",
    ),
    "fcboardNewPeriodResultUncertainContent": MessageLookupByLibrary.simpleMessage(
      "The network response was interrupted, so the new traffic period cannot be confirmed yet. Check the result instead of submitting again.",
    ),
    "fcboardNewPeriodResultUncertainTitle":
        MessageLookupByLibrary.simpleMessage("Unable to confirm the result"),
    "fcboardNewPeriodStarting": MessageLookupByLibrary.simpleMessage(
      "Starting the new traffic period",
    ),
    "fcboardNewPeriodSuccess": MessageLookupByLibrary.simpleMessage(
      "The new traffic period has started",
    ),
    "fcboardNewPeriodTrafficExhaustedDetail": MessageLookupByLibrary.simpleMessage(
      "Your data is used up. Select “Start next period” to check eligibility.",
    ),
    "fcboardNewVersionFound": MessageLookupByLibrary.simpleMessage(
      "New version found",
    ),
    "fcboardNext": MessageLookupByLibrary.simpleMessage("Next"),
    "fcboardNoAvailableNodes": MessageLookupByLibrary.simpleMessage(
      "No available nodes",
    ),
    "fcboardNoAvailablePlan": MessageLookupByLibrary.simpleMessage(
      "No available plan",
    ),
    "fcboardNoAvailableSubscription": MessageLookupByLibrary.simpleMessage(
      "No available subscription",
    ),
    "fcboardNoDocuments": MessageLookupByLibrary.simpleMessage("No documents"),
    "fcboardNoGatewayActive": MessageLookupByLibrary.simpleMessage(
      "No active gateway",
    ),
    "fcboardNoGiftCardRedemptions": MessageLookupByLibrary.simpleMessage(
      "No redemption history",
    ),
    "fcboardNoInternetConnection": MessageLookupByLibrary.simpleMessage(
      "No internet connection, please check network settings",
    ),
    "fcboardNoLatestNotice": MessageLookupByLibrary.simpleMessage(
      "No new announcements",
    ),
    "fcboardNoMessages": MessageLookupByLibrary.simpleMessage("No messages"),
    "fcboardNoNotice": MessageLookupByLibrary.simpleMessage("No announcements"),
    "fcboardNoOrderRecords": MessageLookupByLibrary.simpleMessage(
      "No order records",
    ),
    "fcboardNoPaymentMethods": MessageLookupByLibrary.simpleMessage(
      "No payment methods",
    ),
    "fcboardNoPlansAvailable": MessageLookupByLibrary.simpleMessage(
      "No plans available",
    ),
    "fcboardNoSubscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "No subscription information",
    ),
    "fcboardNoSubscriptionPlans": MessageLookupByLibrary.simpleMessage(
      "No subscription plans",
    ),
    "fcboardNoTicketRecords": MessageLookupByLibrary.simpleMessage(
      "No ticket records",
    ),
    "fcboardNoTrafficRecords": MessageLookupByLibrary.simpleMessage(
      "No traffic records",
    ),
    "fcboardNodeCount": m22,
    "fcboardNodeHealth": MessageLookupByLibrary.simpleMessage("Node status"),
    "fcboardNodeName": MessageLookupByLibrary.simpleMessage("Node Name"),
    "fcboardNodeSelection": MessageLookupByLibrary.simpleMessage(
      "Node selection",
    ),
    "fcboardNone": MessageLookupByLibrary.simpleMessage("None"),
    "fcboardNormal": MessageLookupByLibrary.simpleMessage("Normal"),
    "fcboardNotLoggedIn": MessageLookupByLibrary.simpleMessage("Not Logged In"),
    "fcboardNoticeLoading": MessageLookupByLibrary.simpleMessage(
      "Loading announcements…",
    ),
    "fcboardNoticeTitle": MessageLookupByLibrary.simpleMessage("Announcements"),
    "fcboardNoticeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Announcements are temporarily unavailable",
    ),
    "fcboardOfflineButActive": MessageLookupByLibrary.simpleMessage(
      "Offline, using slot",
    ),
    "fcboardOneClickRepair": MessageLookupByLibrary.simpleMessage(
      "One-click repair",
    ),
    "fcboardOneTimePayment": MessageLookupByLibrary.simpleMessage("One-time"),
    "fcboardOnlineSupport": MessageLookupByLibrary.simpleMessage(
      "Online support",
    ),
    "fcboardOpenCameraSettings": MessageLookupByLibrary.simpleMessage(
      "Open camera settings",
    ),
    "fcboardOpenPaymentFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to open payment page",
    ),
    "fcboardOpenPaymentLinkFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to open payment link",
    ),
    "fcboardOperationFailed": MessageLookupByLibrary.simpleMessage(
      "Operation failed",
    ),
    "fcboardOperationTips": MessageLookupByLibrary.simpleMessage(
      "Operation tips",
    ),
    "fcboardOrderAmount": MessageLookupByLibrary.simpleMessage("Order amount"),
    "fcboardOrderCreationFailed": MessageLookupByLibrary.simpleMessage(
      "Order creation failed",
    ),
    "fcboardOrderInfo": MessageLookupByLibrary.simpleMessage("Order info"),
    "fcboardOrderLoadingFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to load order",
    ),
    "fcboardOrderNotFound": MessageLookupByLibrary.simpleMessage(
      "Order not found",
    ),
    "fcboardOrderNumber": MessageLookupByLibrary.simpleMessage("Order number"),
    "fcboardOrderRecords": MessageLookupByLibrary.simpleMessage(
      "Order records",
    ),
    "fcboardOrderStatus": MessageLookupByLibrary.simpleMessage("Order status"),
    "fcboardOrderStatusCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "fcboardOrderStatusCompleted": MessageLookupByLibrary.simpleMessage(
      "Completed",
    ),
    "fcboardOrderStatusOffset": MessageLookupByLibrary.simpleMessage("Offset"),
    "fcboardOrderStatusOpening": MessageLookupByLibrary.simpleMessage(
      "Activating",
    ),
    "fcboardOrderStatusPending": MessageLookupByLibrary.simpleMessage(
      "Pending payment",
    ),
    "fcboardOriginalPrice": MessageLookupByLibrary.simpleMessage(
      "Original price",
    ),
    "fcboardPackageAmount": MessageLookupByLibrary.simpleMessage(
      "Package amount",
    ),
    "fcboardPassword": MessageLookupByLibrary.simpleMessage("Password"),
    "fcboardPasswordChanged": MessageLookupByLibrary.simpleMessage(
      "Password changed successfully",
    ),
    "fcboardPasswordChangedRememberFailed": MessageLookupByLibrary.simpleMessage(
      "Password changed. Please enter your new password the next time you sign in.",
    ),
    "fcboardPayNow": MessageLookupByLibrary.simpleMessage("Pay now"),
    "fcboardPayableAmount": MessageLookupByLibrary.simpleMessage(
      "Payable amount",
    ),
    "fcboardPaymentCancelled": MessageLookupByLibrary.simpleMessage(
      "Payment cancelled",
    ),
    "fcboardPaymentComplete": MessageLookupByLibrary.simpleMessage(
      "Payment Complete",
    ),
    "fcboardPaymentCompleted": MessageLookupByLibrary.simpleMessage(
      "Payment completed!",
    ),
    "fcboardPaymentFailed": MessageLookupByLibrary.simpleMessage(
      "Payment failed",
    ),
    "fcboardPaymentGateway": MessageLookupByLibrary.simpleMessage(
      "Payment gateway",
    ),
    "fcboardPaymentInfo": MessageLookupByLibrary.simpleMessage(
      "Payment information",
    ),
    "fcboardPaymentInstructions1": MessageLookupByLibrary.simpleMessage(
      "1. Payment page has been opened automatically",
    ),
    "fcboardPaymentInstructions2": MessageLookupByLibrary.simpleMessage(
      "2. Please complete payment in your browser",
    ),
    "fcboardPaymentInstructions3": MessageLookupByLibrary.simpleMessage(
      "3. Return to app after payment, system will detect automatically",
    ),
    "fcboardPaymentLink": MessageLookupByLibrary.simpleMessage("Payment link"),
    "fcboardPaymentLinkCopied": MessageLookupByLibrary.simpleMessage(
      "Payment link copied to clipboard",
    ),
    "fcboardPaymentMethodVerified": MessageLookupByLibrary.simpleMessage(
      "Payment method verified",
    ),
    "fcboardPaymentMethodVerifiedPreparing":
        MessageLookupByLibrary.simpleMessage(
          "Payment method verified, preparing to redirect to payment page",
        ),
    "fcboardPaymentMethods": MessageLookupByLibrary.simpleMessage(
      "Payment methods",
    ),
    "fcboardPaymentPageAutoOpened": MessageLookupByLibrary.simpleMessage(
      "1. Payment page has been opened automatically",
    ),
    "fcboardPaymentPageOpenedCompleteAndReturn":
        MessageLookupByLibrary.simpleMessage(
          "Payment page opened, please complete payment and return to app",
        ),
    "fcboardPaymentPageOpenedInBrowser": MessageLookupByLibrary.simpleMessage(
      "Payment page opened in browser, please return to app after payment",
    ),
    "fcboardPaymentSuccess": MessageLookupByLibrary.simpleMessage(
      "Payment successful",
    ),
    "fcboardPaymentSuccessful": MessageLookupByLibrary.simpleMessage(
      "🎉 Payment successful!",
    ),
    "fcboardPendingOrdersHint": MessageLookupByLibrary.simpleMessage(
      "If you paid but it has not arrived, refresh the order status.",
    ),
    "fcboardPeriod": MessageLookupByLibrary.simpleMessage("Period"),
    "fcboardPlanBased": MessageLookupByLibrary.simpleMessage("Based on plan"),
    "fcboardPlanExpiryReminder": MessageLookupByLibrary.simpleMessage(
      "Plan expiry email reminder",
    ),
    "fcboardPlanInfo": MessageLookupByLibrary.simpleMessage("Plans"),
    "fcboardPlanName": MessageLookupByLibrary.simpleMessage("Plan name"),
    "fcboardPlanNotFound": MessageLookupByLibrary.simpleMessage(
      "Plan not found",
    ),
    "fcboardPlans": MessageLookupByLibrary.simpleMessage("Store"),
    "fcboardPleaseEnterGiftCardCode": MessageLookupByLibrary.simpleMessage(
      "Please enter gift card code",
    ),
    "fcboardPleaseSelectPaymentPeriod": MessageLookupByLibrary.simpleMessage(
      "Please select payment period",
    ),
    "fcboardPleaseWait": MessageLookupByLibrary.simpleMessage("Please wait"),
    "fcboardPoor": MessageLookupByLibrary.simpleMessage("Poor"),
    "fcboardPreparingImport": MessageLookupByLibrary.simpleMessage(
      "Preparing import",
    ),
    "fcboardPreparingPaymentPage": MessageLookupByLibrary.simpleMessage(
      "Preparing payment page, redirecting soon",
    ),
    "fcboardPrevious": MessageLookupByLibrary.simpleMessage("Previous"),
    "fcboardPriority": MessageLookupByLibrary.simpleMessage("Priority"),
    "fcboardProcessing": MessageLookupByLibrary.simpleMessage("Processing..."),
    "fcboardProductInfo": MessageLookupByLibrary.simpleMessage("Product info"),
    "fcboardProfessionalSupport": MessageLookupByLibrary.simpleMessage(
      "Professional support",
    ),
    "fcboardProfile": MessageLookupByLibrary.simpleMessage("Profile"),
    "fcboardProtectNetworkPrivacy": MessageLookupByLibrary.simpleMessage(
      "Protect your network privacy",
    ),
    "fcboardProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "fcboardProxyActualAddress": MessageLookupByLibrary.simpleMessage(
      "System address",
    ),
    "fcboardProxyClientSetting": MessageLookupByLibrary.simpleMessage(
      "Client setting",
    ),
    "fcboardProxyExpectedAddress": MessageLookupByLibrary.simpleMessage(
      "Expected address",
    ),
    "fcboardProxyListening": MessageLookupByLibrary.simpleMessage("Listening"),
    "fcboardProxyLocalPort": MessageLookupByLibrary.simpleMessage("Local port"),
    "fcboardProxyMode": MessageLookupByLibrary.simpleMessage("Proxy Mode"),
    "fcboardProxyModeDirectDescription": MessageLookupByLibrary.simpleMessage(
      "All traffic connects directly without proxy",
    ),
    "fcboardProxyModeGlobalDescription": MessageLookupByLibrary.simpleMessage(
      "Route all network traffic through the proxy (recommended when specific sites are inaccessible)",
    ),
    "fcboardProxyModeRuleDescription": MessageLookupByLibrary.simpleMessage(
      "Intelligently route traffic by destination region for acceleration (recommended)",
    ),
    "fcboardProxyNotListening": MessageLookupByLibrary.simpleMessage(
      "Not listening",
    ),
    "fcboardProxyRepairCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "The proxy core is not running and its stale system proxy has been stopped. Connect first, then run one-click repair.",
    ),
    "fcboardProxyRepairHelperFailed": MessageLookupByLibrary.simpleMessage(
      "TUN repair failed: Helper is unavailable or authorization was denied. Please check permissions and Helper service status.",
    ),
    "fcboardProxyRepairPortUnavailable": MessageLookupByLibrary.simpleMessage(
      "The local proxy port is not listening. Its stale system proxy has been stopped; reconnect to continue.",
    ),
    "fcboardProxyRepairTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection repair timed out. Reconnect; if it still fails, copy the runtime logs for diagnosis.",
    ),
    "fcboardProxyRepairVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "System proxy verification failed after repair; the IP or port still does not match.",
    ),
    "fcboardProxyRepairWriteFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to write the device system proxy settings.",
    ),
    "fcboardProxySelectionFailed": MessageLookupByLibrary.simpleMessage(
      "Node selection was not applied. Please select the node again.",
    ),
    "fcboardProxyStatusClientDisabled": MessageLookupByLibrary.simpleMessage(
      "The client system proxy setting is not enabled",
    ),
    "fcboardProxyStatusMismatch": MessageLookupByLibrary.simpleMessage(
      "The system proxy IP or port does not match the client",
    ),
    "fcboardProxyStatusPortUnavailable": MessageLookupByLibrary.simpleMessage(
      "The local proxy port is not listening",
    ),
    "fcboardProxyStatusReadFailed": MessageLookupByLibrary.simpleMessage(
      "Unable to read the system proxy status",
    ),
    "fcboardProxyStatusSource": MessageLookupByLibrary.simpleMessage(
      "System source",
    ),
    "fcboardProxyStatusStale": MessageLookupByLibrary.simpleMessage(
      "The core is stopped, but a stale system proxy is still enabled",
    ),
    "fcboardProxyStatusSystemDisabled": MessageLookupByLibrary.simpleMessage(
      "The device system proxy is not enabled",
    ),
    "fcboardProxyStatusTunActive": MessageLookupByLibrary.simpleMessage(
      "TUN is active; system proxy is not required",
    ),
    "fcboardPurchasePlan": MessageLookupByLibrary.simpleMessage(
      "Purchase plan",
    ),
    "fcboardPurchaseSubscription": MessageLookupByLibrary.simpleMessage(
      "Purchase subscription",
    ),
    "fcboardPurchaseSubscriptionToUse": MessageLookupByLibrary.simpleMessage(
      "Please purchase a subscription to use",
    ),
    "fcboardPurchaseTraffic": MessageLookupByLibrary.simpleMessage(
      "Purchase traffic",
    ),
    "fcboardQrAuthorizeConfirm": MessageLookupByLibrary.simpleMessage(
      "Allow sign-in",
    ),
    "fcboardQrAuthorizeFailed": MessageLookupByLibrary.simpleMessage(
      "Authorization failed. Please try again.",
    ),
    "fcboardQrAuthorizeMessage": MessageLookupByLibrary.simpleMessage(
      "Allow this computer or TV to sign in to your FastCat account?",
    ),
    "fcboardQrAuthorizeSuccess": MessageLookupByLibrary.simpleMessage(
      "Device sign-in approved",
    ),
    "fcboardQrAuthorizeTitle": MessageLookupByLibrary.simpleMessage(
      "Sign in on a new device",
    ),
    "fcboardQrExpired": MessageLookupByLibrary.simpleMessage("QR code expired"),
    "fcboardQrExpiredSemantics": MessageLookupByLibrary.simpleMessage(
      "QR code expired. Press Select to refresh it.",
    ),
    "fcboardQrExpiresIn": m23,
    "fcboardQrGenerating": MessageLookupByLibrary.simpleMessage(
      "Generating QR code…",
    ),
    "fcboardQrInvalidCode": MessageLookupByLibrary.simpleMessage(
      "Scan a valid FastCat sign-in QR code on your computer or TV",
    ),
    "fcboardQrLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load the QR code",
    ),
    "fcboardQrLogin": MessageLookupByLibrary.simpleMessage("QR Login"),
    "fcboardQrLoginDescription": MessageLookupByLibrary.simpleMessage(
      "Scan and confirm with a phone already signed in to FastCat",
    ),
    "fcboardQrLoginFailed": MessageLookupByLibrary.simpleMessage(
      "Login failed. Refresh the QR code.",
    ),
    "fcboardQrReadySemantics": m24,
    "fcboardQrRefresh": MessageLookupByLibrary.simpleMessage("Refresh QR code"),
    "fcboardQrRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Could not refresh the QR code. Try again later.",
    ),
    "fcboardQrScannerHint": MessageLookupByLibrary.simpleMessage(
      "Scan the sign-in QR code on your computer or TV\nPinch to zoom",
    ),
    "fcboardQrScannerTitle": MessageLookupByLibrary.simpleMessage(
      "Scan to sign in on a device",
    ),
    "fcboardQrUnavailable": MessageLookupByLibrary.simpleMessage(
      "QR code unavailable",
    ),
    "fcboardQuarterlyPayment": MessageLookupByLibrary.simpleMessage(
      "Quarterly",
    ),
    "fcboardRecharge": MessageLookupByLibrary.simpleMessage("Recharge"),
    "fcboardRechargeAmount": MessageLookupByLibrary.simpleMessage(
      "Recharge amount",
    ),
    "fcboardRechargeBalance": MessageLookupByLibrary.simpleMessage(
      "Recharge balance",
    ),
    "fcboardRechargeBalanceTip": MessageLookupByLibrary.simpleMessage(
      "The recharge amount will be added to your account balance.",
    ),
    "fcboardRechargeBonus": MessageLookupByLibrary.simpleMessage(
      "Recharge bonus",
    ),
    "fcboardRechargeNow": MessageLookupByLibrary.simpleMessage("Recharge now"),
    "fcboardRedeemFailed": MessageLookupByLibrary.simpleMessage(
      "Redeem failed",
    ),
    "fcboardRedeemFailedWithError": m25,
    "fcboardRedeemNow": MessageLookupByLibrary.simpleMessage("Redeem now"),
    "fcboardRedeemSuccess": MessageLookupByLibrary.simpleMessage(
      "Redeem successful",
    ),
    "fcboardRefresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "fcboardRefreshFailedHint": MessageLookupByLibrary.simpleMessage(
      "Subscription refresh failed, please refresh manually later",
    ),
    "fcboardRefreshStatus": MessageLookupByLibrary.simpleMessage(
      "Refresh status",
    ),
    "fcboardRefundAmount": MessageLookupByLibrary.simpleMessage(
      "Refund to wallet",
    ),
    "fcboardRegister": MessageLookupByLibrary.simpleMessage("Register"),
    "fcboardRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "Registration failed",
    ),
    "fcboardRegisterSuccess": MessageLookupByLibrary.simpleMessage(
      "Registration successful! Redirecting to login page...",
    ),
    "fcboardReleaseOfflineDevices": MessageLookupByLibrary.simpleMessage(
      "Release offline devices",
    ),
    "fcboardReleaseOfflineDevicesConfirm": MessageLookupByLibrary.simpleMessage(
      "This will remove offline devices that still occupy your device limit. Your current device will not be affected. Continue?",
    ),
    "fcboardReload": MessageLookupByLibrary.simpleMessage("Reload"),
    "fcboardReloadNodes": MessageLookupByLibrary.simpleMessage("Reload"),
    "fcboardRelogin": MessageLookupByLibrary.simpleMessage("Login Again"),
    "fcboardRemainingBalance": MessageLookupByLibrary.simpleMessage(
      "Remaining",
    ),
    "fcboardRememberPassword": MessageLookupByLibrary.simpleMessage(
      "Remember Password",
    ),
    "fcboardRenewPlan": MessageLookupByLibrary.simpleMessage("Renew plan"),
    "fcboardRenewToContinue": MessageLookupByLibrary.simpleMessage(
      "Please renew to continue using",
    ),
    "fcboardReopen": MessageLookupByLibrary.simpleMessage("Reopen"),
    "fcboardReopenPayment": MessageLookupByLibrary.simpleMessage(
      "Reopen Payment",
    ),
    "fcboardReopenPaymentPageTip": MessageLookupByLibrary.simpleMessage(
      "To reopen, click the \\\"Reopen\\\" button below",
    ),
    "fcboardRepairCompleted": MessageLookupByLibrary.simpleMessage(
      "Repair completed",
    ),
    "fcboardReplyFailedRetry": MessageLookupByLibrary.simpleMessage(
      "Reply failed. Please try again later.",
    ),
    "fcboardReplyHint": MessageLookupByLibrary.simpleMessage(
      "Enter a reply...",
    ),
    "fcboardResetCurrentPlanTraffic": MessageLookupByLibrary.simpleMessage(
      "Reset current plan traffic",
    ),
    "fcboardResetTraffic": MessageLookupByLibrary.simpleMessage(
      "Reset traffic",
    ),
    "fcboardResetTrafficByPlanCycle": MessageLookupByLibrary.simpleMessage(
      "Reset traffic by plan cycle",
    ),
    "fcboardResetTrafficConfirmContent": MessageLookupByLibrary.simpleMessage(
      "This will reset the used traffic, but will not extend the plan duration. Continue?",
    ),
    "fcboardResetTrafficDescription": MessageLookupByLibrary.simpleMessage(
      "Reset the current plan\'s data usage",
    ),
    "fcboardResetTrafficInDays": m26,
    "fcboardResetTrafficToday": MessageLookupByLibrary.simpleMessage(
      "Used traffic has been reset today",
    ),
    "fcboardRetry": MessageLookupByLibrary.simpleMessage("Retry"),
    "fcboardRetryGet": MessageLookupByLibrary.simpleMessage("Retry"),
    "fcboardReturn": MessageLookupByLibrary.simpleMessage("Return"),
    "fcboardReturnAfterPaymentAutoDetect": MessageLookupByLibrary.simpleMessage(
      "3. Return to app after payment, system will detect automatically",
    ),
    "fcboardRunDiagnosis": MessageLookupByLibrary.simpleMessage("Run check"),
    "fcboardRunningTime": m27,
    "fcboardScan": MessageLookupByLibrary.simpleMessage("Scan"),
    "fcboardSecureEncryption": MessageLookupByLibrary.simpleMessage(
      "Secure encryption",
    ),
    "fcboardSelectPaymentMethod": MessageLookupByLibrary.simpleMessage(
      "Select payment method",
    ),
    "fcboardSelectPaymentPeriod": MessageLookupByLibrary.simpleMessage(
      "Select payment period",
    ),
    "fcboardSelectPeriod": MessageLookupByLibrary.simpleMessage(
      "Please select purchase period",
    ),
    "fcboardSelectRechargeAmount": MessageLookupByLibrary.simpleMessage(
      "Select recharge amount",
    ),
    "fcboardSendVerificationCode": MessageLookupByLibrary.simpleMessage(
      "Send Verification Code",
    ),
    "fcboardServerError": MessageLookupByLibrary.simpleMessage("Server error"),
    "fcboardServerStatus": MessageLookupByLibrary.simpleMessage(
      "Server status",
    ),
    "fcboardServiceAvailableCount": m28,
    "fcboardServiceBackup": m29,
    "fcboardServiceCheckedAt": MessageLookupByLibrary.simpleMessage(
      "Checked at",
    ),
    "fcboardServiceCheckingEndpoints": MessageLookupByLibrary.simpleMessage(
      "Checking all endpoints",
    ),
    "fcboardServiceCircuitRemaining": m30,
    "fcboardServiceConnectionDegraded": MessageLookupByLibrary.simpleMessage(
      "Unstable",
    ),
    "fcboardServiceDegradedTooltip": MessageLookupByLibrary.simpleMessage(
      "A business request failed. The client is checking the local network and business gateways.",
    ),
    "fcboardServiceInUse": MessageLookupByLibrary.simpleMessage("In use"),
    "fcboardServiceLatency": m31,
    "fcboardServiceNetworkRestricted": MessageLookupByLibrary.simpleMessage(
      "Restricted",
    ),
    "fcboardServiceNetworkRestrictedTooltip": MessageLookupByLibrary.simpleMessage(
      "A network or proxy connection issue is temporarily preventing access to the service. Try switching nodes. If the issue persists, check your Wi-Fi, mobile data, or DNS settings, or run network diagnostics.",
    ),
    "fcboardServiceNoNetwork": MessageLookupByLibrary.simpleMessage(
      "No network",
    ),
    "fcboardServiceNoNetworkTooltip": MessageLookupByLibrary.simpleMessage(
      "This device has no usable network connection, so the proxy cannot work either. Check Wi-Fi, mobile data, or Ethernet.",
    ),
    "fcboardServiceOfflineCacheMode": MessageLookupByLibrary.simpleMessage(
      "Cached mode",
    ),
    "fcboardServiceOfflineCacheTooltip": MessageLookupByLibrary.simpleMessage(
      "The local internet connection is working, but the business service is temporarily unreachable. The proxy can continue using cached subscriptions and nodes, while login, plans, and payments may be unavailable. Offline cache mode ends automatically after recovery.",
    ),
    "fcboardServicePrimary": MessageLookupByLibrary.simpleMessage("Primary"),
    "fcboardServiceRecovering": MessageLookupByLibrary.simpleMessage(
      "Recovering",
    ),
    "fcboardServiceRecoveringTooltip": MessageLookupByLibrary.simpleMessage(
      "The network has recovered. The client is confirming business gateway availability.",
    ),
    "fcboardServiceRecoveryProgress": m32,
    "fcboardServiceStateCircuitOpen": MessageLookupByLibrary.simpleMessage(
      "Circuit open",
    ),
    "fcboardServiceStateHealthy": MessageLookupByLibrary.simpleMessage(
      "Healthy",
    ),
    "fcboardServiceStateRecovering": MessageLookupByLibrary.simpleMessage(
      "Confirming recovery",
    ),
    "fcboardServiceStateServerError": MessageLookupByLibrary.simpleMessage(
      "Service error",
    ),
    "fcboardServiceStateTimeout": MessageLookupByLibrary.simpleMessage(
      "Connection timed out",
    ),
    "fcboardServiceStateUnavailable": MessageLookupByLibrary.simpleMessage(
      "Unavailable",
    ),
    "fcboardServiceStateUnknown": MessageLookupByLibrary.simpleMessage(
      "Not checked",
    ),
    "fcboardServiceStateUnreachable": MessageLookupByLibrary.simpleMessage(
      "Unreachable",
    ),
    "fcboardServiceStatusSource": MessageLookupByLibrary.simpleMessage(
      "Status source",
    ),
    "fcboardServiceStatusUnavailable": MessageLookupByLibrary.simpleMessage(
      "Detailed status is temporarily unavailable",
    ),
    "fcboardServiceStatusUnsupported": MessageLookupByLibrary.simpleMessage(
      "This gateway version does not support detailed checks",
    ),
    "fcboardSetup": MessageLookupByLibrary.simpleMessage("Setup"),
    "fcboardSignedConfigUnavailable": MessageLookupByLibrary.simpleMessage(
      "No valid fastcat-config-v2 signed configuration. Check the network, OSS file and signing public key.",
    ),
    "fcboardSixMonthCycle": MessageLookupByLibrary.simpleMessage(
      "6-month cycle",
    ),
    "fcboardSmartLatencyStarted": MessageLookupByLibrary.simpleMessage(
      "Smart latency test started",
    ),
    "fcboardSmartRouting": MessageLookupByLibrary.simpleMessage(
      "Smart routing",
    ),
    "fcboardSoftwareSettings": MessageLookupByLibrary.simpleMessage(
      "Software settings",
    ),
    "fcboardSpeedLimit": MessageLookupByLibrary.simpleMessage("Speed"),
    "fcboardStartNewPeriod": MessageLookupByLibrary.simpleMessage(
      "Start next traffic period",
    ),
    "fcboardStartProxy": MessageLookupByLibrary.simpleMessage("Start Proxy"),
    "fcboardStartup": MessageLookupByLibrary.simpleMessage("Startup"),
    "fcboardStartupDescription": MessageLookupByLibrary.simpleMessage(
      "Launch at startup and connect to the proxy automatically",
    ),
    "fcboardStop": MessageLookupByLibrary.simpleMessage("Stop"),
    "fcboardStopProxy": MessageLookupByLibrary.simpleMessage("Stop Proxy"),
    "fcboardStreamingAccessible": MessageLookupByLibrary.simpleMessage(
      "Accessible",
    ),
    "fcboardStreamingAccessibleCount": MessageLookupByLibrary.simpleMessage(
      "Accessible services",
    ),
    "fcboardStreamingBlocked": MessageLookupByLibrary.simpleMessage(
      "IP blocked by service",
    ),
    "fcboardStreamingCancelled": MessageLookupByLibrary.simpleMessage(
      "Cancelled",
    ),
    "fcboardStreamingCheck": MessageLookupByLibrary.simpleMessage(
      "Streaming & AI check",
    ),
    "fcboardStreamingCheckSubtitle": MessageLookupByLibrary.simpleMessage(
      "Check common streaming and AI services through the current node",
    ),
    "fcboardStreamingChecking": MessageLookupByLibrary.simpleMessage(
      "Checking…",
    ),
    "fcboardStreamingConnectFirst": MessageLookupByLibrary.simpleMessage(
      "Connect the VPN first. Streaming and AI checks must run through the current node.",
    ),
    "fcboardStreamingConnected": MessageLookupByLibrary.simpleMessage(
      "VPN connected",
    ),
    "fcboardStreamingCopyReport": MessageLookupByLibrary.simpleMessage(
      "Copy report",
    ),
    "fcboardStreamingCurrentNode": MessageLookupByLibrary.simpleMessage(
      "Current node",
    ),
    "fcboardStreamingDisclaimer": MessageLookupByLibrary.simpleMessage(
      "Results are based on service-endpoint and public-page access through the current node and are for reference only. Service policies, account regions, sign-in status, and licensing restrictions may affect actual use.",
    ),
    "fcboardStreamingDisconnected": MessageLookupByLibrary.simpleMessage(
      "The VPN disconnected. These results are no longer valid.",
    ),
    "fcboardStreamingError": MessageLookupByLibrary.simpleMessage(
      "Check failed",
    ),
    "fcboardStreamingExitRegion": MessageLookupByLibrary.simpleMessage(
      "Exit region",
    ),
    "fcboardStreamingNodeChanged": MessageLookupByLibrary.simpleMessage(
      "The node changed during the check. Run the check again.",
    ),
    "fcboardStreamingNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "The current node is temporarily unavailable. Try again shortly.",
    ),
    "fcboardStreamingNotConnected": MessageLookupByLibrary.simpleMessage(
      "VPN not connected",
    ),
    "fcboardStreamingPartiallyAccessible": MessageLookupByLibrary.simpleMessage(
      "Partially available",
    ),
    "fcboardStreamingProgress": MessageLookupByLibrary.simpleMessage(
      "Progress",
    ),
    "fcboardStreamingReportCopied": MessageLookupByLibrary.simpleMessage(
      "Streaming and AI check report copied",
    ),
    "fcboardStreamingReportDetail": MessageLookupByLibrary.simpleMessage(
      "Evidence",
    ),
    "fcboardStreamingReportSystem": MessageLookupByLibrary.simpleMessage(
      "System",
    ),
    "fcboardStreamingReportTime": MessageLookupByLibrary.simpleMessage(
      "Checked at",
    ),
    "fcboardStreamingReportTitle": MessageLookupByLibrary.simpleMessage(
      "FastCat Streaming & AI Check Report",
    ),
    "fcboardStreamingReportVersion": MessageLookupByLibrary.simpleMessage(
      "Client version",
    ),
    "fcboardStreamingRestricted": MessageLookupByLibrary.simpleMessage(
      "Region restricted",
    ),
    "fcboardStreamingResults": MessageLookupByLibrary.simpleMessage("Results"),
    "fcboardStreamingRetest": MessageLookupByLibrary.simpleMessage(
      "Check again",
    ),
    "fcboardStreamingStart": MessageLookupByLibrary.simpleMessage(
      "Start check",
    ),
    "fcboardStreamingSummary": MessageLookupByLibrary.simpleMessage("Summary"),
    "fcboardStreamingSummaryAccessible": MessageLookupByLibrary.simpleMessage(
      "Confirmed available",
    ),
    "fcboardStreamingSummaryInconclusive": MessageLookupByLibrary.simpleMessage(
      "Error/inconclusive",
    ),
    "fcboardStreamingSummaryPartial": MessageLookupByLibrary.simpleMessage(
      "Partially available",
    ),
    "fcboardStreamingSummaryRestricted": MessageLookupByLibrary.simpleMessage(
      "Restricted/unavailable",
    ),
    "fcboardStreamingSummaryVerification": MessageLookupByLibrary.simpleMessage(
      "Verification required",
    ),
    "fcboardStreamingTimeout": MessageLookupByLibrary.simpleMessage(
      "Timed out",
    ),
    "fcboardStreamingUnavailable": MessageLookupByLibrary.simpleMessage(
      "Unavailable",
    ),
    "fcboardStreamingUncertain": MessageLookupByLibrary.simpleMessage(
      "Unable to confirm",
    ),
    "fcboardStreamingUnknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "fcboardStreamingVerificationRequired":
        MessageLookupByLibrary.simpleMessage("Browser verification required"),
    "fcboardStreamingVisit": MessageLookupByLibrary.simpleMessage("Visit"),
    "fcboardSubmitOrder": MessageLookupByLibrary.simpleMessage("Submit order"),
    "fcboardSubmitTicket": MessageLookupByLibrary.simpleMessage(
      "Submit ticket",
    ),
    "fcboardSubmitting": MessageLookupByLibrary.simpleMessage("Submitting..."),
    "fcboardSubscription": MessageLookupByLibrary.simpleMessage("Subscription"),
    "fcboardSubscriptionCopied": MessageLookupByLibrary.simpleMessage(
      "Subscription link copied to clipboard",
    ),
    "fcboardSubscriptionExpired": MessageLookupByLibrary.simpleMessage(
      "Subscription expired",
    ),
    "fcboardSubscriptionHasExpired": MessageLookupByLibrary.simpleMessage(
      "Subscription has expired",
    ),
    "fcboardSubscriptionHealth": MessageLookupByLibrary.simpleMessage(
      "Subscription status",
    ),
    "fcboardSubscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "Subscription information",
    ),
    "fcboardSubscriptionLink": MessageLookupByLibrary.simpleMessage(
      "Subscription link",
    ),
    "fcboardSubscriptionLinkCopied": MessageLookupByLibrary.simpleMessage(
      "Subscription link copied to clipboard",
    ),
    "fcboardSubscriptionPurchase": MessageLookupByLibrary.simpleMessage(
      "Subscription purchase",
    ),
    "fcboardSubscriptionSlowUsingCache": MessageLookupByLibrary.simpleMessage(
      "Server response is slow; using cached data",
    ),
    "fcboardSubscriptionStatus": MessageLookupByLibrary.simpleMessage(
      "Subscription status",
    ),
    "fcboardSurplusAmount": MessageLookupByLibrary.simpleMessage(
      "Surplus amount",
    ),
    "fcboardSwitch": MessageLookupByLibrary.simpleMessage("Switch"),
    "fcboardSyncingSubscription": MessageLookupByLibrary.simpleMessage(
      "Syncing account subscription...",
    ),
    "fcboardTestCurrentNode": MessageLookupByLibrary.simpleMessage(
      "Test current node",
    ),
    "fcboardTestLatency": MessageLookupByLibrary.simpleMessage("Test latency"),
    "fcboardTesting": MessageLookupByLibrary.simpleMessage("Testing"),
    "fcboardThirtySixMonthCycle": MessageLookupByLibrary.simpleMessage(
      "36-month cycle",
    ),
    "fcboardThreeMonthCycle": MessageLookupByLibrary.simpleMessage(
      "3-month cycle",
    ),
    "fcboardThreeYearPayment": MessageLookupByLibrary.simpleMessage(
      "Three-year",
    ),
    "fcboardTicketClosed": MessageLookupByLibrary.simpleMessage("Closed"),
    "fcboardTicketClosedMessage": MessageLookupByLibrary.simpleMessage(
      "Ticket closed",
    ),
    "fcboardTicketDescription": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "fcboardTicketDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Describe your issue in detail",
    ),
    "fcboardTicketDetails": MessageLookupByLibrary.simpleMessage(
      "Ticket details",
    ),
    "fcboardTicketPendingProcessing": MessageLookupByLibrary.simpleMessage(
      "Pending support",
    ),
    "fcboardTicketPendingReply": MessageLookupByLibrary.simpleMessage(
      "Pending reply",
    ),
    "fcboardTicketReplied": MessageLookupByLibrary.simpleMessage("Replied"),
    "fcboardTicketTitle": MessageLookupByLibrary.simpleMessage("Ticket title"),
    "fcboardTicketTitleHint": MessageLookupByLibrary.simpleMessage(
      "Enter ticket title",
    ),
    "fcboardTimeout": MessageLookupByLibrary.simpleMessage("Timeout"),
    "fcboardTokenExpiredContent": MessageLookupByLibrary.simpleMessage(
      "Your login session has expired. Please login again to continue.",
    ),
    "fcboardTokenExpiredTitle": MessageLookupByLibrary.simpleMessage(
      "Login Expired",
    ),
    "fcboardToolsSettings": MessageLookupByLibrary.simpleMessage(
      "Tools & settings",
    ),
    "fcboardTotal": MessageLookupByLibrary.simpleMessage("Total"),
    "fcboardTotalTraffic": MessageLookupByLibrary.simpleMessage("Total"),
    "fcboardTraffic": MessageLookupByLibrary.simpleMessage("Traffic"),
    "fcboardTrafficDetails": MessageLookupByLibrary.simpleMessage(
      "Traffic details",
    ),
    "fcboardTrafficExhausted": MessageLookupByLibrary.simpleMessage(
      "Traffic exhausted",
    ),
    "fcboardTrafficExhaustedRenewConfirmContent":
        MessageLookupByLibrary.simpleMessage(
          "Renewing the plan will not reset traffic immediately. To use service right away, reset traffic or switch plans. Continue?",
        ),
    "fcboardTrafficLogHint": MessageLookupByLibrary.simpleMessage(
      "Only showing traffic data from the last 30 days",
    ),
    "fcboardTrafficReminder": MessageLookupByLibrary.simpleMessage(
      "Traffic usage email reminder",
    ),
    "fcboardTrafficUsedUp": MessageLookupByLibrary.simpleMessage(
      "Traffic used up",
    ),
    "fcboardTunAllTraffic": MessageLookupByLibrary.simpleMessage(
      "All-traffic proxy",
    ),
    "fcboardTunAllTrafficDescription": MessageLookupByLibrary.simpleMessage(
      "Captures traffic from all apps without separate configuration.",
    ),
    "fcboardTunEnabled": MessageLookupByLibrary.simpleMessage("TUN enabled"),
    "fcboardTunGlobalRecommendation": MessageLookupByLibrary.simpleMessage(
      "Fallback: Global + TUN when rules mode does not work as expected",
    ),
    "fcboardTunModeDescription": MessageLookupByLibrary.simpleMessage(
      "TUN mode uses a virtual network interface to proxy application traffic more completely.",
    ),
    "fcboardTunModeTitle": MessageLookupByLibrary.simpleMessage("TUN mode"),
    "fcboardTunPerformance": MessageLookupByLibrary.simpleMessage(
      "Performance optimization",
    ),
    "fcboardTunPerformanceDescription": MessageLookupByLibrary.simpleMessage(
      "Reduces proxy layers to improve network speed.",
    ),
    "fcboardTunRecommendedUsage": MessageLookupByLibrary.simpleMessage(
      "Recommended usage",
    ),
    "fcboardTunRuleRecommendation": MessageLookupByLibrary.simpleMessage(
      "Daily use: Rules + TUN for smart routing and best performance",
    ),
    "fcboardTunTransparentProxy": MessageLookupByLibrary.simpleMessage(
      "Transparent proxy",
    ),
    "fcboardTunTransparentProxyDescription":
        MessageLookupByLibrary.simpleMessage(
          "Apps use the proxy without extra setup for better compatibility.",
        ),
    "fcboardTwelveMonthCycle": MessageLookupByLibrary.simpleMessage(
      "12-month cycle",
    ),
    "fcboardTwentyFourMonthCycle": MessageLookupByLibrary.simpleMessage(
      "24-month cycle",
    ),
    "fcboardTwoYearPayment": MessageLookupByLibrary.simpleMessage("Two-year"),
    "fcboardUnauthorizedAccess": MessageLookupByLibrary.simpleMessage(
      "Unauthorized access, please login first",
    ),
    "fcboardUnknownErrorRetry": MessageLookupByLibrary.simpleMessage(
      "Unknown error, please retry",
    ),
    "fcboardUnknownPeriod": MessageLookupByLibrary.simpleMessage(
      "Unknown period",
    ),
    "fcboardUnknownPlan": MessageLookupByLibrary.simpleMessage("Unknown plan"),
    "fcboardUnknownUser": MessageLookupByLibrary.simpleMessage("Unknown User"),
    "fcboardUnlimited": MessageLookupByLibrary.simpleMessage("Unlimited"),
    "fcboardUnlimitedSpeed": MessageLookupByLibrary.simpleMessage(
      "Unlimited speed",
    ),
    "fcboardUnselected": MessageLookupByLibrary.simpleMessage("Unselected"),
    "fcboardUnsupportedCouponType": MessageLookupByLibrary.simpleMessage(
      "Unsupported coupon type",
    ),
    "fcboardUpdateContent": MessageLookupByLibrary.simpleMessage(
      "Update content:",
    ),
    "fcboardUpdateLater": MessageLookupByLibrary.simpleMessage("Update Later"),
    "fcboardUpdateNodes": MessageLookupByLibrary.simpleMessage("Update nodes"),
    "fcboardUpdateNow": MessageLookupByLibrary.simpleMessage("Update Now"),
    "fcboardUpdateSubscriptionRegularly": MessageLookupByLibrary.simpleMessage(
      "Update subscription regularly to get latest nodes",
    ),
    "fcboardUploadImage": MessageLookupByLibrary.simpleMessage("Upload image"),
    "fcboardUsageInstructions": MessageLookupByLibrary.simpleMessage(
      "Usage instructions",
    ),
    "fcboardUseBalance": MessageLookupByLibrary.simpleMessage("Use balance"),
    "fcboardUsed": MessageLookupByLibrary.simpleMessage("Used"),
    "fcboardUsedTraffic": MessageLookupByLibrary.simpleMessage("Used"),
    "fcboardValidatingConfigFormat": MessageLookupByLibrary.simpleMessage(
      "Validating configuration format",
    ),
    "fcboardValidationFailed": MessageLookupByLibrary.simpleMessage(
      "Validation failed",
    ),
    "fcboardValidityPeriod": MessageLookupByLibrary.simpleMessage("Expires"),
    "fcboardVerify": MessageLookupByLibrary.simpleMessage("Verify"),
    "fcboardVeryPoor": MessageLookupByLibrary.simpleMessage("Very poor"),
    "fcboardWaitingForPayment": MessageLookupByLibrary.simpleMessage(
      "Waiting for payment",
    ),
    "fcboardWaitingPaymentCompletion": MessageLookupByLibrary.simpleMessage(
      "Waiting for payment completion",
    ),
    "fcboardWalletBalance": MessageLookupByLibrary.simpleMessage(
      "Wallet balance",
    ),
    "fcboardWithdrawAmount": MessageLookupByLibrary.simpleMessage("Amount"),
    "fcboardWithdrawAmountExceeded": m33,
    "fcboardYearlyPayment": MessageLookupByLibrary.simpleMessage("Yearly"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Fidelity"),
    "file": MessageLookupByLibrary.simpleMessage("File"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("Directly upload profile"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "The file has been modified. Do you want to save the changes?",
    ),
    "fillInfoToRegister": MessageLookupByLibrary.simpleMessage(
      "Please fill in the following information to complete registration",
    ),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Filter system app",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Find process"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "There is a certain performance loss after opening",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("FontFamily"),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("Forgot Password"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("Four columns"),
    "friendInviteReward": MessageLookupByLibrary.simpleMessage(
      "Earn commission when your invited friends spend",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("FruitSalad"),
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "generalDesc": MessageLookupByLibrary.simpleMessage(
      "Modify general settings",
    ),
    "generateInviteCode": MessageLookupByLibrary.simpleMessage("New code"),
    "generatingInviteCode": MessageLookupByLibrary.simpleMessage(
      "Generating invite code...",
    ),
    "geoData": MessageLookupByLibrary.simpleMessage("GeoData"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Geo Low Memory Mode",
    ),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Enabling will use the Geo low memory loader",
    ),
    "geoipCode": MessageLookupByLibrary.simpleMessage("Geoip code"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage(
      "Get original rules",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Global Proxy"),
    "go": MessageLookupByLibrary.simpleMessage("Go"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Go to download"),
    "goToWeb": MessageLookupByLibrary.simpleMessage("Go to Web"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Do you want to cache the changes?",
    ),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("Add Hosts"),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("Hotkey conflict"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Hotkey Management",
    ),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "Use keyboard to control applications",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("Hours"),
    "iUnderstand": MessageLookupByLibrary.simpleMessage("I Understand"),
    "icon": MessageLookupByLibrary.simpleMessage("Icon"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage(
      "Icon configuration",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Icon style"),
    "import": MessageLookupByLibrary.simpleMessage("Import"),
    "importFile": MessageLookupByLibrary.simpleMessage("Import from file"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "importUrl": MessageLookupByLibrary.simpleMessage("Import from URL"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Long term effective"),
    "init": MessageLookupByLibrary.simpleMessage("Init"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "Please enter the correct hotkey",
    ),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage(
      "Intelligent selection",
    ),
    "internet": MessageLookupByLibrary.simpleMessage("Internet"),
    "interval": MessageLookupByLibrary.simpleMessage("Interval"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Intranet IP"),
    "invalidTransferAmount": MessageLookupByLibrary.simpleMessage(
      "Please enter valid transfer amount",
    ),
    "invite": MessageLookupByLibrary.simpleMessage("Invite"),
    "inviteCode": MessageLookupByLibrary.simpleMessage("Invite Code"),
    "inviteCodeGenFailed": MessageLookupByLibrary.simpleMessage(
      "Invite code generation failed",
    ),
    "inviteCodeGenerated": MessageLookupByLibrary.simpleMessage(
      "Invite code generated",
    ),
    "inviteCodeOptional": MessageLookupByLibrary.simpleMessage(
      "Invite Code (optional)",
    ),
    "inviteCodeRequired": MessageLookupByLibrary.simpleMessage(
      "Invite Code Required",
    ),
    "inviteCodeRequiredMessage": MessageLookupByLibrary.simpleMessage(
      "Registration requires an invite code. Please contact a registered user to get an invite code before registering.",
    ),
    "inviteLinkCopied": MessageLookupByLibrary.simpleMessage(
      "Invite link copied, share with friends",
    ),
    "inviteRegisterReward": MessageLookupByLibrary.simpleMessage(
      "Invite friends to register and subscribe to earn commission",
    ),
    "inviteRules": MessageLookupByLibrary.simpleMessage("Invite Rules"),
    "inviteStats": MessageLookupByLibrary.simpleMessage("Invite Stats"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("Ipcidr"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "When turned on it will be able to receive IPv6 traffic",
    ),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "Allow IPv6 inbound",
    ),
    "just": MessageLookupByLibrary.simpleMessage("Just"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Tcp keep alive interval",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Key"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "layout": MessageLookupByLibrary.simpleMessage("Layout"),
    "light": MessageLookupByLibrary.simpleMessage("Light"),
    "list": MessageLookupByLibrary.simpleMessage("List"),
    "listen": MessageLookupByLibrary.simpleMessage("Listen"),
    "loadMore": MessageLookupByLibrary.simpleMessage("Load More"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading..."),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup local data to local",
    ),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Recovery data from file",
    ),
    "logLevel": MessageLookupByLibrary.simpleMessage("LogLevel"),
    "logcat": MessageLookupByLibrary.simpleMessage("Logcat"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "When enabled, Logs will appear in the root menu",
    ),
    "loggedOutSuccess": MessageLookupByLibrary.simpleMessage("Signed out"),
    "loginNow": MessageLookupByLibrary.simpleMessage("Login Now"),
    "logout": MessageLookupByLibrary.simpleMessage("Sign out"),
    "logoutConfirmMsg": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to sign out? You need to sign in again.",
    ),
    "logoutFailed": m34,
    "logs": MessageLookupByLibrary.simpleMessage("Logs"),
    "logsCleared": MessageLookupByLibrary.simpleMessage(
      "Logs and request records cleared",
    ),
    "logsDesc": MessageLookupByLibrary.simpleMessage("Log capture records"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Logs test"),
    "loopback": MessageLookupByLibrary.simpleMessage("Loopback unlock tool"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage(
      "Used for UWP loopback unlocking",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("Loose"),
    "macTunFirstAuthorization": MessageLookupByLibrary.simpleMessage(
      "Administrator approval is required the first time you enable TUN.",
    ),
    "maxTransferable": m35,
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Memory info"),
    "messageTest": MessageLookupByLibrary.simpleMessage("Message test"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "This is a message.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Min"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("Minimize on exit"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "Modify the default system exit event",
    ),
    "minutes": MessageLookupByLibrary.simpleMessage("Minutes"),
    "mixedPort": MessageLookupByLibrary.simpleMessage("Mixed Port"),
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "months": MessageLookupByLibrary.simpleMessage("Months"),
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "myInviteQr": MessageLookupByLibrary.simpleMessage("My Invite QR"),
    "name": MessageLookupByLibrary.simpleMessage("Name"),
    "nameSort": MessageLookupByLibrary.simpleMessage("Sort by name"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Nameserver"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "For resolving domain",
    ),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage(
      "Nameserver policy",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Specify the corresponding nameserver policy",
    ),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "networkDesc": MessageLookupByLibrary.simpleMessage(
      "Modify network-related settings",
    ),
    "networkDetection": MessageLookupByLibrary.simpleMessage(
      "Network detection",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Network speed"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Neutral"),
    "newMessageFromSupport": MessageLookupByLibrary.simpleMessage(
      "New message from support",
    ),
    "newPassword": MessageLookupByLibrary.simpleMessage("New Password"),
    "noCommissionRecord": MessageLookupByLibrary.simpleMessage(
      "No commission records",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("No data"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("No HotKey"),
    "noIcon": MessageLookupByLibrary.simpleMessage("None"),
    "noInfo": MessageLookupByLibrary.simpleMessage("No info"),
    "noInvitationData": MessageLookupByLibrary.simpleMessage(
      "No invitation data",
    ),
    "noInviteCode": MessageLookupByLibrary.simpleMessage("No invite code"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("No more info"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("No network"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("No network APP"),
    "noProxy": MessageLookupByLibrary.simpleMessage("No proxy"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Please create a profile or add a valid profile",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("No resolve IP"),
    "nodeSelection": MessageLookupByLibrary.simpleMessage("Node Selection"),
    "none": MessageLookupByLibrary.simpleMessage("none"),
    "notConnected": MessageLookupByLibrary.simpleMessage("Not connected"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "The current proxy group cannot be selected.",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "No profile, Please add a profile",
    ),
    "nullTip": m36,
    "numberTip": m37,
    "officialWebsite": MessageLookupByLibrary.simpleMessage("Website"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("One column"),
    "onlineSupport": MessageLookupByLibrary.simpleMessage("Support"),
    "onlineSupportAddMore": MessageLookupByLibrary.simpleMessage("Add More"),
    "onlineSupportApiConfigNotFound": MessageLookupByLibrary.simpleMessage(
      "Online support API configuration not found, please check configuration",
    ),
    "onlineSupportCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "onlineSupportClearHistory": MessageLookupByLibrary.simpleMessage(
      "Clear history",
    ),
    "onlineSupportClearHistoryConfirm": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to clear all chat history? This action cannot be undone.",
    ),
    "onlineSupportClickToSelect": MessageLookupByLibrary.simpleMessage(
      "Click to select images",
    ),
    "onlineSupportConfirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "onlineSupportConnected": MessageLookupByLibrary.simpleMessage(
      "Successfully connected to support system",
    ),
    "onlineSupportConnecting": MessageLookupByLibrary.simpleMessage(
      "Connecting...",
    ),
    "onlineSupportConnectionError": MessageLookupByLibrary.simpleMessage(
      "Connection error",
    ),
    "onlineSupportDisconnected": MessageLookupByLibrary.simpleMessage(
      "Disconnected",
    ),
    "onlineSupportGetMessagesFailed": m38,
    "onlineSupportInputHint": MessageLookupByLibrary.simpleMessage(
      "Please enter your question...",
    ),
    "onlineSupportNoMessages": MessageLookupByLibrary.simpleMessage(
      "No messages yet, send a message to start consultation",
    ),
    "onlineSupportSelectImages": MessageLookupByLibrary.simpleMessage(
      "Select Images",
    ),
    "onlineSupportSelectImagesFailed": m39,
    "onlineSupportSend": MessageLookupByLibrary.simpleMessage("Send"),
    "onlineSupportSendImage": MessageLookupByLibrary.simpleMessage(
      "Send image",
    ),
    "onlineSupportSendMessageFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to send message: Unable to get authentication token",
    ),
    "onlineSupportSupportedFormats": MessageLookupByLibrary.simpleMessage(
      "Supports JPG, PNG, GIF, WebP, BMP\nMax 10MB",
    ),
    "onlineSupportTitle": MessageLookupByLibrary.simpleMessage(
      "Online Support",
    ),
    "onlineSupportTokenNotFound": MessageLookupByLibrary.simpleMessage(
      "Authentication token not found",
    ),
    "onlineSupportUnsupportedHttpMethod": m40,
    "onlineSupportUploadFailed": m41,
    "onlineSupportWebSocketConfigNotFound": MessageLookupByLibrary.simpleMessage(
      "Online support WebSocket configuration not found, please check configuration",
    ),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Icon"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage(
      "Only third-party apps",
    ),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Only statistics proxy",
    ),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "When turned on, only statistics proxy traffic",
    ),
    "openWebFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to open web, please visit manually",
    ),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "orderAmount": m42,
    "orderNumber": m43,
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "otherContributors": MessageLookupByLibrary.simpleMessage(
      "Other contributors",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Outbound mode"),
    "override": MessageLookupByLibrary.simpleMessage("Override"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage(
      "Override Proxy related config",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("DNS override"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Turning it on will override the DNS options in the profile",
    ),
    "overrideInvalidTip": MessageLookupByLibrary.simpleMessage(
      "Does not take effect in script mode",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage(
      "Override the original rule",
    ),
    "pageNumber": m44,
    "palette": MessageLookupByLibrary.simpleMessage("Palette"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordMin8Chars": MessageLookupByLibrary.simpleMessage(
      "Password must be at least 8 characters",
    ),
    "passwordMinLength": MessageLookupByLibrary.simpleMessage(
      "Password must be at least 6 characters",
    ),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
    "passwordResetFailed": MessageLookupByLibrary.simpleMessage(
      "Password reset failed",
    ),
    "passwordResetSuccessful": MessageLookupByLibrary.simpleMessage(
      "Password reset successful! Please login with your new password",
    ),
    "passwordsDoNotMatch": MessageLookupByLibrary.simpleMessage(
      "Passwords do not match",
    ),
    "paste": MessageLookupByLibrary.simpleMessage("Paste"),
    "pendingCommission": MessageLookupByLibrary.simpleMessage("Pending"),
    "pendingCommissionTooltipCommissionBalance":
        MessageLookupByLibrary.simpleMessage(
          "Commissions are automatically confirmed three days after your friend places an order and added to the commission balance.",
        ),
    "pendingCommissionTooltipWalletBalance": MessageLookupByLibrary.simpleMessage(
      "Commissions are automatically confirmed three days after your friend places an order and added to the wallet balance.",
    ),
    "plans": MessageLookupByLibrary.simpleMessage("Plans"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Please bind WebDAV",
    ),
    "pleaseConfirmNewPassword": MessageLookupByLibrary.simpleMessage(
      "Please re-enter new password",
    ),
    "pleaseConfirmPassword": MessageLookupByLibrary.simpleMessage(
      "Please confirm password",
    ),
    "pleaseEnterAtLeast8CharsPassword": MessageLookupByLibrary.simpleMessage(
      "At least 8 characters",
    ),
    "pleaseEnterEmail": MessageLookupByLibrary.simpleMessage(
      "Please enter email address",
    ),
    "pleaseEnterEmailAddress": MessageLookupByLibrary.simpleMessage(
      "Please enter email address",
    ),
    "pleaseEnterEmailVerificationCode": MessageLookupByLibrary.simpleMessage(
      "Please enter email verification code",
    ),
    "pleaseEnterInviteCode": MessageLookupByLibrary.simpleMessage(
      "Please enter invite code",
    ),
    "pleaseEnterNewPassword": MessageLookupByLibrary.simpleMessage(
      "Please enter new password",
    ),
    "pleaseEnterPassword": MessageLookupByLibrary.simpleMessage(
      "Please enter password",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Please enter a script name",
    ),
    "pleaseEnterValidEmail": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid email address",
    ),
    "pleaseEnterValidEmailAddress": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid email address",
    ),
    "pleaseEnterValidVerificationCode": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid verification code",
    ),
    "pleaseEnterVerificationCode": MessageLookupByLibrary.simpleMessage(
      "Please enter email verification code",
    ),
    "pleaseEnterWithdrawAccount": MessageLookupByLibrary.simpleMessage(
      "Enter account",
    ),
    "pleaseEnterYourEmailAddress": MessageLookupByLibrary.simpleMessage(
      "Please enter your email address",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "Please enter the admin password",
    ),
    "pleaseReEnterPassword": MessageLookupByLibrary.simpleMessage(
      "Please re-enter password",
    ),
    "pleaseSelectWithdrawMethod": MessageLookupByLibrary.simpleMessage(
      "Select method",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage(
      "Please upload file",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Please upload a valid QR code",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Please enter a different port",
    ),
    "portTip": m45,
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "Prioritize the use of DOH\'s http/3",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "Please press the keyboard.",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Preview"),
    "profile": MessageLookupByLibrary.simpleMessage("Profile"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please input a valid interval time format",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Please enter the auto update interval time",
        ),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "The profile has been modified. Do you want to disable auto update?",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input the profile name",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "profile parse error",
    ),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input a valid profile URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Please input the profile URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Profiles sort"),
    "project": MessageLookupByLibrary.simpleMessage("Project"),
    "providers": MessageLookupByLibrary.simpleMessage("Providers"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("Proxies setting"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Proxy group"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("Proxy nameserver"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Domain for resolving proxy nodes",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("ProxyPort"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage(
      "Set the Clash listening port",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Proxy providers"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Pure black mode"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR code"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scan QR code to obtain profile",
    ),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("Rainbow"),
    "recovery": MessageLookupByLibrary.simpleMessage("Recovery"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("Recovery all data"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage(
      "Only recovery profiles",
    ),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage(
      "Recovery strategy",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Override",
    ),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("Recovery success"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir Port"),
    "redo": MessageLookupByLibrary.simpleMessage("redo"),
    "refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "regExp": MessageLookupByLibrary.simpleMessage("RegExp"),
    "registerAccount": MessageLookupByLibrary.simpleMessage("Register Account"),
    "registerSuccessSaveCredentials": MessageLookupByLibrary.simpleMessage(
      "Registration successful - Saving credentials:",
    ),
    "registrationFailed": m46,
    "rememberPassword": MessageLookupByLibrary.simpleMessage(
      "Remember your password?",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Backup local data to WebDAV",
    ),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Recovery data from WebDAV",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "rename": MessageLookupByLibrary.simpleMessage("Rename"),
    "requests": MessageLookupByLibrary.simpleMessage("Requests"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage(
      "View recently request records",
    ),
    "resendVerificationCode": MessageLookupByLibrary.simpleMessage(
      "Resend Verification Code",
    ),
    "reset": MessageLookupByLibrary.simpleMessage("Reset"),
    "resetPassword": MessageLookupByLibrary.simpleMessage("Reset Password"),
    "resetTip": MessageLookupByLibrary.simpleMessage("Make sure to reset"),
    "resources": MessageLookupByLibrary.simpleMessage("Resources"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "External resource related info",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Respect rules"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS connection following rules, need to configure proxy-server-nameserver",
    ),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Route address"),
    "routeAddressDesc": MessageLookupByLibrary.simpleMessage(
      "Config listen route address",
    ),
    "routeMode": MessageLookupByLibrary.simpleMessage("Route mode"),
    "routeMode_bypassPrivate": MessageLookupByLibrary.simpleMessage(
      "Bypass private route address",
    ),
    "routeMode_config": MessageLookupByLibrary.simpleMessage("Use config"),
    "rule": MessageLookupByLibrary.simpleMessage("Smart Routing"),
    "ruleName": MessageLookupByLibrary.simpleMessage("Rule name"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Rule providers"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Rule target"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveChanges": MessageLookupByLibrary.simpleMessage(
      "Do you want to save the changes?",
    ),
    "saveQr": MessageLookupByLibrary.simpleMessage("Save QR"),
    "saveQrCodeFeature": MessageLookupByLibrary.simpleMessage(
      "Save QR feature coming soon",
    ),
    "saveTip": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to save?",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "search": MessageLookupByLibrary.simpleMessage("Search"),
    "seconds": MessageLookupByLibrary.simpleMessage("Seconds"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Select all"),
    "selectTheme": MessageLookupByLibrary.simpleMessage("Select Theme"),
    "selected": MessageLookupByLibrary.simpleMessage("Selected"),
    "selectedCountTitle": m47,
    "sendCodeFailed": MessageLookupByLibrary.simpleMessage(
      "Failed to send verification code",
    ),
    "sendVerificationCode": MessageLookupByLibrary.simpleMessage("Send code"),
    "sendVerificationCodeFailed": m48,
    "setNewPassword": MessageLookupByLibrary.simpleMessage("Set New Password"),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "show": MessageLookupByLibrary.simpleMessage("Show Window"),
    "shrink": MessageLookupByLibrary.simpleMessage("Shrink"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("SilentLaunch"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Start in the background",
    ),
    "size": MessageLookupByLibrary.simpleMessage("Size"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks Port"),
    "sort": MessageLookupByLibrary.simpleMessage("Sort"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("Source IP"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Stack mode"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "start": MessageLookupByLibrary.simpleMessage("Connect"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Starting VPN..."),
    "status": MessageLookupByLibrary.simpleMessage("Status"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "System DNS will be used when turned off",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Stopping VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "subRule": MessageLookupByLibrary.simpleMessage("Sub rule"),
    "submit": MessageLookupByLibrary.simpleMessage("Submit"),
    "subscriptionExpired": MessageLookupByLibrary.simpleMessage(
      "Subscription expired",
    ),
    "subscriptionExpiredDetail": m49,
    "subscriptionExpiresToday": MessageLookupByLibrary.simpleMessage(
      "Subscription expires today",
    ),
    "subscriptionExpiresTodayDetail": MessageLookupByLibrary.simpleMessage(
      "Plan will expire today, please renew immediately to avoid service interruption",
    ),
    "subscriptionExpiringInDays": MessageLookupByLibrary.simpleMessage(
      "Subscription expiring soon",
    ),
    "subscriptionExpiringInDaysDetail": m50,
    "subscriptionImportFailed": MessageLookupByLibrary.simpleMessage(
      "Subscription import failed",
    ),
    "subscriptionImportSuccess": MessageLookupByLibrary.simpleMessage(
      "Subscription imported",
    ),
    "subscriptionNoSubscription": MessageLookupByLibrary.simpleMessage(
      "No subscription",
    ),
    "subscriptionNoSubscriptionDetail": MessageLookupByLibrary.simpleMessage(
      "No available subscription plan found, please purchase a plan to use",
    ),
    "subscriptionNotLoggedIn": MessageLookupByLibrary.simpleMessage(
      "Not logged in",
    ),
    "subscriptionNotLoggedInDetail": MessageLookupByLibrary.simpleMessage(
      "Please login first",
    ),
    "subscriptionTrafficExhausted": MessageLookupByLibrary.simpleMessage(
      "Traffic exhausted",
    ),
    "subscriptionTrafficExhaustedDetail": MessageLookupByLibrary.simpleMessage(
      "Plan traffic has been used up, please reset traffic or change plan",
    ),
    "subscriptionUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "Subscription update failed",
    ),
    "subscriptionUpdateSuccess": MessageLookupByLibrary.simpleMessage(
      "Subscription updated",
    ),
    "subscriptionValid": MessageLookupByLibrary.simpleMessage(
      "Subscription valid",
    ),
    "subscriptionValidDetail": m51,
    "switchTheme": MessageLookupByLibrary.simpleMessage("Switch Theme"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "system": MessageLookupByLibrary.simpleMessage("System"),
    "systemApp": MessageLookupByLibrary.simpleMessage("System APP"),
    "systemFont": MessageLookupByLibrary.simpleMessage("System font"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("System proxy"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Attach HTTP proxy to VpnService",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Tab"),
    "tapToConnect": MessageLookupByLibrary.simpleMessage("Tap to connect"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP concurrent"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Enabling it will allow TCP concurrency",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("Test url"),
    "textScale": MessageLookupByLibrary.simpleMessage("Text Scaling"),
    "theme": MessageLookupByLibrary.simpleMessage("Theme"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Theme color"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "Set dark mode,adjust the color",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("Theme mode"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("Three columns"),
    "ticketRecords": MessageLookupByLibrary.simpleMessage("Ticket"),
    "tight": MessageLookupByLibrary.simpleMessage("Tight"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "tip": MessageLookupByLibrary.simpleMessage("tip"),
    "toggle": MessageLookupByLibrary.simpleMessage("Toggle"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("TonalSpot"),
    "tools": MessageLookupByLibrary.simpleMessage("Tools"),
    "totalCommission": MessageLookupByLibrary.simpleMessage("Earnings"),
    "totalInvites": MessageLookupByLibrary.simpleMessage("Invites"),
    "totalRecords": m52,
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy Port"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Traffic usage"),
    "transfer": MessageLookupByLibrary.simpleMessage("Transfer"),
    "transferAmount": MessageLookupByLibrary.simpleMessage("Transfer Amount"),
    "transferAmountExceeded": m53,
    "transferFailed": m54,
    "transferNote": MessageLookupByLibrary.simpleMessage(
      "Transferred balance can be used for in-app purchases",
    ),
    "transferSuccess": MessageLookupByLibrary.simpleMessage(
      "Transfer Success!",
    ),
    "transferSuccessMsg": m55,
    "transferToWallet": MessageLookupByLibrary.simpleMessage(
      "Transfer to Wallet",
    ),
    "transferring": MessageLookupByLibrary.simpleMessage("Transferring..."),
    "trayDisconnect": MessageLookupByLibrary.simpleMessage(
      "Disconnect connection",
    ),
    "trayStartConnection": MessageLookupByLibrary.simpleMessage(
      "Start connection",
    ),
    "tun": MessageLookupByLibrary.simpleMessage(
      "Virtual network adapter (TUN)",
    ),
    "tunAuthorizationCancelled": MessageLookupByLibrary.simpleMessage(
      "TUN authorization was cancelled.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage("Admin approval required"),
    "tunPrivilegesIneffective": MessageLookupByLibrary.simpleMessage(
      "The restarted core still lacks TUN privileges.",
    ),
    "tunReadOnly": MessageLookupByLibrary.simpleMessage(
      "The core is on a read-only filesystem. TUN permissions could not be applied.",
    ),
    "tunSetupFailed": MessageLookupByLibrary.simpleMessage(
      "TUN permission setup failed.",
    ),
    "tunSystemDenied": MessageLookupByLibrary.simpleMessage(
      "System policy blocked TUN authorization.",
    ),
    "tunToolsMissing": MessageLookupByLibrary.simpleMessage(
      "TUN requires sudo and the libcap tools.",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("Two columns"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "unable to update current profile",
    ),
    "undo": MessageLookupByLibrary.simpleMessage("undo"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Unified delay"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Remove extra delays such as handshaking",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Unnamed"),
    "update": MessageLookupByLibrary.simpleMessage("Update"),
    "updateCheckAllServersUnavailable": MessageLookupByLibrary.simpleMessage(
      "All configured update servers are unavailable",
    ),
    "updateCheckCurrentVersion": m56,
    "updateCheckForceUpdate": m57,
    "updateCheckMustUpdate": MessageLookupByLibrary.simpleMessage(
      "Must Update",
    ),
    "updateCheckNewVersionFound": m58,
    "updateCheckNoServerUrlsConfigured": MessageLookupByLibrary.simpleMessage(
      "No update server URLs configured, please check configuration",
    ),
    "updateCheckReleaseNotes": MessageLookupByLibrary.simpleMessage(
      "Release Notes:",
    ),
    "updateCheckServerError": m59,
    "updateCheckServerTemporarilyUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "Server temporarily unavailable, please try again later",
        ),
    "updateCheckServerUrlNotConfigured": MessageLookupByLibrary.simpleMessage(
      "Update server URL not configured, please check configuration",
    ),
    "updateCheckUpdateLater": MessageLookupByLibrary.simpleMessage(
      "Update Later",
    ),
    "updateCheckUpdateNow": MessageLookupByLibrary.simpleMessage("Update Now"),
    "upload": MessageLookupByLibrary.simpleMessage("Upload"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage(
      "Obtain profile through URL",
    ),
    "urlTip": m60,
    "useHosts": MessageLookupByLibrary.simpleMessage("Use hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("Use system hosts"),
    "userCenter": MessageLookupByLibrary.simpleMessage("User Center"),
    "value": MessageLookupByLibrary.simpleMessage("Value"),
    "verificationCode": MessageLookupByLibrary.simpleMessage(
      "Verification Code",
    ),
    "verificationCode6Digits": MessageLookupByLibrary.simpleMessage(
      "Verification code should be 6 digits",
    ),
    "verificationCodeSent": MessageLookupByLibrary.simpleMessage(
      "Verification code has been sent to your email, please check",
    ),
    "verificationCodeSentCheckEmail": MessageLookupByLibrary.simpleMessage(
      "Verification code sent, please check your email",
    ),
    "verificationCodeSentTo": m61,
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Vibrant"),
    "view": MessageLookupByLibrary.simpleMessage("View"),
    "viewHistory": MessageLookupByLibrary.simpleMessage("View History"),
    "visitWebVersion": MessageLookupByLibrary.simpleMessage(
      "Please visit web version to withdraw",
    ),
    "vpnDesc": MessageLookupByLibrary.simpleMessage(
      "Modify VPN related settings",
    ),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Auto routes all system traffic through VpnService",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Attach HTTP proxy to VpnService",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage(
      "Changes take effect after restarting the VPN",
    ),
    "walletBalance": MessageLookupByLibrary.simpleMessage("Balance"),
    "walletDetails": MessageLookupByLibrary.simpleMessage("Wallet Details"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "WebDAV configuration",
    ),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Whitelist mode"),
    "windowsTunAdapterDown": MessageLookupByLibrary.simpleMessage(
      "TUN adapter is not up",
    ),
    "windowsTunAuthorization": MessageLookupByLibrary.simpleMessage(
      "TUN requires administrator authorization",
    ),
    "withdraw": MessageLookupByLibrary.simpleMessage("Withdraw"),
    "withdrawAccount": MessageLookupByLibrary.simpleMessage("Account"),
    "withdrawAlipay": MessageLookupByLibrary.simpleMessage("Alipay"),
    "withdrawCommission": MessageLookupByLibrary.simpleMessage(
      "Withdraw Commission",
    ),
    "withdrawMethod": MessageLookupByLibrary.simpleMessage("Method"),
    "withdrawRequestSubmitted": MessageLookupByLibrary.simpleMessage(
      "Withdrawal request submitted",
    ),
    "withdrawRequestSubmittedWaitReview": MessageLookupByLibrary.simpleMessage(
      "Withdrawal request submitted, please wait for review",
    ),
    "withdrawSubmissionFailed": MessageLookupByLibrary.simpleMessage(
      "Submission failed",
    ),
    "withdrawSubmissionFailedWithError": m62,
    "withdrawSubmissionNote": MessageLookupByLibrary.simpleMessage(
      "The withdrawal request will be submitted through the ticket system. Please wait for admin review.",
    ),
    "withdrawWechat": MessageLookupByLibrary.simpleMessage("WeChat Pay"),
    "withdrawableAmount": m63,
    "withdrawalAvailable": MessageLookupByLibrary.simpleMessage(
      "Available commission can be withdrawn",
    ),
    "years": MessageLookupByLibrary.simpleMessage("Years"),
    "zh_CN": MessageLookupByLibrary.simpleMessage("Simplified Chinese"),
    "zoom": MessageLookupByLibrary.simpleMessage("Zoom"),
  };
}
