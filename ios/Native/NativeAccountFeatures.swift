import FastCatSupport
import SwiftUI
import NetworkExtension
import Network
import AVFoundation
import WebKit
import UserNotifications

@MainActor enum NativeDeviceIdentity {
  static let value: String = {
    if let existing = KeychainStore.read(key: "device-id"), !existing.isEmpty { return existing }
    let value = "fastcat-" + UUID().uuidString.lowercased()
    KeychainStore.write(value, key: "device-id"); return value
  }()
}

struct NativeAmountRow: View {
  let title: String
  let value: String
  @Environment(\.sizeCategory) private var size
  var body: some View {
    Group {
      if size.isAccessibilityCategory {
        VStack(alignment: .leading, spacing: 8) { Text(title); Text(value).fontWeight(.medium) }
      } else {
        HStack(alignment: .firstTextBaseline) { Text(title); Spacer(minLength: 12); Text(value) }
      }
    }.fixedSize(horizontal: false, vertical: true)
  }
}

struct NativeChoicePicker: View {
  let title: String
  @Binding var selection: String
  let options: [(id: String, title: String)]
  var icon: String? = nil
  var subtitle: String? = nil
  var body: some View {
    Menu {
      Picker(title, selection: $selection) {
        ForEach(Array(options.enumerated()), id: \.offset) { _, option in Text(option.title).tag(option.id) }
      }
    } label: {
      if let icon {
        FCFlutterRow(title: title, icon: icon, subtitle: subtitle, value: options.first(where: { $0.id == selection })?.title ?? "—", iconSize: 22, iconColor: .secondary)
      } else {
        HStack {
          Text(title).foregroundStyle(.secondary)
          Spacer(minLength: 8)
          Text(options.first(where: { $0.id == selection })?.title ?? "—")
          Image(systemName: "chevron.up.chevron.down").fcFont(.caption)
        }.frame(minHeight: 44)
      }
    }.buttonStyle(.plain).accessibilityLabel(title).accessibilityValue(options.first(where: { $0.id == selection })?.title ?? "")
  }
}

struct NativeInputRow: View {
  let title: String
  @Binding var value: String
  var secure = false
  var keyboard: UIKeyboardType = .default
  var contentType: UITextContentType? = nil
  var icon: String? = nil
  var validationMessage: String? = nil
  @State private var reveal = false
  @Environment(\.dynamicTypeSize) private var typeSize
  @FocusState private var focused: Bool
  @Environment(\.locale) private var locale
  @Environment(\.colorScheme) private var scheme
  var body: some View {
    HStack(spacing: 12) {
      if let icon { FCFlutterIcon(name: icon, size: 24, color: .secondary) }
      VStack(alignment: .leading, spacing: 3) {
        if focused || !value.isEmpty || typeSize.isAccessibilitySize { Text(title).fcFont(.caption).foregroundStyle(focused ? Color.accentColor : .secondary).fixedSize(horizontal: false, vertical: true) }
        Group {
          if secure && !reveal { SecureField(focused || !value.isEmpty || typeSize.isAccessibilitySize ? "" : title, text: $value) }
          else { TextField(focused || !value.isEmpty || typeSize.isAccessibilitySize ? "" : title, text: $value) }
        }.focused($focused).keyboardType(keyboard).textContentType(contentType)
          .textInputAutocapitalization(.never).autocorrectionDisabled().fcFont(.input)
          .accessibilityLabel(title)
          .accessibilityHint(validationMessage ?? "")
      }
      if secure {
        Button { reveal.toggle() } label: {
          FCFlutterIcon(name: reveal ? "visibility_outlined" : "visibility_off_outlined", size: 24, color: .secondary)
            .frame(width: 44, height: 44)
        }.buttonStyle(.plain).accessibilityLabel(locale.languageCode == "zh" ? (reveal ? "隐藏密码" : "显示密码") : (reveal ? "Hide password" : "Show password"))
      }
    }.padding(.horizontal, 18).padding(.vertical, 12).frame(minHeight: 56)
      .background(scheme == .dark ? FCFlutterStyle.darkCard : FCFlutterStyle.input, in: RoundedRectangle(cornerRadius: 14))
      .overlay { RoundedRectangle(cornerRadius: 14).stroke(validationMessage != nil ? FCFlutterStyle.fieldError(scheme) : focused ? Color.accentColor : (scheme == .dark ? FCFlutterStyle.darkOutline : FCFlutterStyle.border), lineWidth: focused ? 1.5 : 1) }
  }
}

@MainActor enum NativeCoreIPC {
  static func invoke(_ method: String, data: String? = nil, timeout: TimeInterval = 20) async -> String? {
    guard !Task.isCancelled else { return nil }
    return await withCheckedContinuation { continuation in
      let reply = IOSVPNReply { continuation.resume(returning: $0) }
      DispatchQueue.main.asyncAfter(deadline: .now() + timeout) { reply.finish(nil) }
      VPNManager.shared.sendClashMessage(method: method, data: data) { reply.finish($0) }
    }
  }
  static func effectiveNode() async -> String {
    var name = UserDefaults.standard.string(forKey: "fastcat.native-ios.selected-node") ?? "GLOBAL"
    guard let raw = await invoke("getProxies"), let bytes = raw.data(using: .utf8), let root = try? JSONSerialization.jsonObject(with: bytes) as? [String: Any] else { return name }
    let proxies = root["proxies"] as? [String: Any] ?? root
    var seen = Set<String>()
    for _ in 0..<16 {
      guard seen.insert(name).inserted, let row = proxies[name] as? [String: Any], let next = row["now"] as? String, !next.isEmpty, proxies[next] != nil else { break }
      name = next
    }
    return name
  }
}

