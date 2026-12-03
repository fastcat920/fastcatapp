// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_CN locale. All the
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
  String get localeName => 'zh_CN';

  static String m0(limit) => "当前最低提现佣金为 ${limit}";

  static String m1(minute) => "密码错误次数过多，请 ${minute} 分钟后再试";

  static String m2(rate) => "当前综合佣金返利比例：${rate}%";

  static String m3(label) => "确定删除选中的${label}吗？";

  static String m4(label) => "确定删除当前${label}吗？";

  static String m5(label) => "${label}不能为空";

  static String m6(label) => "${label}当前已存在";

  static String m7(amount) => "¥${amount}";

  static String m8(index) => "业务 API ${index}";

  static String m9(count, limit) => "活跃 ${count} 台 · 限额 ${limit}";

  static String m10(count) => "${count}台";

  static String m11(date) => "已于 ${date} 到期";

  static String m12(date) => "有效期至 ${date}";

  static String m13(date, days) => "于 ${date} 到期，距离到期还有 ${days} 天";

  static String m14(index) => "网关 API ${index}";

  static String m15(count) => "${count} 个候选";

  static String m16(amount) => "账户余额 ¥${amount}";

  static String m17(name, days) => "${name}（${days} 天）";

  static String m18(days) => "套餐（${days} 天）";

  static String m19(amount) => "${amount} GB 套餐流量";

  static String m20(days) => "${days} 天订阅时长";

  static String m21(message) => "订阅导入：${message}";

  static String m22(count) => "${count} 个节点";

  static String m23(time) => "${time}秒后过期";

  static String m24(time) => "登录二维码，${time}秒后过期，按确认键刷新二维码";

  static String m25(error) => "兑换失败：${error}";

  static String m26(days) => "已用流量将在 ${days} 天后重置";

  static String m27(time) => "运行时间: ${time}";

  static String m28(healthy, total) => "${healthy}/${total} 可用";

  static String m29(index) => "备用接口 ${index}";

  static String m30(seconds) => "${seconds} 秒后重新检测";

  static String m31(latency) => "${latency}ms";

  static String m32(current, required) => "恢复进度 ${current}/${required}";

  static String m33(amount) => "提现金额不能超过 ${amount}";

  static String m34(error) => "退出失败：${error}";

  static String m35(amount) => "可划转金额：${amount}";

  static String m36(label) => "暂无${label}";

  static String m37(label) => "${label}必须为数字";

  static String m38(statusCode) => "获取消息失败: ${statusCode}";

  static String m39(error) => "选择图片失败: ${error}";

  static String m40(method) => "不支持的HTTP方法: ${method}";

  static String m41(error) => "上传失败: ${error}";

  static String m42(amount) => "订单金额: ${amount}";

  static String m43(orderNo) => "订单: ${orderNo}";

  static String m44(page) => "第 ${page} 页";

  static String m45(label) => "${label} 必须在 1024 到 49151 之间";

  static String m46(e) => "注册失败: ${e}";

  static String m47(count) => "已选择 ${count} 项";

  static String m48(e) => "发送验证码失败: ${e}";

  static String m49(date) => "套餐已于 ${date} 过期，请续费后继续使用";

  static String m50(days) => "套餐将在 ${days} 天后过期，建议及时续费";

  static String m51(days) => "订阅将在 ${days} 天后过期";

  static String m52(count) => "共 ${count} 条记录";

  static String m53(amount) => "划转金额不能超过 ${amount}";

  static String m54(error) => "划转失败：${error}";

  static String m55(amount) => "划转成功！已划转 ${amount} 到钱包";

  static String m56(version) => "当前版本: ${version}";

  static String m57(version) => "强制更新: ${version}";

  static String m58(version) => "发现新版本: ${version}";

  static String m59(statusCode) => "服务器返回错误状态码 ${statusCode}";

  static String m60(label) => "${label}必须为URL";

  static String m61(email) => "验证码已发送到 ${email}，请查收并输入验证码和新密码";

  static String m62(error) => "提交失败：${error}";

  static String m63(amount) => "可提现金额: ${amount}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("关于"),
    "accessControl": MessageLookupByLibrary.simpleMessage("访问控制"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "只允许选中应用进入VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("配置应用访问代理"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "选中应用将会被排除在VPN之外",
    ),
    "account": MessageLookupByLibrary.simpleMessage("账号"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "action_mode": MessageLookupByLibrary.simpleMessage("切换模式"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "action_start": MessageLookupByLibrary.simpleMessage("启动/停止"),
    "action_tun": MessageLookupByLibrary.simpleMessage("虚拟网卡"),
    "action_view": MessageLookupByLibrary.simpleMessage("显示/隐藏"),
    "add": MessageLookupByLibrary.simpleMessage("添加"),
    "addRule": MessageLookupByLibrary.simpleMessage("添加规则"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("附加到原始规则"),
    "address": MessageLookupByLibrary.simpleMessage("地址"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAV服务器地址"),
    "addressTip": MessageLookupByLibrary.simpleMessage("请输入有效的WebDAV地址"),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("管理员自启动"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage("使用管理员模式开机自启动"),
    "ago": MessageLookupByLibrary.simpleMessage("前"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApps": MessageLookupByLibrary.simpleMessage("所有应用"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("允许应用绕过VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("开启后部分应用可绕过VPN"),
    "allowLan": MessageLookupByLibrary.simpleMessage("局域网代理"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("允许通过局域网访问代理"),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage("已有账号？"),
    "app": MessageLookupByLibrary.simpleMessage("应用"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("应用访问控制"),
    "appDesc": MessageLookupByLibrary.simpleMessage("处理应用相关设置"),
    "application": MessageLookupByLibrary.simpleMessage("应用程序"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("修改应用程序相关设置"),
    "auto": MessageLookupByLibrary.simpleMessage("自动"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自动检查更新"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage("应用启动时自动检查更新"),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("自动关闭连接"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "切换节点后自动关闭连接",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("开机启动"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("跟随系统自启动"),
    "autoRun": MessageLookupByLibrary.simpleMessage("自动运行"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("应用打开时自动运行"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("自动设置系统DNS"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自动更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自动更新间隔（分钟）"),
    "availableCommission": MessageLookupByLibrary.simpleMessage("佣金余额"),
    "backToLogin": MessageLookupByLibrary.simpleMessage("返回登录"),
    "backendErrorAccountSuspended": MessageLookupByLibrary.simpleMessage(
      "该账户已被停止使用",
    ),
    "backendErrorCouponEmpty": MessageLookupByLibrary.simpleMessage("优惠券不能为空"),
    "backendErrorCouponExpired": MessageLookupByLibrary.simpleMessage("优惠券已过期"),
    "backendErrorCouponInvalid": MessageLookupByLibrary.simpleMessage("优惠券无效"),
    "backendErrorCouponLimitExceeded": MessageLookupByLibrary.simpleMessage(
      "优惠券使用次数已达上限",
    ),
    "backendErrorCouponNotFound": MessageLookupByLibrary.simpleMessage(
      "优惠券不存在",
    ),
    "backendErrorEmailEmpty": MessageLookupByLibrary.simpleMessage("邮箱不能为空"),
    "backendErrorEmailExists": MessageLookupByLibrary.simpleMessage("该邮箱已注册"),
    "backendErrorEmailFormatInvalid": MessageLookupByLibrary.simpleMessage(
      "邮箱格式不正确",
    ),
    "backendErrorFailedToOpenTicket": MessageLookupByLibrary.simpleMessage(
      "提现工单创建失败",
    ),
    "backendErrorGiftCardAlreadyUsedByUser":
        MessageLookupByLibrary.simpleMessage("该礼品卡已被该用户使用"),
    "backendErrorGiftCardEmpty": MessageLookupByLibrary.simpleMessage(
      "礼品卡不能为空",
    ),
    "backendErrorGiftCardExpired": MessageLookupByLibrary.simpleMessage(
      "该礼品卡已过期",
    ),
    "backendErrorGiftCardLimitReached": MessageLookupByLibrary.simpleMessage(
      "该礼品卡使用次数已达上限",
    ),
    "backendErrorGiftCardNotFound": MessageLookupByLibrary.simpleMessage(
      "该礼品卡不存在",
    ),
    "backendErrorGiftCardNotYetValid": MessageLookupByLibrary.simpleMessage(
      "该礼品卡尚未生效",
    ),
    "backendErrorGiftCardTypeNotSuitable": MessageLookupByLibrary.simpleMessage(
      "该礼品卡类型不适用",
    ),
    "backendErrorGiftCardTypeUnknown": MessageLookupByLibrary.simpleMessage(
      "未知礼品卡类型",
    ),
    "backendErrorIncorrectEmailOrPassword":
        MessageLookupByLibrary.simpleMessage("邮箱或密码错误"),
    "backendErrorInsufficientCommissionBalance":
        MessageLookupByLibrary.simpleMessage("佣金余额不足"),
    "backendErrorInviteCodeInvalid": MessageLookupByLibrary.simpleMessage(
      "邀请码无效",
    ),
    "backendErrorInviteCodeNotFound": MessageLookupByLibrary.simpleMessage(
      "邀请码不存在",
    ),
    "backendErrorInviteLimitReached": MessageLookupByLibrary.simpleMessage(
      "已达到创建数量上限",
    ),
    "backendErrorMinimumWithdrawalCommission": m0,
    "backendErrorMinimumWithdrawalCommissionGeneric":
        MessageLookupByLibrary.simpleMessage("未达到最低提现佣金要求"),
    "backendErrorNewPasswordEmpty": MessageLookupByLibrary.simpleMessage(
      "新密码不能为空",
    ),
    "backendErrorOldPasswordWrong": MessageLookupByLibrary.simpleMessage(
      "旧密码错误",
    ),
    "backendErrorOrderNotFound": MessageLookupByLibrary.simpleMessage("订单不存在"),
    "backendErrorPasswordEmpty": MessageLookupByLibrary.simpleMessage("密码不能为空"),
    "backendErrorPasswordTooShort": MessageLookupByLibrary.simpleMessage(
      "密码必须大于 8 位",
    ),
    "backendErrorPlanNotFound": MessageLookupByLibrary.simpleMessage("套餐不存在"),
    "backendErrorResetFailed": MessageLookupByLibrary.simpleMessage(
      "重置失败，请稍后重试",
    ),
    "backendErrorSaveFailed": MessageLookupByLibrary.simpleMessage(
      "保存失败，请稍后重试",
    ),
    "backendErrorTicketClosed": MessageLookupByLibrary.simpleMessage("工单已关闭"),
    "backendErrorTicketNotFound": MessageLookupByLibrary.simpleMessage("工单不存在"),
    "backendErrorTooManyPasswordErrors": m1,
    "backendErrorTooManyPasswordErrorsGeneric":
        MessageLookupByLibrary.simpleMessage("密码错误次数过多，请稍后再试"),
    "backendErrorTooManyRequests": MessageLookupByLibrary.simpleMessage(
      "操作过于频繁，请稍后再试",
    ),
    "backendErrorTransferAmountEmpty": MessageLookupByLibrary.simpleMessage(
      "划转金额不能为空",
    ),
    "backendErrorTransferAmountInvalid": MessageLookupByLibrary.simpleMessage(
      "划转金额参数错误",
    ),
    "backendErrorTransferFailed": MessageLookupByLibrary.simpleMessage("划转失败"),
    "backendErrorUserNotFound": MessageLookupByLibrary.simpleMessage("用户不存在"),
    "backendErrorVerificationCodeInvalid": MessageLookupByLibrary.simpleMessage(
      "验证码不正确",
    ),
    "backendErrorWithdrawNotSupported": MessageLookupByLibrary.simpleMessage(
      "当前不支持提现",
    ),
    "backendErrorWithdrawalAccountEmpty": MessageLookupByLibrary.simpleMessage(
      "提现账号不能为空",
    ),
    "backendErrorWithdrawalMethodEmpty": MessageLookupByLibrary.simpleMessage(
      "提现方式不能为空",
    ),
    "backendErrorWithdrawalMethodUnsupported":
        MessageLookupByLibrary.simpleMessage("不支持该提现方式"),
    "backendFallbackCouponFailed": MessageLookupByLibrary.simpleMessage(
      "优惠券校验失败",
    ),
    "backendFallbackEmailVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "验证码发送失败",
    ),
    "backendFallbackLoginFailed": MessageLookupByLibrary.simpleMessage("登录失败"),
    "backendFallbackOperationFailed": MessageLookupByLibrary.simpleMessage(
      "操作失败",
    ),
    "backendFallbackOrderFailed": MessageLookupByLibrary.simpleMessage(
      "订单操作失败",
    ),
    "backendFallbackPasswordFailed": MessageLookupByLibrary.simpleMessage(
      "密码操作失败",
    ),
    "backendFallbackRegisterFailed": MessageLookupByLibrary.simpleMessage(
      "注册失败",
    ),
    "backendFallbackTicketFailed": MessageLookupByLibrary.simpleMessage(
      "工单操作失败",
    ),
    "backendFallbackTransferFailed": MessageLookupByLibrary.simpleMessage(
      "划转失败",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("备份"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("备份与恢复"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "通过WebDAV或者文件同步数据",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("备份成功"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("基本配置"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("全局修改基本配置"),
    "bind": MessageLookupByLibrary.simpleMessage("绑定"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("黑名单模式"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除域名"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage("仅在系统代理启用时生效"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("缓存已损坏，是否清空？"),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage("取消过滤系统应用"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("取消全选"),
    "cannotGetWebUrl": MessageLookupByLibrary.simpleMessage("无法获取网页地址，请联系客服"),
    "cannotOpenBrowser": MessageLookupByLibrary.simpleMessage(
      "无法打开浏览器，请手动访问网页版",
    ),
    "checkError": MessageLookupByLibrary.simpleMessage("检测失败"),
    "checkNetwork": MessageLookupByLibrary.simpleMessage("请检查网络连接后重试"),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("检查更新"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("当前应用已经是最新版了"),
    "checking": MessageLookupByLibrary.simpleMessage("检测中..."),
    "clearCacheAndRestart": MessageLookupByLibrary.simpleMessage("清除缓存并重启"),
    "clearData": MessageLookupByLibrary.simpleMessage("清除数据"),
    "clearLogs": MessageLookupByLibrary.simpleMessage("清空日志"),
    "clearLogsConfirm": MessageLookupByLibrary.simpleMessage(
      "确定要清空当前日志和请求记录吗？此操作无法撤销。",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("导出剪贴板"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("剪贴板导入"),
    "close": MessageLookupByLibrary.simpleMessage("关闭"),
    "color": MessageLookupByLibrary.simpleMessage("颜色"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("配色方案"),
    "columns": MessageLookupByLibrary.simpleMessage("列数"),
    "commissionHistory": MessageLookupByLibrary.simpleMessage("佣金历史"),
    "commissionRate": MessageLookupByLibrary.simpleMessage("佣金比例"),
    "commissionSettled": MessageLookupByLibrary.simpleMessage(
      "佣金将在好友订阅成功后结算到账户",
    ),
    "compatible": MessageLookupByLibrary.simpleMessage("兼容模式"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "开启将失去部分应用能力，获得全量的Clash的支持",
    ),
    "complete": MessageLookupByLibrary.simpleMessage("完成"),
    "completeWithdrawal": MessageLookupByLibrary.simpleMessage(
      "网页版提供更完整的提现功能和支付方式选择",
    ),
    "configurationError": MessageLookupByLibrary.simpleMessage("应用配置异常，请联系客服"),
    "confirm": MessageLookupByLibrary.simpleMessage("确定"),
    "confirmLogout": MessageLookupByLibrary.simpleMessage("确认退出"),
    "confirmNewPassword": MessageLookupByLibrary.simpleMessage("确认新密码"),
    "confirmTransfer": MessageLookupByLibrary.simpleMessage("确认划转"),
    "connected": MessageLookupByLibrary.simpleMessage("已连接"),
    "connections": MessageLookupByLibrary.simpleMessage("连接"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("查看当前连接数据"),
    "connectivity": MessageLookupByLibrary.simpleMessage("连通性："),
    "contactMe": MessageLookupByLibrary.simpleMessage("联系我"),
    "contactSupport": MessageLookupByLibrary.simpleMessage("客服"),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("内容主题"),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage("已复制到剪贴板"),
    "copy": MessageLookupByLibrary.simpleMessage("复制"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("复制环境变量"),
    "copyInviteLink": MessageLookupByLibrary.simpleMessage("复制邀请链接"),
    "copyLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "copyLogs": MessageLookupByLibrary.simpleMessage("复制日志"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("复制成功"),
    "core": MessageLookupByLibrary.simpleMessage("内核"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("内核信息"),
    "country": MessageLookupByLibrary.simpleMessage("区域"),
    "crashTest": MessageLookupByLibrary.simpleMessage("崩溃测试"),
    "create": MessageLookupByLibrary.simpleMessage("创建"),
    "createAccount": MessageLookupByLibrary.simpleMessage("创建账号"),
    "credentialsSaved": MessageLookupByLibrary.simpleMessage("凭据已保存"),
    "currentCommissionRate": m2,
    "customerServiceLoadFailed": MessageLookupByLibrary.simpleMessage(
      "客服页面加载失败，请稍后重试",
    ),
    "customerServiceLoadingSlow": MessageLookupByLibrary.simpleMessage(
      "客服页面加载较慢，请耐心等待...",
    ),
    "cut": MessageLookupByLibrary.simpleMessage("剪切"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "dashboard": MessageLookupByLibrary.simpleMessage("仪表盘"),
    "days": MessageLookupByLibrary.simpleMessage("天"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("默认域名服务器"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析DNS服务器"),
    "defaultSort": MessageLookupByLibrary.simpleMessage("按默认排序"),
    "defaultText": MessageLookupByLibrary.simpleMessage("默认"),
    "delay": MessageLookupByLibrary.simpleMessage("延迟"),
    "delaySort": MessageLookupByLibrary.simpleMessage("按延迟排序"),
    "delete": MessageLookupByLibrary.simpleMessage("删除"),
    "deleteMultipTip": m3,
    "deleteTip": m4,
    "desc": MessageLookupByLibrary.simpleMessage("基于ClashMeta的多平台代理客户端"),
    "desktopTunAuthorize": MessageLookupByLibrary.simpleMessage("授权启用"),
    "desktopTunAuthorizeHint": MessageLookupByLibrary.simpleMessage(
      "请打开首页的虚拟网卡开关菜单，点击「授权启用」。",
    ),
    "desktopTunRouteOther": MessageLookupByLibrary.simpleMessage(
      "系统测试路由经过其他网卡",
    ),
    "desktopTunRouteSelected": MessageLookupByLibrary.simpleMessage(
      "系统测试路由经过 TUN 网卡",
    ),
    "desktopTunRouteUnknown": MessageLookupByLibrary.simpleMessage(
      "未能确认系统测试路由",
    ),
    "detectionTip": MessageLookupByLibrary.simpleMessage("依赖第三方api，仅供参考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("开发者模式"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("开发者模式已启用。"),
    "direct": MessageLookupByLibrary.simpleMessage("直连"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("重要提示"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "本软件目前在公测阶段，如果收到更新提醒，请前往更新。旧版本容易导致服务不稳定或无法使用。",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage("发现新版本"),
    "discovery": MessageLookupByLibrary.simpleMessage("发现新版本"),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("更新DNS相关设置"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS模式"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("是否要通过"),
    "domain": MessageLookupByLibrary.simpleMessage("域名"),
    "domainStatusAvailable": MessageLookupByLibrary.simpleMessage("服务可用"),
    "domainStatusChecking": MessageLookupByLibrary.simpleMessage("检查中..."),
    "domainStatusUnavailable": MessageLookupByLibrary.simpleMessage("服务不可用"),
    "download": MessageLookupByLibrary.simpleMessage("下载"),
    "edit": MessageLookupByLibrary.simpleMessage("编辑"),
    "emailAddress": MessageLookupByLibrary.simpleMessage("邮箱地址"),
    "emailVerificationCode": MessageLookupByLibrary.simpleMessage("邮箱验证码"),
    "emptyTip": m5,
    "en": MessageLookupByLibrary.simpleMessage("英语"),
    "enableOverride": MessageLookupByLibrary.simpleMessage("启用覆写"),
    "enterEmailForReset": MessageLookupByLibrary.simpleMessage(
      "请输入您的邮箱地址，我们会发送验证码到您的邮箱",
    ),
    "enterTransferAmount": MessageLookupByLibrary.simpleMessage("请输入划转金额"),
    "enterTransferAmountError": MessageLookupByLibrary.simpleMessage("请输入划转金额"),
    "entries": MessageLookupByLibrary.simpleMessage("个条目"),
    "exclude": MessageLookupByLibrary.simpleMessage("从最近任务中隐藏"),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("应用在后台时,从最近任务中隐藏应用"),
    "existsTip": m6,
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "expand": MessageLookupByLibrary.simpleMessage("标准"),
    "expirationTime": MessageLookupByLibrary.simpleMessage("到期时间"),
    "exportFile": MessageLookupByLibrary.simpleMessage("导出文件"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("导出日志"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("导出成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("表现力"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部控制器"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将可以通过9090端口控制Clash内核",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部链接"),
    "externalResources": MessageLookupByLibrary.simpleMessage("外部资源"),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fakeip过滤"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fakeip范围"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("一般情况下使用境外DNS"),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback过滤"),
    "fcboard": MessageLookupByLibrary.simpleMessage("首页"),
    "fcboard24HourCustomerService": MessageLookupByLibrary.simpleMessage(
      "24小时客服支持",
    ),
    "fcboardAccountBalance": MessageLookupByLibrary.simpleMessage("余额"),
    "fcboardAccountBanned": MessageLookupByLibrary.simpleMessage("账号已封禁"),
    "fcboardAccountBannedDetail": MessageLookupByLibrary.simpleMessage(
      "当前账号已被封禁，请联系客服处理。",
    ),
    "fcboardAccountInfo": MessageLookupByLibrary.simpleMessage("我的账号"),
    "fcboardAccountLogin": MessageLookupByLibrary.simpleMessage("账号登录"),
    "fcboardAccountManagement": MessageLookupByLibrary.simpleMessage("账号管理"),
    "fcboardActualPaidAmount": MessageLookupByLibrary.simpleMessage("应付金额"),
    "fcboardAddLinkToConfig": MessageLookupByLibrary.simpleMessage(
      "在配置文件中添加此订阅链接",
    ),
    "fcboardAddingToConfigList": MessageLookupByLibrary.simpleMessage(
      "添加到配置列表",
    ),
    "fcboardAfterPurchasingPlan": MessageLookupByLibrary.simpleMessage(
      "购买套餐后您将享受：",
    ),
    "fcboardApiUrlNotConfigured": MessageLookupByLibrary.simpleMessage(
      "API地址未配置",
    ),
    "fcboardAutoCheckEvery5Seconds": MessageLookupByLibrary.simpleMessage(
      "系统每5秒自动检查一次，支付完成后会自动跳转",
    ),
    "fcboardAutoDetectPaymentStatus": MessageLookupByLibrary.simpleMessage(
      "自动检测支付状态",
    ),
    "fcboardAutoOpeningPaymentPage": MessageLookupByLibrary.simpleMessage(
      "正在自动打开支付页面，完成支付后请返回应用",
    ),
    "fcboardAutoRenewal": MessageLookupByLibrary.simpleMessage("自动续费"),
    "fcboardAutoRenewalDescription": MessageLookupByLibrary.simpleMessage(
      "套餐到期前将使用账户余额自动续费，请确保余额充足。",
    ),
    "fcboardAutoRenewalDisabled": MessageLookupByLibrary.simpleMessage(
      "自动续费已关闭",
    ),
    "fcboardAutoRenewalEnabled": MessageLookupByLibrary.simpleMessage(
      "自动续费已开启",
    ),
    "fcboardAutoRenewalNoPlan": MessageLookupByLibrary.simpleMessage(
      "购买套餐后可开启自动续费。",
    ),
    "fcboardAutoRenewalUpdateFailed": MessageLookupByLibrary.simpleMessage(
      "自动续费设置更新失败，请稍后重试",
    ),
    "fcboardAutoRunDescription": MessageLookupByLibrary.simpleMessage(
      "应用打开自动连接代理",
    ),
    "fcboardAutoTesting": MessageLookupByLibrary.simpleMessage("自动测试中"),
    "fcboardBack": MessageLookupByLibrary.simpleMessage("返回"),
    "fcboardBalancePay": MessageLookupByLibrary.simpleMessage("余额支付"),
    "fcboardBalanceWithAmount": m7,
    "fcboardBrowserNotOpenedTip": MessageLookupByLibrary.simpleMessage(
      "如果浏览器未自动打开，可以点击\\\"重新打开\\\"或复制链接手动打开",
    ),
    "fcboardBusinessApiLabel": m8,
    "fcboardBuyMoreTrafficOrUpgrade": MessageLookupByLibrary.simpleMessage(
      "请购买更多流量或升级套餐",
    ),
    "fcboardBuyNow": MessageLookupByLibrary.simpleMessage("立即购买"),
    "fcboardBuyPlan": MessageLookupByLibrary.simpleMessage("购买套餐"),
    "fcboardBuyoutPlan": MessageLookupByLibrary.simpleMessage("买断制"),
    "fcboardCameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "相机权限已关闭，请在系统设置中允许 FastCat 使用相机后重试。",
    ),
    "fcboardCameraSettingsUnavailable": MessageLookupByLibrary.simpleMessage(
      "无法打开设置，请手动前往系统设置开启相机权限。",
    ),
    "fcboardCameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "相机暂不可用，请检查设备后重试。",
    ),
    "fcboardCancel": MessageLookupByLibrary.simpleMessage("取消"),
    "fcboardCancelOrder": MessageLookupByLibrary.simpleMessage("取消订单"),
    "fcboardCancelPayment": MessageLookupByLibrary.simpleMessage("取消支付"),
    "fcboardCanceling": MessageLookupByLibrary.simpleMessage("取消中..."),
    "fcboardChangePassword": MessageLookupByLibrary.simpleMessage("修改密码"),
    "fcboardCheckOrders": MessageLookupByLibrary.simpleMessage("查看订单"),
    "fcboardCheckPaymentFailed": MessageLookupByLibrary.simpleMessage(
      "检查支付状态失败",
    ),
    "fcboardCheckPaymentStatus": MessageLookupByLibrary.simpleMessage("检查支付状态"),
    "fcboardCheckStatus": MessageLookupByLibrary.simpleMessage("检查状态"),
    "fcboardChecking": MessageLookupByLibrary.simpleMessage("检查中"),
    "fcboardCheckingCachedSubscription": MessageLookupByLibrary.simpleMessage(
      "离线模式，正在检查本地订阅",
    ),
    "fcboardCheckingSubscription": MessageLookupByLibrary.simpleMessage("检查订阅"),
    "fcboardCleaningOldConfig": MessageLookupByLibrary.simpleMessage("清理旧配置"),
    "fcboardClearError": MessageLookupByLibrary.simpleMessage("清除错误"),
    "fcboardClickToCopy": MessageLookupByLibrary.simpleMessage("点击复制"),
    "fcboardClickToSetupNodes": MessageLookupByLibrary.simpleMessage("点击设置节点"),
    "fcboardCloseTicket": MessageLookupByLibrary.simpleMessage("关闭工单"),
    "fcboardCloseTicketConfirm": MessageLookupByLibrary.simpleMessage(
      "确定要关闭此工单吗？关闭后将无法继续回复。",
    ),
    "fcboardCommissionConfirmed": MessageLookupByLibrary.simpleMessage("已确认"),
    "fcboardCommissionIssuing": MessageLookupByLibrary.simpleMessage("发放中"),
    "fcboardCommissionOffsetAmount": MessageLookupByLibrary.simpleMessage(
      "佣金折抵金额",
    ),
    "fcboardCompletePaymentInBrowser": MessageLookupByLibrary.simpleMessage(
      "2. 请在浏览器中完成支付操作",
    ),
    "fcboardConfigDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "配置文件下载失败，请检查套餐是否正常",
    ),
    "fcboardConfigFormatError": MessageLookupByLibrary.simpleMessage(
      "配置文件格式错误，请联系服务提供商",
    ),
    "fcboardConfigSaveFailed": MessageLookupByLibrary.simpleMessage(
      "保存配置失败，请检查存储空间",
    ),
    "fcboardConfigurationError": MessageLookupByLibrary.simpleMessage("配置错误"),
    "fcboardConfirm": MessageLookupByLibrary.simpleMessage("确定"),
    "fcboardConfirmAction": MessageLookupByLibrary.simpleMessage("确定"),
    "fcboardConfirmChange": MessageLookupByLibrary.simpleMessage("确认修改"),
    "fcboardConfirmClose": MessageLookupByLibrary.simpleMessage("确认关闭"),
    "fcboardConfirmNewPeriod": MessageLookupByLibrary.simpleMessage(
      "确认开启下一个流量周期？",
    ),
    "fcboardConfirmPassword": MessageLookupByLibrary.simpleMessage("确认密码"),
    "fcboardConfirmPurchase": MessageLookupByLibrary.simpleMessage("确认购买"),
    "fcboardConfirmRenewPlan": MessageLookupByLibrary.simpleMessage("确认续费套餐"),
    "fcboardConfirmResetTraffic": MessageLookupByLibrary.simpleMessage(
      "确认重置流量",
    ),
    "fcboardCongratulationsSubscriptionActivated":
        MessageLookupByLibrary.simpleMessage("恭喜！您的套餐已成功购买并生效"),
    "fcboardConnectGlobalQualityNodes": MessageLookupByLibrary.simpleMessage(
      "连接全球优质节点",
    ),
    "fcboardConnecting": MessageLookupByLibrary.simpleMessage("正在连接"),
    "fcboardConnectionHealth": MessageLookupByLibrary.simpleMessage("连接健康"),
    "fcboardConnectionHealthSubtitle": MessageLookupByLibrary.simpleMessage(
      "检查服务器、订阅、节点和设备状态",
    ),
    "fcboardConnectionTimeout": MessageLookupByLibrary.simpleMessage(
      "连接超时，请检查网络连接",
    ),
    "fcboardContactCustomerService": MessageLookupByLibrary.simpleMessage(
      "联系客服",
    ),
    "fcboardCopyDiagnosticBundle": MessageLookupByLibrary.simpleMessage(
      "复制诊断包",
    ),
    "fcboardCopyFailed": MessageLookupByLibrary.simpleMessage("复制失败"),
    "fcboardCopyInviteCode": MessageLookupByLibrary.simpleMessage("复制邀请码"),
    "fcboardCopyInviteLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "fcboardCopyLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "fcboardCopyPaymentLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "fcboardCopySubscriptionLinkAbove": MessageLookupByLibrary.simpleMessage(
      "复制上方的订阅链接",
    ),
    "fcboardCoreDisconnectFailed": MessageLookupByLibrary.simpleMessage("断开失败"),
    "fcboardCoreRestoring": MessageLookupByLibrary.simpleMessage("系统 VPN 正在恢复"),
    "fcboardCoreStageCheckingHelper": MessageLookupByLibrary.simpleMessage(
      "检查 helper",
    ),
    "fcboardCoreStageConnected": MessageLookupByLibrary.simpleMessage("已连接"),
    "fcboardCoreStageCoreConnecting": MessageLookupByLibrary.simpleMessage(
      "核心回连",
    ),
    "fcboardCoreStageFailed": MessageLookupByLibrary.simpleMessage("连接失败"),
    "fcboardCoreStageHelperReady": MessageLookupByLibrary.simpleMessage(
      "helper 已复用",
    ),
    "fcboardCoreStageStartingService": MessageLookupByLibrary.simpleMessage(
      "启动服务",
    ),
    "fcboardCoreStageStopping": MessageLookupByLibrary.simpleMessage("正在断开"),
    "fcboardCoreStageTunApplying": MessageLookupByLibrary.simpleMessage(
      "应用 TUN",
    ),
    "fcboardCoreVerifying": MessageLookupByLibrary.simpleMessage("正在确认内核连接"),
    "fcboardCouponExpired": MessageLookupByLibrary.simpleMessage("优惠券已过期"),
    "fcboardCouponNotYetActive": MessageLookupByLibrary.simpleMessage(
      "优惠券尚未生效",
    ),
    "fcboardCouponOptional": MessageLookupByLibrary.simpleMessage("优惠券（可选）"),
    "fcboardCreateTicket": MessageLookupByLibrary.simpleMessage("创建工单"),
    "fcboardCreateTicketHint": MessageLookupByLibrary.simpleMessage(
      "遇到问题可以创建工单联系客服。",
    ),
    "fcboardCreatedAt": MessageLookupByLibrary.simpleMessage("创建时间"),
    "fcboardCreatingOrder": MessageLookupByLibrary.simpleMessage("正在创建订单"),
    "fcboardCreatingOrderPleaseWait": MessageLookupByLibrary.simpleMessage(
      "我们正在为您创建新订单，请稍候",
    ),
    "fcboardCreditedAmount": MessageLookupByLibrary.simpleMessage("到账金额"),
    "fcboardCurrentBalance": MessageLookupByLibrary.simpleMessage("当前余额"),
    "fcboardCurrentBusinessApi": MessageLookupByLibrary.simpleMessage(
      "当前业务API",
    ),
    "fcboardCurrentDomain": MessageLookupByLibrary.simpleMessage("当前域名"),
    "fcboardCurrentGateway": MessageLookupByLibrary.simpleMessage("当前网关"),
    "fcboardCurrentNode": MessageLookupByLibrary.simpleMessage("当前节点"),
    "fcboardCurrentPassword": MessageLookupByLibrary.simpleMessage("当前密码"),
    "fcboardCurrentPlanBased": MessageLookupByLibrary.simpleMessage("基于当前套餐"),
    "fcboardCurrentVersion": MessageLookupByLibrary.simpleMessage("当前版本"),
    "fcboardCustomRechargeAmount": MessageLookupByLibrary.simpleMessage(
      "自定义充值金额",
    ),
    "fcboardCustomerServiceLoadTimeout": MessageLookupByLibrary.simpleMessage(
      "加载超时，请检查网络后重试",
    ),
    "fcboardCustomerServiceNotConfigured": MessageLookupByLibrary.simpleMessage(
      "未配置在线客服",
    ),
    "fcboardDays": MessageLookupByLibrary.simpleMessage("天"),
    "fcboardDeductedBalance": MessageLookupByLibrary.simpleMessage("已抵扣余额"),
    "fcboardDeductibleBalance": MessageLookupByLibrary.simpleMessage("可使用余额"),
    "fcboardDeductibleDuringPayment": MessageLookupByLibrary.simpleMessage(
      "支付时可抵扣",
    ),
    "fcboardDeviceAutoOfflineHint": MessageLookupByLibrary.simpleMessage(
      "离线超过30天的设备会被自动移除",
    ),
    "fcboardDeviceCurrentDeviceLabel": MessageLookupByLibrary.simpleMessage(
      "当前设备",
    ),
    "fcboardDeviceExpired": MessageLookupByLibrary.simpleMessage("已过期"),
    "fcboardDeviceGatewayRelogin": MessageLookupByLibrary.simpleMessage(
      "设备登录会话已变化，请重新登录",
    ),
    "fcboardDeviceHealth": MessageLookupByLibrary.simpleMessage("设备状态"),
    "fcboardDeviceHistory": MessageLookupByLibrary.simpleMessage("历史设备"),
    "fcboardDeviceHistoryHint": MessageLookupByLibrary.simpleMessage(
      "仅保留 90 天内的移除记录，超期设备将自动清理",
    ),
    "fcboardDeviceKickedContent": MessageLookupByLibrary.simpleMessage(
      "当前账号已在其他设备登录，本设备已断开连接。请重新登录或前往设备管理处理。",
    ),
    "fcboardDeviceKickedTitle": MessageLookupByLibrary.simpleMessage("本设备已下线"),
    "fcboardDeviceLabelId": MessageLookupByLibrary.simpleMessage("设备标识"),
    "fcboardDeviceLabelLastIp": MessageLookupByLibrary.simpleMessage("最近 IP"),
    "fcboardDeviceLabelLastOnline": MessageLookupByLibrary.simpleMessage(
      "最后在线",
    ),
    "fcboardDeviceLabelOsVersion": MessageLookupByLibrary.simpleMessage("系统版本"),
    "fcboardDeviceLabelRegion": MessageLookupByLibrary.simpleMessage("归属地"),
    "fcboardDeviceLabelRevokedAt": MessageLookupByLibrary.simpleMessage("移除时间"),
    "fcboardDeviceLabelRevokedBy": MessageLookupByLibrary.simpleMessage("移除来源"),
    "fcboardDeviceManagement": MessageLookupByLibrary.simpleMessage("设备管理"),
    "fcboardDeviceNoRecords": MessageLookupByLibrary.simpleMessage("暂无设备记录"),
    "fcboardDeviceNoRecordsHint": MessageLookupByLibrary.simpleMessage(
      "登录过的设备会显示在这里，方便你随时移除。",
    ),
    "fcboardDeviceOffline": MessageLookupByLibrary.simpleMessage("离线"),
    "fcboardDeviceOnline": MessageLookupByLibrary.simpleMessage("在线"),
    "fcboardDeviceRemoveCurrentConfirm": MessageLookupByLibrary.simpleMessage(
      "这台设备是当前登录设备，移除后会立即退出登录。",
    ),
    "fcboardDeviceRemoveTitle": MessageLookupByLibrary.simpleMessage("移除设备"),
    "fcboardDeviceRemoved": MessageLookupByLibrary.simpleMessage("设备已移除"),
    "fcboardDeviceRevoked": MessageLookupByLibrary.simpleMessage("已移除"),
    "fcboardDeviceSessionRevokedContent": MessageLookupByLibrary.simpleMessage(
      "本设备的登录权限已被移除，连接已断开。请重新登录以继续使用。",
    ),
    "fcboardDeviceSessionRevokedTitle": MessageLookupByLibrary.simpleMessage(
      "设备已被移除",
    ),
    "fcboardDeviceSummary": m9,
    "fcboardDeviceUnit": m10,
    "fcboardDeviceUnknown": MessageLookupByLibrary.simpleMessage("未知"),
    "fcboardDeviceUnknownVersion": MessageLookupByLibrary.simpleMessage("未知版本"),
    "fcboardDeviceUnlimited": MessageLookupByLibrary.simpleMessage("无限制"),
    "fcboardDiagnosticBundleCopied": MessageLookupByLibrary.simpleMessage(
      "诊断包已复制",
    ),
    "fcboardDiagnosticBusinessServices": MessageLookupByLibrary.simpleMessage(
      "业务服务",
    ),
    "fcboardDiagnosticHealthyAccount": MessageLookupByLibrary.simpleMessage(
      "账户与订阅可用",
    ),
    "fcboardDiagnosticHealthyCore": MessageLookupByLibrary.simpleMessage(
      "代理核心运行正常",
    ),
    "fcboardDiagnosticHealthyGateway": MessageLookupByLibrary.simpleMessage(
      "当前业务网关可用",
    ),
    "fcboardDiagnosticHealthyHeartbeat": MessageLookupByLibrary.simpleMessage(
      "设备心跳成功",
    ),
    "fcboardDiagnosticHealthyItems": MessageLookupByLibrary.simpleMessage(
      "正常项目",
    ),
    "fcboardDiagnosticHealthyNodes": MessageLookupByLibrary.simpleMessage(
      "可用代理节点",
    ),
    "fcboardDiagnosticHealthyProxy": MessageLookupByLibrary.simpleMessage(
      "系统代理运行端口",
    ),
    "fcboardDiagnosticIssueCore": MessageLookupByLibrary.simpleMessage(
      "代理核心未运行",
    ),
    "fcboardDiagnosticIssueGateway": MessageLookupByLibrary.simpleMessage(
      "没有可用的业务网关",
    ),
    "fcboardDiagnosticIssueNodes": MessageLookupByLibrary.simpleMessage(
      "没有可用的代理节点",
    ),
    "fcboardDiagnosticIssueProxy": MessageLookupByLibrary.simpleMessage(
      "系统代理已开启但没有运行",
    ),
    "fcboardDiagnosticLatestNetwork": MessageLookupByLibrary.simpleMessage(
      "最近一次网络连通性检测",
    ),
    "fcboardDiagnosticNetworkConnectivity":
        MessageLookupByLibrary.simpleMessage("网络连通性"),
    "fcboardDiagnosticNetworkNotRun": MessageLookupByLibrary.simpleMessage(
      "尚未执行网络连通性检测",
    ),
    "fcboardDiagnosticNetworkSnapshotTime":
        MessageLookupByLibrary.simpleMessage("检测时间"),
    "fcboardDiagnosticNoticeGateways": MessageLookupByLibrary.simpleMessage(
      "尚未验证的备用网关",
    ),
    "fcboardDiagnosticNoticeTun": MessageLookupByLibrary.simpleMessage(
      "TUN 已配置但当前未生效，流量正在使用其他代理模式",
    ),
    "fcboardDiagnosticNotices": MessageLookupByLibrary.simpleMessage("注意项目"),
    "fcboardDiagnosticOverall": MessageLookupByLibrary.simpleMessage("总体状态"),
    "fcboardDiagnosticOverallAbnormal": MessageLookupByLibrary.simpleMessage(
      "发现异常",
    ),
    "fcboardDiagnosticOverallAttention": MessageLookupByLibrary.simpleMessage(
      "基本正常，但有需要注意的项目",
    ),
    "fcboardDiagnosticOverallHealthy": MessageLookupByLibrary.simpleMessage(
      "正常",
    ),
    "fcboardDiagnosticOverallServiceHealthy":
        MessageLookupByLibrary.simpleMessage("服务与系统代理状态正常，网络连通性尚未验证"),
    "fcboardDiagnosticPlatform": MessageLookupByLibrary.simpleMessage("平台"),
    "fcboardDiagnosticProblems": MessageLookupByLibrary.simpleMessage("异常项目"),
    "fcboardDiagnosticProxyAndSystem": MessageLookupByLibrary.simpleMessage(
      "代理与系统",
    ),
    "fcboardDiagnosticServiceStatus": MessageLookupByLibrary.simpleMessage(
      "服务状态",
    ),
    "fcboardDiagnosticSuggestion": MessageLookupByLibrary.simpleMessage("建议"),
    "fcboardDiagnosticSuggestionNetwork": MessageLookupByLibrary.simpleMessage(
      "请先检查 Wi-Fi、网线或系统网络设置，恢复网络后重新检测。",
    ),
    "fcboardDiagnosticSuggestionNode": MessageLookupByLibrary.simpleMessage(
      "本地网络可用，但当前节点链路异常；请切换节点后重新检测。",
    ),
    "fcboardDiagnosticSuggestionNone": MessageLookupByLibrary.simpleMessage(
      "当前连接工作正常，无需处理。",
    ),
    "fcboardDiagnosticSuggestionRepair": MessageLookupByLibrary.simpleMessage(
      "请先刷新状态或使用一键修复，然后重新检测网络并复制报告。",
    ),
    "fcboardDiagnosticSuggestionRunNetwork":
        MessageLookupByLibrary.simpleMessage(
          "服务和系统代理配置正常；如需确认节点入口、TLS 和代理链路，请执行网络连通性检测。",
        ),
    "fcboardDiagnosticSuggestionTun": MessageLookupByLibrary.simpleMessage(
      "当前连接可以使用；只有部分应用无法使用系统代理时才需要启用 TUN。",
    ),
    "fcboardDiagnosticSummaryTitle": MessageLookupByLibrary.simpleMessage(
      "FastCat 诊断报告",
    ),
    "fcboardDiagnosticsCenter": MessageLookupByLibrary.simpleMessage("诊断中心"),
    "fcboardDiagnosticsCenterSubtitle": MessageLookupByLibrary.simpleMessage(
      "检查服务状态、代理配置和网络连通性",
    ),
    "fcboardDisconnecting": MessageLookupByLibrary.simpleMessage("正在断开"),
    "fcboardDiscountAmount": MessageLookupByLibrary.simpleMessage("优惠金额"),
    "fcboardDiscounted": MessageLookupByLibrary.simpleMessage("已优惠"),
    "fcboardDiscountedPrice": MessageLookupByLibrary.simpleMessage("优惠后价格"),
    "fcboardDocImageUnavailable": MessageLookupByLibrary.simpleMessage(
      "教程图片暂不可用，请参考文字步骤或联系在线客服。",
    ),
    "fcboardDocsCenter": MessageLookupByLibrary.simpleMessage("使用文档"),
    "fcboardDownloadingConfig": MessageLookupByLibrary.simpleMessage("下载配置文件"),
    "fcboardEmail": MessageLookupByLibrary.simpleMessage("邮箱"),
    "fcboardEmailUnavailable": MessageLookupByLibrary.simpleMessage("邮箱不可用"),
    "fcboardEnableTun": MessageLookupByLibrary.simpleMessage("开启 TUN"),
    "fcboardEnjoyFastNetworkExperience": MessageLookupByLibrary.simpleMessage(
      "享受极速网络体验",
    ),
    "fcboardEnterAmount": MessageLookupByLibrary.simpleMessage("请输入金额"),
    "fcboardEnterCouponCode": MessageLookupByLibrary.simpleMessage("请输入优惠券代码"),
    "fcboardEnterGiftCardCode": MessageLookupByLibrary.simpleMessage(
      "请输入礼品卡兑换码",
    ),
    "fcboardEnterGiftCardCodeHint": MessageLookupByLibrary.simpleMessage(
      "请输入礼品卡兑换码",
    ),
    "fcboardEnterWithdrawAmount": MessageLookupByLibrary.simpleMessage(
      "请输入提现金额",
    ),
    "fcboardExcellent": MessageLookupByLibrary.simpleMessage("优秀"),
    "fcboardExpiredOnDate": m11,
    "fcboardExpiresOnDate": m12,
    "fcboardExpiresOnWithDays": m13,
    "fcboardExpiryTime": MessageLookupByLibrary.simpleMessage("过期时间"),
    "fcboardFailedToCheckPaymentStatus": MessageLookupByLibrary.simpleMessage(
      "检查支付状态失败",
    ),
    "fcboardFailedToGetSubscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "获取订阅信息失败",
    ),
    "fcboardFailedToOpenPaymentLink": MessageLookupByLibrary.simpleMessage(
      "打开支付链接失败",
    ),
    "fcboardFailedToOpenPaymentPage": MessageLookupByLibrary.simpleMessage(
      "打开支付页面失败",
    ),
    "fcboardFair": MessageLookupByLibrary.simpleMessage("一般"),
    "fcboardForceUpdate": MessageLookupByLibrary.simpleMessage("强制更新"),
    "fcboardForgotPassword": MessageLookupByLibrary.simpleMessage("忘记密码"),
    "fcboardGatewayApiLabel": m14,
    "fcboardGatewayCandidateCount": m15,
    "fcboardGatewayStatus": MessageLookupByLibrary.simpleMessage("网关状态"),
    "fcboardGatewayUnavailable": MessageLookupByLibrary.simpleMessage(
      "业务网关暂不可用，请稍后重试",
    ),
    "fcboardGetGroupLinkFailed": MessageLookupByLibrary.simpleMessage(
      "获取群组链接失败",
    ),
    "fcboardGettingIP": MessageLookupByLibrary.simpleMessage("获取中..."),
    "fcboardGiftCardAlreadyUsedByUser": MessageLookupByLibrary.simpleMessage(
      "兑换失败：该礼品卡已被该用户使用",
    ),
    "fcboardGiftCardBalanceValue": m16,
    "fcboardGiftCardCode": MessageLookupByLibrary.simpleMessage("礼品卡兑换码"),
    "fcboardGiftCardCodeLabel": MessageLookupByLibrary.simpleMessage("礼品卡码"),
    "fcboardGiftCardNotFound": MessageLookupByLibrary.simpleMessage(
      "兑换失败：该礼品卡不存在",
    ),
    "fcboardGiftCardPlanDuration": m17,
    "fcboardGiftCardPlanDurationFallback": m18,
    "fcboardGiftCardPlanTraffic": m19,
    "fcboardGiftCardRedeem": MessageLookupByLibrary.simpleMessage("礼品卡兑换"),
    "fcboardGiftCardRedeemSuccessRefreshed":
        MessageLookupByLibrary.simpleMessage("兑换成功：已自动刷新用户信息"),
    "fcboardGiftCardRedeemTitle": MessageLookupByLibrary.simpleMessage("礼品卡兑换"),
    "fcboardGiftCardRedemptionRecords": MessageLookupByLibrary.simpleMessage(
      "兑换记录",
    ),
    "fcboardGiftCardRedemptionsLoadFailed":
        MessageLookupByLibrary.simpleMessage("兑换记录加载失败"),
    "fcboardGiftCardResetPlanTraffic": MessageLookupByLibrary.simpleMessage(
      "重置套餐流量",
    ),
    "fcboardGiftCardSubscriptionDuration": m20,
    "fcboardGiftCardUsageGuideItem1": MessageLookupByLibrary.simpleMessage(
      "1. 使用礼品卡可以兑换余额、流量、套餐时长等。",
    ),
    "fcboardGiftCardUsageGuideItem2": MessageLookupByLibrary.simpleMessage(
      "2. 礼品卡仅限本账户使用。",
    ),
    "fcboardGiftCardUsageGuideItem3": MessageLookupByLibrary.simpleMessage(
      "3. 兑换后无法撤销。",
    ),
    "fcboardGlobalNodes": MessageLookupByLibrary.simpleMessage("全球节点"),
    "fcboardGlobalProxy": MessageLookupByLibrary.simpleMessage("全局代理"),
    "fcboardGood": MessageLookupByLibrary.simpleMessage("良好"),
    "fcboardGotIt": MessageLookupByLibrary.simpleMessage("知道了"),
    "fcboardGroup": MessageLookupByLibrary.simpleMessage("所属组"),
    "fcboardGroupLinkNotConfigured": MessageLookupByLibrary.simpleMessage(
      "未配置群组链接",
    ),
    "fcboardHalfYearlyPayment": MessageLookupByLibrary.simpleMessage("半年付"),
    "fcboardHandleLater": MessageLookupByLibrary.simpleMessage("稍后再说"),
    "fcboardHandlingFee": MessageLookupByLibrary.simpleMessage("手续费"),
    "fcboardHealthCoreRunning": MessageLookupByLibrary.simpleMessage("运行中"),
    "fcboardHealthDisabled": MessageLookupByLibrary.simpleMessage("未开启"),
    "fcboardHealthDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "fcboardHealthDnsCustom": MessageLookupByLibrary.simpleMessage("使用自定义 DNS"),
    "fcboardHealthDnsDefault": MessageLookupByLibrary.simpleMessage("使用默认 DNS"),
    "fcboardHealthEnabled": MessageLookupByLibrary.simpleMessage("已开启"),
    "fcboardHealthHelper": MessageLookupByLibrary.simpleMessage("Helper"),
    "fcboardHealthHelperAvailable": MessageLookupByLibrary.simpleMessage("可用"),
    "fcboardHealthHelperCheckFailed": MessageLookupByLibrary.simpleMessage(
      "检查失败",
    ),
    "fcboardHealthHelperChecking": MessageLookupByLibrary.simpleMessage("检查中"),
    "fcboardHealthHelperNoResponse": MessageLookupByLibrary.simpleMessage(
      "helper HTTP 未响应",
    ),
    "fcboardHealthHelperNotRequired": MessageLookupByLibrary.simpleMessage(
      "当前平台不需要 Windows helper",
    ),
    "fcboardHealthHelperUnavailable": MessageLookupByLibrary.simpleMessage(
      "不可用",
    ),
    "fcboardHealthLastEvent": MessageLookupByLibrary.simpleMessage("最近事件"),
    "fcboardHealthSubscriptionImport": m21,
    "fcboardHealthTunApplied": MessageLookupByLibrary.simpleMessage("已应用"),
    "fcboardHealthTunPending": MessageLookupByLibrary.simpleMessage("等待应用"),
    "fcboardHealthy": MessageLookupByLibrary.simpleMessage("正常"),
    "fcboardHigh": MessageLookupByLibrary.simpleMessage("高"),
    "fcboardHighSpeedNetwork": MessageLookupByLibrary.simpleMessage("高速网络"),
    "fcboardHome": MessageLookupByLibrary.simpleMessage("首页"),
    "fcboardImageUploadUnavailable": MessageLookupByLibrary.simpleMessage(
      "图片上传未配置，请联系管理员",
    ),
    "fcboardImportCancelled": MessageLookupByLibrary.simpleMessage("导入已取消"),
    "fcboardImportFailed": MessageLookupByLibrary.simpleMessage("导入失败"),
    "fcboardImportSuccess": MessageLookupByLibrary.simpleMessage("导入成功"),
    "fcboardImportingSubscription": MessageLookupByLibrary.simpleMessage(
      "正在导入订阅",
    ),
    "fcboardInitConnecting": MessageLookupByLibrary.simpleMessage("正在连接服务器…"),
    "fcboardInitFailed": MessageLookupByLibrary.simpleMessage("初始化失败"),
    "fcboardInitFetchingConfig": MessageLookupByLibrary.simpleMessage(
      "正在获取配置…",
    ),
    "fcboardInitInitializing": MessageLookupByLibrary.simpleMessage("正在初始化…"),
    "fcboardInitPreparing": MessageLookupByLibrary.simpleMessage("正在准备初始化…"),
    "fcboardInitReady": MessageLookupByLibrary.simpleMessage("初始化完成"),
    "fcboardInitializing": MessageLookupByLibrary.simpleMessage("正在初始化"),
    "fcboardInsufficientBalance": MessageLookupByLibrary.simpleMessage("余额不足"),
    "fcboardInvalidCredentials": MessageLookupByLibrary.simpleMessage(
      "用户名或密码错误",
    ),
    "fcboardInvalidOrExpiredCoupon": MessageLookupByLibrary.simpleMessage(
      "优惠券代码无效或已过期",
    ),
    "fcboardInvalidResponseFormat": MessageLookupByLibrary.simpleMessage(
      "服务器返回数据格式错误",
    ),
    "fcboardInvalidWithdrawAmount": MessageLookupByLibrary.simpleMessage(
      "请输入大于 0 且最多两位小数的提现金额",
    ),
    "fcboardInviteCode": MessageLookupByLibrary.simpleMessage("邀请码"),
    "fcboardJoinGroup": MessageLookupByLibrary.simpleMessage("加入群组"),
    "fcboardKeepSubscriptionLinkSafe": MessageLookupByLibrary.simpleMessage(
      "请妥善保管您的订阅链接，不要分享给他人",
    ),
    "fcboardLatencyTestFailed": MessageLookupByLibrary.simpleMessage("测速失败"),
    "fcboardLater": MessageLookupByLibrary.simpleMessage("稍后处理"),
    "fcboardLoadFailedCheckNetwork": MessageLookupByLibrary.simpleMessage(
      "加载失败，请检查网络",
    ),
    "fcboardLoadingConfiguration": MessageLookupByLibrary.simpleMessage(
      "正在加载配置...",
    ),
    "fcboardLoadingFailed": MessageLookupByLibrary.simpleMessage("加载失败"),
    "fcboardLoadingPaymentPage": MessageLookupByLibrary.simpleMessage(
      "正在加载支付页面",
    ),
    "fcboardLocalIP": MessageLookupByLibrary.simpleMessage("本机IP"),
    "fcboardLoggedIn": MessageLookupByLibrary.simpleMessage("已登录"),
    "fcboardLoggingIn": MessageLookupByLibrary.simpleMessage("登录中..."),
    "fcboardLogin": MessageLookupByLibrary.simpleMessage("登录"),
    "fcboardLoginErrorConfigLoad": MessageLookupByLibrary.simpleMessage(
      "配置加载失败，请稍后再试",
    ),
    "fcboardLoginErrorCredentials": MessageLookupByLibrary.simpleMessage(
      "账号或密码错误，请先检查账号密码",
    ),
    "fcboardLoginErrorDeviceLimit": MessageLookupByLibrary.simpleMessage(
      "登录设备已达到上限，请先释放离线设备",
    ),
    "fcboardLoginErrorLimited": MessageLookupByLibrary.simpleMessage(
      "登录尝试过于频繁，请稍后再试",
    ),
    "fcboardLoginErrorNetwork": MessageLookupByLibrary.simpleMessage(
      "服务暂时不可用，请稍后重试",
    ),
    "fcboardLoginExpired": MessageLookupByLibrary.simpleMessage("登录已过期，请重新登录"),
    "fcboardLoginFailed": MessageLookupByLibrary.simpleMessage("登录失败"),
    "fcboardLoginSuccess": MessageLookupByLibrary.simpleMessage("登录成功"),
    "fcboardLoginToViewSubscription": MessageLookupByLibrary.simpleMessage(
      "请登录后查看套餐使用情况",
    ),
    "fcboardLogout": MessageLookupByLibrary.simpleMessage("退出登录"),
    "fcboardLogoutConfirmContent": MessageLookupByLibrary.simpleMessage(
      "确定要退出当前账户吗？退出后需要重新登录。",
    ),
    "fcboardLogoutConfirmTitle": MessageLookupByLibrary.simpleMessage("确认退出"),
    "fcboardLogoutFailed": MessageLookupByLibrary.simpleMessage("退出失败"),
    "fcboardLogoutForceAction": MessageLookupByLibrary.simpleMessage("仍然退出"),
    "fcboardLogoutForceConfirmContent": MessageLookupByLibrary.simpleMessage(
      "强制退出会清除本地登录状态和节点缓存，服务恢复前可能无法再次登录。确定继续吗？",
    ),
    "fcboardLogoutForceConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "确认强制退出",
    ),
    "fcboardLogoutProtectedContent": MessageLookupByLibrary.simpleMessage(
      "当前服务连接异常，退出后可能暂时无法重新登录。建议保留当前登录状态，等待服务恢复。",
    ),
    "fcboardLogoutProtectedTitle": MessageLookupByLibrary.simpleMessage(
      "登录保护已开启",
    ),
    "fcboardLogoutSuccess": MessageLookupByLibrary.simpleMessage("已退出登录"),
    "fcboardLow": MessageLookupByLibrary.simpleMessage("低"),
    "fcboardManageDevices": MessageLookupByLibrary.simpleMessage("管理设备"),
    "fcboardMaybeLater": MessageLookupByLibrary.simpleMessage("稍后再说"),
    "fcboardMedium": MessageLookupByLibrary.simpleMessage("中"),
    "fcboardMine": MessageLookupByLibrary.simpleMessage("我的"),
    "fcboardMissingRequiredField": MessageLookupByLibrary.simpleMessage(
      "缺少必要字段",
    ),
    "fcboardModeNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "当前节点不支持目标模式，请先选择其他节点。",
    ),
    "fcboardMonthlyPayment": MessageLookupByLibrary.simpleMessage("月付"),
    "fcboardMonthlyRenewal": MessageLookupByLibrary.simpleMessage("每月续费"),
    "fcboardMustUpdate": MessageLookupByLibrary.simpleMessage("必须更新"),
    "fcboardMyServices": MessageLookupByLibrary.simpleMessage("我的服务"),
    "fcboardMyTickets": MessageLookupByLibrary.simpleMessage("我的工单"),
    "fcboardMyWallet": MessageLookupByLibrary.simpleMessage("我的钱包"),
    "fcboardNeedsAttention": MessageLookupByLibrary.simpleMessage("需要处理"),
    "fcboardNetworkConnectionFailed": MessageLookupByLibrary.simpleMessage(
      "网络连接失败，请检查网络设置",
    ),
    "fcboardNetworkDiagnostics": MessageLookupByLibrary.simpleMessage("网络诊断"),
    "fcboardNetworkDiagnosticsConclusion": MessageLookupByLibrary.simpleMessage(
      "诊断结论",
    ),
    "fcboardNetworkDiagnosticsConclusionConfiguration":
        MessageLookupByLibrary.simpleMessage(
          "代理配置尚未成功应用，或当前节点不在内核中。请先重新加载订阅或配置；这不代表本地网络或节点 DNS 故障。",
        ),
    "fcboardNetworkDiagnosticsConclusionCoreUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "未获得可用的内核诊断结果。请先检查核心及配置状态，再重新检测；不能据此判断本地网络故障。",
        ),
    "fcboardNetworkDiagnosticsConclusionDisconnectedDns":
        MessageLookupByLibrary.simpleMessage(
          "VPN 尚未连接，且基础网络 DNS 结果异常；请先修复本地网络或 DNS，再诊断节点链路。",
        ),
    "fcboardNetworkDiagnosticsConclusionDisconnectedHealthy":
        MessageLookupByLibrary.simpleMessage(
          "VPN 尚未连接；基础网络工作正常，连接 VPN 后可继续诊断节点链路。",
        ),
    "fcboardNetworkDiagnosticsConclusionDisconnectedNetwork":
        MessageLookupByLibrary.simpleMessage("VPN 尚未连接，且基础网络可能异常或无法连接外网。"),
    "fcboardNetworkDiagnosticsConclusionDns":
        MessageLookupByLibrary.simpleMessage("DNS 解析结果异常，请检查 DNS 设置或当前网络。"),
    "fcboardNetworkDiagnosticsConclusionHealthy":
        MessageLookupByLibrary.simpleMessage("DNS 与网络链路工作正常。"),
    "fcboardNetworkDiagnosticsConclusionNetwork":
        MessageLookupByLibrary.simpleMessage("本地网络可能异常或无法连接外网。"),
    "fcboardNetworkDiagnosticsConclusionNoNetwork":
        MessageLookupByLibrary.simpleMessage(
          "当前设备没有可用网络连接。代理内核虽然正在运行，但无法访问本地网络或互联网；请检查 Wi-Fi、网线或系统网络设置。",
        ),
    "fcboardNetworkDiagnosticsConclusionNodeDns":
        MessageLookupByLibrary.simpleMessage("当前网络无法解析所选节点的入口域名。"),
    "fcboardNetworkDiagnosticsConclusionNodeUnknown":
        MessageLookupByLibrary.simpleMessage("VPN 已连接，但无法识别当前使用的节点。"),
    "fcboardNetworkDiagnosticsConclusionProtocol":
        MessageLookupByLibrary.simpleMessage("节点入口可达，但代理协议握手失败，请检查传输方式和鉴权参数。"),
    "fcboardNetworkDiagnosticsConclusionProxy":
        MessageLookupByLibrary.simpleMessage("当前代理节点或代理链路不可用。"),
    "fcboardNetworkDiagnosticsConclusionProxyWorking":
        MessageLookupByLibrary.simpleMessage("代理链路正常，当前网络部分直连目标受限，不影响代理使用。"),
    "fcboardNetworkDiagnosticsConclusionRouteUncertain":
        MessageLookupByLibrary.simpleMessage(
          "本机基准与节点检测均未通过，但 VPN/TUN 可能影响系统路由；目前无法区分本地网络与代理链路故障。请先检查核心、配置和 TUN 状态。",
        ),
    "fcboardNetworkDiagnosticsConclusionTcp":
        MessageLookupByLibrary.simpleMessage(
          "本机 HTTPS 基准可达，但所选节点的 TCP 入口连接超时；该入口可能不可达或受到当前网络限制。",
        ),
    "fcboardNetworkDiagnosticsConclusionTcpRefused":
        MessageLookupByLibrary.simpleMessage("所选节点拒绝 TCP 连接，请检查服务器进程和监听端口。"),
    "fcboardNetworkDiagnosticsConclusionTls":
        MessageLookupByLibrary.simpleMessage(
          "TCP 连接成功，但节点 TLS 握手失败，请检查 SNI、证书或当前网络的 TLS 过滤。",
        ),
    "fcboardNetworkDiagnosticsConclusionUdp":
        MessageLookupByLibrary.simpleMessage(
          "本机 HTTPS 基准可达，但 UDP 节点测试超时；当前网络可能不支持或限制 UDP。",
        ),
    "fcboardNetworkDiagnosticsConnectFirst":
        MessageLookupByLibrary.simpleMessage("请先连接 VPN，再进行网络连通性诊断。"),
    "fcboardNetworkDiagnosticsConnected": MessageLookupByLibrary.simpleMessage(
      "已连接",
    ),
    "fcboardNetworkDiagnosticsCopied": MessageLookupByLibrary.simpleMessage(
      "诊断报告已复制",
    ),
    "fcboardNetworkDiagnosticsCopyReport": MessageLookupByLibrary.simpleMessage(
      "复制报告",
    ),
    "fcboardNetworkDiagnosticsCoreUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "未获得可用的内核分层诊断结果；未执行的项目已跳过，本机 HTTPS 结果单独展示。",
        ),
    "fcboardNetworkDiagnosticsDescription":
        MessageLookupByLibrary.simpleMessage(
          "DNS 检测使用系统解析器；节点诊断会继续检测实际入口 DNS、TCP 或 UDP 传输、代理握手及 HTTP 连通性。",
        ),
    "fcboardNetworkDiagnosticsDeviceHttp": MessageLookupByLibrary.simpleMessage(
      "本机 HTTP 204",
    ),
    "fcboardNetworkDiagnosticsDirectHttps":
        MessageLookupByLibrary.simpleMessage("本机 HTTPS（不经内核测试接口）"),
    "fcboardNetworkDiagnosticsDisconnected":
        MessageLookupByLibrary.simpleMessage("未连接"),
    "fcboardNetworkDiagnosticsDisconnectedInvalidated":
        MessageLookupByLibrary.simpleMessage("VPN 已断开，网络诊断已停止，当前结果已清除。"),
    "fcboardNetworkDiagnosticsDns": MessageLookupByLibrary.simpleMessage(
      "DNS 解析",
    ),
    "fcboardNetworkDiagnosticsDomain": MessageLookupByLibrary.simpleMessage(
      "域名",
    ),
    "fcboardNetworkDiagnosticsDownloadAverageSpeed":
        MessageLookupByLibrary.simpleMessage("平均下载速度"),
    "fcboardNetworkDiagnosticsDownloadCancel":
        MessageLookupByLibrary.simpleMessage("停止测速"),
    "fcboardNetworkDiagnosticsDownloadCancelled":
        MessageLookupByLibrary.simpleMessage("测速已停止"),
    "fcboardNetworkDiagnosticsDownloadFailed":
        MessageLookupByLibrary.simpleMessage("未能测得下载速度"),
    "fcboardNetworkDiagnosticsDownloadNoNode":
        MessageLookupByLibrary.simpleMessage("已跳过 · 当前没有可测速的代理节点"),
    "fcboardNetworkDiagnosticsDownloadRunning":
        MessageLookupByLibrary.simpleMessage("正在测量下载速度…"),
    "fcboardNetworkDiagnosticsDownloadSampleTime":
        MessageLookupByLibrary.simpleMessage("采样用时"),
    "fcboardNetworkDiagnosticsDownloadSecondsUnit":
        MessageLookupByLibrary.simpleMessage("秒"),
    "fcboardNetworkDiagnosticsDownloadShort":
        MessageLookupByLibrary.simpleMessage("采样时间较短"),
    "fcboardNetworkDiagnosticsDownloadSpeed":
        MessageLookupByLibrary.simpleMessage("下载测速"),
    "fcboardNetworkDiagnosticsDownloadTotalBytes":
        MessageLookupByLibrary.simpleMessage("总下载量"),
    "fcboardNetworkDiagnosticsDownloadTrafficNote":
        MessageLookupByLibrary.simpleMessage(
          "诊断会通过当前节点进行下载测速，最多持续 10 秒，可能消耗最多 100 MB 流量。",
        ),
    "fcboardNetworkDiagnosticsEmptyResult":
        MessageLookupByLibrary.simpleMessage("返回结果为空"),
    "fcboardNetworkDiagnosticsEndpointUnavailable":
        MessageLookupByLibrary.simpleMessage("无法获取节点入口信息"),
    "fcboardNetworkDiagnosticsExpectedFakeIp":
        MessageLookupByLibrary.simpleMessage("当前 fake-ip 模式的正常结果"),
    "fcboardNetworkDiagnosticsHttpFailed": MessageLookupByLibrary.simpleMessage(
      "代理已连接，但 HTTP 测试失败",
    ),
    "fcboardNetworkDiagnosticsHttps": MessageLookupByLibrary.simpleMessage(
      "HTTPS 连通性",
    ),
    "fcboardNetworkDiagnosticsIpConnectivity":
        MessageLookupByLibrary.simpleMessage("本机 IPv4 / IPv6（系统路由）"),
    "fcboardNetworkDiagnosticsLocalProxy": MessageLookupByLibrary.simpleMessage(
      "实际代理链路（经本地代理端口）",
    ),
    "fcboardNetworkDiagnosticsLocalProxyFailed":
        MessageLookupByLibrary.simpleMessage(
          "所选节点测试通过，但实际代理链路失败，请检查代理组实际选择后重试。",
        ),
    "fcboardNetworkDiagnosticsNativeRouteNote":
        MessageLookupByLibrary.simpleMessage("经系统路由测试，可能受 VPN 影响。"),
    "fcboardNetworkDiagnosticsNetworkEthernet":
        MessageLookupByLibrary.simpleMessage("有线网络"),
    "fcboardNetworkDiagnosticsNetworkMobile":
        MessageLookupByLibrary.simpleMessage("移动网络"),
    "fcboardNetworkDiagnosticsNetworkNone":
        MessageLookupByLibrary.simpleMessage("无网络连接"),
    "fcboardNetworkDiagnosticsNetworkOther":
        MessageLookupByLibrary.simpleMessage("其他网络"),
    "fcboardNetworkDiagnosticsNetworkType":
        MessageLookupByLibrary.simpleMessage("网络类型"),
    "fcboardNetworkDiagnosticsNode": MessageLookupByLibrary.simpleMessage(
      "当前节点",
    ),
    "fcboardNetworkDiagnosticsNodeDns": MessageLookupByLibrary.simpleMessage(
      "节点 DNS",
    ),
    "fcboardNetworkDiagnosticsNodeDnsFailed":
        MessageLookupByLibrary.simpleMessage("节点域名解析失败"),
    "fcboardNetworkDiagnosticsNodeDnsSuccess":
        MessageLookupByLibrary.simpleMessage("节点域名解析成功"),
    "fcboardNetworkDiagnosticsNodeEndpoint":
        MessageLookupByLibrary.simpleMessage("节点入口"),
    "fcboardNetworkDiagnosticsNodeHandshake":
        MessageLookupByLibrary.simpleMessage("TLS / 代理握手 / HTTP"),
    "fcboardNetworkDiagnosticsNodeHttpSuccess":
        MessageLookupByLibrary.simpleMessage("节点握手与 HTTP 测试成功"),
    "fcboardNetworkDiagnosticsNodeLayers": MessageLookupByLibrary.simpleMessage(
      "节点分层检测",
    ),
    "fcboardNetworkDiagnosticsNodeTcp": MessageLookupByLibrary.simpleMessage(
      "TCP 端口",
    ),
    "fcboardNetworkDiagnosticsNodeTls": MessageLookupByLibrary.simpleMessage(
      "TLS 握手",
    ),
    "fcboardNetworkDiagnosticsProtocolFailed":
        MessageLookupByLibrary.simpleMessage("节点入口可达，但代理协议握手失败"),
    "fcboardNetworkDiagnosticsProxyHttps": MessageLookupByLibrary.simpleMessage(
      "节点代理 HTTPS（境外参考）",
    ),
    "fcboardNetworkDiagnosticsReachable": MessageLookupByLibrary.simpleMessage(
      "可连接",
    ),
    "fcboardNetworkDiagnosticsReportTitle":
        MessageLookupByLibrary.simpleMessage("FastCat 网络诊断报告"),
    "fcboardNetworkDiagnosticsRunning": MessageLookupByLibrary.simpleMessage(
      "诊断中…",
    ),
    "fcboardNetworkDiagnosticsRunningTime":
        MessageLookupByLibrary.simpleMessage("运行时间"),
    "fcboardNetworkDiagnosticsSkippedPrerequisite":
        MessageLookupByLibrary.simpleMessage("前置条件未满足，此项未执行"),
    "fcboardNetworkDiagnosticsStart": MessageLookupByLibrary.simpleMessage(
      "开始诊断",
    ),
    "fcboardNetworkDiagnosticsSubtitle": MessageLookupByLibrary.simpleMessage(
      "检查 VPN 状态、DNS 解析和 HTTPS 连通性",
    ),
    "fcboardNetworkDiagnosticsSuspiciousAddress":
        MessageLookupByLibrary.simpleMessage("疑似 DNS 污染：私网或保留地址"),
    "fcboardNetworkDiagnosticsTargetBaidu":
        MessageLookupByLibrary.simpleMessage("百度"),
    "fcboardNetworkDiagnosticsTargetHuawei204":
        MessageLookupByLibrary.simpleMessage("华为 204"),
    "fcboardNetworkDiagnosticsTargetVivo204":
        MessageLookupByLibrary.simpleMessage("vivo 204"),
    "fcboardNetworkDiagnosticsTargetXiaomi204":
        MessageLookupByLibrary.simpleMessage("小米 204"),
    "fcboardNetworkDiagnosticsTcpRefused": MessageLookupByLibrary.simpleMessage(
      "TCP 连接被拒绝，服务器端口可能未监听",
    ),
    "fcboardNetworkDiagnosticsTcpSkippedUdp":
        MessageLookupByLibrary.simpleMessage("当前节点基于 UDP，不适用 TCP 端口检测"),
    "fcboardNetworkDiagnosticsTcpSuccess": MessageLookupByLibrary.simpleMessage(
      "TCP 连接成功",
    ),
    "fcboardNetworkDiagnosticsTcpTimeout": MessageLookupByLibrary.simpleMessage(
      "TCP 连接超时，节点入口可能不可达或受到当前网络限制",
    ),
    "fcboardNetworkDiagnosticsTcpUnreachable":
        MessageLookupByLibrary.simpleMessage("没有到节点入口的可用路由"),
    "fcboardNetworkDiagnosticsTestDomain": MessageLookupByLibrary.simpleMessage(
      "测试域名",
    ),
    "fcboardNetworkDiagnosticsTime": MessageLookupByLibrary.simpleMessage("时间"),
    "fcboardNetworkDiagnosticsTimeout": MessageLookupByLibrary.simpleMessage(
      "请求超时",
    ),
    "fcboardNetworkDiagnosticsTlsFailed": MessageLookupByLibrary.simpleMessage(
      "TCP 已连接，但 TLS 握手失败",
    ),
    "fcboardNetworkDiagnosticsUdpFailed": MessageLookupByLibrary.simpleMessage(
      "UDP 节点测试超时，当前网络可能不支持或限制 UDP",
    ),
    "fcboardNetworkDiagnosticsUnavailable":
        MessageLookupByLibrary.simpleMessage("不可用"),
    "fcboardNetworkDiagnosticsUnreachable":
        MessageLookupByLibrary.simpleMessage("无法连接"),
    "fcboardNetworkDiagnosticsViaNode": MessageLookupByLibrary.simpleMessage(
      "经当前节点",
    ),
    "fcboardNetworkDiagnosticsVpnRequired":
        MessageLookupByLibrary.simpleMessage(
          "VPN 尚未连接，已跳过节点 DNS、端口、TLS 和代理链路检测。",
        ),
    "fcboardNetworkDiagnosticsVpnStatus": MessageLookupByLibrary.simpleMessage(
      "VPN 状态",
    ),
    "fcboardNewPeriodCheckingResult": MessageLookupByLibrary.simpleMessage(
      "正在检查操作结果",
    ),
    "fcboardNewPeriodConfirmContent": MessageLookupByLibrary.simpleMessage(
      "开启后将重置已使用流量，并扣除当前流量周期剩余的套餐时长。此操作无法撤销，是否继续？",
    ),
    "fcboardNewPeriodFailed": MessageLookupByLibrary.simpleMessage(
      "开启新的流量周期失败，请稍后重试",
    ),
    "fcboardNewPeriodInsufficientDuration":
        MessageLookupByLibrary.simpleMessage("套餐剩余时长不足，无法开启新周期"),
    "fcboardNewPeriodNotAllowed": MessageLookupByLibrary.simpleMessage(
      "当前套餐不支持开启新周期",
    ),
    "fcboardNewPeriodResultUncertainContent":
        MessageLookupByLibrary.simpleMessage(
          "网络响应异常，暂时无法确认新的流量周期是否已开启。请检查结果，不要重复提交。",
        ),
    "fcboardNewPeriodResultUncertainTitle":
        MessageLookupByLibrary.simpleMessage("暂时无法确认操作结果"),
    "fcboardNewPeriodStarting": MessageLookupByLibrary.simpleMessage(
      "正在开启新的流量周期",
    ),
    "fcboardNewPeriodSuccess": MessageLookupByLibrary.simpleMessage(
      "新的流量周期已开启",
    ),
    "fcboardNewPeriodTrafficExhaustedDetail":
        MessageLookupByLibrary.simpleMessage("套餐流量已用完，点击「开启下一周期」查看是否可提前开启。"),
    "fcboardNewVersionFound": MessageLookupByLibrary.simpleMessage("发现新版本"),
    "fcboardNext": MessageLookupByLibrary.simpleMessage("下一条"),
    "fcboardNoAvailableNodes": MessageLookupByLibrary.simpleMessage("暂无可用节点"),
    "fcboardNoAvailablePlan": MessageLookupByLibrary.simpleMessage("无可用套餐"),
    "fcboardNoAvailableSubscription": MessageLookupByLibrary.simpleMessage(
      "无可用套餐",
    ),
    "fcboardNoDocuments": MessageLookupByLibrary.simpleMessage("暂无文档"),
    "fcboardNoGatewayActive": MessageLookupByLibrary.simpleMessage("暂无可用网关"),
    "fcboardNoGiftCardRedemptions": MessageLookupByLibrary.simpleMessage(
      "暂无兑换记录",
    ),
    "fcboardNoInternetConnection": MessageLookupByLibrary.simpleMessage(
      "无网络连接，请检查网络设置",
    ),
    "fcboardNoLatestNotice": MessageLookupByLibrary.simpleMessage("当前没有最新公告"),
    "fcboardNoMessages": MessageLookupByLibrary.simpleMessage("暂无消息"),
    "fcboardNoNotice": MessageLookupByLibrary.simpleMessage("暂无公告"),
    "fcboardNoOrderRecords": MessageLookupByLibrary.simpleMessage("暂无订单记录"),
    "fcboardNoPaymentMethods": MessageLookupByLibrary.simpleMessage("暂无可用支付方式"),
    "fcboardNoPlansAvailable": MessageLookupByLibrary.simpleMessage("暂无套餐信息"),
    "fcboardNoSubscriptionInfo": MessageLookupByLibrary.simpleMessage("暂无套餐信息"),
    "fcboardNoSubscriptionPlans": MessageLookupByLibrary.simpleMessage(
      "暂无套餐信息",
    ),
    "fcboardNoTicketRecords": MessageLookupByLibrary.simpleMessage("暂无工单记录"),
    "fcboardNoTrafficRecords": MessageLookupByLibrary.simpleMessage("暂无流量记录"),
    "fcboardNodeCount": m22,
    "fcboardNodeHealth": MessageLookupByLibrary.simpleMessage("节点状态"),
    "fcboardNodeName": MessageLookupByLibrary.simpleMessage("节点名称"),
    "fcboardNodeSelection": MessageLookupByLibrary.simpleMessage("节点选择"),
    "fcboardNone": MessageLookupByLibrary.simpleMessage("无"),
    "fcboardNormal": MessageLookupByLibrary.simpleMessage("普通"),
    "fcboardNotLoggedIn": MessageLookupByLibrary.simpleMessage("未登录"),
    "fcboardNoticeLoading": MessageLookupByLibrary.simpleMessage("正在加载公告…"),
    "fcboardNoticeTitle": MessageLookupByLibrary.simpleMessage("公告"),
    "fcboardNoticeUnavailable": MessageLookupByLibrary.simpleMessage(
      "暂时无法获取公告",
    ),
    "fcboardOfflineButActive": MessageLookupByLibrary.simpleMessage("离线占用"),
    "fcboardOneClickRepair": MessageLookupByLibrary.simpleMessage("一键修复"),
    "fcboardOneTimePayment": MessageLookupByLibrary.simpleMessage("一次性"),
    "fcboardOnlineSupport": MessageLookupByLibrary.simpleMessage("在线客服"),
    "fcboardOpenCameraSettings": MessageLookupByLibrary.simpleMessage(
      "去设置开启相机",
    ),
    "fcboardOpenPaymentFailed": MessageLookupByLibrary.simpleMessage(
      "打开支付页面失败",
    ),
    "fcboardOpenPaymentLinkFailed": MessageLookupByLibrary.simpleMessage(
      "打开支付链接失败",
    ),
    "fcboardOperationFailed": MessageLookupByLibrary.simpleMessage("操作失败"),
    "fcboardOperationTips": MessageLookupByLibrary.simpleMessage("操作提示"),
    "fcboardOrderAmount": MessageLookupByLibrary.simpleMessage("订单金额"),
    "fcboardOrderCreationFailed": MessageLookupByLibrary.simpleMessage(
      "创建订单失败",
    ),
    "fcboardOrderInfo": MessageLookupByLibrary.simpleMessage("订单信息"),
    "fcboardOrderLoadingFailed": MessageLookupByLibrary.simpleMessage("订单加载失败"),
    "fcboardOrderNotFound": MessageLookupByLibrary.simpleMessage("订单不存在"),
    "fcboardOrderNumber": MessageLookupByLibrary.simpleMessage("订单号"),
    "fcboardOrderRecords": MessageLookupByLibrary.simpleMessage("订单记录"),
    "fcboardOrderStatus": MessageLookupByLibrary.simpleMessage("订单状态"),
    "fcboardOrderStatusCancelled": MessageLookupByLibrary.simpleMessage("已取消"),
    "fcboardOrderStatusCompleted": MessageLookupByLibrary.simpleMessage("已完成"),
    "fcboardOrderStatusOffset": MessageLookupByLibrary.simpleMessage("已抵扣"),
    "fcboardOrderStatusOpening": MessageLookupByLibrary.simpleMessage("开通中"),
    "fcboardOrderStatusPending": MessageLookupByLibrary.simpleMessage("待支付"),
    "fcboardOriginalPrice": MessageLookupByLibrary.simpleMessage("原价"),
    "fcboardPackageAmount": MessageLookupByLibrary.simpleMessage("套餐金额"),
    "fcboardPassword": MessageLookupByLibrary.simpleMessage("密码"),
    "fcboardPasswordChanged": MessageLookupByLibrary.simpleMessage("密码修改成功"),
    "fcboardPasswordChangedRememberFailed":
        MessageLookupByLibrary.simpleMessage("密码已修改，下次登录请手动输入新密码"),
    "fcboardPayNow": MessageLookupByLibrary.simpleMessage("立即支付"),
    "fcboardPayableAmount": MessageLookupByLibrary.simpleMessage("应付金额"),
    "fcboardPaymentCancelled": MessageLookupByLibrary.simpleMessage("支付已取消"),
    "fcboardPaymentComplete": MessageLookupByLibrary.simpleMessage("支付完成"),
    "fcboardPaymentCompleted": MessageLookupByLibrary.simpleMessage("支付完成！"),
    "fcboardPaymentFailed": MessageLookupByLibrary.simpleMessage("支付失败"),
    "fcboardPaymentGateway": MessageLookupByLibrary.simpleMessage("支付网关"),
    "fcboardPaymentInfo": MessageLookupByLibrary.simpleMessage("支付信息"),
    "fcboardPaymentInstructions1": MessageLookupByLibrary.simpleMessage(
      "1. 系统已自动为您打开支付页面",
    ),
    "fcboardPaymentInstructions2": MessageLookupByLibrary.simpleMessage(
      "2. 请在浏览器中完成支付操作",
    ),
    "fcboardPaymentInstructions3": MessageLookupByLibrary.simpleMessage(
      "3. 支付完成后返回应用，系统将自动检测",
    ),
    "fcboardPaymentLink": MessageLookupByLibrary.simpleMessage("支付链接"),
    "fcboardPaymentLinkCopied": MessageLookupByLibrary.simpleMessage(
      "支付链接已复制到剪贴板",
    ),
    "fcboardPaymentMethodVerified": MessageLookupByLibrary.simpleMessage(
      "支付方式验证通过",
    ),
    "fcboardPaymentMethodVerifiedPreparing":
        MessageLookupByLibrary.simpleMessage("支付方式已验证，准备跳转到支付页面"),
    "fcboardPaymentMethods": MessageLookupByLibrary.simpleMessage("支付方式"),
    "fcboardPaymentPageAutoOpened": MessageLookupByLibrary.simpleMessage(
      "1. 系统已自动为您打开支付页面",
    ),
    "fcboardPaymentPageOpenedCompleteAndReturn":
        MessageLookupByLibrary.simpleMessage("支付页面已打开，请完成支付并返回应用"),
    "fcboardPaymentPageOpenedInBrowser": MessageLookupByLibrary.simpleMessage(
      "已在浏览器中打开支付页面，完成支付后请返回应用",
    ),
    "fcboardPaymentSuccess": MessageLookupByLibrary.simpleMessage("支付成功"),
    "fcboardPaymentSuccessful": MessageLookupByLibrary.simpleMessage(
      "🎉 支付成功！",
    ),
    "fcboardPendingOrdersHint": MessageLookupByLibrary.simpleMessage(
      "如已支付未到账，可在订单页刷新状态",
    ),
    "fcboardPeriod": MessageLookupByLibrary.simpleMessage("周期"),
    "fcboardPlanBased": MessageLookupByLibrary.simpleMessage("基于套餐"),
    "fcboardPlanExpiryReminder": MessageLookupByLibrary.simpleMessage(
      "套餐到期邮件提醒",
    ),
    "fcboardPlanInfo": MessageLookupByLibrary.simpleMessage("购买订阅"),
    "fcboardPlanName": MessageLookupByLibrary.simpleMessage("套餐名称"),
    "fcboardPlanNotFound": MessageLookupByLibrary.simpleMessage("套餐不存在"),
    "fcboardPlans": MessageLookupByLibrary.simpleMessage("商店"),
    "fcboardPleaseEnterGiftCardCode": MessageLookupByLibrary.simpleMessage(
      "请输入礼品卡码",
    ),
    "fcboardPleaseSelectPaymentPeriod": MessageLookupByLibrary.simpleMessage(
      "请选择购买周期",
    ),
    "fcboardPleaseWait": MessageLookupByLibrary.simpleMessage("请稍候"),
    "fcboardPoor": MessageLookupByLibrary.simpleMessage("较差"),
    "fcboardPreparingImport": MessageLookupByLibrary.simpleMessage("准备导入"),
    "fcboardPreparingPaymentPage": MessageLookupByLibrary.simpleMessage(
      "正在准备支付页面，即将跳转",
    ),
    "fcboardPrevious": MessageLookupByLibrary.simpleMessage("上一条"),
    "fcboardPriority": MessageLookupByLibrary.simpleMessage("优先级"),
    "fcboardProcessing": MessageLookupByLibrary.simpleMessage("处理中..."),
    "fcboardProductInfo": MessageLookupByLibrary.simpleMessage("商品信息"),
    "fcboardProfessionalSupport": MessageLookupByLibrary.simpleMessage("专业客服"),
    "fcboardProfile": MessageLookupByLibrary.simpleMessage("配置文件"),
    "fcboardProtectNetworkPrivacy": MessageLookupByLibrary.simpleMessage(
      "保护您的网络隐私",
    ),
    "fcboardProxy": MessageLookupByLibrary.simpleMessage("代理"),
    "fcboardProxyActualAddress": MessageLookupByLibrary.simpleMessage("系统实际地址"),
    "fcboardProxyClientSetting": MessageLookupByLibrary.simpleMessage("客户端设置"),
    "fcboardProxyExpectedAddress": MessageLookupByLibrary.simpleMessage("期望地址"),
    "fcboardProxyListening": MessageLookupByLibrary.simpleMessage("监听正常"),
    "fcboardProxyLocalPort": MessageLookupByLibrary.simpleMessage("本地端口"),
    "fcboardProxyMode": MessageLookupByLibrary.simpleMessage("代理模式"),
    "fcboardProxyModeDirectDescription": MessageLookupByLibrary.simpleMessage(
      "所有流量都直接连接，不使用代理",
    ),
    "fcboardProxyModeGlobalDescription": MessageLookupByLibrary.simpleMessage(
      "全球网络均通过代理进行访问（建议特殊网址无法访问时使用）",
    ),
    "fcboardProxyModeRuleDescription": MessageLookupByLibrary.simpleMessage(
      "智能区分目标网络地区实现加速（推荐使用）",
    ),
    "fcboardProxyNotListening": MessageLookupByLibrary.simpleMessage("未监听"),
    "fcboardProxyRepairCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "代理核心未运行，已停止残留系统代理。请先连接后再执行一键修复。",
    ),
    "fcboardProxyRepairHelperFailed": MessageLookupByLibrary.simpleMessage(
      "TUN 修复失败：Helper 不可用或未获得授权，请检查权限和 Helper 服务状态。",
    ),
    "fcboardProxyRepairPortUnavailable": MessageLookupByLibrary.simpleMessage(
      "本地代理端口未监听，已停止残留系统代理，请重新连接。",
    ),
    "fcboardProxyRepairTimeout": MessageLookupByLibrary.simpleMessage(
      "连接修复超时，请重新连接；如仍失败，请复制运行日志排查。",
    ),
    "fcboardProxyRepairVerifyFailed": MessageLookupByLibrary.simpleMessage(
      "修复后回读验证失败，系统代理 IP 或端口仍不匹配。",
    ),
    "fcboardProxyRepairWriteFailed": MessageLookupByLibrary.simpleMessage(
      "写入设备系统代理设置失败。",
    ),
    "fcboardProxySelectionFailed": MessageLookupByLibrary.simpleMessage(
      "节点选择未生效，请重新选择节点。",
    ),
    "fcboardProxyStatusClientDisabled": MessageLookupByLibrary.simpleMessage(
      "客户端系统代理设置未开启",
    ),
    "fcboardProxyStatusMismatch": MessageLookupByLibrary.simpleMessage(
      "系统代理 IP 或端口与客户端不一致",
    ),
    "fcboardProxyStatusPortUnavailable": MessageLookupByLibrary.simpleMessage(
      "本地代理端口未监听",
    ),
    "fcboardProxyStatusReadFailed": MessageLookupByLibrary.simpleMessage(
      "无法读取系统代理状态",
    ),
    "fcboardProxyStatusSource": MessageLookupByLibrary.simpleMessage("系统来源"),
    "fcboardProxyStatusStale": MessageLookupByLibrary.simpleMessage(
      "代理核心已停止，但系统仍残留代理设置",
    ),
    "fcboardProxyStatusSystemDisabled": MessageLookupByLibrary.simpleMessage(
      "设备系统代理未开启",
    ),
    "fcboardProxyStatusTunActive": MessageLookupByLibrary.simpleMessage(
      "TUN 已生效，无需开启系统代理",
    ),
    "fcboardPurchasePlan": MessageLookupByLibrary.simpleMessage("购买套餐"),
    "fcboardPurchaseSubscription": MessageLookupByLibrary.simpleMessage("购买套餐"),
    "fcboardPurchaseSubscriptionToUse": MessageLookupByLibrary.simpleMessage(
      "请购买套餐后使用",
    ),
    "fcboardPurchaseTraffic": MessageLookupByLibrary.simpleMessage("购买流量"),
    "fcboardQrAuthorizeConfirm": MessageLookupByLibrary.simpleMessage("确认登录"),
    "fcboardQrAuthorizeFailed": MessageLookupByLibrary.simpleMessage(
      "授权失败，请重试",
    ),
    "fcboardQrAuthorizeMessage": MessageLookupByLibrary.simpleMessage(
      "确认允许这台电脑或电视登录你的快猫账号吗？",
    ),
    "fcboardQrAuthorizeSuccess": MessageLookupByLibrary.simpleMessage(
      "已允许设备登录",
    ),
    "fcboardQrAuthorizeTitle": MessageLookupByLibrary.simpleMessage("登录新设备"),
    "fcboardQrExpired": MessageLookupByLibrary.simpleMessage("二维码已过期"),
    "fcboardQrExpiredSemantics": MessageLookupByLibrary.simpleMessage(
      "二维码已过期，按确认键刷新二维码",
    ),
    "fcboardQrExpiresIn": m23,
    "fcboardQrGenerating": MessageLookupByLibrary.simpleMessage("正在生成二维码…"),
    "fcboardQrInvalidCode": MessageLookupByLibrary.simpleMessage(
      "请扫描有效的快猫电脑或电视登录二维码",
    ),
    "fcboardQrLoadFailed": MessageLookupByLibrary.simpleMessage("二维码加载失败"),
    "fcboardQrLogin": MessageLookupByLibrary.simpleMessage("扫码登录"),
    "fcboardQrLoginDescription": MessageLookupByLibrary.simpleMessage(
      "使用已登录快猫的手机扫描并确认",
    ),
    "fcboardQrLoginFailed": MessageLookupByLibrary.simpleMessage("登录失败，请刷新二维码"),
    "fcboardQrReadySemantics": m24,
    "fcboardQrRefresh": MessageLookupByLibrary.simpleMessage("刷新二维码"),
    "fcboardQrRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "二维码刷新失败，请稍后重试",
    ),
    "fcboardQrScannerHint": MessageLookupByLibrary.simpleMessage(
      "扫描电脑或电视上的登录二维码\n可双指缩放",
    ),
    "fcboardQrScannerTitle": MessageLookupByLibrary.simpleMessage("扫一扫登录设备"),
    "fcboardQrUnavailable": MessageLookupByLibrary.simpleMessage("二维码不可用"),
    "fcboardQuarterlyPayment": MessageLookupByLibrary.simpleMessage("季付"),
    "fcboardRecharge": MessageLookupByLibrary.simpleMessage("充值"),
    "fcboardRechargeAmount": MessageLookupByLibrary.simpleMessage("充值金额"),
    "fcboardRechargeBalance": MessageLookupByLibrary.simpleMessage("余额充值"),
    "fcboardRechargeBalanceTip": MessageLookupByLibrary.simpleMessage(
      "充值金额将进入账户余额，可用于购买套餐或支付订单。",
    ),
    "fcboardRechargeBonus": MessageLookupByLibrary.simpleMessage("充值奖励"),
    "fcboardRechargeNow": MessageLookupByLibrary.simpleMessage("立即充值"),
    "fcboardRedeemFailed": MessageLookupByLibrary.simpleMessage("兑换失败"),
    "fcboardRedeemFailedWithError": m25,
    "fcboardRedeemNow": MessageLookupByLibrary.simpleMessage("立即兑换"),
    "fcboardRedeemSuccess": MessageLookupByLibrary.simpleMessage("兑换成功"),
    "fcboardRefresh": MessageLookupByLibrary.simpleMessage("刷新"),
    "fcboardRefreshFailedHint": MessageLookupByLibrary.simpleMessage(
      "订阅配置刷新失败，请稍后手动刷新",
    ),
    "fcboardRefreshStatus": MessageLookupByLibrary.simpleMessage("刷新状态"),
    "fcboardRefundAmount": MessageLookupByLibrary.simpleMessage("退回钱包金额"),
    "fcboardRegister": MessageLookupByLibrary.simpleMessage("注册"),
    "fcboardRegisterFailed": MessageLookupByLibrary.simpleMessage("注册失败"),
    "fcboardRegisterSuccess": MessageLookupByLibrary.simpleMessage(
      "注册成功！正在跳转到登录页面...",
    ),
    "fcboardReleaseOfflineDevices": MessageLookupByLibrary.simpleMessage(
      "释放离线设备",
    ),
    "fcboardReleaseOfflineDevicesConfirm": MessageLookupByLibrary.simpleMessage(
      "将移除离线但仍占用名额的设备，不会影响当前设备。继续吗？",
    ),
    "fcboardReload": MessageLookupByLibrary.simpleMessage("重新获取"),
    "fcboardReloadNodes": MessageLookupByLibrary.simpleMessage("重新加载"),
    "fcboardRelogin": MessageLookupByLibrary.simpleMessage("重新登录"),
    "fcboardRemainingBalance": MessageLookupByLibrary.simpleMessage("剩余"),
    "fcboardRememberPassword": MessageLookupByLibrary.simpleMessage("记住密码"),
    "fcboardRenewPlan": MessageLookupByLibrary.simpleMessage("续费套餐"),
    "fcboardRenewToContinue": MessageLookupByLibrary.simpleMessage("请续费后继续使用"),
    "fcboardReopen": MessageLookupByLibrary.simpleMessage("重新打开"),
    "fcboardReopenPayment": MessageLookupByLibrary.simpleMessage("重新打开"),
    "fcboardReopenPaymentPageTip": MessageLookupByLibrary.simpleMessage(
      "如需重新打开，可点击下方\\\"重新打开\\\"按钮",
    ),
    "fcboardRepairCompleted": MessageLookupByLibrary.simpleMessage("修复完成"),
    "fcboardReplyFailedRetry": MessageLookupByLibrary.simpleMessage(
      "回复失败，请稍后重试",
    ),
    "fcboardReplyHint": MessageLookupByLibrary.simpleMessage("输入回复内容..."),
    "fcboardResetCurrentPlanTraffic": MessageLookupByLibrary.simpleMessage(
      "重置当前套餐流量",
    ),
    "fcboardResetTraffic": MessageLookupByLibrary.simpleMessage("重置流量"),
    "fcboardResetTrafficByPlanCycle": MessageLookupByLibrary.simpleMessage(
      "按套餐周期重置流量",
    ),
    "fcboardResetTrafficConfirmContent": MessageLookupByLibrary.simpleMessage(
      "此操作将重置已使用的流量，但不会增加套餐时长，是否继续？",
    ),
    "fcboardResetTrafficDescription": MessageLookupByLibrary.simpleMessage(
      "重置当前套餐流量",
    ),
    "fcboardResetTrafficInDays": m26,
    "fcboardResetTrafficToday": MessageLookupByLibrary.simpleMessage(
      "已用流量已在今天重置",
    ),
    "fcboardRetry": MessageLookupByLibrary.simpleMessage("重试"),
    "fcboardRetryGet": MessageLookupByLibrary.simpleMessage("重新获取"),
    "fcboardReturn": MessageLookupByLibrary.simpleMessage("返回"),
    "fcboardReturnAfterPaymentAutoDetect": MessageLookupByLibrary.simpleMessage(
      "3. 支付完成后返回应用，系统将自动检测",
    ),
    "fcboardRunDiagnosis": MessageLookupByLibrary.simpleMessage("运行自检"),
    "fcboardRunningTime": m27,
    "fcboardScan": MessageLookupByLibrary.simpleMessage("扫码"),
    "fcboardSecureEncryption": MessageLookupByLibrary.simpleMessage("安全加密"),
    "fcboardSelectPaymentMethod": MessageLookupByLibrary.simpleMessage(
      "选择支付方式",
    ),
    "fcboardSelectPaymentPeriod": MessageLookupByLibrary.simpleMessage(
      "选择购买周期",
    ),
    "fcboardSelectPeriod": MessageLookupByLibrary.simpleMessage("请选择购买周期"),
    "fcboardSelectRechargeAmount": MessageLookupByLibrary.simpleMessage(
      "选择充值金额",
    ),
    "fcboardSendVerificationCode": MessageLookupByLibrary.simpleMessage(
      "发送验证码",
    ),
    "fcboardServerError": MessageLookupByLibrary.simpleMessage("服务器错误"),
    "fcboardServerStatus": MessageLookupByLibrary.simpleMessage("服务器状态"),
    "fcboardServiceAvailableCount": m28,
    "fcboardServiceBackup": m29,
    "fcboardServiceCheckedAt": MessageLookupByLibrary.simpleMessage("检测时间"),
    "fcboardServiceCheckingEndpoints": MessageLookupByLibrary.simpleMessage(
      "正在检测所有接口",
    ),
    "fcboardServiceCircuitRemaining": m30,
    "fcboardServiceConnectionDegraded": MessageLookupByLibrary.simpleMessage(
      "服务连接不稳定",
    ),
    "fcboardServiceDegradedTooltip": MessageLookupByLibrary.simpleMessage(
      "业务请求出现异常，客户端正在确认本地网络和业务网关状态。",
    ),
    "fcboardServiceInUse": MessageLookupByLibrary.simpleMessage("正在使用"),
    "fcboardServiceLatency": m31,
    "fcboardServiceNetworkRestricted": MessageLookupByLibrary.simpleMessage(
      "网络连接受限",
    ),
    "fcboardServiceNetworkRestrictedTooltip":
        MessageLookupByLibrary.simpleMessage(
          "当前网络或代理连接异常，暂时无法访问服务。请尝试更换节点；若仍未恢复，请检查 Wi-Fi、移动数据或 DNS 设置，也可运行网络诊断。",
        ),
    "fcboardServiceNoNetwork": MessageLookupByLibrary.simpleMessage("本地网络不可用"),
    "fcboardServiceNoNetworkTooltip": MessageLookupByLibrary.simpleMessage(
      "当前设备没有可用的网络连接，代理也无法正常使用。请检查 Wi-Fi、移动数据或有线网络。",
    ),
    "fcboardServiceOfflineCacheMode": MessageLookupByLibrary.simpleMessage(
      "离线缓存模式",
    ),
    "fcboardServiceOfflineCacheTooltip": MessageLookupByLibrary.simpleMessage(
      "本地网络正常，但暂时无法连接业务服务器。当前代理可继续使用已缓存的订阅和节点，登录、套餐、支付等功能可能暂不可用。网络或网关恢复后会自动退出离线缓存模式。",
    ),
    "fcboardServicePrimary": MessageLookupByLibrary.simpleMessage("主接口"),
    "fcboardServiceRecovering": MessageLookupByLibrary.simpleMessage("正在恢复连接"),
    "fcboardServiceRecoveringTooltip": MessageLookupByLibrary.simpleMessage(
      "网络已恢复，客户端正在重新确认业务网关状态。",
    ),
    "fcboardServiceRecoveryProgress": m32,
    "fcboardServiceStateCircuitOpen": MessageLookupByLibrary.simpleMessage(
      "熔断中",
    ),
    "fcboardServiceStateHealthy": MessageLookupByLibrary.simpleMessage("正常"),
    "fcboardServiceStateRecovering": MessageLookupByLibrary.simpleMessage(
      "恢复确认中",
    ),
    "fcboardServiceStateServerError": MessageLookupByLibrary.simpleMessage(
      "服务异常",
    ),
    "fcboardServiceStateTimeout": MessageLookupByLibrary.simpleMessage("连接超时"),
    "fcboardServiceStateUnavailable": MessageLookupByLibrary.simpleMessage(
      "不可用",
    ),
    "fcboardServiceStateUnknown": MessageLookupByLibrary.simpleMessage("待检测"),
    "fcboardServiceStateUnreachable": MessageLookupByLibrary.simpleMessage(
      "无法连接",
    ),
    "fcboardServiceStatusSource": MessageLookupByLibrary.simpleMessage("状态来源"),
    "fcboardServiceStatusUnavailable": MessageLookupByLibrary.simpleMessage(
      "暂时无法获取详细状态",
    ),
    "fcboardServiceStatusUnsupported": MessageLookupByLibrary.simpleMessage(
      "当前网关版本不支持详细检测",
    ),
    "fcboardSetup": MessageLookupByLibrary.simpleMessage("设置"),
    "fcboardSignedConfigUnavailable": MessageLookupByLibrary.simpleMessage(
      "没有可用的 fastcat-config-v2 签名配置，请检查网络、OSS文件和签名公钥",
    ),
    "fcboardSixMonthCycle": MessageLookupByLibrary.simpleMessage("6个月周期"),
    "fcboardSmartLatencyStarted": MessageLookupByLibrary.simpleMessage(
      "已开始智能测速",
    ),
    "fcboardSmartRouting": MessageLookupByLibrary.simpleMessage("智能分流"),
    "fcboardSoftwareSettings": MessageLookupByLibrary.simpleMessage("软件设置"),
    "fcboardSpeedLimit": MessageLookupByLibrary.simpleMessage("限速"),
    "fcboardStartNewPeriod": MessageLookupByLibrary.simpleMessage("开启新周期"),
    "fcboardStartProxy": MessageLookupByLibrary.simpleMessage("启动代理"),
    "fcboardStartup": MessageLookupByLibrary.simpleMessage("自启动"),
    "fcboardStartupDescription": MessageLookupByLibrary.simpleMessage(
      "开机启动与自动连接代理",
    ),
    "fcboardStop": MessageLookupByLibrary.simpleMessage("停止"),
    "fcboardStopProxy": MessageLookupByLibrary.simpleMessage("停止代理"),
    "fcboardStreamingAccessible": MessageLookupByLibrary.simpleMessage("可访问"),
    "fcboardStreamingAccessibleCount": MessageLookupByLibrary.simpleMessage(
      "可访问服务",
    ),
    "fcboardStreamingBlocked": MessageLookupByLibrary.simpleMessage("IP 被平台限制"),
    "fcboardStreamingCancelled": MessageLookupByLibrary.simpleMessage("已取消"),
    "fcboardStreamingCheck": MessageLookupByLibrary.simpleMessage("流媒体与 AI 检测"),
    "fcboardStreamingCheckSubtitle": MessageLookupByLibrary.simpleMessage(
      "检测当前节点对常用流媒体与 AI 服务的访问状态",
    ),
    "fcboardStreamingChecking": MessageLookupByLibrary.simpleMessage("检测中…"),
    "fcboardStreamingConnectFirst": MessageLookupByLibrary.simpleMessage(
      "请先连接 VPN，流媒体与 AI 检测必须通过当前节点进行。",
    ),
    "fcboardStreamingConnected": MessageLookupByLibrary.simpleMessage(
      "VPN 已连接",
    ),
    "fcboardStreamingCopyReport": MessageLookupByLibrary.simpleMessage("复制报告"),
    "fcboardStreamingCurrentNode": MessageLookupByLibrary.simpleMessage("当前节点"),
    "fcboardStreamingDisclaimer": MessageLookupByLibrary.simpleMessage(
      "检测结果基于当前节点对服务接口和公开页面的访问情况，仅供参考；服务策略、账号地区、登录状态和版权限制都可能影响实际使用。",
    ),
    "fcboardStreamingDisconnected": MessageLookupByLibrary.simpleMessage(
      "VPN 已断开，当前检测结果已失效。",
    ),
    "fcboardStreamingError": MessageLookupByLibrary.simpleMessage("检测失败"),
    "fcboardStreamingExitRegion": MessageLookupByLibrary.simpleMessage("出口地区"),
    "fcboardStreamingNodeChanged": MessageLookupByLibrary.simpleMessage(
      "检测期间节点发生变化，当前结果已失效，请重新检测。",
    ),
    "fcboardStreamingNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "暂时无法获取当前节点，请稍后重试。",
    ),
    "fcboardStreamingNotConnected": MessageLookupByLibrary.simpleMessage(
      "VPN 未连接",
    ),
    "fcboardStreamingPartiallyAccessible": MessageLookupByLibrary.simpleMessage(
      "部分可用",
    ),
    "fcboardStreamingProgress": MessageLookupByLibrary.simpleMessage("检测进度"),
    "fcboardStreamingReportCopied": MessageLookupByLibrary.simpleMessage(
      "流媒体与 AI 检测报告已复制",
    ),
    "fcboardStreamingReportDetail": MessageLookupByLibrary.simpleMessage(
      "判定依据",
    ),
    "fcboardStreamingReportSystem": MessageLookupByLibrary.simpleMessage("系统"),
    "fcboardStreamingReportTime": MessageLookupByLibrary.simpleMessage("检测时间"),
    "fcboardStreamingReportTitle": MessageLookupByLibrary.simpleMessage(
      "FastCat 流媒体与 AI 检测报告",
    ),
    "fcboardStreamingReportVersion": MessageLookupByLibrary.simpleMessage(
      "客户端版本",
    ),
    "fcboardStreamingRestricted": MessageLookupByLibrary.simpleMessage("地区受限"),
    "fcboardStreamingResults": MessageLookupByLibrary.simpleMessage("检测结果"),
    "fcboardStreamingRetest": MessageLookupByLibrary.simpleMessage("重新检测"),
    "fcboardStreamingStart": MessageLookupByLibrary.simpleMessage("开始检测"),
    "fcboardStreamingSummary": MessageLookupByLibrary.simpleMessage("检测汇总"),
    "fcboardStreamingSummaryAccessible": MessageLookupByLibrary.simpleMessage(
      "确认可用",
    ),
    "fcboardStreamingSummaryInconclusive": MessageLookupByLibrary.simpleMessage(
      "异常/无法确认",
    ),
    "fcboardStreamingSummaryPartial": MessageLookupByLibrary.simpleMessage(
      "部分可用",
    ),
    "fcboardStreamingSummaryRestricted": MessageLookupByLibrary.simpleMessage(
      "明确受限/不可用",
    ),
    "fcboardStreamingSummaryVerification": MessageLookupByLibrary.simpleMessage(
      "需要验证",
    ),
    "fcboardStreamingTimeout": MessageLookupByLibrary.simpleMessage("检测超时"),
    "fcboardStreamingUnavailable": MessageLookupByLibrary.simpleMessage("不可访问"),
    "fcboardStreamingUncertain": MessageLookupByLibrary.simpleMessage("无法确认"),
    "fcboardStreamingUnknown": MessageLookupByLibrary.simpleMessage("未知"),
    "fcboardStreamingVerificationRequired":
        MessageLookupByLibrary.simpleMessage("需要浏览器验证"),
    "fcboardStreamingVisit": MessageLookupByLibrary.simpleMessage("访问"),
    "fcboardSubmitOrder": MessageLookupByLibrary.simpleMessage("提交订单"),
    "fcboardSubmitTicket": MessageLookupByLibrary.simpleMessage("提交工单"),
    "fcboardSubmitting": MessageLookupByLibrary.simpleMessage("提交中..."),
    "fcboardSubscription": MessageLookupByLibrary.simpleMessage("订阅"),
    "fcboardSubscriptionCopied": MessageLookupByLibrary.simpleMessage(
      "订阅链接已复制到剪贴板",
    ),
    "fcboardSubscriptionExpired": MessageLookupByLibrary.simpleMessage("订阅已过期"),
    "fcboardSubscriptionHasExpired": MessageLookupByLibrary.simpleMessage(
      "订阅已过期",
    ),
    "fcboardSubscriptionHealth": MessageLookupByLibrary.simpleMessage("订阅状态"),
    "fcboardSubscriptionInfo": MessageLookupByLibrary.simpleMessage("订阅信息"),
    "fcboardSubscriptionLink": MessageLookupByLibrary.simpleMessage("订阅链接"),
    "fcboardSubscriptionLinkCopied": MessageLookupByLibrary.simpleMessage(
      "订阅链接已复制到剪贴板",
    ),
    "fcboardSubscriptionPurchase": MessageLookupByLibrary.simpleMessage("订阅购买"),
    "fcboardSubscriptionSlowUsingCache": MessageLookupByLibrary.simpleMessage(
      "后端响应较慢，正在使用缓存",
    ),
    "fcboardSubscriptionStatus": MessageLookupByLibrary.simpleMessage("订阅状态"),
    "fcboardSurplusAmount": MessageLookupByLibrary.simpleMessage("旧套餐折抵金额"),
    "fcboardSwitch": MessageLookupByLibrary.simpleMessage("切换"),
    "fcboardSyncingSubscription": MessageLookupByLibrary.simpleMessage(
      "正在同步账号订阅信息...",
    ),
    "fcboardTestCurrentNode": MessageLookupByLibrary.simpleMessage("测试当前节点"),
    "fcboardTestLatency": MessageLookupByLibrary.simpleMessage("测试延迟"),
    "fcboardTesting": MessageLookupByLibrary.simpleMessage("测试中"),
    "fcboardThirtySixMonthCycle": MessageLookupByLibrary.simpleMessage(
      "36个月周期",
    ),
    "fcboardThreeMonthCycle": MessageLookupByLibrary.simpleMessage("3个月周期"),
    "fcboardThreeYearPayment": MessageLookupByLibrary.simpleMessage("三年付"),
    "fcboardTicketClosed": MessageLookupByLibrary.simpleMessage("已关闭"),
    "fcboardTicketClosedMessage": MessageLookupByLibrary.simpleMessage("工单已关闭"),
    "fcboardTicketDescription": MessageLookupByLibrary.simpleMessage("问题描述"),
    "fcboardTicketDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "请详细描述你遇到的问题",
    ),
    "fcboardTicketDetails": MessageLookupByLibrary.simpleMessage("工单详情"),
    "fcboardTicketPendingProcessing": MessageLookupByLibrary.simpleMessage(
      "待处理",
    ),
    "fcboardTicketPendingReply": MessageLookupByLibrary.simpleMessage("待回复"),
    "fcboardTicketReplied": MessageLookupByLibrary.simpleMessage("已回复"),
    "fcboardTicketTitle": MessageLookupByLibrary.simpleMessage("工单标题"),
    "fcboardTicketTitleHint": MessageLookupByLibrary.simpleMessage("请输入工单标题"),
    "fcboardTimeout": MessageLookupByLibrary.simpleMessage("超时"),
    "fcboardTokenExpiredContent": MessageLookupByLibrary.simpleMessage(
      "您的登录状态已过期，请重新登录以继续使用。",
    ),
    "fcboardTokenExpiredTitle": MessageLookupByLibrary.simpleMessage("登录已过期"),
    "fcboardToolsSettings": MessageLookupByLibrary.simpleMessage("工具设置"),
    "fcboardTotal": MessageLookupByLibrary.simpleMessage("总计"),
    "fcboardTotalTraffic": MessageLookupByLibrary.simpleMessage("总计"),
    "fcboardTraffic": MessageLookupByLibrary.simpleMessage("流量"),
    "fcboardTrafficDetails": MessageLookupByLibrary.simpleMessage("流量明细"),
    "fcboardTrafficExhausted": MessageLookupByLibrary.simpleMessage("流量已用完"),
    "fcboardTrafficExhaustedRenewConfirmContent":
        MessageLookupByLibrary.simpleMessage(
          "续费套餐不会立即重置流量，如需立即使用可以重置流量或更换套餐，是否继续？",
        ),
    "fcboardTrafficLogHint": MessageLookupByLibrary.simpleMessage(
      "仅显示近一个月的流量明细",
    ),
    "fcboardTrafficReminder": MessageLookupByLibrary.simpleMessage("流量使用邮件提醒"),
    "fcboardTrafficUsedUp": MessageLookupByLibrary.simpleMessage("流量已用完"),
    "fcboardTunAllTraffic": MessageLookupByLibrary.simpleMessage("全流量代理"),
    "fcboardTunAllTrafficDescription": MessageLookupByLibrary.simpleMessage(
      "捕获所有应用的网络流量，无需单独配置。",
    ),
    "fcboardTunEnabled": MessageLookupByLibrary.simpleMessage("TUN已启用"),
    "fcboardTunGlobalRecommendation": MessageLookupByLibrary.simpleMessage(
      "备用方案：全局 + TUN，规则模式异常时使用",
    ),
    "fcboardTunModeDescription": MessageLookupByLibrary.simpleMessage(
      "TUN 模式通过虚拟网络接口实现更完整的应用流量代理。",
    ),
    "fcboardTunModeTitle": MessageLookupByLibrary.simpleMessage("TUN 模式"),
    "fcboardTunPerformance": MessageLookupByLibrary.simpleMessage("性能优化"),
    "fcboardTunPerformanceDescription": MessageLookupByLibrary.simpleMessage(
      "减少代理层级，提升网络访问速度。",
    ),
    "fcboardTunRecommendedUsage": MessageLookupByLibrary.simpleMessage(
      "推荐使用方式",
    ),
    "fcboardTunRuleRecommendation": MessageLookupByLibrary.simpleMessage(
      "日常使用：规则 + TUN，智能分流且性能最佳",
    ),
    "fcboardTunTransparentProxy": MessageLookupByLibrary.simpleMessage("透明代理"),
    "fcboardTunTransparentProxyDescription":
        MessageLookupByLibrary.simpleMessage("应用无需额外设置即可使用代理，兼容性更好。"),
    "fcboardTwelveMonthCycle": MessageLookupByLibrary.simpleMessage("12个月周期"),
    "fcboardTwentyFourMonthCycle": MessageLookupByLibrary.simpleMessage(
      "24个月周期",
    ),
    "fcboardTwoYearPayment": MessageLookupByLibrary.simpleMessage("两年付"),
    "fcboardUnauthorizedAccess": MessageLookupByLibrary.simpleMessage(
      "未授权访问，请先登录",
    ),
    "fcboardUnknownErrorRetry": MessageLookupByLibrary.simpleMessage(
      "未知错误，请重试",
    ),
    "fcboardUnknownPeriod": MessageLookupByLibrary.simpleMessage("未知周期"),
    "fcboardUnknownPlan": MessageLookupByLibrary.simpleMessage("未知套餐"),
    "fcboardUnknownUser": MessageLookupByLibrary.simpleMessage("未知用户"),
    "fcboardUnlimited": MessageLookupByLibrary.simpleMessage("不限速"),
    "fcboardUnlimitedSpeed": MessageLookupByLibrary.simpleMessage("不限速"),
    "fcboardUnselected": MessageLookupByLibrary.simpleMessage("未选择"),
    "fcboardUnsupportedCouponType": MessageLookupByLibrary.simpleMessage(
      "不支持的优惠券类型",
    ),
    "fcboardUpdateContent": MessageLookupByLibrary.simpleMessage("更新内容："),
    "fcboardUpdateLater": MessageLookupByLibrary.simpleMessage("稍后更新"),
    "fcboardUpdateNodes": MessageLookupByLibrary.simpleMessage("更新节点"),
    "fcboardUpdateNow": MessageLookupByLibrary.simpleMessage("立即更新"),
    "fcboardUpdateSubscriptionRegularly": MessageLookupByLibrary.simpleMessage(
      "定期更新订阅获取最新节点",
    ),
    "fcboardUploadImage": MessageLookupByLibrary.simpleMessage("上传图片"),
    "fcboardUsageInstructions": MessageLookupByLibrary.simpleMessage("使用说明"),
    "fcboardUseBalance": MessageLookupByLibrary.simpleMessage("使用余额"),
    "fcboardUsed": MessageLookupByLibrary.simpleMessage("已用"),
    "fcboardUsedTraffic": MessageLookupByLibrary.simpleMessage("已用"),
    "fcboardValidatingConfigFormat": MessageLookupByLibrary.simpleMessage(
      "验证配置格式",
    ),
    "fcboardValidationFailed": MessageLookupByLibrary.simpleMessage("验证失败"),
    "fcboardValidityPeriod": MessageLookupByLibrary.simpleMessage("有效期"),
    "fcboardVerify": MessageLookupByLibrary.simpleMessage("核验"),
    "fcboardVeryPoor": MessageLookupByLibrary.simpleMessage("很差"),
    "fcboardWaitingForPayment": MessageLookupByLibrary.simpleMessage("正在等待支付"),
    "fcboardWaitingPaymentCompletion": MessageLookupByLibrary.simpleMessage(
      "等待支付完成",
    ),
    "fcboardWalletBalance": MessageLookupByLibrary.simpleMessage("钱包余额"),
    "fcboardWithdrawAmount": MessageLookupByLibrary.simpleMessage("提现金额"),
    "fcboardWithdrawAmountExceeded": m33,
    "fcboardYearlyPayment": MessageLookupByLibrary.simpleMessage("年付"),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("高保真"),
    "file": MessageLookupByLibrary.simpleMessage("文件"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("直接上传配置文件"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage("文件有修改，是否保存修改"),
    "fillInfoToRegister": MessageLookupByLibrary.simpleMessage("请填写以下信息完成注册"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("过滤系统应用"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("查找进程"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage("开启后会有一定性能损耗"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("字体"),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("忘记密码"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("四列"),
    "friendInviteReward": MessageLookupByLibrary.simpleMessage(
      "好友邀请的人成功消费，您也能赚取佣金",
    ),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("果缤纷"),
    "general": MessageLookupByLibrary.simpleMessage("常规"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("修改通用设置"),
    "generateInviteCode": MessageLookupByLibrary.simpleMessage("生成邀请码"),
    "generatingInviteCode": MessageLookupByLibrary.simpleMessage("正在生成邀请码..."),
    "geoData": MessageLookupByLibrary.simpleMessage("地理数据"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("Geo低内存模式"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage("开启将使用Geo低内存加载器"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("Geoip代码"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("获取原始规则"),
    "global": MessageLookupByLibrary.simpleMessage("全局代理"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "goDownload": MessageLookupByLibrary.simpleMessage("前往下载"),
    "goToWeb": MessageLookupByLibrary.simpleMessage("前往网页"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否缓存修改"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("追加Hosts"),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("快捷键冲突"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("快捷键管理"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage("使用键盘控制应用程序"),
    "hours": MessageLookupByLibrary.simpleMessage("小时"),
    "iUnderstand": MessageLookupByLibrary.simpleMessage("我知道了"),
    "icon": MessageLookupByLibrary.simpleMessage("图片"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("图片配置"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("图标样式"),
    "import": MessageLookupByLibrary.simpleMessage("导入"),
    "importFile": MessageLookupByLibrary.simpleMessage("通过文件导入"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("从URL导入"),
    "importUrl": MessageLookupByLibrary.simpleMessage("通过URL导入"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("长期有效"),
    "init": MessageLookupByLibrary.simpleMessage("初始化"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage("请输入正确的快捷键"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("智能选择"),
    "internet": MessageLookupByLibrary.simpleMessage("互联网"),
    "interval": MessageLookupByLibrary.simpleMessage("间隔"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("内网 IP"),
    "invalidTransferAmount": MessageLookupByLibrary.simpleMessage("请输入有效的划转金额"),
    "invite": MessageLookupByLibrary.simpleMessage("邀请"),
    "inviteCode": MessageLookupByLibrary.simpleMessage("邀请码"),
    "inviteCodeGenFailed": MessageLookupByLibrary.simpleMessage("邀请码生成失败"),
    "inviteCodeGenerated": MessageLookupByLibrary.simpleMessage("邀请码生成成功"),
    "inviteCodeOptional": MessageLookupByLibrary.simpleMessage("邀请码（可选）"),
    "inviteCodeRequired": MessageLookupByLibrary.simpleMessage("需要邀请码"),
    "inviteCodeRequiredMessage": MessageLookupByLibrary.simpleMessage(
      "注册需要邀请码，请联系已注册用户获取邀请码后再进行注册。",
    ),
    "inviteLinkCopied": MessageLookupByLibrary.simpleMessage("邀请链接已复制，可分享给好友"),
    "inviteRegisterReward": MessageLookupByLibrary.simpleMessage(
      "邀请好友注册并成功订阅，即可获得佣金奖励",
    ),
    "inviteRules": MessageLookupByLibrary.simpleMessage("邀请规则"),
    "inviteStats": MessageLookupByLibrary.simpleMessage("邀请统计"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP/掩码"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("开启后将可以接收IPv6流量"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("允许IPv6入站"),
    "just": MessageLookupByLibrary.simpleMessage("刚刚"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage("TCP保持活动间隔"),
    "key": MessageLookupByLibrary.simpleMessage("键"),
    "language": MessageLookupByLibrary.simpleMessage("语言"),
    "layout": MessageLookupByLibrary.simpleMessage("布局"),
    "light": MessageLookupByLibrary.simpleMessage("浅色"),
    "list": MessageLookupByLibrary.simpleMessage("列表"),
    "listen": MessageLookupByLibrary.simpleMessage("监听"),
    "loadMore": MessageLookupByLibrary.simpleMessage("加载更多"),
    "loading": MessageLookupByLibrary.simpleMessage("加载中..."),
    "local": MessageLookupByLibrary.simpleMessage("本地"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("备份数据到本地"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("通过文件恢复数据"),
    "logLevel": MessageLookupByLibrary.simpleMessage("日志等级"),
    "logcat": MessageLookupByLibrary.simpleMessage("日志捕获"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("开启后日志将在根菜单中显示"),
    "loggedOutSuccess": MessageLookupByLibrary.simpleMessage("已退出登录"),
    "loginNow": MessageLookupByLibrary.simpleMessage("立即登录"),
    "logout": MessageLookupByLibrary.simpleMessage("退出登录"),
    "logoutConfirmMsg": MessageLookupByLibrary.simpleMessage(
      "确定要退出当前账户吗？退出后需要重新登录。",
    ),
    "logoutFailed": m34,
    "logs": MessageLookupByLibrary.simpleMessage("日志"),
    "logsCleared": MessageLookupByLibrary.simpleMessage("日志和请求记录已清空"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("日志捕获记录"),
    "logsTest": MessageLookupByLibrary.simpleMessage("日志测试"),
    "loopback": MessageLookupByLibrary.simpleMessage("回环解锁工具"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("用于UWP回环解锁"),
    "loose": MessageLookupByLibrary.simpleMessage("宽松"),
    "macTunFirstAuthorization": MessageLookupByLibrary.simpleMessage(
      "首次启用 TUN 需要管理员验证。",
    ),
    "maxTransferable": m35,
    "memoryInfo": MessageLookupByLibrary.simpleMessage("内存信息"),
    "messageTest": MessageLookupByLibrary.simpleMessage("消息测试"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("这是一条消息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("退出时最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage("修改系统默认退出事件"),
    "minutes": MessageLookupByLibrary.simpleMessage("分钟"),
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "mode": MessageLookupByLibrary.simpleMessage("模式"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("单色"),
    "months": MessageLookupByLibrary.simpleMessage("月"),
    "more": MessageLookupByLibrary.simpleMessage("更多"),
    "myInviteQr": MessageLookupByLibrary.simpleMessage("我的邀请二维码"),
    "name": MessageLookupByLibrary.simpleMessage("名称"),
    "nameSort": MessageLookupByLibrary.simpleMessage("按名称排序"),
    "nameserver": MessageLookupByLibrary.simpleMessage("域名服务器"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析域名"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("域名服务器策略"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage("指定对应域名服务器策略"),
    "network": MessageLookupByLibrary.simpleMessage("网络"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("修改网络相关设置"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("网络检测"),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("网络速度"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "newMessageFromSupport": MessageLookupByLibrary.simpleMessage("客服新消息"),
    "newPassword": MessageLookupByLibrary.simpleMessage("新密码"),
    "noCommissionRecord": MessageLookupByLibrary.simpleMessage("暂无佣金记录"),
    "noData": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("暂无快捷键"),
    "noIcon": MessageLookupByLibrary.simpleMessage("无图标"),
    "noInfo": MessageLookupByLibrary.simpleMessage("暂无信息"),
    "noInvitationData": MessageLookupByLibrary.simpleMessage("暂无邀请数据"),
    "noInviteCode": MessageLookupByLibrary.simpleMessage("暂无邀请码"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("暂无更多信息"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("无网络"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("无网络应用"),
    "noProxy": MessageLookupByLibrary.simpleMessage("暂无代理"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage("请创建配置文件或者添加有效配置文件"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析IP"),
    "nodeSelection": MessageLookupByLibrary.simpleMessage("节点选择"),
    "none": MessageLookupByLibrary.simpleMessage("无"),
    "notConnected": MessageLookupByLibrary.simpleMessage("未连接"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("当前代理组无法选中"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("没有配置文件,请先添加配置文件"),
    "nullTip": m36,
    "numberTip": m37,
    "officialWebsite": MessageLookupByLibrary.simpleMessage("官网"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("一列"),
    "onlineSupport": MessageLookupByLibrary.simpleMessage("在线客服"),
    "onlineSupportAddMore": MessageLookupByLibrary.simpleMessage("添加更多"),
    "onlineSupportApiConfigNotFound": MessageLookupByLibrary.simpleMessage(
      "在线客服API配置未找到，请检查配置",
    ),
    "onlineSupportCancel": MessageLookupByLibrary.simpleMessage("取消"),
    "onlineSupportClearHistory": MessageLookupByLibrary.simpleMessage("清除历史记录"),
    "onlineSupportClearHistoryConfirm": MessageLookupByLibrary.simpleMessage(
      "确定要清除所有聊天历史记录吗？此操作不可恢复。",
    ),
    "onlineSupportClickToSelect": MessageLookupByLibrary.simpleMessage(
      "点击选择图片",
    ),
    "onlineSupportConfirm": MessageLookupByLibrary.simpleMessage("确定"),
    "onlineSupportConnected": MessageLookupByLibrary.simpleMessage("成功连接客服系统"),
    "onlineSupportConnecting": MessageLookupByLibrary.simpleMessage("连接中..."),
    "onlineSupportConnectionError": MessageLookupByLibrary.simpleMessage(
      "连接错误",
    ),
    "onlineSupportDisconnected": MessageLookupByLibrary.simpleMessage("已断开"),
    "onlineSupportGetMessagesFailed": m38,
    "onlineSupportInputHint": MessageLookupByLibrary.simpleMessage(
      "请输入您的问题...",
    ),
    "onlineSupportNoMessages": MessageLookupByLibrary.simpleMessage(
      "暂无消息，发送消息开始咨询",
    ),
    "onlineSupportSelectImages": MessageLookupByLibrary.simpleMessage("选择图片"),
    "onlineSupportSelectImagesFailed": m39,
    "onlineSupportSend": MessageLookupByLibrary.simpleMessage("发送"),
    "onlineSupportSendImage": MessageLookupByLibrary.simpleMessage("发送图片"),
    "onlineSupportSendMessageFailed": MessageLookupByLibrary.simpleMessage(
      "发送消息失败: 无法获取认证token",
    ),
    "onlineSupportSupportedFormats": MessageLookupByLibrary.simpleMessage(
      "支持 JPG, PNG, GIF, WebP, BMP\n最大 10MB",
    ),
    "onlineSupportTitle": MessageLookupByLibrary.simpleMessage("在线客服"),
    "onlineSupportTokenNotFound": MessageLookupByLibrary.simpleMessage(
      "未找到认证token",
    ),
    "onlineSupportUnsupportedHttpMethod": m40,
    "onlineSupportUploadFailed": m41,
    "onlineSupportWebSocketConfigNotFound":
        MessageLookupByLibrary.simpleMessage("在线客服WebSocket配置未找到，请检查配置"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("仅图标"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("仅第三方应用"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("仅统计代理"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "开启后，将只统计代理流量",
    ),
    "openWebFailed": MessageLookupByLibrary.simpleMessage("打开网页失败，请手动访问网页版"),
    "options": MessageLookupByLibrary.simpleMessage("选项"),
    "orderAmount": m42,
    "orderNumber": m43,
    "other": MessageLookupByLibrary.simpleMessage("其他"),
    "otherContributors": MessageLookupByLibrary.simpleMessage("其他贡献者"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("出站模式"),
    "override": MessageLookupByLibrary.simpleMessage("覆写"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("覆写代理相关配置"),
    "overrideDns": MessageLookupByLibrary.simpleMessage("覆写DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage("开启后将覆盖配置中的DNS选项"),
    "overrideInvalidTip": MessageLookupByLibrary.simpleMessage("在脚本模式下不生效"),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage("覆盖原始规则"),
    "pageNumber": m44,
    "palette": MessageLookupByLibrary.simpleMessage("调色板"),
    "password": MessageLookupByLibrary.simpleMessage("密码"),
    "passwordMin8Chars": MessageLookupByLibrary.simpleMessage("密码至少需要8位字符"),
    "passwordMinLength": MessageLookupByLibrary.simpleMessage("密码长度至少6位"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage("两次输入的密码不一致"),
    "passwordResetFailed": MessageLookupByLibrary.simpleMessage("密码重置失败"),
    "passwordResetSuccessful": MessageLookupByLibrary.simpleMessage(
      "密码重置成功！请使用新密码登录",
    ),
    "passwordsDoNotMatch": MessageLookupByLibrary.simpleMessage("两次输入的密码不一致"),
    "paste": MessageLookupByLibrary.simpleMessage("粘贴"),
    "pendingCommission": MessageLookupByLibrary.simpleMessage("待确认佣金"),
    "pendingCommissionTooltipCommissionBalance":
        MessageLookupByLibrary.simpleMessage("好友下单三天后会自动确认佣金并发放到佣金余额"),
    "pendingCommissionTooltipWalletBalance":
        MessageLookupByLibrary.simpleMessage("好友下单三天后会自动确认佣金并发放到钱包余额"),
    "plans": MessageLookupByLibrary.simpleMessage("套餐"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("请绑定WebDAV"),
    "pleaseConfirmNewPassword": MessageLookupByLibrary.simpleMessage(
      "请再次输入新密码",
    ),
    "pleaseConfirmPassword": MessageLookupByLibrary.simpleMessage("请确认密码"),
    "pleaseEnterAtLeast8CharsPassword": MessageLookupByLibrary.simpleMessage(
      "请输入至少8位密码",
    ),
    "pleaseEnterEmail": MessageLookupByLibrary.simpleMessage("请输入邮箱地址"),
    "pleaseEnterEmailAddress": MessageLookupByLibrary.simpleMessage("请先输入邮箱地址"),
    "pleaseEnterEmailVerificationCode": MessageLookupByLibrary.simpleMessage(
      "请输入邮箱验证码",
    ),
    "pleaseEnterInviteCode": MessageLookupByLibrary.simpleMessage("请输入邀请码"),
    "pleaseEnterNewPassword": MessageLookupByLibrary.simpleMessage("请输入新密码"),
    "pleaseEnterPassword": MessageLookupByLibrary.simpleMessage("请输入密码"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("请输入脚本名称"),
    "pleaseEnterValidEmail": MessageLookupByLibrary.simpleMessage("请输入有效的邮箱地址"),
    "pleaseEnterValidEmailAddress": MessageLookupByLibrary.simpleMessage(
      "请输入有效的邮箱地址",
    ),
    "pleaseEnterValidVerificationCode": MessageLookupByLibrary.simpleMessage(
      "请输入有效的验证码",
    ),
    "pleaseEnterVerificationCode": MessageLookupByLibrary.simpleMessage(
      "请输入邮箱验证码",
    ),
    "pleaseEnterWithdrawAccount": MessageLookupByLibrary.simpleMessage(
      "请输入提现账号",
    ),
    "pleaseEnterYourEmailAddress": MessageLookupByLibrary.simpleMessage(
      "请输入您的邮箱地址",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "请输入管理员密码",
    ),
    "pleaseReEnterPassword": MessageLookupByLibrary.simpleMessage("请再次输入密码"),
    "pleaseSelectWithdrawMethod": MessageLookupByLibrary.simpleMessage(
      "请选择提现方式",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("请上传文件"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "请上传有效的二维码",
    ),
    "port": MessageLookupByLibrary.simpleMessage("端口"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("请输入不同的端口"),
    "portTip": m45,
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("优先使用DOH的http/3"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("请按下按键"),
    "preview": MessageLookupByLibrary.simpleMessage("预览"),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入有效间隔时间格式"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入自动更新间隔时间"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "配置文件已经修改,是否关闭自动更新 ",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置名称",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage("配置文件解析错误"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入有效配置URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "project": MessageLookupByLibrary.simpleMessage("项目"),
    "providers": MessageLookupByLibrary.simpleMessage("提供者"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("代理设置"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("代理组"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("代理域名服务器"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析代理节点的域名"),
    "proxyPort": MessageLookupByLibrary.simpleMessage("代理端口"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("设置Clash监听端口"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("代理提供者"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("纯黑模式"),
    "qrcode": MessageLookupByLibrary.simpleMessage("二维码"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("扫描二维码获取配置文件"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("彩虹"),
    "recovery": MessageLookupByLibrary.simpleMessage("恢复"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("恢复所有数据"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("仅恢复配置文件"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("恢复策略"),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("兼容"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("覆盖"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("恢复成功"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir端口"),
    "redo": MessageLookupByLibrary.simpleMessage("重做"),
    "refresh": MessageLookupByLibrary.simpleMessage("刷新"),
    "regExp": MessageLookupByLibrary.simpleMessage("正则"),
    "registerAccount": MessageLookupByLibrary.simpleMessage("注册账号"),
    "registerSuccessSaveCredentials": MessageLookupByLibrary.simpleMessage(
      "注册成功 - 保存凭据:",
    ),
    "registrationFailed": m46,
    "rememberPassword": MessageLookupByLibrary.simpleMessage("记起密码了？"),
    "remote": MessageLookupByLibrary.simpleMessage("远程"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("备份数据到WebDAV"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage("通过WebDAV恢复数据"),
    "remove": MessageLookupByLibrary.simpleMessage("移除"),
    "rename": MessageLookupByLibrary.simpleMessage("重命名"),
    "requests": MessageLookupByLibrary.simpleMessage("请求"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage("查看最近请求记录"),
    "resendVerificationCode": MessageLookupByLibrary.simpleMessage("重新发送验证码"),
    "reset": MessageLookupByLibrary.simpleMessage("重置"),
    "resetPassword": MessageLookupByLibrary.simpleMessage("重置密码"),
    "resetTip": MessageLookupByLibrary.simpleMessage("确定要重置吗?"),
    "resources": MessageLookupByLibrary.simpleMessage("资源"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("外部资源相关信息"),
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守规则"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS连接跟随rules,需配置proxy-server-nameserver",
    ),
    "routeAddress": MessageLookupByLibrary.simpleMessage("路由地址"),
    "routeAddressDesc": MessageLookupByLibrary.simpleMessage("配置监听路由地址"),
    "routeMode": MessageLookupByLibrary.simpleMessage("路由模式"),
    "routeMode_bypassPrivate": MessageLookupByLibrary.simpleMessage("绕过私有路由地址"),
    "routeMode_config": MessageLookupByLibrary.simpleMessage("使用配置"),
    "rule": MessageLookupByLibrary.simpleMessage("智能分流"),
    "ruleName": MessageLookupByLibrary.simpleMessage("规则名称"),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("规则提供者"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("规则目标"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("是否保存更改？"),
    "saveQr": MessageLookupByLibrary.simpleMessage("保存二维码"),
    "saveQrCodeFeature": MessageLookupByLibrary.simpleMessage(
      "保存二维码功能开发中，敬请期待",
    ),
    "saveTip": MessageLookupByLibrary.simpleMessage("确定要保存吗？"),
    "script": MessageLookupByLibrary.simpleMessage("脚本"),
    "search": MessageLookupByLibrary.simpleMessage("搜索"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "selectTheme": MessageLookupByLibrary.simpleMessage("选择主题"),
    "selected": MessageLookupByLibrary.simpleMessage("已选择"),
    "selectedCountTitle": m47,
    "sendCodeFailed": MessageLookupByLibrary.simpleMessage("发送验证码失败"),
    "sendVerificationCode": MessageLookupByLibrary.simpleMessage("发送验证码"),
    "sendVerificationCodeFailed": m48,
    "setNewPassword": MessageLookupByLibrary.simpleMessage("设置新密码"),
    "settings": MessageLookupByLibrary.simpleMessage("设置"),
    "show": MessageLookupByLibrary.simpleMessage("显示窗口"),
    "shrink": MessageLookupByLibrary.simpleMessage("紧凑"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("静默启动"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage("后台启动"),
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks端口"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("来源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("源IP"),
    "stackMode": MessageLookupByLibrary.simpleMessage("栈模式"),
    "standard": MessageLookupByLibrary.simpleMessage("标准"),
    "start": MessageLookupByLibrary.simpleMessage("连接"),
    "startVpn": MessageLookupByLibrary.simpleMessage("正在启动VPN..."),
    "status": MessageLookupByLibrary.simpleMessage("状态"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("关闭后将使用系统DNS"),
    "stop": MessageLookupByLibrary.simpleMessage("断开"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止VPN..."),
    "style": MessageLookupByLibrary.simpleMessage("风格"),
    "subRule": MessageLookupByLibrary.simpleMessage("子规则"),
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "subscriptionExpired": MessageLookupByLibrary.simpleMessage("订阅已过期"),
    "subscriptionExpiredDetail": m49,
    "subscriptionExpiresToday": MessageLookupByLibrary.simpleMessage("订阅今日过期"),
    "subscriptionExpiresTodayDetail": MessageLookupByLibrary.simpleMessage(
      "套餐将在今日过期，请立即续费以免影响使用",
    ),
    "subscriptionExpiringInDays": MessageLookupByLibrary.simpleMessage(
      "订阅即将过期",
    ),
    "subscriptionExpiringInDaysDetail": m50,
    "subscriptionImportFailed": MessageLookupByLibrary.simpleMessage("订阅导入失败"),
    "subscriptionImportSuccess": MessageLookupByLibrary.simpleMessage("订阅导入成功"),
    "subscriptionNoSubscription": MessageLookupByLibrary.simpleMessage("无订阅套餐"),
    "subscriptionNoSubscriptionDetail": MessageLookupByLibrary.simpleMessage(
      "当前账户暂无可用的订阅套餐，请购买套餐后使用",
    ),
    "subscriptionNotLoggedIn": MessageLookupByLibrary.simpleMessage("未登录"),
    "subscriptionNotLoggedInDetail": MessageLookupByLibrary.simpleMessage(
      "请先登录账户",
    ),
    "subscriptionTrafficExhausted": MessageLookupByLibrary.simpleMessage(
      "流量已用完",
    ),
    "subscriptionTrafficExhaustedDetail": MessageLookupByLibrary.simpleMessage(
      "套餐流量已用完，请重置流量或更换套餐",
    ),
    "subscriptionUpdateFailed": MessageLookupByLibrary.simpleMessage("订阅更新失败"),
    "subscriptionUpdateSuccess": MessageLookupByLibrary.simpleMessage("订阅更新成功"),
    "subscriptionValid": MessageLookupByLibrary.simpleMessage("订阅有效"),
    "subscriptionValidDetail": m51,
    "switchTheme": MessageLookupByLibrary.simpleMessage("切换主题"),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "system": MessageLookupByLibrary.simpleMessage("系统"),
    "systemApp": MessageLookupByLibrary.simpleMessage("系统应用"),
    "systemFont": MessageLookupByLibrary.simpleMessage("系统字体"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("设置系统代理"),
    "tab": MessageLookupByLibrary.simpleMessage("标签页"),
    "tapToConnect": MessageLookupByLibrary.simpleMessage("点击连接"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP并发"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("开启后允许TCP并发"),
    "testUrl": MessageLookupByLibrary.simpleMessage("测速链接"),
    "textScale": MessageLookupByLibrary.simpleMessage("文本缩放"),
    "theme": MessageLookupByLibrary.simpleMessage("主题"),
    "themeColor": MessageLookupByLibrary.simpleMessage("主题色彩"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("设置深色模式，调整色彩"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主题模式"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("三列"),
    "ticketRecords": MessageLookupByLibrary.simpleMessage("工单"),
    "tight": MessageLookupByLibrary.simpleMessage("紧凑"),
    "time": MessageLookupByLibrary.simpleMessage("时间"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "toggle": MessageLookupByLibrary.simpleMessage("切换"),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("调性点缀"),
    "tools": MessageLookupByLibrary.simpleMessage("工具"),
    "totalCommission": MessageLookupByLibrary.simpleMessage("累计佣金"),
    "totalInvites": MessageLookupByLibrary.simpleMessage("总邀请数"),
    "totalRecords": m52,
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy端口"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量统计"),
    "transfer": MessageLookupByLibrary.simpleMessage("划转"),
    "transferAmount": MessageLookupByLibrary.simpleMessage("划转金额"),
    "transferAmountExceeded": m53,
    "transferFailed": m54,
    "transferNote": MessageLookupByLibrary.simpleMessage("划转到钱包的余额可以抵扣app内消费"),
    "transferSuccess": MessageLookupByLibrary.simpleMessage("划转成功！"),
    "transferSuccessMsg": m55,
    "transferToWallet": MessageLookupByLibrary.simpleMessage("划转到钱包"),
    "transferring": MessageLookupByLibrary.simpleMessage("正在划转..."),
    "trayDisconnect": MessageLookupByLibrary.simpleMessage("断开连接"),
    "trayStartConnection": MessageLookupByLibrary.simpleMessage("启动连接"),
    "tun": MessageLookupByLibrary.simpleMessage("虚拟网卡（TUN）"),
    "tunAuthorizationCancelled": MessageLookupByLibrary.simpleMessage(
      "已取消 TUN 授权",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage("需管理员身份验证"),
    "tunPrivilegesIneffective": MessageLookupByLibrary.simpleMessage(
      "内核重启后仍无 TUN 权限。",
    ),
    "tunReadOnly": MessageLookupByLibrary.simpleMessage(
      "内核位于只读文件系统，无法设置 TUN 权限。",
    ),
    "tunSetupFailed": MessageLookupByLibrary.simpleMessage("设置 TUN 权限失败。"),
    "tunSystemDenied": MessageLookupByLibrary.simpleMessage("系统策略阻止设置 TUN 权限。"),
    "tunToolsMissing": MessageLookupByLibrary.simpleMessage(
      "缺少 TUN 授权工具，请安装 sudo 和 libcap 工具。",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("两列"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "无法更新当前配置文件",
    ),
    "undo": MessageLookupByLibrary.simpleMessage("撤销"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("统一延迟"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage("去除握手等额外延迟"),
    "unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateCheckAllServersUnavailable": MessageLookupByLibrary.simpleMessage(
      "所有配置的更新服务器都不可用",
    ),
    "updateCheckCurrentVersion": m56,
    "updateCheckForceUpdate": m57,
    "updateCheckMustUpdate": MessageLookupByLibrary.simpleMessage("必须更新"),
    "updateCheckNewVersionFound": m58,
    "updateCheckNoServerUrlsConfigured": MessageLookupByLibrary.simpleMessage(
      "未配置任何更新服务器URL，请检查配置",
    ),
    "updateCheckReleaseNotes": MessageLookupByLibrary.simpleMessage("更新内容："),
    "updateCheckServerError": m59,
    "updateCheckServerTemporarilyUnavailable":
        MessageLookupByLibrary.simpleMessage("服务器暂时不可用，请稍后重试"),
    "updateCheckServerUrlNotConfigured": MessageLookupByLibrary.simpleMessage(
      "未配置更新服务器URL，请检查配置",
    ),
    "updateCheckUpdateLater": MessageLookupByLibrary.simpleMessage("稍后更新"),
    "updateCheckUpdateNow": MessageLookupByLibrary.simpleMessage("立即更新"),
    "upload": MessageLookupByLibrary.simpleMessage("上传"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("通过URL获取配置文件"),
    "urlTip": m60,
    "useHosts": MessageLookupByLibrary.simpleMessage("使用Hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("使用系统Hosts"),
    "userCenter": MessageLookupByLibrary.simpleMessage("个人中心"),
    "value": MessageLookupByLibrary.simpleMessage("值"),
    "verificationCode": MessageLookupByLibrary.simpleMessage("验证码"),
    "verificationCode6Digits": MessageLookupByLibrary.simpleMessage(
      "验证码应为6位数字",
    ),
    "verificationCodeSent": MessageLookupByLibrary.simpleMessage(
      "验证码已发送到您的邮箱，请查收",
    ),
    "verificationCodeSentCheckEmail": MessageLookupByLibrary.simpleMessage(
      "验证码已发送，请查收邮箱",
    ),
    "verificationCodeSentTo": m61,
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("活力"),
    "view": MessageLookupByLibrary.simpleMessage("查看"),
    "viewHistory": MessageLookupByLibrary.simpleMessage("查看历史记录"),
    "visitWebVersion": MessageLookupByLibrary.simpleMessage("请前往网页版提交提现申请"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("修改VPN相关设置"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "通过VpnService自动路由系统所有流量",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "为VpnService附加HTTP代理",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("重启VPN后改变生效"),
    "walletBalance": MessageLookupByLibrary.simpleMessage("钱包余额"),
    "walletDetails": MessageLookupByLibrary.simpleMessage("钱包详情"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV配置"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("白名单模式"),
    "windowsTunAdapterDown": MessageLookupByLibrary.simpleMessage("TUN 网卡未启动"),
    "windowsTunAuthorization": MessageLookupByLibrary.simpleMessage(
      "TUN 需要管理员授权",
    ),
    "withdraw": MessageLookupByLibrary.simpleMessage("提现"),
    "withdrawAccount": MessageLookupByLibrary.simpleMessage("提现账号"),
    "withdrawAlipay": MessageLookupByLibrary.simpleMessage("支付宝"),
    "withdrawCommission": MessageLookupByLibrary.simpleMessage("提现佣金"),
    "withdrawMethod": MessageLookupByLibrary.simpleMessage("提现方式"),
    "withdrawRequestSubmitted": MessageLookupByLibrary.simpleMessage("提现申请已提交"),
    "withdrawRequestSubmittedWaitReview": MessageLookupByLibrary.simpleMessage(
      "提现申请已提交，请等待审核",
    ),
    "withdrawSubmissionFailed": MessageLookupByLibrary.simpleMessage("提交失败"),
    "withdrawSubmissionFailedWithError": m62,
    "withdrawSubmissionNote": MessageLookupByLibrary.simpleMessage(
      "提现申请将通过工单系统提交，请等待管理员审核。",
    ),
    "withdrawWechat": MessageLookupByLibrary.simpleMessage("微信支付"),
    "withdrawableAmount": m63,
    "withdrawalAvailable": MessageLookupByLibrary.simpleMessage("可用佣金可申请提现"),
    "years": MessageLookupByLibrary.simpleMessage("年"),
    "zh_CN": MessageLookupByLibrary.simpleMessage("中文简体"),
    "zoom": MessageLookupByLibrary.simpleMessage("缩放"),
  };
}