#if DEBUG && targetEnvironment(simulator)
enum NativePreviewData {
  static func decode<T: Decodable>(_ path: String) throws -> T {
    let previewState = ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"] ?? "normal"
    let route = path.components(separatedBy: "?")[0]
    if previewState == "error" { throw NativeFailure(message: "Service temporarily unavailable. Please retry.") }
    if previewState == "large", ["/user/invite/users", "/user/invite/ledger", "/user/balance/records"].contains(route) {
      let current = Int(URLComponents(string: path)?.queryItems?.first(where: { $0.name == "current" })?.value ?? "1") ?? 1
      let start = max(0, (current - 1) * 20)
      let items: [[String: Any]] = start < 45 ? (start..<min(45, start + 20)).map { index in
        ["id": index + 1, "masked_email": "user\(index)***@example.com", "type": "commission_income", "status": index.isMultiple(of: 2) ? "effective" : "pending", "amount": 1234, "balance_after": 2345, "created_at": 1796342400]
      } : []
      return try JSONDecoder().decode(T.self, from: JSONSerialization.data(withJSONObject: ["total": 45, "items": items]))
    }
    if previewState == "large", route == "/user/order/fetch" {
      let page = Int(URLComponents(string: path)?.queryItems?.first(where: { $0.name == "page" })?.value ?? "1") ?? 1
      let start = max(0, (page - 1) * 30)
      let items: [[String: Any]] = start < 65 ? (start..<min(65, start + 30)).map { index in
        ["trade_no": "202612070000\(index)", "total_amount": 2000, "status": 3, "period": "month_price", "created_at": 1796342400, "plan": ["name": "Standard Plan"]]
      } : []
      return try JSONDecoder().decode(T.self, from: JSONSerialization.data(withJSONObject: ["total": 65, "items": items]))
    }
    if previewState == "empty", ["/user/invite/users", "/user/invite/ledger", "/user/balance/records", "/user/coupon/wallet", "/user/stat/getTrafficLog", "/user/ticket/fetch", "/user/knowledge/fetch", "/user/devices"].contains(route) {
      return try JSONDecoder().decode(T.self, from: Data("[]".utf8))
    }
    if previewState == "highest", route == "/user/invite/program" {
      return try JSONDecoder().decode(T.self, from: Data(#"{"program":{"level":{"name":"高级会员","name_en":"Advanced Member","member_discount":10},"commission_rate":20,"effective_invites":50}}"#.utf8))
    }
    if previewState == "no-withdraw", ["/user/comm/config", "/guest/comm/config"].contains(route) {
      return try JSONDecoder().decode(T.self, from: Data(#"{"currency_symbol":"¥","withdraw_close":0,"withdraw_methods":[]}"#.utf8))
    }
    let value: String
    switch path.components(separatedBy: "?")[0] {
    case "/user/info": value = #"{"email":"preview@example.com","balance":12345,"commission_balance":67890,"remind_expire":1,"remind_traffic":1}"#
    case "/user/getSubscribe": value = #"{"plan_id":1,"plan":{"name":"Standard Plan"},"u":0,"d":950000000,"transfer_enable":1000000000,"expired_at":1893456000,"allow_new_period":true,"new_period":{"eligible":true,"reset_at":1890000000,"current_expires_at":1893456000,"new_expires_at":1892592000,"deduct_seconds":864000}}"#
    case "/guest/comm/config": value = #"{"is_email_verify":0,"is_invite_force":0}"#
    case "/user/comm/config": value = #"{"currency":"CNY","currency_symbol":"¥","withdraw_close":0,"withdraw_methods":["Bank transfer with a long method name","PayPal"],"deposit_bounus":["100:10","200:30"]}"#
    case "/user/plan/fetch": value = #"[{"id":1,"name":"Standard Plan with a long English title","transfer_enable":100,"show":1,"month_price":2000,"year_price":20000,"content":"<p><strong>100 GB premium data</strong></p><p><span style='color:#e65100'>Limited-time benefits</span> · Monthly renewal</p>","active_flash_sales":{"month_price":{"name":"Limited-time offer","final_amount":1500,"ends_at":1893456000,"allow_coupon":false}}},{"id":2,"name":"Basic Plan","transfer_enable":50,"show":1,"month_price":1000,"speed_limit":100,"device_limit":3}]"#
    case "/user/order/preview": value = #"{"original_amount":2000,"activity_discount":100,"coupon_discount":100,"member_discount":0,"surplus_amount":0,"balance_amount":100,"payable_amount":1700,"available_coupons":[{"id":1,"template":{"name":"Welcome discount with a very long title"}}]}"#
    case "/user/order/fetch":
      value = "[" + (-1...4).map { status in
        """
        {"trade_no":"20261204123456789012345678\(status + 1)","plan":{"name":"Standard Plan with a long English title"},"period":"\(status == 3 ? "deposit" : "two_year_price")","total_amount":2000,"status":\(status),"created_at":1796342400}
        """
      }.joined(separator: ",") + "]"
    case "/user/order/detail": value = #"{"trade_no":"202612041234567890123456789","plan_id":1,"period":"month_price","created_at":1796342400,"total_amount":1200,"balance_amount":300,"discount_amount":500,"flash_sale_discount_amount":200,"coupon_discount_amount":100,"handling_amount":50,"status":0}"#
    case "/user/order/getPaymentMethod": value = #"[{"id":1,"name":"Payment method with a long name","handling_fee_fixed":50,"handling_fee_percent":1}]"#
    case "/user/devices": value = #"{"devices":[{"id":"preview","device_name":"iPhone with a long device name","platform":"ios","status":"active","is_current":true,"is_online":true,"app_version":"3.6.5","last_seen_at":"2026-12-04T10:00:00Z","os_version":"iOS 26.5","last_ip_region":"中国","last_ip_region_en":"China"},{"id":"offline-preview","device_name":"MacBook Pro","platform":"macos","status":"active","is_online":false,"app_version":"3.6.5","last_seen_at":"2026-11-20T10:00:00Z"},{"id":"history-preview","device_name":"Old Android phone","platform":"android","status":"revoked","revoked_by":"user","last_seen_at":"2026-11-01T10:00:00Z","revoked_at":"2026-11-02T10:00:00Z"}],"active_count":2,"device_limit":3}"#
    case "/user/invite/fetch": value = #"{"stat":[12,12345,678,15,12345],"codes":[{"code":"FASTCAT123"}]}"#
    case "/user/invite/users": value = #"{"total":2,"items":[{"id":1,"masked_email":"lo***@example.com","status":"effective","created_at":1796342400},{"id":2,"masked_email":"ne***@example.com","status":"pending","created_at":1796342400}]}"#
    case "/user/giftcard/redemptions": value = #"[{"id":1,"code_masked":"GIFT-****-920","type":1,"value":5000,"giftcard_name":"Welcome gift card with a long title","redeemed_at":1796342400},{"id":2,"code_masked":"TIME-****-123","type":2,"value":30,"redeemed_at":1796342400},{"id":3,"code_masked":"DATA-****-456","type":3,"value":100,"redeemed_at":1796342400},{"id":4,"code_masked":"RESET-****-789","type":4,"value":0,"redeemed_at":1796342400},{"id":5,"code_masked":"PLAN-****-123","type":5,"value":30,"plan_name":"Standard Plan","redeemed_at":1796342400}]"#
    case "/user/invite/ledger", "/user/balance/records": value = #"{"total":2,"items":[{"id":1,"type":"commission_income","amount":1234,"balance_after":2345,"status":"completed","created_at":1796342400},{"id":2,"type":"withdrawal","amount":-500,"balance_after":1845,"status":"pending","created_at":1796342400}]}"#
    case "/user/invite/program": value = #"{"program":{"level":{"name":"中级会员","name_en":"Intermediate Member","member_discount":5},"commission_rate":15,"effective_invites":12,"referral_revenue":12000,"next_level":{"name":"高级会员","name_en":"Advanced Member with a long English title","required_invites":20,"required_revenue":40000,"commission_rate":20,"member_discount":10,"reward":{"reward_type":"balance","reward_value":1000}}}}"#
    case "/user/coupon/wallet": value = #"[{"id":1,"status":"available","template":{"name":"欢迎优惠券","name_en":"Welcome coupon with a long English title","description":"适用于指定套餐","description_en":"For selected plans and billing periods","discount_type":"fixed","discount_value":100,"plan_ids":[1],"periods":["month_price","year_price"],"first_order_only":true,"stackable":true},"starts_at":"2026-01-01T00:00:00Z","expires_at":"2027-01-01T00:00:00Z"},{"id":2,"status":"pending","template":{"name":"待生效优惠券","name_en":"Upcoming coupon","discount_type":"percent","discount_value":10},"expires_at":"2027-01-01T00:00:00Z"},{"id":3,"status":"used","template":{"name":"已使用优惠券","name_en":"Used coupon","discount_type":"fixed","discount_value":200}},{"id":4,"status":"expired","template":{"name":"过期优惠券","name_en":"Expired coupon","discount_type":"fixed","discount_value":300}},{"id":5,"status":"locked","locked_trade_no":"202612041234567890123456789","template":{"name":"订单占用优惠券","name_en":"Coupon reserved by an unpaid order","discount_type":"fixed","discount_value":100}}]"#
    case "/user/knowledge/fetch": value = path.contains("id=") ? #"{"title":"Guide","updated_at":1796342400000,"body":"<h2>Getting started</h2><p>Choose a server and connect.</p>"}"# : #"{"Getting Started":[{"id":1,"title":"How to connect with a long article title","updated_at":1796342400}]}"#
    case "/user/ticket/fetch": value = path.contains("id=") ? #"{"id":1,"subject":"Preview support ticket","status":0,"message":[{"is_me":true,"message":"An example question"},{"is_me":false,"message":"An example answer"}]}"# : #"[{"id":1,"subject":"Preview support ticket","status":0}]"#
    case "/user/stat/getTrafficLog": value = #"[{"u":1048576,"d":104857600,"rate":1,"record_at":1796342400}]"#
    case "/user/invite/save": throw GatewayClient.GatewayError.server("No submissions in layout preview")
    default: value = #"[{"id":1,"type":"commission_income","amount":1234,"balance_after":2345,"status":"completed","description":"Preview record","created_at":1796342400}]"#
    }
    return try JSONDecoder().decode(T.self, from: Data(value.utf8))
  }
}
#endif

@MainActor
final class NativeSupportNotifications: NSObject, ObservableObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
  static let shared = NativeSupportNotifications()
  struct SupportNotification: Equatable {
    let conversationID: String
    let messageID: String
  }

  @Published var unreadCount = UIApplication.shared.applicationIconBadgeNumber
  @Published var pendingNotification: SupportNotification?
  @Published var notice: String?
  var chatVisible = false
  private var deviceToken: Data?
  private var support: FastCatSupport?
  private var owner: SessionStore.LoginIdentity?
  private var logoutTask: Task<Void, Never>?
  private var connectionTask: Task<Void, Never>?
  private var registrationInFlight = false
  private var lastRegistration: PushRegistration?
  private var lastRegistrationAt: Date?
  private var requestedPermission = false
  private var recentMessages: [String] = []
  private var player: AVAudioPlayer?
  private static let soundKey = "fastcat.native.support.sound"

  private struct PushRegistration: Equatable {
    let conversation: String
    let token: Data
    let language: String
  }


  func client(for session: SessionStore, language: String) async -> FastCatSupport? {
#if DEBUG && targetEnvironment(simulator)
    if ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] != nil { return nil }
#endif
    let currentOwner = session.loginIdentity
    await logoutTask?.value
    guard !Task.isCancelled, session.loginIdentity == currentOwner else { return nil }
    if let support, owner == currentOwner { return support }
    guard let configuration = await TVRemoteConfigManager.shared.supportConfiguration(),
          !Task.isCancelled, session.loginIdentity == currentOwner,
          configuration.baseURL.scheme == "https" else { return nil }
    if let support, owner == currentOwner { return support }

    let email = session.email?.trimmingCharacters(in: .whitespacesAndNewlines)
    guard currentOwner == nil || email?.isEmpty == false else { return nil }
    let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    let client = FastCatSupport(configuration: .init(
      baseURL: configuration.baseURL, appKey: configuration.appKey,
      user: .init(id: email?.lowercased() ?? "guest", email: email, profile: [
        "platform": .string("ios"), "appVersion": .string(version),
      ]),
      apnsEnvironment: Self.environment == "sandbox" ? .sandbox : .production
    ))
    client.hostLanguage = TVLanguage.resolved(from: language).locale.languageCode ?? "en"
    client.incomingSoundManagedByHost = true
    client.soundEnabled = UserDefaults.standard.object(forKey: Self.soundKey) as? Bool ?? true
    client.onIncomingMessage = { [weak self, weak client] message in
      guard let self, let client, self.support === client else { return }
      self.playIncomingMessage(message.id)
    }
    client.onUnreadCount = { [weak self, weak client] count in
      guard let self, let client, self.support === client else { return }
      self.unreadCount = count
      UIApplication.shared.applicationIconBadgeNumber = count
    }
    client.diagnosticHandlers["basic"] = { request in
      try request.checkAuthorization()
      return ["platform": .string("ios"), "appVersion": .string(version),
              "osVersion": .string(ProcessInfo.processInfo.operatingSystemVersionString)]
    }
    client.diagnosticHandlers["status"] = { request in
      try request.checkAuthorization()
      return ["connection": .object(["status": .string(VPNManager.shared.statusString)])]
    }
    client.diagnosticHandlers["network"] = { request in
      try request.checkAuthorization()
      let start = ProcessInfo.processInfo.systemUptime
      let probe = URLRequest(url: URL(string: "https://www.gstatic.com/generate_204")!, timeoutInterval: 8)
      let (_, response) = try await URLSession.shared.data(for: probe)
      try request.checkAuthorization()
      let milliseconds = (ProcessInfo.processInfo.systemUptime - start) * 1000
      return ["checks": .object(["systemRouteHTTPS": .number(Double((response as? HTTPURLResponse)?.statusCode ?? 0)),
                                  "elapsedMs": .number(milliseconds.rounded())])]
    }
    client.diagnosticHandlers["logs"] = { request in
      try request.checkAuthorization()
      return ["logs": .array(NativeActivityLog.shared.rows.suffix(60).map { .string($0) })]
    }
    owner = currentOwner
    support = client
    return client
  }

  func monitor(session: SessionStore, language: String) async {
    guard session.isSignedIn else { return }
    let currentOwner = session.loginIdentity
    while !Task.isCancelled && session.loginIdentity == currentOwner {
      if let client = await client(for: session, language: language) {
        client.hostLanguage = TVLanguage.resolved(from: language).locale.languageCode ?? "en"
        await connect(client)
        guard !Task.isCancelled, support === client else { return }
        if !client.conversationID.isEmpty {
          if !requestedPermission && Self.environment != nil {
            requestedPermission = true
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            if settings.authorizationStatus == .notDetermined && !Task.isCancelled && support === client {
              await enable()
            }
          }
          if deviceToken == nil && Self.environment != nil && !Task.isCancelled {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            if settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional {
              UIApplication.shared.registerForRemoteNotifications()
            }
          }
          await registerToken()
        }
      }
      do { try await Task.sleep(nanoseconds: 30_000_000_000) }
      catch { return }
    }
  }

  func connect(_ client: FastCatSupport) async {
    guard support === client else { return }
    if let connectionTask { await connectionTask.value; return }
    let task = Task { await client.connect() }
    connectionTask = task
    await task.value
    if support === client { connectionTask = nil }
  }

  func updateChatVisibility(_ visible: Bool, client: FastCatSupport) {
    guard support === client else { return }
    chatVisible = visible
    Task {
      guard self.support === client, self.chatVisible == visible, self.owner != nil else { return }
      if visible {
        await client.setVisible(true)
        await self.connect(client)
      } else {
        await client.leaveChat()
      }
    }
  }

  func saveSoundPreference(_ enabled: Bool) {
    UserDefaults.standard.set(enabled, forKey: Self.soundKey)
    if enabled { playTone() }
  }

  private func playIncomingMessage(_ id: String) {
    guard !id.isEmpty, UIApplication.shared.applicationState == .active,
          !recentMessages.contains(id) else { return }
    recentMessages.append(id)
    if recentMessages.count > 128 { recentMessages.removeFirst() }
    if support?.soundEnabled == true { playTone() }
  }

  private func playTone() {
    guard let url = Bundle.main.url(forResource: "SupportNotification", withExtension: "wav") else { return }
    player = try? AVAudioPlayer(contentsOf: url)
    player?.play()
  }

  func registerToken() async {
    guard owner != nil, Self.environment != nil, let support, let deviceToken,
          !support.conversationID.isEmpty, !registrationInFlight else { return }
    let registration = PushRegistration(conversation: support.conversationID, token: deviceToken, language: support.hostLanguage)
    if lastRegistration == registration, let lastRegistrationAt,
       Date().timeIntervalSince(lastRegistrationAt) < 6 * 3600 { return }
    registrationInFlight = true
    defer { registrationInFlight = false }
    do {
      try await support.registerAPNsToken(deviceToken)
      guard self.support === support else { return }
      lastRegistration = registration
      lastRegistrationAt = Date()
      notice = nil
    } catch {
      if self.support === support { notice = "推送注册失败，可稍后重试 / Push registration failed. Try again later." }
    }
  }

  func openNotification(for session: SessionStore, language: String) async -> Bool {
    guard session.isSignedIn, let notification = pendingNotification,
          let support = await client(for: session, language: language) else { return false }
    await connect(support)
    guard !Task.isCancelled, self.support === support, pendingNotification == notification else { return false }
    pendingNotification = nil
    let opensChat = support.handleNotification([
      "type": "support.reply", "conversationId": notification.conversationID, "messageId": notification.messageID,
    ])
    return opensChat
  }

  func endSession(email: String? = nil) {
    let previous = support
    connectionTask?.cancel()
    connectionTask = nil
    support = nil
    owner = nil
    lastRegistration = nil
    lastRegistrationAt = nil
    recentMessages.removeAll()
    player?.stop()
    player = nil
    chatVisible = false
    notice = nil
    unreadCount = 0
    UIApplication.shared.applicationIconBadgeNumber = 0
    let address = email?.trimmingCharacters(in: .whitespacesAndNewlines)
    guard previous != nil || address?.isEmpty == false else { return }
    let priorLogout = logoutTask
    logoutTask = Task {
      await priorLogout?.value
      let client: FastCatSupport
      if let previous {
        client = previous
      } else {
        guard let address, let config = await TVRemoteConfigManager.shared.supportConfiguration(),
              config.baseURL.scheme == "https" else { return }
        client = FastCatSupport(configuration: .init(
          baseURL: config.baseURL, appKey: config.appKey,
          user: .init(id: address.lowercased(), email: address)
        ))
      }
      do { try await client.logout() }
      catch {
        try? await client.unregisterPushDevice()
        await client.stop()
      }
    }
  }

  func unregister(email: String?) {
    pendingNotification = nil
    endSession(email: email)
    guard let saved = KeychainStore.read(key: "support-push-revoke"), let bytes = saved.data(using: .utf8), let object = try? JSONDecoder().decode([String: String].self, from: bytes), let raw = object["url"], let url = URL(string: raw), let token = object["token"], let body = object["body"] else { return }
    var request = URLRequest(url: url, timeoutInterval: 15); request.httpMethod = "DELETE"
    request.setValue("Bearer " + token, forHTTPHeaderField: "Authorization"); request.setValue("application/json", forHTTPHeaderField: "Content-Type"); request.httpBody = body.data(using: .utf8)
    Task {
      if let (_, response) = try? await URLSession.shared.data(for: request), let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode), KeychainStore.read(key: "support-push-revoke") == saved { KeychainStore.delete(key: "support-push-revoke") }
    }
  }
  func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    NativeTrafficActivity.registerNotificationActions()
    if Self.environment != nil {
      Task {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
          application.registerForRemoteNotifications()
        default:
          break
        }
      }
    }
    return true
  }
  func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    let bridge = NativeSupportNotifications.shared
    bridge.deviceToken = deviceToken
    Task { await bridge.registerToken() }
  }
  func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
    NativeSupportNotifications.shared.notice = "推送暂不可用 / Push is currently unavailable"
  }
  func enable() async {
    do {
      let allowed = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
      if allowed { UIApplication.shared.registerForRemoteNotifications() }
      else { notice = "请在系统设置中允许通知 / Allow notifications in Settings" }
    } catch { notice = "通知授权失败 / Could not request notification permission" }
  }
  static var environment: String? {
    guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision") else {
#if targetEnvironment(simulator)
      return nil
#else
      return "production"
#endif
    }
    guard let bytes = try? Data(contentsOf: url), let text = String(data: bytes, encoding: .isoLatin1), let start = text.range(of: "<?xml"), let end = text.range(of: "</plist>", range: start.lowerBound..<text.endIndex), let xml = String(text[start.lowerBound..<end.upperBound]).data(using: .utf8), let profile = (try? PropertyListSerialization.propertyList(from: xml, format: nil)) as? [String: Any], let entitlements = profile["Entitlements"] as? [String: Any], let value = entitlements["aps-environment"] as? String else { return nil }
    return value == "development" ? "sandbox" : value == "production" ? "production" : nil
  }
  nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
    if notification.request.identifier == NativeTrafficNotice.identifier {
      completionHandler([.list])
      return
    }
    let count = notification.request.content.badge?.intValue
    let info = notification.request.content.userInfo
    let conversation = info["type"] as? String == "support.reply" ? info["conversationId"] as? String : nil
    let messageID = info["messageId"] as? String
    Task { @MainActor in
      let bridge = NativeSupportNotifications.shared
      let belongsToCurrentChat = conversation != nil && conversation == bridge.support?.conversationID
      if belongsToCurrentChat {
        if let messageID { bridge.playIncomingMessage(messageID) }
        if bridge.chatVisible {
          completionHandler([])
          return
        }
        if let count { bridge.unreadCount = max(0, count) }
        completionHandler([.banner, .list, .badge])
      } else {
        completionHandler([.banner, .list, .sound, .badge])
      }
    }
  }
  nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
    let info = response.notification.request.content.userInfo
    if response.notification.request.identifier == NativeTrafficNotice.identifier,
       response.actionIdentifier == NativeTrafficNotice.disconnectAction,
       let sessionID = info[NativeTrafficNotice.sessionKey] as? String {
      Task { @MainActor in
        await NativeTrafficActivity.disconnectFromNotification(sessionID: sessionID)
        completionHandler()
      }
      return
    }
    if info["type"] as? String == "support.reply",
       let conversationID = info["conversationId"] as? String,
       let messageID = info["messageId"] as? String {
      Task { @MainActor in
        NativeSupportNotifications.shared.pendingNotification = .init(conversationID: conversationID, messageID: messageID)
      }
    }
    completionHandler()
  }
}

struct NativeShareSheet: UIViewControllerRepresentable {
  let items: [Any]
  func makeUIViewController(context: Context) -> UIActivityViewController { UIActivityViewController(activityItems: items, applicationActivities: nil) }
  func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

struct NativeArticleHTML: UIViewRepresentable {
  let html: String
  func makeCoordinator() -> Coordinator { Coordinator() }
  func makeUIView(context: Context) -> WKWebView {
    let configuration = WKWebViewConfiguration(); configuration.websiteDataStore = .nonPersistent()
    configuration.defaultWebpagePreferences.allowsContentJavaScript = false
    let view = WKWebView(frame: .zero, configuration: configuration); view.navigationDelegate = context.coordinator
    view.isOpaque = false; view.backgroundColor = .clear
    let spinner = UIActivityIndicatorView(style: .medium); spinner.translatesAutoresizingMaskIntoConstraints = false; spinner.startAnimating(); view.addSubview(spinner)
    NSLayoutConstraint.activate([spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor), spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)])
    context.coordinator.spinner = spinner
    return view
  }
  func updateUIView(_ view: WKWebView, context: Context) {
    guard context.coordinator.loaded != html else { return }; context.coordinator.loaded = html
    let css = "<meta name='viewport' content='width=device-width,initial-scale=1'><meta http-equiv='Content-Security-Policy' content=\"default-src 'none'; img-src https: data:; style-src 'unsafe-inline';\"><style>:root{color-scheme:light dark}body{font:-apple-system-body;margin:20px;overflow-wrap:anywhere}img{max-width:100%;height:auto}pre{white-space:pre-wrap}a{color:#3260ae}</style>"
    view.loadHTMLString(css + html, baseURL: nil)
  }
  final class Coordinator: NSObject, WKNavigationDelegate {
    var loaded = ""
    weak var spinner: UIActivityIndicatorView?
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { spinner?.stopAnimating() }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { showFailure(webView) }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { showFailure(webView) }
    private func showFailure(_ webView: WKWebView) {
      spinner?.stopAnimating()
      let label = UILabel(); label.text = "文章加载失败，请返回重试 / Could not load article. Go back and retry."; label.numberOfLines = 0; label.textAlignment = .center; label.frame = webView.bounds.insetBy(dx: 20, dy: 20); label.autoresizingMask = [.flexibleWidth, .flexibleHeight]; webView.addSubview(label)
    }
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
      if navigationAction.navigationType == .linkActivated {
        if let url = navigationAction.request.url, ["https", "http", "mailto"].contains(url.scheme ?? ""), url.user == nil, url.password == nil { UIApplication.shared.open(url) }
        decisionHandler(.cancel)
      } else { decisionHandler(.allow) }
    }
  }
}

@MainActor
enum NativeRuntimeOptions {
  static let defaults = UserDefaults.standard
  static func domains(_ key: String) -> [String] {
    (defaults.string(forKey: key) ?? "").components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }.filter { !$0.isEmpty }
  }
  static func dnsServers(_ key: String) -> [String] {
    (defaults.string(forKey: key) ?? "").components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
  }
  static func validateDomains(_ input: String) -> Bool {
    NativeRoutingRules.validate(input)
  }
  static func patch(_ input: [String: Any], selected: String, routing: [NativeRoutingEntry]? = nil, dns: NativeDNSSettings? = nil) -> [String: Any] {
    var config = input
    let settings = dns ?? NativeDNSSettings.load()
    if dns != nil || defaults.data(forKey: NativeDNSSettings.storageKey) != nil || settings.enabled { config = settings.patch(config) }
    let custom = routing.map { $0.map { $0.rule(proxyGroup: selected) } } ?? (domains("native.routing.direct").map { route($0, target: "DIRECT") } + domains("native.routing.proxy").map { route($0, target: selected) })
    if !custom.isEmpty { config["rules"] = custom + (config["rules"] as? [String] ?? []) }
    return config
  }
  private static func route(_ value: String, target: String) -> String {
    NativeRoutingRules.rule(value, target: target)
  }
}

@MainActor
final class NativeActivityLog: ObservableObject {
  static let shared = NativeActivityLog()
  @Published private(set) var rows: [String] = UserDefaults.standard.stringArray(forKey: "native.activity.events") ?? []
  func append(_ event: String) {
    // Callers supply fixed event names, never credentials, profiles or URLs.
    rows.append(Date().formatted(date: .omitted, time: .standard) + " " + event)
    if rows.count > 200 { rows.removeFirst(rows.count - 200) }
    UserDefaults.standard.set(rows, forKey: "native.activity.events")
  }
}

struct NativeToolsPage: View {
  @AppStorage("fastcat.native-ios.language") private var preferredLanguage = "system"
  @AppStorage("fastcat.native-ios.appearance") private var appearance = "system"
  @AppStorage("native.start.autoConnect") private var autoConnect = false
  @ObservedObject var session: SessionStore
  let language: String
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }
  var body: some View {
    FCFlutterForm {
      FCFlutterSection(l("application"), spacing: 0) {
        NativeChoicePicker(title: l("language"), selection: $preferredLanguage, options: [("system", l("system")), ("zh-CN", "简体中文"), ("en", "English")], icon: "language_outlined")
        Divider()
        NativeChoicePicker(title: l("theme"), selection: $appearance, options: [("system", l("auto")), ("light", l("light")), ("dark", l("dark"))], icon: "brightness_6_outlined")
        Divider()
        Toggle(isOn: $autoConnect) {
          FCFlutterRow(title: tvText("启动自连接", "Auto-connect on startup", language: language), icon: "power_settings_new_outlined", chevron: false, iconSize: 22, iconColor: .secondary)
        }.tint(.accentColor)
      }
      FCFlutterSection(l("network"), spacing: 0) {
        NavigationLink { NativeDNSSettingsPage(session: session, language: language) } label: { settingsRow(l("overrideDns"), icon: "dns_outlined") }
        Divider()
        NavigationLink { NativeRoutingPage(session: session, language: language) } label: { settingsRow(tvText("自定义分流", "Custom routing", language: language), icon: "route_outlined") }
        Divider()
        NavigationLink { NativeDiagnosticPage(session: session, language: language, streaming: false) } label: { settingsRow(l("fcboardDiagnosticsCenter"), icon: "monitor_heart_outlined") }
        Divider()
        NavigationLink { NativeDiagnosticPage(session: session, language: language, streaming: true) } label: { settingsRow(l("fcboardStreamingCheck"), icon: "live_tv_outlined") }
      }
      FCFlutterSection(l("other"), spacing: 0) {
        NavigationLink { NativeAboutPage(language: language) } label: { settingsRow(l("about"), icon: "info_outline") }
      }
    }.navigationTitle(l("settings")).navigationBarTitleDisplayMode(.inline).navigationBarHidden(false)
  }
  private func settingsRow(_ title: String, icon: String) -> some View {
    FCFlutterRow(title: title, icon: icon, iconSize: 22, iconColor: .secondary)
  }
}

struct NativeNetworkSettingsPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  var section = "startup"
  @AppStorage("native.start.autoConnect") private var autoConnect = false
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }
  var body: some View {
    FCFlutterForm {
      FCFlutterSection {
        Toggle(l("autoLaunch"), isOn: .constant(false)).disabled(true)
        Text(tvText("当前平台暂不支持开机启动", "Not supported on this platform", language: language)).fcFont(.caption).foregroundStyle(.secondary)
        Divider()
        Toggle(l("autoRun"), isOn: $autoConnect)
      }
    }.navigationTitle(l("fcboardStartup")).navigationBarTitleDisplayMode(.inline).navigationBarHidden(false)
  }
}

struct NativeLogPage: View {
  let language: String
  @ObservedObject private var log = NativeActivityLog.shared
  @State private var tunnelEvents: [String] = []
  var body: some View {
    List {
      if log.rows.isEmpty { Text(tvText("暂无运行记录", "No activity recorded", language: language)) }
      ForEach(Array(log.rows.enumerated()), id: \.offset) { _, row in Text(row).font(.footnote.monospaced()).textSelection(.enabled) }
      if !tunnelEvents.isEmpty { FCFlutterSection("VPN") { ForEach(Array(tunnelEvents.enumerated()), id: \.offset) { _, row in Text(row).font(.footnote.monospaced()).textSelection(.enabled) } } }
    }.navigationTitle(tvText("运行日志", "Activity Log", language: language)).navigationBarTitleDisplayMode(.inline)
      .toolbar { Button(tvText("复制", "Copy", language: language)) { UIPasteboard.general.string = (log.rows + tunnelEvents).joined(separator: "\n") } }
      .onAppear { let group = Bundle.main.object(forInfoDictionaryKey: "AppGroupIdentifier") as? String ?? "group.com.fastcat.app"; tunnelEvents = UserDefaults(suiteName: group)?.stringArray(forKey: "fastcat.native.tunnel-events") ?? [] }
  }
}

struct NativeDiagnosticPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  let streaming: Bool
  @State private var items: [NativeDiagnosticResult] = []
  @State private var busy = false
  @State private var runID = UUID().uuidString
  @State private var checkedAt: Date?
  @State private var checkTask: Task<Void, Never>?
  @State private var node = ""
  @State private var resultOwner = ""
  @State private var services = false
  @State private var domain = "www.google.com"
  @State private var vpnState = VPNManager.shared.statusString
  private var connected: Bool { preview ? ["connected", "diagnostic-results"].contains(ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"] ?? "") : vpnState == "connected" }
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private func diagnosticText(_ key: String) -> String {
    FCFlutterText.get("fcboardNetworkDiagnostics" + key, language: language)
  }
  private var historyKey: String { "\(streaming)|\(services)|\(language)" }
  private var completed: Int { items.filter { $0.status == .success || $0.status == .warning || $0.status == .failure }.count }
  private var preview: Bool {
#if DEBUG && targetEnvironment(simulator)
    ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] != nil
#else
    false
#endif
  }
  var body: some View {
    FCFlutterPage {
      if !streaming {
        Picker(t("检测类型", "Check type"), selection: $services) {
          Text(t("网络连通性", "Network checks")).tag(false)
          Text(t("服务状态", "Services")).tag(true)
        }.pickerStyle(.segmented).disabled(busy)
      }
      VStack(alignment: .leading, spacing: 12) {
        HStack {
          FCFlutterIcon(name: streaming ? "live_tv_outlined" : "monitor_heart_outlined", size: 28)
          VStack(alignment: .leading, spacing: 4) {
            Text(streaming ? t("流媒体与 AI 服务", "Streaming & AI services") : t("网络与服务诊断", "Network & service checks")).fcFont(.input, weight: .medium)
            Text(busy ? t("正在检测", "Checking") : items.isEmpty ? t("尚未检测", "Ready to check") : items.contains(where: { $0.status == .cancelled }) ? t("检测已停止", "Checks stopped") : t("最近一次结果", "Latest results")).fcFont(.caption).foregroundStyle(.secondary)
          }
        }
        if !connected {
          Label(t("请先连接 VPN，再开始检测。", "Connect the VPN before running checks."), systemImage: "network.slash")
            .fcFont(.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        if !streaming && !services {
          TextField(t("检测域名", "Domain to check"), text: $domain)
            .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
            .textFieldStyle(.roundedBorder).disabled(busy)
          if !NativeDiagnosticNetworking.validDomain(domain) {
            Text(t("请输入有效域名，不包含协议或路径。", "Enter a valid domain without a scheme or path.")).fcFont(.caption).foregroundStyle(FCStatus.error)
          }
        }
        if preview { Text(t("模拟检测数据", "Sample check data")).fcFont(.caption).foregroundStyle(.secondary) }
        if !node.isEmpty { Text(t("当前节点：", "Current node: ") + node).fcFont(.body).fixedSize(horizontal: false, vertical: true) }
        Text(streaming ? t("通过当前节点检测服务可访问性；可访问不代表会员内容已解锁。", "Checks reachability through the current node. Reachability does not guarantee access to subscription content.") : t("本机项目使用系统路由，可能受 VPN 影响；节点项目经当前代理检测。", "Local checks use system routing and may be affected by the VPN. Node checks use the current proxy.")).fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        if !items.isEmpty {
          ProgressView(value: Double(completed), total: Double(max(1, items.count))).accessibilityLabel(t("检测进度", "Check progress"))
          Text("\(completed) / \(items.count)").fcFont(.caption).monospacedDigit()
          HStack(spacing: 12) {
            counter(t("正常", "Passed"), status: .success, color: FCStatus.success)
            counter(t("需留意", "Attention"), status: .warning, color: FCStatus.warning)
            counter(t("失败", "Failed"), status: .failure, color: FCStatus.error)
          }
        }
        Button { if busy { stop() } else { checkTask = Task { await check() } } } label: {
          Label(busy ? t("停止检测", "Stop checks") : items.isEmpty ? t("开始检测", "Run checks") : t("重新检测", "Run again"), systemImage: busy ? "stop.circle" : "play.circle")
        }.buttonStyle(FCFlutterPrimaryButtonStyle()).disabled(!busy && (!connected || (!streaming && !services && !NativeDiagnosticNetworking.validDomain(domain))))
        if !streaming && !services {
          Text(diagnosticText("DownloadTrafficNote")).fcFont(.caption).foregroundStyle(.secondary)
        }
        if let checkedAt { Text(t("检测时间：", "Checked: ") + checkedAt.formatted()).fcFont(.caption).foregroundStyle(.secondary) }
      }.fcCard()
      ForEach(resultSections.indices, id: \.self) { index in
        let section = resultSections[index]
        if !section.items.isEmpty {
          FCFlutterSection(section.title, spacing: 0) {
            ForEach(section.items) { item in
              if item.id != section.items.first?.id { Divider() }
              NativeDiagnosticResultRow(item: item, language: language, icon: streaming ? streamIcon(item.id) : nil)
            }
          }
        }
      }
    }.navigationTitle(streaming ? FCFlutterText.get("fcboardStreamingCheck", language: language) : FCFlutterText.get("fcboardDiagnosticsCenter", language: language)).navigationBarTitleDisplayMode(.inline)
      .toolbar { Button(t("复制报告", "Copy report")) { UIPasteboard.general.string = report }.disabled(items.isEmpty || busy) }
      .task {
        vpnState = VPNManager.shared.statusString
        resultOwner = session.token ?? "guest"
        if let cached = NativeDiagnosticHistory.shared.load(owner: session.token ?? "guest", key: historyKey) {
          items = cached.items; checkedAt = cached.checkedAt; node = cached.node
        }
        if preview, !streaming, !services, ProcessInfo.processInfo.environment["FASTCAT_UI_STATE"] == "diagnostic-results" {
          checkTask = Task { await check() }
        }
      }
      .onReceive(NotificationCenter.default.publisher(for: Notification.Name("fastcat.vpn.statusChanged"))) { _ in
        vpnState = VPNManager.shared.statusString
        if !connected && busy { stop(); save() }
      }
      .onChange(of: session.token) { _ in stop(); items = []; checkedAt = nil; node = ""; resultOwner = session.token ?? "guest" }
      .onChange(of: services) { _ in
        items = []; checkedAt = nil; node = ""
        if let cached = NativeDiagnosticHistory.shared.load(owner: session.token ?? "guest", key: historyKey) {
          items = cached.items; checkedAt = cached.checkedAt; node = cached.node
        }
      }
      .onDisappear { stop(); save() }
  }
  private var resultSections: [(title: String, items: [NativeDiagnosticResult])] {
    func section(_ title: String, _ matches: (String) -> Bool) -> (String, [NativeDiagnosticResult]) {
      (title, items.filter { matches($0.id) })
    }
    if streaming {
      let ai = ["ChatGPT", "Claude", "Gemini"]
      return [section(t("流媒体", "Streaming")) { !ai.contains($0) }, section(t("AI 服务", "AI services")) { ai.contains($0) }]
    }
    if services {
      return [
        section(t("业务服务", "Business services")) { ["business", "subscription", "gateway", "devices"].contains($0) },
        section(t("代理与系统", "Proxy & system")) { !["business", "subscription", "gateway", "devices"].contains($0) }
      ]
    }
    return [
      section(diagnosticText("Conclusion")) { $0 == "conclusion" },
      section(diagnosticText("DownloadSpeed")) { $0 == "download" },
      section(t("网络与 DNS", "Network & DNS")) { ["vpn", "network", "dns", "IPv4", "IPv6"].contains($0) },
      section(t("节点分层检测", "Layered node checks")) { $0 == "node" || $0.hasPrefix("node-") },
      section(t("本机 HTTP", "Local HTTP")) { $0.hasPrefix(t("本机 HTTP ·", "Local HTTP ·")) },
      section(t("本机 HTTPS", "Local HTTPS")) { $0.hasPrefix(t("本机 HTTPS ·", "Local HTTPS ·")) },
      section(t("节点代理 HTTPS", "Node proxy HTTPS")) { $0.hasPrefix("Proxy ·") }
    ]
  }

  private func streamIcon(_ name: String) -> String {
    switch name {
    case "YouTube": return "play.rectangle.fill"
    case "Apple TV+": return "appletv"
    case "TikTok": return "music.note"
    case "DAZN": return "sportscourt"
    case "ChatGPT", "Claude", "Gemini": return "sparkles"
    case "Crunchyroll": return "play.circle"
    case "BBC iPlayer", "Prime Video": return "tv"
    default: return "film"
    }
  }

  private func counter(_ title: String, status: NativeDiagnosticResult.Status, color: Color) -> some View {
    VStack(spacing: 4) {
      Text("\(items.filter { $0.status == status }.count)").fcFont(.heading, weight: .bold).foregroundStyle(color)
      Text(title).fcFont(.caption).fixedSize(horizontal: false, vertical: true)
    }.frame(maxWidth: .infinity).padding(8).background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
  }
  private var report: String {
    "FastCat Native iOS \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")\n" + (checkedAt?.formatted() ?? "") + "\n" + t("当前节点：", "Current node: ") + node + "\n" + items.map { $0.title + ": " + ($0.resultLabel ?? $0.label(language)) + " · " + $0.detail }.joined(separator: "\n")
  }
  private func save() {
    guard resultOwner == (session.token ?? "guest") else { return }
    NativeDiagnosticHistory.shared.save(owner: resultOwner, key: historyKey, value: .init(items: items, checkedAt: checkedAt, node: node))
  }
  private func stop() {
    checkTask?.cancel(); checkTask = nil; busy = false
    let id = runID; runID = UUID().uuidString
    for index in items.indices where items[index].status == .pending || items[index].status == .running { items[index].status = .cancelled }
    if !preview { Task { _ = await NativeCoreIPC.invoke("cancelStreamingProbes", data: id) } }
  }
  @MainActor private func set(_ id: String, _ status: NativeDiagnosticResult.Status, _ detail: String = "", resultLabel: String? = nil) {
    guard let index = items.firstIndex(where: { $0.id == id }) else { return }
    items[index].status = status; items[index].detail = detail; items[index].resultLabel = resultLabel
  }
  private var targets: [(String, String)] {
    if streaming { return [("Netflix", "https://www.netflix.com/title/70143836"), ("Disney+", "https://www.disneyplus.com/"), ("YouTube", "https://www.youtube.com/premium"), ("Prime Video", "https://www.primevideo.com/"), ("Max", "https://www.max.com/"), ("Apple TV+", "https://tv.apple.com/"), ("BBC iPlayer", "https://www.bbc.co.uk/iplayer"), ("DAZN", "https://www.dazn.com/"), ("Crunchyroll", "https://www.crunchyroll.com/"), ("TikTok", "https://www.tiktok.com/"), ("ChatGPT", "https://chatgpt.com/"), ("Claude", "https://claude.ai/"), ("Gemini", "https://gemini.google.com/")] }
    return [("IPv4", "https://ipv4.icanhazip.com"), ("IPv6", "https://ipv6.icanhazip.com"),
      (t("本机 HTTP · 小米", "Local HTTP · Xiaomi"), "http://connect.rom.miui.com/generate_204"),
      (t("本机 HTTP · vivo", "Local HTTP · vivo"), "http://wifi.vivo.com.cn/generate_204"),
      (t("本机 HTTP · 华为", "Local HTTP · Huawei"), "http://connectivitycheck.platform.hicloud.com/generate_204"),
      (t("本机 HTTPS · 小米", "Local HTTPS · Xiaomi"), "https://connect.rom.miui.com/generate_204"),
      (t("本机 HTTPS · vivo", "Local HTTPS · vivo"), "https://wifi.vivo.com.cn/generate_204"),
      (t("本机 HTTPS · 华为", "Local HTTPS · Huawei"), "https://connectivitycheck.platform.hicloud.com/generate_204"),
      (t("本机 HTTPS · 百度", "Local HTTPS · Baidu"), "https://www.baidu.com"),
      ("Proxy · gstatic", "https://www.gstatic.com/generate_204"), ("Proxy · Google", "https://www.google.com/generate_204"), ("Proxy · YouTube", "https://www.youtube.com/generate_204")]
  }
  @MainActor private func check() async {
    guard !busy, connected, streaming || services || NativeDiagnosticNetworking.validDomain(domain) else { return }
    busy = true; checkedAt = Date(); runID = UUID().uuidString
    let id = runID; let owner = session.loginIdentity
    defer { if runID == id { busy = false; save() } }
    items = services && !streaming ? [
      .init(id: "business", title: t("业务 API 候选接口", "Business API endpoints")),
      .init(id: "subscription", title: t("订阅状态", "Subscription status")),
      .init(id: "gateway", title: t("网关候选接口", "Gateway endpoints")),
      .init(id: "devices", title: t("设备授权", "Device authorization")),
      .init(id: "node", title: t("当前节点", "Current node")),
      .init(id: "core", title: t("代理内核", "Proxy core")),
      .init(id: "tun", title: t("系统 VPN 隧道", "System VPN tunnel")),
      .init(id: "dns", title: "DNS")
    ] : targets.map { .init(id: $0.0, title: $0.0) }
    if !streaming && !services {
      items.insert(contentsOf: [
        .init(id: "vpn", title: diagnosticText("VpnStatus")),
        .init(id: "node-delay", title: t("当前节点", "Current node")),
        .init(id: "network", title: t("本机网络", "Device network")),
        .init(id: "dns", title: t("DNS 解析", "DNS lookup")),
        .init(id: "node", title: t("节点入口", "Node endpoint")),
        .init(id: "node-dns", title: t("节点 DNS", "Node DNS")),
        .init(id: "node-tcp", title: t("TCP 端口", "TCP port")),
        .init(id: "node-proxy", title: t("代理握手与 HTTP", "Proxy handshake & HTTP"))
      ], at: 0)
      items.append(.init(id: "download", title: diagnosticText("DownloadSpeed")))
      items.append(.init(id: "conclusion", title: diagnosticText("Conclusion")))
    }
    if preview {
      node = t("模拟节点", "Sample node")
      for (index, item) in items.enumerated() {
        guard !Task.isCancelled, runID == id else { return }
        set(item.id, .running)
        try? await Task.sleep(nanoseconds: 300_000_000)
        guard !Task.isCancelled, runID == id else { return }
        if item.id == "download" {
          displayDownload(.object(["status": .string("complete"), "sample-us": .number(5_050_000), "bytes": .number(99_999_999)]))
          continue
        }
        if item.id == "conclusion" { setNetworkConclusion(.null); continue }
        if item.id == "vpn" { set("vpn", .success, diagnosticText("Connected") + " · 00:01:22"); continue }
        set(item.id, index % 5 == 2 ? .warning : index % 5 == 3 ? .failure : .success, index % 5 == 2 ? t("访问受限 · HTTP 403 · 180 ms", "Restricted · HTTP 403 · 180 ms") : index % 5 == 3 ? t("连接超时", "Connection timed out") : "HTTP 200 · 120 ms")
      }
      return
    }
    let status = VPNManager.shared.statusString
    node = status == "connected" ? await NativeCoreIPC.effectiveNode() : ""
    guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
    if streaming && node.isEmpty {
      for item in items { set(item.id, .warning, t("请先连接 VPN，再检测当前节点。", "Connect the VPN before checking the current node.")) }
      return
    }
    if services && !streaming {
      await checkServices(id: id)
      return
    }
    var nodeDiagnostic: NativeJSON = .null
    if !streaming {
      let uptime = VPNManager.shared.connectedSince.map { NativeConnectionClock.format(Date().timeIntervalSince($0)) }
      set("vpn", .success, [diagnosticText("Connected"), uptime.map { diagnosticText("RunningTime") + " " + $0 }].compactMap { $0 }.joined(separator: " · "))
      set("network", .running)
      let network = await NativeDiagnosticNetworking.networkType()
      guard !Task.isCancelled, runID == id, connected else { return }
      set("network", network == "Offline" ? .failure : network == "Unknown" ? .warning : .success, network)
      set("dns", .running)
      let dns = await NativeDiagnosticNetworking.lookup(domain)
      guard !Task.isCancelled, runID == id, connected else { return }
      let fake = dns.ipv4.contains { $0.hasPrefix("198.18.") || $0.hasPrefix("198.19.") }
      set("dns", dns.ipv4.isEmpty && dns.ipv6.isEmpty ? .failure : .success,
          [domain, dns.ipv4.isEmpty ? nil : "A: " + dns.ipv4.map(NativeDiagnosticNetworking.maskedEndpoint).joined(separator: ", "), dns.ipv6.isEmpty ? nil : "AAAA: " + dns.ipv6.map(NativeDiagnosticNetworking.maskedEndpoint).joined(separator: ", "), fake ? t("fake-IP 模式正常结果", "Normal fake-IP result") : nil, dns.error, "\(dns.milliseconds) ms"].compactMap { $0 }.joined(separator: "\n"))
      if !node.isEmpty {
        set("node-delay", .running)
        let delayReply = await ipc("asyncTestDelay", ["proxy-name": node, "test-url": "https://www.gstatic.com/generate_204", "timeout": 5000])
        guard !Task.isCancelled, runID == id, session.loginIdentity == owner else { return }
        let delay = delayReply?.data(using: .utf8).flatMap { try? JSONDecoder().decode(NativeJSON.self, from: $0) }?["value"].number ?? 0
        set("node-delay", delay > 0 ? .success : .failure, node, resultLabel: delay > 0 ? "\(Int(delay)) ms" : nil)
        set("node", .running)
        let reply = await ipc("diagnoseProxy", ["proxy-name": node, "test-url": "https://www.gstatic.com/generate_204", "timeout": 5000])
        guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
        if let bytes = reply?.data(using: .utf8), let value = try? JSONDecoder().decode(NativeJSON.self, from: bytes) {
          nodeDiagnostic = value
          let port = value["port"].text
          let host = value["host"].text
          let address = host.isEmpty ? "" : NativeDiagnosticNetworking.maskedEndpoint(host)
            + (port.isEmpty ? "" : ":" + NativeDiagnosticNetworking.maskedPort(port))
          let endpoint = [value["proxy-type"].text, value["network"].text.uppercased(), address].filter { !$0.isEmpty }.joined(separator: " · ")
          let failure = value["failure-stage"].text
          set("node", value["host"].text.isEmpty ? .warning : .success, endpoint)
          func layer(_ id: String, status: String, elapsed: String) {
            let skipped = ["skipped", "unavailable", ""].contains(status)
            let detail = skipped ? t("此阶段未执行", "Stage not tested") : [elapsed.isEmpty ? "" : "\(elapsed) ms", status == "success" ? "" : failure].filter { !$0.isEmpty }.joined(separator: " · ")
            let addresses = id == "node-dns" ? value["resolved-ips"].rows.map { NativeDiagnosticNetworking.maskedEndpoint($0.text) }.joined(separator: ", ") : ""
            set(id, status == "success" ? .success : skipped ? .warning : .failure, [status, addresses, detail].filter { !$0.isEmpty }.joined(separator: " · "))
          }
          layer("node-dns", status: value["dns-status"].text, elapsed: value["dns-elapsed-ms"].text)
          layer("node-tcp", status: value["tcp-status"].text, elapsed: value["tcp-elapsed-ms"].text)
          layer("node-proxy", status: value["proxy-status"].text, elapsed: value["http-elapsed-ms"].text)
        } else {
          set("node", .failure, t("内核未返回结果，请重试", "No core response. Try again."))
          for key in ["node-dns", "node-tcp", "node-proxy"] { set(key, .warning, t("此阶段未执行", "Stage not tested")) }
        }
      } else {
        for key in ["node-delay", "node", "node-dns", "node-tcp", "node-proxy"] { set(key, .warning, t("未能读取当前节点", "Current node unavailable")) }
      }
    }
    for (name, url) in targets {
      guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
      if name.hasPrefix("Proxy ·") && node.isEmpty {
        set(name, .warning, t("未能读取当前节点", "Current node unavailable"))
        continue
      }
      set(name, .running)
      let started = Date()
      do {
        let assessment: NativeStreamingStatus
        let http: Int; let elapsed: Int
        if !node.isEmpty && (streaming || name.hasPrefix("Proxy ·")) {
          let reply = await ipc("streamingProbe", ["url": url, "proxy-name": node, "timeout": 8000, "max-body-size": streaming ? 524288 : 1024, "run-id": id])
          guard let bytes = reply?.data(using: .utf8), let value = try? JSONDecoder().decode(NativeJSON.self, from: bytes) else { throw NativeFailure(message: t("内核未返回结果", "No core response")) }
          http = Int(value["status-code"].number ?? 0); elapsed = Int(value["elapsed-ms"].number ?? 0)
          assessment = NativeStreamingRules.classify(service: name, status: http, body: value["body"].text, finalURL: value["final-url"].text)
        } else {
          let (data, response) = try await URLSession.shared.data(for: URLRequest(url: URL(string: url)!, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 8))
          http = (response as? HTTPURLResponse)?.statusCode ?? 0; elapsed = Int(Date().timeIntervalSince(started) * 1000)
          assessment = NativeStreamingRules.classify(service: name, status: http, body: String(decoding: data.prefix(524288), as: UTF8.self), finalURL: response.url?.absoluteString ?? "")
        }
        guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
        let expectedHTTP = name == "IPv4" || name == "IPv6" || url.contains("www.baidu.com") ? 200 : 204
        let outcome: NativeDiagnosticResult.Status = streaming
          ? (assessment == .reachable ? .success : assessment == .unreachable ? .failure : .warning)
          : (http == expectedHTTP ? .success : .failure)
        let timing = "HTTP \(http) · \(elapsed) ms"
        set(name, outcome, timing,
            resultLabel: streaming ? statusTitle(assessment) : nil)
      } catch {
        guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
        set(name, .failure, error.localizedDescription)
      }
    }
    if !streaming, runID == id, connected, !Task.isCancelled, session.loginIdentity == owner {
      setNetworkConclusion(nodeDiagnostic)
      await measureDownload(id: id, nodeName: node)
    }
  }

  private func setNetworkConclusion(_ diagnostic: NativeJSON) {
    let direct = items.filter { $0.id.hasPrefix(t("本机 HTTP", "Local HTTP")) }
    let directOK = direct.contains { $0.status == .success }
    let ipOK = items.contains { ["IPv4", "IPv6"].contains($0.id) && $0.status == .success }
    let proxyOK = items.contains { $0.id.hasPrefix("Proxy ·") && $0.status == .success }
    let dnsOK = items.contains { $0.id == "dns" && $0.status == .success }
    let stage = diagnostic["failure-stage"].text
    let result: (NativeDiagnosticResult.Status, String)
    if !proxyOK && stage == "configuration" { result = (.failure, "Configuration") }
    else if !proxyOK && !node.isEmpty && ["", "unavailable", "core_unavailable"].contains(diagnostic["diagnostic-status"].text) { result = (.warning, "CoreUnavailable") }
    else if !proxyOK && !directOK && !ipOK && items.contains(where: { $0.id == "network" && $0.status == .failure }) { result = (.failure, "NoNetwork") }
    else if proxyOK {
      result = dnsOK && ipOK && direct.allSatisfy { $0.status == .success } ? (.success, "Healthy") : (.warning, "ProxyWorking")
    } else if !directOK && !ipOK { result = (.warning, "RouteUncertain") }
    else if !dnsOK { result = (.failure, "Dns") }
    else if node.isEmpty { result = (.warning, "NodeUnknown") }
    else {
      let reason = ["dns": "NodeDns", "tcp": diagnostic["tcp-status"].text == "refused" ? "TcpRefused" : "Tcp",
                    "tls": "Tls", "protocol": "Protocol", "udp": "Udp"]
      result = (.failure, reason[stage] ?? "Proxy")
    }
    set("conclusion", result.0, diagnosticText("Conclusion" + result.1))
  }

  @MainActor private func checkServices(id: String) async {
    guard let owner = session.loginIdentity else { return }
    do {
      let client = try await GatewayClient.configured()
      set("business", .running)
      do {
        let business = try await client.nativeBusinessEndpointHealth(token: owner.token)
        guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
        set("business", business.contains(where: { $0.available }) ? .success : business.isEmpty ? .warning : .failure, endpointDetails(business))
      } catch {
        guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
        set("business", .warning, t("网关未能提供业务接口状态", "Business endpoint status unavailable from gateway"))
      }
      set("subscription", .running)
      do {
        let summary = try await client.fetchSubscriptionSummary(token: owner.token)
        guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
        let expired = (summary.expiredAt ?? .greatestFiniteMagnitude) <= Date().timeIntervalSince1970
        let exhausted = summary.transferLimit > 0 && summary.remainingBytes == 0
        let valid = summary.planID != nil && !expired && !exhausted
        set("subscription", valid ? .success : .warning, summary.planID == nil ? t("未购买套餐", "No subscription") : expired ? t("套餐已过期", "Subscription expired") : exhausted ? t("套餐流量已用完", "Subscription data exhausted") : t("业务接口响应正常，订阅有效", "Business API responded; subscription valid"))
      } catch {
        guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
        set("subscription", .failure, error.localizedDescription)
      }
      guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
      set("gateway", .running)
      let endpoints = await client.nativeEndpointHealth(token: owner.token)
      guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
      set("gateway", endpoints.contains(where: { $0.available }) ? .success : .failure, endpointDetails(endpoints))
      set("devices", .running)
      do {
        let value = try await client.nativeDiagnosticRead("/user/devices", token: owner.token)
        guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
        let rows = value.rows
        let count = Int(value["active_count"].number ?? Double(rows.count))
        let limit = Int(value["device_limit"].number ?? 0)
        set("devices", limit > 0 && count > limit ? .warning : .success, t("活跃设备：", "Active devices: ") + "\(count) · " + t("限额：", "Limit: ") + (limit > 0 ? "\(limit)" : t("无限制", "Unlimited")))
      } catch {
        guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
        set("devices", .failure, error.localizedDescription)
      }
      guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
      set("node", node.isEmpty ? .warning : .success, node.isEmpty ? t("当前节点不可用", "Current node unavailable") : node)
      set("core", .running)
      let config = await ipc("getProxies", [:])
      guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
      let coreReady = config?.data(using: .utf8).flatMap { try? JSONSerialization.jsonObject(with: $0) } != nil
      set("core", coreReady ? .success : .failure, coreReady ? t("内核代理状态接口响应正常", "Core proxy status interface responded") : t("内核未响应", "Core did not respond"))
      set("tun", connected ? .success : .failure, t("以系统 Network Extension 的连接状态为依据。", "Based on the system Network Extension connection status."))
      set("dns", .running)
      let dns = await NativeDiagnosticNetworking.lookup("www.google.com")
      guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
      set("dns", dns.ipv4.isEmpty && dns.ipv6.isEmpty ? .failure : .success, dns.error ?? t("系统 DNS 解析成功", "System DNS lookup succeeded"))
    } catch {
      guard runID == id, !Task.isCancelled else { return }
      for item in items where item.status == .pending || item.status == .running { set(item.id, .failure, error.localizedDescription) }
    }
  }
  private func endpointDetails(_ endpoints: [NativeEndpointHealth]) -> String {
    if endpoints.isEmpty { return t("未找到候选地址", "No endpoint candidates") }
    return endpoints.enumerated().map { index, value in
      "\(index + 1). " + (value.available ? "✓ " : "✗ ") + "\(value.elapsed) ms"
        + (value.reason.isEmpty ? "" : " · " + value.reason)
    }.joined(separator: "\n")
  }

  @MainActor private func measureDownload(id: String, nodeName: String) async {
    guard !nodeName.isEmpty else { set("download", .warning, diagnosticText("DownloadNoNode")); return }
    set("download", .running, diagnosticText("DownloadRunning"))
    let owner = session.loginIdentity
    guard await NativeCoreIPC.effectiveNode() == nodeName, !Task.isCancelled, runID == id else {
      if runID == id { set("download", .cancelled, diagnosticText("DownloadCancelled")) }
      return
    }
    let reply = await ipc("streamingProbe", ["proxy-name": nodeName, "url": "", "timeout": 10000, "download-speed": true, "run-id": id])
    guard !Task.isCancelled, connected, runID == id, session.loginIdentity == owner else { return }
    let current = await NativeCoreIPC.effectiveNode()
    guard !Task.isCancelled, runID == id else { return }
    guard current == nodeName else { set("download", .cancelled, diagnosticText("DownloadCancelled")); return }
    let result = reply?.data(using: .utf8).flatMap { try? JSONDecoder().decode(NativeJSON.self, from: $0) }?["download"] ?? .null
    displayDownload(result)
  }

  private func displayDownload(_ result: NativeJSON) {
    let bytes = result["bytes"].number ?? 0
    let sample = result["sample-us"].number ?? 0
    var lines: [String] = []
    let status: NativeDiagnosticResult.Status
    switch result["status"].text {
    case "complete" where bytes > 0 && sample > 0:
      status = .success
      lines.append(diagnosticText("DownloadAverageSpeed") + ": " + String(format: "%.2f Mbps", bytes * 8 / sample))
    case "no-node": status = .warning; lines.append(diagnosticText("DownloadNoNode"))
    case "cancelled": status = .cancelled; lines.append(diagnosticText("DownloadCancelled"))
    default:
      status = .failure; lines.append(diagnosticText("DownloadFailed"))
      if let code = result["http-status"].number, code != 200 { lines.append("HTTP \(Int(code))") }
    }
    if sample > 0 { lines.append(diagnosticText("DownloadSampleTime") + ": " + String(format: "%.2f ", sample / 1_000_000) + diagnosticText("DownloadSecondsUnit")) }
    if bytes > 0 { lines.append(diagnosticText("DownloadTotalBytes") + ": " + String(format: "%.2f MB", bytes / 1_000_000)) }
    if status == .success && sample < 1_000_000 { lines.append(diagnosticText("DownloadShort")) }
    set("download", status, lines.joined(separator: "\n"))
  }
  private func statusTitle(_ value: NativeStreamingStatus) -> String {
    switch value {
    case .reachable: return t("服务可访问", "Service reachable")
    case .restricted: return t("访问受限", "Restricted")
    case .originalsOnly: return t("可能仅限自制内容", "May be originals only")
    case .verificationRequired: return t("需要浏览器验证", "Browser verification required")
    case .uncertain: return t("结果不确定", "Inconclusive")
    case .unreachable: return t("无法连接", "Unreachable")
    }
  }
  private func ipc(_ method: String, _ payload: [String: Any]) async -> String? {
    guard !preview, let bytes = try? JSONSerialization.data(withJSONObject: payload) else { return nil }
    return await NativeCoreIPC.invoke(method, data: String(decoding: bytes, as: UTF8.self))
  }
}

struct NativeAboutPage: View {
  let language: String
  @State private var message: String?
  @State private var update: TVUpdateInfo?
  @State private var checking = false
  var body: some View {
    GeometryReader { geometry in
      ScrollView {
        VStack(spacing: 0) {
          Image("LaunchImage").resizable().scaledToFit().padding(10).frame(width: 88, height: 88)
            .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 26)).accessibilityHidden(true)
          Text(tvText("快猫", "FastCat", language: language)).fcFont(.amount).padding(.top, 12)
          Text("V" + (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""))
            .fcFont(.body).padding(.top, 4)
          VStack(spacing: 0) {
            Button { Task { await checkUpdate() } } label: {
              HStack {
                FCFlutterRow(title: FCFlutterText.get("checkUpdate", language: language), icon: "system_update_outlined", chevron: !checking, iconColor: .secondary)
                if checking { ProgressView() }
              }
            }.disabled(checking)
            Divider()
            NavigationLink { NativeLogPage(language: language) } label: {
              FCFlutterRow(title: FCFlutterText.get("logs", language: language), icon: "article_outlined", iconColor: .secondary)
            }
          }.buttonStyle(.plain).padding(.horizontal, 16).padding(.vertical, 4).fcCard(padding: 0).padding(.top, 24)
          if let update {
            VStack(alignment: .leading, spacing: 12) {
              Text(update.latestVersion).fcFont(.input, weight: .medium)
              Text(update.releaseNotes).fixedSize(horizontal: false, vertical: true)
              Link(tvText("前往 App Store 更新", "Update on App Store", language: language), destination: update.updateURL)
                .buttonStyle(FCFlutterPrimaryButtonStyle())
            }.fcCard().padding(.top, 12)
          }
          if let message { Text(message).fcFont(.body).fixedSize(horizontal: false, vertical: true).padding(.top, 12) }
          Spacer(minLength: 24)
          HStack(spacing: 16) {
            Link(tvText("隐私政策", "Privacy policy", language: language), destination: legalURL("FastCatPrivacyPolicyURL", path: "privacy"))
            Link(tvText("服务条款", "Terms of service", language: language), destination: legalURL("FastCatTermsOfServiceURL", path: "terms"))
          }.fcFont(.caption).fixedSize(horizontal: false, vertical: true).frame(minHeight: 44)
        }.padding(20).frame(maxWidth: 680).frame(minHeight: max(0, geometry.size.height)).frame(maxWidth: .infinity)
      }.background(NativeAboutBackground())
    }.navigationTitle(tvText("关于", "About", language: language)).navigationBarTitleDisplayMode(.inline)
  }
  @MainActor private func checkUpdate() async {
    guard !checking else { return }
    checking = true; defer { checking = false }
    do {
      _ = try await TVRemoteConfigManager.shared.remoteConfig(forceRefresh: true)
      update = await TVRemoteConfigManager.shared.availableTVUpdate(language: TVLanguage.resolved(from: language), platformName: "ios")
      message = update == nil ? tvText("当前无可用更新；测试版本请同时查看 TestFlight。", "No update available. For test builds, also check TestFlight.", language: language) : nil
    } catch { message = error.localizedDescription }
  }
  private func legalURL(_ key: String, path: String) -> URL {
    if let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String, let url = URL(string: raw), url.scheme == "https", url.host != nil { return url }
    return URL(string: "https://www.fastcat6.com/" + path)!
  }
}

private struct NativeAboutBackground: View {
  @Environment(\.colorScheme) private var scheme
  var body: some View { (scheme == .dark ? FCFlutterStyle.darkPage : FCFlutterStyle.page).ignoresSafeArea() }
}

struct NativeQRApprovalPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @StateObject private var state = NativeBusinessState()
  @State private var raw = ""
  @State private var cameraID = UUID()
  @State private var confirm = false
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private var challenge: String? {
    NativeBusinessRules.qrChallenge(raw)
  }
  var body: some View {
    FCFlutterForm {
      Text(t("仅扫描你正在使用的电脑或电视上的快猫登录二维码。", "Only scan a FastCat sign-in code on your own computer or TV."))
      NativeQRScanner { value in raw = value }
        .id(cameraID).frame(height: 240).accessibilityLabel(t("二维码扫描区域", "QR scanner"))
      Button(t("重新扫描", "Scan Again")) { raw = ""; cameraID = UUID() }
      TextField(t("或粘贴二维码内容", "Or paste the QR link"), text: $raw).textInputAutocapitalization(.never).autocorrectionDisabled()
      Button(t("授权登录", "Authorize Sign-in")) { confirm = true }.disabled(challenge == nil || state.busy)
      NativeBusinessFeedback(state: state)
    }.navigationTitle(t("扫码授权", "Scan to Authorize")).navigationBarTitleDisplayMode(.inline)
      .alert(t("允许该设备登录？", "Authorize This Device?"), isPresented: $confirm) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(t("允许登录", "Authorize")) { Task { await approve() } }
      } message: { Text(t("此操作会让展示该二维码的设备登录你的账户。", "The device displaying this code will sign in to your account.")) }
  }
  @MainActor private func approve() async {
    guard let challenge else { return }
    await state.run(session: session) { client, token in try await client.nativeWrite("/auth/qr/sessions/" + challenge, body: [String: String](), token: token) }
    if state.error == nil { state.notice = t("已授权", "Authorized"); raw = "" }
  }
}

struct NativeQRScanner: UIViewControllerRepresentable {
  let found: (String) -> Void
  func makeUIViewController(context: Context) -> NativeCameraController { let controller = NativeCameraController(); controller.found = found; return controller }
  func updateUIViewController(_ controller: NativeCameraController, context: Context) {}
  static func dismantleUIViewController(_ controller: NativeCameraController, coordinator: ()) { controller.stop() }
}

final class NativeCameraController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
  var found: ((String) -> Void)?
  private let camera = AVCaptureSession()
  private let queue = DispatchQueue(label: "fastcat.native.camera")
  private var preview: AVCaptureVideoPreviewLayer?
  private var active = true
  override func viewDidLoad() {
    super.viewDidLoad()
#if targetEnvironment(simulator)
    let label = UILabel(); label.text = "模拟器不支持相机 / Camera unavailable in Simulator"; label.numberOfLines = 0; label.textAlignment = .center; label.frame = view.bounds; label.autoresizingMask = [.flexibleWidth, .flexibleHeight]; view.addSubview(label)
#else
    AVCaptureDevice.requestAccess(for: .video) { [weak self] allowed in
      guard let self else { return }
      if allowed { self.queue.async { self.configure() } }
      else { DispatchQueue.main.async { let label = UILabel(); label.text = "请允许相机访问 / Allow Camera Access"; label.numberOfLines = 0; label.frame = self.view.bounds; label.autoresizingMask = [.flexibleWidth, .flexibleHeight]; self.view.addSubview(label) } }
    }
#endif
  }
  private func configure() {
    guard active, let device = AVCaptureDevice.default(for: .video), let input = try? AVCaptureDeviceInput(device: device), camera.canAddInput(input) else { return }
    camera.addInput(input)
    let output = AVCaptureMetadataOutput(); guard camera.canAddOutput(output) else { return }; camera.addOutput(output)
    output.setMetadataObjectsDelegate(self, queue: .main); output.metadataObjectTypes = [.qr]
    DispatchQueue.main.async { let layer = AVCaptureVideoPreviewLayer(session: self.camera); layer.videoGravity = .resizeAspectFill; layer.frame = self.view.bounds; self.preview = layer; self.view.layer.addSublayer(layer) }
    camera.startRunning()
  }
  override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); preview?.frame = view.bounds }
  func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput objects: [AVMetadataObject], from connection: AVCaptureConnection) {
    guard let value = (objects.first as? AVMetadataMachineReadableCodeObject)?.stringValue else { return }; found?(value); if NativeBusinessRules.qrChallenge(value) != nil { stop() }
  }
  func stop() { queue.async { self.active = false; self.camera.stopRunning() } }
}

extension NativeJSON: Encodable {
  func encode(to encoder: Encoder) throws {
    var value = encoder.singleValueContainer()
    switch self {
    case .object(let object): try value.encode(object)
    case .array(let array): try value.encode(array)
    case .string(let string): try value.encode(string)
    case .number(let number): try value.encode(number)
    case .boolean(let bool): try value.encode(bool)
    case .null: try value.encodeNil()
    }
  }
}

@MainActor
final class NativeBusinessState: ObservableObject {
  @Published var data: NativeJSON = .null
  @Published var busy = false
  @Published var error: String?
  @Published var notice: String?
  func load(session: SessionStore, path: String) async {
    guard !busy, let owner = session.loginIdentity else { return }
    if data.isNull, let client = try? await GatewayClient.configured(), let snapshot = await client.nativeSnapshot(path, token: owner.token), session.loginIdentity == owner {
      data = snapshot
    }
    await run(session: session) { client, token in try await client.nativeRead(path, token: token) }
  }
  func run(session: SessionStore, _ work: (GatewayClient, String) async throws -> NativeJSON) async {
    guard !busy, let owner = session.loginIdentity else { return }
    busy = true; error = nil; notice = nil
    defer { busy = false }
    do {
      let client = try await GatewayClient.configured()
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      let value = try await work(client, owner.token)
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      data = value
    } catch {
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      if error is CancellationError { return }
      if !session.handleSessionRejection(error, owner: owner) { self.error = error.localizedDescription }
    }
  }
}

struct NativeBusinessFeedback: View {
  @ObservedObject var state: NativeBusinessState
  var body: some View {
    Group {
      if state.busy && state.data.isNull { ProgressView() }
      if let error = state.error { Text(error).foregroundColor(FCStatus.error).fixedSize(horizontal: false, vertical: true).accessibilityLabel(error) }
      if let notice = state.notice { Text(notice).foregroundColor(FCStatus.success).fixedSize(horizontal: false, vertical: true) }
    }
  }
}

enum NativeAccountAction: String, CaseIterable, Identifiable {
  case password, email, giftCard, transfer, recharge, deleteAccount, newTicket
  var id: String { rawValue }
  func title(_ language: String) -> String {
    let names: (String, String)
    switch self {
    case .password: names = ("修改密码", "Change Password")
    case .email: names = ("修改邮箱", "Change Email")
    case .giftCard: names = ("兑换礼品卡", "Redeem Gift Card")
    case .transfer: names = ("划转到余额", "Transfer to Balance")
    case .recharge: names = ("余额充值", "Add Balance")
    case .deleteAccount: names = ("注销账户", "Delete Account")
    case .newTicket: names = ("新建工单", "New Ticket")
    }
    return tvText(names.0, names.1, language: language)
  }
}

struct NativeAccountActionPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  let action: NativeAccountAction
  @StateObject private var state = NativeBusinessState()
  @State private var first = ""
  @State private var second = ""
  @State private var confirmation = ""
  @State private var code = ""
  @State private var confirm = false
  @State private var succeeded = false
  @State private var trade = ""
  @State private var sentAt: Date?
  @State private var actionCurrency = "¥"
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private var valid: Bool {
    switch action {
    case .password: return !first.isEmpty && second.count >= 8 && second == confirmation
    case .email: return first.contains("@") && !second.isEmpty && code.range(of: "^[0-9]{6}$", options: .regularExpression) != nil
    case .deleteAccount: return confirmation == "DELETE" && code.range(of: "^[0-9]{6}$", options: .regularExpression) != nil
    case .transfer: return NativeMoney.cents(first).map { Double($0) <= (state.data["commission_balance"].number ?? 0) } ?? false
    case .recharge: return NativeMoney.cents(first) != nil
    case .giftCard: return !first.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    case .newTicket: return !first.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !second.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
  }
  var body: some View {
    FCFlutterForm(maxWidth: 480) {
      if succeeded { Label(t("操作成功", "Completed"), systemImage: "checkmark.circle").foregroundColor(FCStatus.success) }
      if !trade.isEmpty { NavigationLink(t("查看充值订单", "View Deposit Order")) { NativePurchasePage(session: session, language: language, tradeNumber: trade) } }
      if !succeeded {
        FCFlutterSection {
          if action == .transfer {
            VStack(spacing: 8) {
              FCFlutterIcon(name: "account_balance_wallet", size: 48)
              Text(FCFlutterText.format("maxTransferable", language: language, arguments: [actionCurrency + String(format: "%.2f", (state.data["commission_balance"].number ?? 0) / 100)])).fcFont(.heading, weight: .medium).fixedSize(horizontal: false, vertical: true)
            }.frame(maxWidth: .infinity)
          }
          if action == .recharge {
            ForEach(Array(state.data["deposit_bounus"].rows.enumerated()), id: \.offset) { _, item in
              let parts = item.text.split(separator: ":")
              if parts.count == 2, NativeMoney.cents(String(parts[0])) != nil {
                Button(String(parts[0]) + " + " + t("赠送", "Bonus") + " " + String(parts[1])) { first = String(parts[0]) }
              }
            }
          }
          fields
          if !first.isEmpty && (action == .transfer || action == .recharge) && !valid { Text(t("请输入不超过可用金额的正数，最多两位小数。", "Enter a positive amount within the available balance, with up to two decimal places.")).fcFont(.caption).foregroundColor(FCStatus.error) }
          if action == .password && !second.isEmpty && (second.count < 8 || (!confirmation.isEmpty && confirmation != second)) { Text(t("密码至少 8 位，两次输入需一致。", "Use at least 8 characters and match both passwords.")).fcFont(.caption).foregroundColor(FCStatus.error) }
          if action == .email || action == .deleteAccount {
            NativeInputRow(title: t("邮箱验证码", "Email Verification Code"), value: $code, keyboard: .numberPad, contentType: .oneTimeCode)
            TimelineView(.periodic(from: .now, by: 1)) { context in
              let remaining = max(0, 60 - Int(context.date.timeIntervalSince(sentAt ?? .distantPast)))
              Button(remaining > 0 ? t("\(remaining) 秒后重发", "Resend in \(remaining)s") : t("发送验证码", "Send Code")) { Task { await sendCode() } }
                .disabled(state.busy || remaining > 0 || (action == .email && (!first.contains("@") || second.isEmpty)))
            }
          }
        }.disabled(state.busy)
        Button(action.title(language), role: action == .deleteAccount ? .destructive : nil) { confirm = true }
          .buttonStyle(FCFlutterPrimaryButtonStyle()).disabled(!valid || state.busy)
      }
      NativeBusinessFeedback(state: state)
      if action == .giftCard { NavigationLink(t("兑换记录", "Redemption History")) { NativeRecordsPage(session: session, language: language, kind: .giftCards) } }
    }.navigationTitle(action.title(language)).navigationBarTitleDisplayMode(.inline)
      .task(id: session.token) {
        if action == .transfer || action == .recharge {
          await state.run(session: session) { client, token in try await client.nativeRead(action == .transfer ? "/user/info" : "/user/comm/config", token: token) }
          guard let owner = session.loginIdentity, let client = try? await GatewayClient.configured(),
                let config: NativeJSON = try? await client.nativeRead("/user/comm/config", token: owner.token),
                session.loginIdentity == owner, !Task.isCancelled else { return }
          let symbol = config["currency_symbol"].text
          let code = config["currency"].text
          actionCurrency = !symbol.isEmpty ? symbol : !code.isEmpty ? code : "¥"
        }
      }
      .alert(action.title(language), isPresented: $confirm) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(t("确认", "Confirm"), role: action == .deleteAccount ? .destructive : nil) { Task { await submit() } }
      } message: { Text(confirmationMessage) }
  }
  private var confirmationMessage: String {
    switch action {
    case .deleteAccount: return t("账户将被永久注销，所有设备将退出登录，套餐和订阅会立即停止。此操作无法撤销。", "Your account will be permanently deleted. All devices will be signed out and service will stop immediately. This cannot be undone.")
    case .email: return first + "\n" + t("修改成功后需要重新登录。", "You will need to sign in again after changing your email.")
    case .transfer, .recharge: return t("金额", "Amount") + ": " + first + "\n" + t("确认提交？", "Submit?")
    case .newTicket: return first + "\n" + second
    default: return t("确认提交当前填写的信息？", "Submit the information above?")
    }
  }
  @ViewBuilder private var fields: some View {
    switch action {
    case .password:
      NativeInputRow(title: t("当前密码", "Current Password"), value: $first, secure: true, contentType: .password)
      NativeInputRow(title: t("新密码", "New password"), value: $second, secure: true, contentType: .newPassword)
      Text(t("至少 8 位字符", "At least 8 characters")).fcFont(.caption).foregroundStyle(.secondary)
      NativeInputRow(title: t("确认新密码", "Confirm New Password"), value: $confirmation, secure: true, contentType: .newPassword)
    case .email:
      NativeInputRow(title: t("新邮箱", "New Email"), value: $first, keyboard: .emailAddress)
      NativeInputRow(title: t("当前密码", "Current Password"), value: $second, secure: true)
    case .giftCard:
      NativeInputRow(title: t("礼品卡兑换码", "Gift Card Code"), value: $first)
    case .transfer, .recharge:
      NativeInputRow(title: action == .transfer ? FCFlutterText.get("transferAmount", language: language) : t("金额", "Amount"), value: $first, keyboard: .decimalPad)
      Text(action == .transfer ? t("仅将佣金转入账户余额，不能撤销。", "Transfers commission to your account balance. This cannot be undone.") : t("创建充值订单后选择支付方式。最终金额以订单为准。", "Choose a payment method after creating your deposit order. Your order shows the final amount.")).fcFont(.caption).foregroundColor(.secondary)
    case .deleteAccount:
      Text(t("请输入 DELETE 确认注销", "Type DELETE to confirm account deletion")).foregroundColor(FCStatus.error)
      NativeInputRow(title: "DELETE", value: $confirmation)
    case .newTicket:
      NativeInputRow(title: t("工单标题", "Subject"), value: $first)
      TextEditor(text: $second).frame(minHeight: 140).accessibilityLabel(t("工单内容", "Message"))
    }
  }
  @MainActor private func sendCode() async {
    await state.run(session: session) { client, token in
      if action == .deleteAccount { try await client.sendDeletionCode(token: token) }
      else { try await client.nativeMutation("/user/sendChangeEmailVerify", body: ["new_email": first.trimmingCharacters(in: .whitespacesAndNewlines), "password": second], token: token) }
      return .boolean(true)
    }
    if state.error == nil { sentAt = Date(); state.notice = t("验证码已发送", "Verification code sent") }
  }
  @MainActor private func submit() async {
    guard valid, let owner = session.loginIdentity else { return }
    await state.run(session: session) { client, token in
      switch action {
      case .password: try await client.nativeMutation("/user/changePassword", body: ["old_password": first, "new_password": second], token: token)
      case .email: try await client.nativeMutation("/user/changeEmail", body: ["new_email": first.trimmingCharacters(in: .whitespacesAndNewlines), "password": second, "email_code": code], token: token)
      case .deleteAccount: try await client.deleteAccount(token: token, code: code)
      case .giftCard:
        try await client.nativeRedeemGiftCard(code: first, token: token)
      case .transfer: try await client.nativeMutation("/user/transfer", body: ["transfer_amount": NativeMoney.cents(first)!], token: token)
      case .recharge:
        return try await client.nativeWrite("/user/order/save", body: ["period": NativeJSON.string("deposit"), "deposit_amount": .number(Double(NativeMoney.cents(first)!)), "plan_id": .number(0)], token: token)
      case .newTicket:
        try await client.nativeMutation("/user/ticket/save", body: ["subject": NativeJSON.string(first), "message": .string(second), "level": .number(1)], token: token)
      }
      return .boolean(true)
    }
    guard session.loginIdentity == owner else { return }
    if state.error == nil {
      succeeded = true; first = ""; second = ""; confirmation = ""; code = ""
      if action == .recharge { trade = state.data.text }
      if action == .email || action == .deleteAccount {
        await withCheckedContinuation { continuation in VPNManager.shared.disconnect { _ in continuation.resume() } }
        guard session.loginIdentity == owner else { return }
        await GatewayClient.clearCachedSubscription(token: owner.token); session.signOut()
      }
      NotificationCenter.default.post(name: .nativeAccountChanged, object: nil)
    } else if action == .recharge || action == .transfer || action == .giftCard || action == .newTicket {
      state.error! += t("\n请先检查记录，确认结果后再重试。", "\nCheck your records before retrying.")
    }
  }
}

extension Notification.Name { static let nativeAccountChanged = Notification.Name("fastcat.native.accountChanged") }

struct NativeNextPeriodPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @State private var summary: TVSubscriptionSummary?
  @State private var busy = false
  @State private var error: String?
  @State private var notice: String?
  @State private var confirm = false
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  var body: some View {
    FCFlutterForm {
      if let summary {
        Text(summary.planName ?? t("当前套餐", "Current Plan")).fcFont(.input, weight: .medium)
        if let preview = summary.newPeriod {
          if let message = preview.message { Text(message).fixedSize(horizontal: false, vertical: true) }
          if let seconds = preview.deductSeconds { Text(t("将扣除当前周期剩余时长", "Remaining time deducted") + ": \(seconds / 86400) " + t("天", "days")) }
          if let expiry = preview.newExpiresAt { NativeAmountRow(title: t("新的到期时间", "New Expiry"), value: Date(timeIntervalSince1970: Double(expiry)).formatted(.dateTime.year().month().day().locale(TVLanguage.resolved(from: language).locale))) }
        }
        Text(t("流量将重置，并扣除当前流量周期的剩余订阅时长。", "Your data resets and the remaining time in the current data cycle is deducted.")).fcFont(.caption).foregroundColor(.secondary)
        Button(t("开启下一周期", "Start Next Cycle")) {
          if summary.canStartNewPeriod { confirm = true }
          else { error = summary.newPeriod?.message ?? t("当前套餐不符合开启条件，请刷新套餐信息。", "Your plan does not currently qualify. Refresh your plan information.") }
        }.buttonStyle(FCFlutterPrimaryButtonStyle()).disabled(busy || !summary.showNewPeriodAction)
      }
      if busy { ProgressView() }
      if let error { Text(error).foregroundColor(FCStatus.error) }
      if let notice { Text(notice).foregroundColor(FCStatus.success) }
      Button(t("刷新套餐", "Refresh Plan")) { Task { await run(start: false) } }.disabled(busy)
    }.navigationTitle(t("开启下一周期", "Start Next Cycle")).navigationBarTitleDisplayMode(.inline).task { await run(start: false) }
      .alert(t("确认开启下一周期？", "Start Next Cycle?"), isPresented: $confirm) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(t("确认开启", "Start Cycle")) { Task { await run(start: true) } }
      } message: { Text(t("确认后将重置流量并扣除上述订阅时长，不能撤销。", "This resets your data and deducts the time shown above. It cannot be undone.")) }
  }
  @MainActor private func run(start: Bool) async {
    guard !busy, let owner = session.loginIdentity else { return }; busy = true; error = nil; defer { busy = false }
    do {
      let client = try await GatewayClient.configured()
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      if start {
        guard let summary, summary.canStartNewPeriod else { return }
        try await client.startNewPeriod(token: owner.token, preview: summary.newPeriod)
      }
      let value = try await client.fetchSubscriptionSummary(token: owner.token)
      guard session.loginIdentity == owner else { return }; summary = value
      if start { notice = t("下一周期已开启", "Next cycle started"); NotificationCenter.default.post(name: .nativeAccountChanged, object: nil) }
    } catch {
      guard session.loginIdentity == owner else { return }
      if !session.handleSessionRejection(error, owner: owner) { self.error = error.localizedDescription }
    }
  }
}

enum NativeRecordKind: String, CaseIterable, Identifiable {
  case balance, commissions, coupons, giftCards, tickets, traffic, inviteUsers
  var id: String { rawValue }
  var path: String {
    switch self {
    case .balance: return "/user/balance/records"
    case .commissions: return "/user/invite/ledger"
    case .coupons: return "/user/coupon/wallet"
    case .giftCards: return "/user/giftcard/redemptions"
    case .tickets: return "/user/ticket/fetch"
    case .traffic: return "/user/stat/getTrafficLog"
    case .inviteUsers: return "/user/invite/users"
    }
  }
  func title(_ language: String) -> String {
    let names: (String, String)
    switch self {
    case .balance: names = ("余额明细", "Balance Records")
    case .commissions: names = ("佣金记录", "Commission Records")
    case .coupons: names = ("优惠券", "Coupons")
    case .giftCards: names = ("兑换记录", "Redemptions")
    case .tickets: names = ("我的工单", "Support Tickets")
    case .traffic: names = ("流量详情", "Data Usage")
    case .inviteUsers: names = ("邀请用户", "Invited Users")
    }
    return tvText(names.0, names.1, language: language)
  }
}

struct NativeRecordsPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  let kind: NativeRecordKind
  var embedded = false
  @StateObject private var state = NativeBusinessState()
  @State private var rows: [NativeJSON] = []
  @State private var page = 1
  @State private var more = false
  @State private var couponFilter = "available"
  @State private var couponPlans: [String: String] = [:]
  @State private var retryReset = true
  @State private var recordCurrency = UserDefaults.standard.string(forKey: "native.currency.symbol") ?? "¥"
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  var body: some View {
    Group {
      if embedded {
        VStack(alignment: .leading, spacing: 16) { recordContent }
          .task(id: session.token) { rows = []; page = 1; more = false; await load(reset: true) }
          .onReceive(NotificationCenter.default.publisher(for: .nativeAccountChanged)) { _ in Task { await load(reset: true) } }
      } else {
    FCFlutterPage {
      recordContent
    }.navigationTitle(kind.title(language)).navigationBarTitleDisplayMode(.inline).task(id: session.token) { rows = []; page = 1; more = false; await load(reset: true) }.refreshable { guard !state.busy else { return }; await NativeResponseCache.shared.invalidate(); await load(reset: true) }
      .onReceive(NotificationCenter.default.publisher(for: .nativeAccountChanged)) { _ in Task { await load(reset: true) } }
  }
      }
    }
  @ViewBuilder private var recordContent: some View {
      NativeBusinessFeedback(state: state)
      if state.error != nil {
        Button(t("重试", "Retry")) { Task { await load(reset: retryReset) } }.frame(minHeight: 44).disabled(state.busy)
      }
      if kind == .coupons {
        Picker(t("优惠券状态", "Coupon status"), selection: $couponFilter) {
          ForEach(["available", "pending", "used", "inactive"], id: \.self) { filter in
            Text(couponFilterTitle(filter)).tag(filter)
          }
        }.pickerStyle(.segmented).frame(maxWidth: .infinity)

      }
      ForEach(Array(visibleRows.enumerated()), id: \.offset) { _, row in
        if kind == .tickets {
          NavigationLink { NativeTicketPage(session: session, language: language, ticketID: row["id"].text) } label: {
            FCFlutterRow(title: row["subject"].text, icon: "confirmation_number_outlined", subtitle: FCFlutterText.get(row["status"].number != 0 ? "fcboardTicketClosed" : row["reply_status"].number == 1 ? "fcboardTicketReplied" : "fcboardTicketPendingProcessing", language: language))
          }.buttonStyle(.plain).padding(.horizontal, 16).padding(.vertical, 4).fcCard(padding: 0)
        } else if kind == .coupons {
          VStack(alignment: .leading, spacing: 8) {
            NativeCouponCard(coupon: row, language: language, planNames: couponPlans)
            if row["status"].text == "locked", !row["locked_trade_no"].text.isEmpty {
              NavigationLink(t("查看订单", "View order")) { NativePurchasePage(session: session, language: language, tradeNumber: row["locked_trade_no"].text) }.frame(minHeight: 44)
            }
          }
        } else if kind == .commissions || kind == .inviteUsers || kind == .balance { ledger(row).fcCard(padding: 12, radius: 14) }
        else if embedded { record(row) }
        else { record(row).fcCard() }
      }
      if visibleRows.isEmpty && !state.busy && state.error == nil {
        VStack(spacing: 12) {
          FCFlutterIcon(name: kind == .inviteUsers ? "group_off_outlined" : "receipt_long_outlined", size: 48, color: .secondary)
          Text(kind == .coupons ? t("暂无此类优惠券", "No coupons in this category") : kind == .inviteUsers ? t("暂无邀请用户", "No invited users") : t("暂无记录", "No records available")).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, minHeight: 160)
      }
      if more { Button(t("加载更多", "Load More")) { Task { await load(reset: false) } }.disabled(state.busy) }
      if kind == .tickets { NavigationLink(t("新建工单", "New Ticket")) { NativeAccountActionPage(session: session, language: language, action: .newTicket) } }
  }
  private var visibleRows: [NativeJSON] { kind == .coupons ? rows.filter { couponGroup($0["status"].text) == couponFilter } : rows }
  private func ledger(_ row: NativeJSON) -> some View {
    let status = ledgerStatus(row)
    let amount = row["amount"].number ?? row["get_amount"].number ?? 0
    return HStack(alignment: .top, spacing: 12) {
      VStack(alignment: .leading, spacing: 6) {
        let email = row["masked_email"].text
        Text(kind == .inviteUsers ? (email.isEmpty ? row["email"].text : email) : recordType(row["type"].text))
          .fcFont(.body, weight: .medium).fixedSize(horizontal: false, vertical: true)
        if kind != .inviteUsers {
          if let balance = row["balance_after"].number {
            Text(t("余额：", "Balance: ") + money(balance)).fcFont(.caption).foregroundStyle(.secondary)
          }
          if !row["remark"].text.isEmpty {
            Text(row["remark"].text).fcFont(.caption).fixedSize(horizontal: false, vertical: true)
          }
        }
        if let timestamp = row["created_at"].number {
          Text(NativePlanTiming.dateText(timestamp, includeTime: true).replacingOccurrences(of: "/", with: "-"))
            .fcFont(.caption).foregroundStyle(.secondary)
        } else if !row["created_at"].text.isEmpty {
          Text(row["created_at"].text).fcFont(.caption).foregroundStyle(.secondary)
        }
      }.frame(maxWidth: .infinity, alignment: .leading)

      VStack(alignment: .trailing, spacing: 6) {
        if kind != .inviteUsers {
          Text((amount >= 0 ? "+" : "−") + money(abs(amount))).fcFont(.input, weight: .bold)
            .foregroundStyle(amount >= 0 ? Color.accentColor : FCStatus.error)
        }
        if !status.title.isEmpty {
          Text(status.title).fcFont(.caption, weight: .medium).foregroundStyle(status.color)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(status.color.opacity(0.12), in: Capsule())
        }
      }.multilineTextAlignment(.trailing).fixedSize(horizontal: false, vertical: true)
    }.accessibilityElement(children: .combine)
  }

  private func ledgerStatus(_ row: NativeJSON) -> (title: String, color: Color) {
    let status = row["status"].text
    if kind == .inviteUsers {
      return status == "effective" ? (t("有效邀请", "Effective invite"), FCStatus.success) : (t("待首购", "Awaiting first order"), FCStatus.warning)
    }
    if kind == .commissions {
      switch status {
      case "0": return (FCFlutterText.get("pendingCommission", language: language), FCStatus.warning)
      case "1": return (FCFlutterText.get("fcboardCommissionIssuing", language: language), Color.accentColor)
      case "2": return (FCFlutterText.get("fcboardCommissionConfirmed", language: language), FCStatus.success)
      case "3": return (FCFlutterText.get("unknown", language: language), .secondary)
      default: break
      }
    }
    switch status {
    case "completed", "success", "granted", "effective": return (recordStatus(status), FCStatus.success)
    case "pending", "processing": return (recordStatus(status), FCStatus.warning)
    case "failed", "rejected": return (recordStatus(status), FCStatus.error)
    default: return (recordStatus(status), .secondary)
    }
  }
  private func couponGroup(_ status: String) -> String {
    switch status { case "locked": return "available"; case "expired", "revoked": return "inactive"; default: return status }
  }
  private func couponFilterTitle(_ filter: String) -> String {
    switch filter { case "available": return t("可使用", "Available"); case "pending": return t("待生效", "Upcoming"); case "used": return t("已使用", "Used"); default: return t("已失效", "Inactive") }
  }
  @ViewBuilder private func record(_ row: NativeJSON) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      if kind == .traffic {
        if let date = row["record_at"].number { Text(Date(timeIntervalSince1970: date), style: .date).fcFont(.input, weight: .medium) }
        Text(t("上传", "Upload") + ": " + ByteCountFormatter.string(fromByteCount: Int64(row["u"].number ?? 0), countStyle: .binary))
        Text(t("下载", "Download") + ": " + ByteCountFormatter.string(fromByteCount: Int64(row["d"].number ?? 0), countStyle: .binary))
        if let rate = row["rate"].number { Text(t("计费倍率", "Usage Multiplier") + ": \(rate)").fcFont(.caption) }
      } else {
        if kind == .coupons {
          let title = row["template"][TVLanguage.resolved(from: language).locale.languageCode == "en" ? "name_en" : "name"].text
          Text(title.isEmpty ? row["template"]["name"].text : title).fcFont(.input, weight: .medium)
          let template = row["template"]
          if let discount = template["discount_value"].number { Text(template["discount_type"].text == "percent" ? "\(Int(discount))%" : NativeMoney.format(discount)) }
          if !row["expires_at"].text.isEmpty { Text(t("有效期至", "Expires") + ": " + row["expires_at"].text).fcFont(.caption).foregroundColor(.secondary) }
        }
        if !row["type"].text.isEmpty, kind != .giftCards, kind != .coupons { Text(recordType(row["type"].text)).fcFont(.input, weight: .medium) }
        if !row["status"].text.isEmpty { Text(recordStatus(row["status"].text)).fcFont(.caption).foregroundColor(.secondary) }
        ForEach(["name", "title", "description", "remark", "code_masked", "plan_name", "type_name", "email", "status_text"], id: \.self) { key in
          if !row[key].text.isEmpty { Text(row[key].text).fixedSize(horizontal: false, vertical: true).textSelection(.enabled) }
        }
        if let amount = row["amount"].number ?? row["get_amount"].number { Text(t("金额", "Amount") + ": " + NativeMoney.format(amount)) }
        if let balance = row["balance_after"].number { Text(t("余额", "Balance") + ": " + NativeMoney.format(balance)).foregroundColor(.secondary) }
        if !row["code"].text.isEmpty { Text(row["code"].text).font(.body.monospaced()).textSelection(.enabled) }
        if let value = row["value"].number {
          if kind == .giftCards {
            let type = Int(row["type"].number ?? 0)
            Text(type == 1 ? NativeMoney.format(value) : type == 3 ? "\(value) GB" : type == 4 ? t("重置流量", "Reset Data") : "\(Int(value)) " + t("天", "days"))
          } else { Text(t("面值", "Value") + ": \(value)") }
        }
        if let date = row["created_at"].number ?? row["redeemed_at"].number { Text(Date(timeIntervalSince1970: date), style: .date).fcFont(.caption).foregroundColor(.secondary) }
        else if let date = ISO8601DateFormatter().date(from: row["created_at"].text) { Text(date, style: .date).fcFont(.caption).foregroundColor(.secondary) }
      }
    }.padding(.vertical, 8)
  }
  private func recordType(_ type: String) -> String {
    switch type {
    case "commission_income": return t("邀请返佣", "Referral commission")
    case "reward_income": return t("邀请奖励", "Referral reward")
    case "transfer_out": return t("划转至余额", "Transfer to balance")
    case "transfer_in": return t("佣金转入", "Commission Transfer")
    case "withdrawal": return t("提现", "Withdrawal")
    case "withdrawal_refund": return t("提现退回", "Withdrawal Refund")
    case "deposit", "recharge": return t("充值", "Deposit")
    case "purchase", "order_payment": return t("订单支付", "Order Payment")
    case "commission_reversal": return t("佣金冲正", "Commission Reversal")
    case "admin_adjustment": return t("后台调整", "Admin adjustment")
    default: return type
    }
  }
  private func recordStatus(_ status: String) -> String {
    switch status {
    case "available": return t("可使用", "Available")
    case "used": return t("已使用", "Used")
    case "expired": return t("已过期", "Expired")
    case "locked": return t("订单占用中", "Reserved for Order")
    case "completed", "effective", "success", "granted": return t("已完成", "Completed")
    case "pending", "processing": return t("处理中", "Processing")
    case "failed", "rejected": return t("已失败", "Failed")
    case "cancelled", "canceled": return t("已取消", "Cancelled")
    default: return status
    }
  }
  @MainActor private func load(reset: Bool) async {
    guard !state.busy, let owner = session.loginIdentity else { return }; let next = reset ? 1 : page + 1
    retryReset = reset
    let path = kind.path + "?current=\(next)&page_size=20"
    if reset, rows.isEmpty, let client = try? await GatewayClient.configured(), let snapshot = await client.nativeSnapshot(path, token: owner.token), session.loginIdentity == owner {
      rows = snapshot.rows
    }
    await state.load(session: session, path: path)
    guard session.loginIdentity == owner, !Task.isCancelled else { return }
    if state.error == nil {
      let incoming = state.data.rows
      let existing = Set(rows.map(recordIdentity))
      let additions = reset ? incoming : incoming.filter { !existing.contains(recordIdentity($0)) }
      rows = reset ? incoming : rows + additions; page = next
      let total = state.data["total"].number ?? state.data["pagination"]["total"].number
      more = [.balance, .commissions, .inviteUsers].contains(kind) && !additions.isEmpty && (total.map { Double(rows.count) < $0 } ?? (incoming.count == 20))
      if kind == .coupons, reset {
        let plans: NativeJSON? = try? await GatewayClient.configured().nativeRead("/user/plan/fetch", token: owner.token)
        guard session.loginIdentity == owner, !Task.isCancelled else { return }
        couponPlans = Dictionary((plans?.rows ?? []).map { ($0["id"].text, $0["name"].text) }, uniquingKeysWith: { first, _ in first })
      }
    }
  }
  private func recordIdentity(_ row: NativeJSON) -> String {
    if !row["id"].text.isEmpty { return row["id"].text }
    return ["trade_no", "created_at", "email", "masked_email", "amount", "type", "status"].map { row[$0].text }.joined(separator: "|")
  }
  private func money(_ cents: Double) -> String { (recordCurrency.isEmpty ? "¥" : recordCurrency) + String(format: "%.2f", cents / 100) }
}

struct NativeTicketPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  let ticketID: String
  @StateObject private var state = NativeBusinessState()
  @State private var message = ""
  @State private var close = false
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  var body: some View {
    FCFlutterForm {
      Text(state.data["subject"].text).fcFont(.input, weight: .medium)
      ForEach(Array(state.data["message"].rows.enumerated()), id: \.offset) { _, row in
        VStack(alignment: .leading, spacing: 8) {
          Text(row["is_me"].flag ? t("我", "You") : t("客服", "Support")).fcFont(.caption).foregroundColor(.secondary)
          Text(row["message"].text).textSelection(.enabled)
          if let timestamp = row["created_at"].number { Text(NativePlanTiming.dateText(timestamp, includeTime: true)).fcFont(.caption).foregroundStyle(.secondary) }
        }.frame(maxWidth: .infinity, alignment: .leading).fcCard(padding: 12, radius: 14)
      }
      if state.data["status"].number == 0 {
        FCFlutterSection(t("回复", "Reply")) {
          TextEditor(text: $message).frame(minHeight: 100).accessibilityLabel(t("回复内容", "Reply Message"))
          Button(t("发送回复", "Send Reply")) { Task { await mutate(closing: false) } }.disabled(state.busy || message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
          Button(t("关闭工单", "Close Ticket"), role: .destructive) { close = true }.disabled(state.busy)
        }
      }
      NativeBusinessFeedback(state: state)
      if state.error != nil { Button(t("重试", "Retry")) { Task { await load() } }.frame(minHeight: 44).disabled(state.busy) }
    }.navigationTitle(t("工单详情", "Ticket Details")).navigationBarTitleDisplayMode(.inline).task { await load() }.refreshable { guard !state.busy else { return }; await NativeResponseCache.shared.invalidate(); await load() }
      .alert(t("关闭工单？", "Close Ticket?"), isPresented: $close) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(t("关闭", "Close"), role: .destructive) { Task { await mutate(closing: true) } }
      }
  }
  @MainActor private func load() async {
    guard ticketID.allSatisfy(\.isNumber), !ticketID.isEmpty else { return }
    await state.load(session: session, path: "/user/ticket/fetch?id=" + ticketID)
  }
  @MainActor private func mutate(closing: Bool) async {
    guard let id = Int(ticketID) else { return }
    await state.run(session: session) { client, token in
      var body: [String: NativeJSON] = ["id": .number(Double(id))]
      if !closing { body["message"] = .string(message) }
      try await client.nativeMutation(closing ? "/user/ticket/close" : "/user/ticket/reply", body: body, token: token)
      return .boolean(true)
    }
    if state.error == nil { message = ""; await load() }
  }
}

struct NativeWalletPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @StateObject private var state = NativeBusinessState()
  @State private var config: NativeJSON = .null
  @State private var walletOwner: SessionStore.LoginIdentity?
  @State private var tab = 0
  @State private var amount = ""
  @State private var creating = false
  @State private var confirm = false
  @State private var trade = ""
  @State private var depositError: String?
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }
  private var symbol: String { config["currency_symbol"].text.isEmpty ? config["currency"].text : config["currency_symbol"].text }
  private var balance: String { symbol + String(format: "%.2f", (state.data["balance"].number ?? 0) / 100) }
  var body: some View {
    FCFlutterForm(maxWidth: 760) {
      FCFlutterSection {
        HStack(alignment: .center, spacing: 16) {
          VStack(alignment: .leading, spacing: 8) {
            Text(l("walletBalance")).fcFont(.body).foregroundStyle(.secondary)
            Text(state.data.isNull ? "—" : balance).fcFont(.price, weight: .bold).foregroundStyle(Color.accentColor)
          }.frame(maxWidth: .infinity, alignment: .leading)
          Toggle(l("fcboardAutoRenewal"), isOn: Binding(get: { state.data["auto_renewal"].flag }, set: { value in
            Task {
              await state.run(session: session) { client, token in
                try await client.nativeMutation("/user/update", body: ["auto_renewal": value ? 1 : 0], token: token)
                return try await client.nativeRead("/user/info", token: token)
              }
              if state.error == nil { NotificationCenter.default.post(name: .nativeAccountChanged, object: nil) }
            }
          })).fixedSize(horizontal: false, vertical: true)
            .disabled(state.busy || creating || state.data.isNull || ((state.data["plan_id"].number ?? 0) <= 0 && !state.data["auto_renewal"].flag))
        }
      }
      NativeTallModePicker(titles: [t("余额充值", "Recharge"), t("余额明细", "Balance records")], values: [0, 1], selection: $tab)
        .frame(height: 40).frame(maxWidth: .infinity)
      if tab == 0 {
        FCFlutterSection {
          Text(l("fcboardSelectRechargeAmount")).fcFont(.heading, weight: .bold)
          LazyVGrid(columns: [GridItem(.adaptive(minimum: 140))], spacing: 12) {
            ForEach(Array(config["deposit_bounus"].rows.enumerated()), id: \.offset) { _, option in
              let parts = option.text.split(separator: ":").map(String.init)
              if parts.count == 2, NativeMoney.cents(parts[0]) != nil {
                Button { amount = parts[0] } label: {
                  VStack(spacing: 6) {
                    Text(symbol + parts[0]).fcFont(.heading, weight: .bold)
                    if (Double(parts[1]) ?? 0) > 0 { Text(t("赠送 ", "Bonus ") + symbol + parts[1]).fcFont(.caption) }
                  }.frame(maxWidth: .infinity, minHeight: 40).contentShape(Rectangle())
                }.buttonStyle(.plain).padding(8).background(Color.accentColor.opacity(NativeMoney.cents(amount) == NativeMoney.cents(parts[0]) ? 0.15 : 0.05), in: RoundedRectangle(cornerRadius: 14))
              }
            }
          }
          NativeInputRow(title: t("充值金额", "Recharge amount") + (symbol.isEmpty ? "" : " (\(symbol))"), value: $amount, keyboard: .decimalPad)
          if !amount.isEmpty && NativeMoney.cents(amount) == nil { Text(t("请输入正数金额，最多两位小数。", "Enter a positive amount with up to two decimal places.")).fcFont(.caption).foregroundStyle(FCStatus.error) }
          Button { confirm = true } label: {
            HStack { if creating { ProgressView() }; Text(t("立即充值", "Recharge now")) }
          }.buttonStyle(FCFlutterPrimaryButtonStyle(busy: creating)).disabled(creating || config.isNull || NativeMoney.cents(amount) == nil)
        }.disabled(creating)
      } else {
        NativeRecordsPage(session: session, language: language, kind: .balance, embedded: true)
      }
      NativeBusinessFeedback(state: state)
      if let depositError { Text(depositError).foregroundStyle(FCStatus.error).fixedSize(horizontal: false, vertical: true) }
      if !state.busy && (state.error != nil || config.isNull) { Button(t("重试", "Retry")) { Task { await load() } }.frame(minHeight: 44) }
    }.navigationTitle(l("walletBalance")).navigationBarTitleDisplayMode(.inline)
      .task(id: session.token) { await load() }
      .refreshable { guard !creating && !state.busy else { return }; await NativeResponseCache.shared.invalidate(); await load(); NotificationCenter.default.post(name: .nativeAccountChanged, object: nil) }
      .onReceive(NotificationCenter.default.publisher(for: .nativeAccountChanged)) { _ in Task { await load() } }
      .alert(t("确认充值", "Confirm recharge"), isPresented: $confirm) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(t("确认", "Confirm")) { Task { await createDeposit() } }
      } message: { Text(symbol + amount) }
      .sheet(isPresented: Binding(get: { !trade.isEmpty }, set: { if !$0 { trade = "" } })) {
        NavigationView {
          NativePurchasePage(session: session, language: language, tradeNumber: trade)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(t("关闭", "Close")) { trade = "" } } }
        }.navigationViewStyle(.stack)
      }
  }
  @MainActor private func load() async {
    guard let owner = session.loginIdentity else { return }
    if walletOwner != owner { state.data = .null; config = .null; depositError = nil; walletOwner = owner }
    if let client = try? await GatewayClient.configured() {
      if state.data.isNull, let saved = await client.nativeSnapshot("/user/info", token: owner.token), session.loginIdentity == owner { state.data = saved }
      if config.isNull, let saved = await client.nativeSnapshot("/user/comm/config", token: owner.token), session.loginIdentity == owner { config = saved }
    }
    guard session.loginIdentity == owner else { return }
    await state.run(session: session) { client, token in
      async let user: NativeJSON = client.nativeRead("/user/info", token: token)
      let billing: NativeJSON? = try? await client.nativeRead("/user/comm/config", token: token)
      if session.token == token, let billing { config = billing }
      return try await user
    }
  }
  @MainActor private func createDeposit() async {
    guard !creating, let owner = session.loginIdentity, let cents = NativeMoney.cents(amount) else { return }
    creating = true; depositError = nil
    defer { creating = false }
    do {
      let client = try await GatewayClient.configured()
      let value: NativeJSON = try await client.nativeWrite("/user/order/save", body: ["period": NativeJSON.string("deposit"), "deposit_amount": .number(Double(cents)), "plan_id": .number(0)], token: owner.token)
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      let id: String
      switch value {
      case .string(let text): id = text
      case .object: id = value["trade_no"].text
      default: throw GatewayClient.GatewayError.invalidResponse
      }
      guard !id.isEmpty else { throw GatewayClient.GatewayError.invalidResponse }
      trade = id
    } catch {
      guard session.loginIdentity == owner else { return }
      if !session.handleSessionRejection(error, owner: owner) { depositError = error.localizedDescription + t("\n请先检查订单，避免重复充值。", "\nCheck your orders before retrying.") }
    }
  }
}

struct NativeGiftCardPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @State private var detailTab = 0
  @State private var code = ""
  @State private var submitting = false
  @State private var loading = false
  @State private var records: [NativeJSON] = []
  @State private var recordsError: String?
  @State private var message: String?
  @State private var failed = false
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }
  var body: some View {
    FCFlutterForm(maxWidth: 700) {
      FCFlutterSection {
        NativeInputRow(title: l("fcboardGiftCardCode"), value: $code, icon: "card_giftcard_outlined").disabled(submitting)
        Button { Task { await redeem() } } label: {
          HStack(spacing: 8) { if submitting { ProgressView() } else { FCFlutterIcon(name: "card_giftcard_outlined", size: 18, color: .white) }; Text(l("fcboardRedeemNow")) }
        }.buttonStyle(FCFlutterPrimaryButtonStyle(busy: submitting)).disabled(submitting || code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        if let message { Text(message).foregroundStyle(failed ? FCStatus.error : FCStatus.success).fixedSize(horizontal: false, vertical: true).accessibilityLabel(message) }
      }
      NativeTallModePicker(
        titles: [l("fcboardUsageInstructions"), t("兑换记录", "Redemption History")],
        values: [0, 1],
        selection: $detailTab
      ).frame(height: 40).frame(maxWidth: .infinity)
      if detailTab == 0 {
        FCFlutterSection {
          ForEach(1...3, id: \.self) { index in Text(l("fcboardGiftCardUsageGuideItem\(index)")).fcFont(.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
        }
      } else {
        if loading && records.isEmpty { ProgressView().frame(maxWidth: .infinity, minHeight: 80) }
        if let recordsError { Text(recordsError).foregroundStyle(FCStatus.error); Button(t("重试", "Retry")) { Task { await loadRecords() } }.disabled(loading) }
        if !loading && records.isEmpty && recordsError == nil { Text(l("fcboardNoGiftCardRedemptions")).foregroundStyle(.secondary).frame(maxWidth: .infinity, minHeight: 80) }
        ForEach(Array(records.enumerated()), id: \.offset) { _, row in
          HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
              Text(row["code_masked"].text).fcFont(.body, weight: .medium).textSelection(.enabled)
              if !row["giftcard_name"].text.isEmpty { Text(row["giftcard_name"].text).fcFont(.caption).foregroundStyle(.secondary) }
            }.frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 4) {
              Text(valueLabel(row)).fcFont(.caption, weight: .medium).foregroundStyle(Color.accentColor).multilineTextAlignment(.trailing)
              Text(row["redeemed_at"].number.map { NativePlanTiming.dateText($0, includeTime: true).replacingOccurrences(of: "/", with: "-") } ?? "—").fcFont(.caption).foregroundStyle(.secondary)
            }
          }.fcCard(padding: 12, radius: 14)
        }
      }
    }.navigationTitle(l("fcboardGiftCardRedeem")).navigationBarTitleDisplayMode(.inline)
      .task(id: session.token) { code = ""; records = []; message = nil; await loadRecords() }
      .refreshable { guard !submitting else { return }; await loadRecords(); NotificationCenter.default.post(name: .nativeAccountChanged, object: nil) }
  }
  private func valueLabel(_ row: NativeJSON) -> String {
    let value = row["value"].number ?? 0
    let number = String(format: "%g", value)
    switch Int(row["type"].number ?? 0) {
    case 1: return FCFlutterText.format("fcboardGiftCardBalanceValue", language: language, arguments: [String(format: "%.2f", value / 100)])
    case 2: return FCFlutterText.format("fcboardGiftCardSubscriptionDuration", language: language, arguments: [number])
    case 3: return FCFlutterText.format("fcboardGiftCardPlanTraffic", language: language, arguments: [number])
    case 4: return l("fcboardGiftCardResetPlanTraffic")
    case 5: return row["plan_name"].text.isEmpty
      ? FCFlutterText.format("fcboardGiftCardPlanDurationFallback", language: language, arguments: [number])
      : FCFlutterText.format("fcboardGiftCardPlanDuration", language: language, arguments: [row["plan_name"].text, number])
    default: return "—"
    }
  }
  @MainActor private func loadRecords() async {
    guard !loading, let owner = session.loginIdentity else { return }
    loading = true; recordsError = nil; defer { loading = false }
    do {
      let value: NativeJSON = try await GatewayClient.configured().nativeRead("/user/giftcard/redemptions", token: owner.token)
      guard session.loginIdentity == owner, !Task.isCancelled else { return }; records = value.rows
    } catch {
      guard session.loginIdentity == owner else { return }
      if !session.handleSessionRejection(error, owner: owner) { recordsError = error.localizedDescription }
    }
  }
  @MainActor private func redeem() async {
    guard !submitting, let owner = session.loginIdentity else { return }
    let value = code.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !value.isEmpty else { return }
    submitting = true; message = nil; failed = false; defer { submitting = false }
    do {
      let client = try await GatewayClient.configured()
      try await client.nativeRedeemGiftCard(code: value, token: owner.token)
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      async let user: NativeJSON? = try? client.nativeRead("/user/info", token: owner.token)
      async let plan: NativeJSON? = try? client.nativeRead("/user/getSubscribe", token: owner.token)
      let refreshed = await (user, plan)
      guard session.loginIdentity == owner, !Task.isCancelled else { return }
      code = ""; message = refreshed.0 != nil && refreshed.1 != nil ? l("fcboardGiftCardRedeemSuccessRefreshed") : t("兑换成功，请下拉刷新账户信息。", "Redeemed. Pull to refresh your account details.")
      NotificationCenter.default.post(name: .nativeAccountChanged, object: nil)
      await loadRecords()
    } catch {
      guard session.loginIdentity == owner else { return }
      if !session.handleSessionRejection(error, owner: owner) { failed = true; message = error.localizedDescription + t("\n请检查兑换记录后再重试。", "\nCheck redemption history before retrying.") }
    }
  }
}

struct NativeAccountOverview: View {
  @ObservedObject var session: SessionStore
  let language: String
  var onSignOut: (() -> Void)? = nil
  @StateObject private var state = NativeBusinessState()
  @State private var confirmSignOut = false
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  var body: some View {
    FCFlutterForm {
      FCFlutterSection(t("账户", "Account"), verticalInset: 4) {
        FCFlutterRow(title: FCFlutterText.get("fcboardEmail", language: language), icon: "email_outlined", subtitle: state.data["email"].text.isEmpty ? session.email ?? "" : state.data["email"].text, chevron: false)
      }
      FCFlutterSection(t("通知", "Notifications")) {
        reminder("remind_expire", t("到期提醒", "Expiry Reminder"))
        reminder("remind_traffic", t("流量提醒", "Data Usage Reminder"))
      }.disabled(state.busy || state.error != nil || state.data.isNull)
      FCFlutterSection(spacing: 0) {
        NavigationLink { NativeAccountActionPage(session: session, language: language, action: .email) } label: { FCFlutterRow(title: NativeAccountAction.email.title(language), icon: "alternate_email_outlined") }
        Divider()
        NavigationLink { NativeAccountActionPage(session: session, language: language, action: .password) } label: { FCFlutterRow(title: NativeAccountAction.password.title(language), icon: "lock_outline") }
      }
      NativeBusinessFeedback(state: state)
      if state.error != nil { Button(t("重试", "Retry")) { Task { await load() } }.frame(minHeight: 44).disabled(state.busy) }
      if let onSignOut {
        Button(role: .destructive) { confirmSignOut = true } label: {
          Text(t("退出登录", "Sign out")).frame(maxWidth: .infinity, minHeight: 48).fcCard(padding: 4).contentShape(Rectangle())
        }.buttonStyle(.plain)
      }
      NavigationLink { NativeAccountActionPage(session: session, language: language, action: .deleteAccount) } label: { Text(t("注销账号", "Delete account")).foregroundStyle(FCStatus.error).frame(maxWidth: .infinity, minHeight: 44) }
    }.navigationTitle(t("账户信息", "Account Information")).navigationBarTitleDisplayMode(.inline).task { await load() }.refreshable { guard !state.busy else { return }; await NativeResponseCache.shared.invalidate(); await load() }
      .alert(t("退出登录？", "Sign out?"), isPresented: $confirmSignOut) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(t("退出登录", "Sign out"), role: .destructive) { onSignOut?() }
      } message: { Text(t("当前 VPN 连接将断开。", "Your current VPN connection will disconnect.")) }
      .onReceive(NotificationCenter.default.publisher(for: .nativeAccountChanged)) { _ in Task { await load() } }
  }
  private func reminder(_ key: String, _ title: String) -> some View {
    Toggle(title, isOn: Binding(get: { state.data[key].flag }, set: { value in
      Task {
        await state.run(session: session) { client, token in
          try await client.nativeMutation("/user/update", body: [key: value ? 1 : 0], token: token)
          return try await client.nativeRead("/user/info", token: token)
        }
      }
    }))
  }
  @MainActor private func load() async { await state.load(session: session, path: "/user/info") }
}
