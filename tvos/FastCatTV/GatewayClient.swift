import CryptoKit
import Foundation
#if os(iOS)
import UIKit
#endif

struct QRLoginChallenge: Decodable {
  let id: String
  let pollToken: String
  let qrData: String
  let expiresAt: Date
  let deliveryACK: Bool

  enum CodingKeys: String, CodingKey {
    case id
    case pollToken = "poll_token"
    case qrData = "qr_data"
    case expiresAt = "expires_at"
    case deliveryACK = "delivery_ack"
  }

  init(from decoder: Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    id = try values.decode(String.self, forKey: .id)
    pollToken = try values.decode(String.self, forKey: .pollToken)
    qrData = try values.decode(String.self, forKey: .qrData)
    deliveryACK = (try? values.decode(Bool.self, forKey: .deliveryACK)) ?? false
    if let raw = try? values.decode(String.self, forKey: .expiresAt) {
      let formatter = ISO8601DateFormatter()
      let standard = formatter.date(from: raw)
      formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
      guard let expiry = standard ?? formatter.date(from: raw) else { throw GatewayClient.GatewayError.invalidResponse }
      expiresAt = expiry
    } else if let seconds = values.flexibleDouble(forKey: .expiresAt) {
      expiresAt = Date(timeIntervalSince1970: seconds > 10_000_000_000 ? seconds / 1_000 : seconds)
    } else {
      throw GatewayClient.GatewayError.invalidResponse
    }
    let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_-"))
    guard !id.isEmpty, id.unicodeScalars.allSatisfy({ allowed.contains($0) }),
          !pollToken.isEmpty, let qr = URLComponents(string: qrData),
          qr.scheme == "fastcat", qr.host == "login", qr.path == "/qr",
          qr.queryItems?.first(where: { $0.name == "challenge" })?.value == id else {
      throw GatewayClient.GatewayError.invalidResponse
    }
  }
}

struct QRLoginResponse: Decodable {
  let status: String
  let login: LoginPayload?
  let deliveryID: String?
  enum CodingKeys: String, CodingKey { case status, login; case deliveryID = "delivery_id" }
  struct LoginPayload: Decodable {
    let authData: String?
    let token: String?
    let email: String?
    enum CodingKeys: String, CodingKey { case authData = "auth_data", token, email }
  }
}

struct TVLoginCredentials: Decodable {
  let authData: String?
  let token: String?
  let email: String?
  enum CodingKeys: String, CodingKey { case authData = "auth_data", token, email }
}

struct TVGuestConfig: Decodable {
  let requiresEmailVerification: Bool
  let requiresInviteCode: Bool

  private enum CodingKeys: String, CodingKey {
    case requiresEmailVerification = "is_email_verify"
    case requiresInviteCode = "is_invite_force"
  }

  init(requiresEmailVerification: Bool, requiresInviteCode: Bool) {
    self.requiresEmailVerification = requiresEmailVerification
    self.requiresInviteCode = requiresInviteCode
  }

  init(from decoder: Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    requiresEmailVerification = values.flexibleBool(forKey: .requiresEmailVerification) ?? false
    requiresInviteCode = values.flexibleBool(forKey: .requiresInviteCode) ?? false
  }
}

struct TVNotice: Decodable, Identifiable {
  let id: Int
  let title: String
  let content: String
  let isVisible: Bool
  let createdAt: TimeInterval?

  private enum CodingKeys: String, CodingKey {
    case id, title, content, show
    case createdAt = "created_at"
  }

  init(id: Int, title: String, content: String, isVisible: Bool = true, createdAt: TimeInterval? = nil) {
    self.id = id
    self.title = title
    self.content = content
    self.isVisible = isVisible
    self.createdAt = createdAt
  }

  init(from decoder: Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    id = values.flexibleInt(forKey: .id) ?? 0
    title = (try? values.decode(String.self, forKey: .title)) ?? "公告"
    content = (try? values.decode(String.self, forKey: .content)) ?? ""
    if let flag = try? values.decode(Bool.self, forKey: .show) {
      isVisible = flag
    } else {
      isVisible = (values.flexibleInt(forKey: .show) ?? 1) == 1
    }
    createdAt = values.flexibleDouble(forKey: .createdAt)
  }
}

struct TVNewPeriodPreview: Decodable {
  let eligible: Bool
  let message: String?
  let reason: String?
  let resetAt: Int?
  let currentExpiresAt: Int?
  let newExpiresAt: Int?
  let deductSeconds: Int?

  enum CodingKeys: String, CodingKey {
    case eligible, message, reason
    case resetAt = "reset_at"
    case currentExpiresAt = "current_expires_at"
    case newExpiresAt = "new_expires_at"
    case deductSeconds = "deduct_seconds"
  }
}

struct TVSubscriptionSummary: Decodable {
  let planID: Int?
  let planName: String?
  let uploadedBytes: Int64
  let downloadedBytes: Int64
  let transferLimit: Int64
  let expiredAt: TimeInterval?
  let allowNewPeriod: Bool
  let newPeriod: TVNewPeriodPreview?
  let nextResetAt: TimeInterval?
  let resetDay: Int?
  private let hasUsageCounters: Bool

  var showNewPeriodAction: Bool {
    allowNewPeriod && transferLimit > 0 && usedBytes >= transferLimit - transferLimit / 10
  }

  var canStartNewPeriod: Bool {
    guard allowNewPeriod, let newPeriod, newPeriod.eligible,
          let resetAt = newPeriod.resetAt, let expiresAt = newPeriod.currentExpiresAt,
          newPeriod.newExpiresAt != nil, newPeriod.deductSeconds != nil else { return false }
    let now = Date().timeIntervalSince1970
    return Double(resetAt) > now && Double(expiresAt) > now
  }

  func hasAdvancedPeriod(since before: TVSubscriptionSummary) -> Bool {
    guard planID == before.planID else { return false }
    if hasUsageCounters && before.hasUsageCounters && usedBytes < before.usedBytes { return true }
    if let old = before.expiredAt, let new = expiredAt, old != new { return true }
    if let old = before.nextResetAt, let new = nextResetAt, old != new { return true }
    if let old = before.resetDay, let new = resetDay, old != new { return true }
    return false
  }

  var usedBytes: Int64 { max(0, uploadedBytes + downloadedBytes) }
  var remainingBytes: Int64 { max(0, transferLimit - usedBytes) }
  var hasVerifiedTraffic: Bool {
    hasUsageCounters && transferLimit > 0 && uploadedBytes >= 0 && downloadedBytes >= 0
  }
  var usageFraction: Double {
    guard transferLimit > 0 else { return 0 }
    return min(1, max(0, Double(usedBytes) / Double(transferLimit)))
  }

  private struct Plan: Decodable {
    let name: String?
  }

  private enum CodingKeys: String, CodingKey {
    case plan
    case planID = "plan_id"
    case planName = "plan_name"
    case uploadedBytes = "u"
    case downloadedBytes = "d"
    case transferLimit = "transfer_enable"
    case expiredAt = "expired_at"
    case allowNewPeriod = "allow_new_period"
    case newPeriod = "new_period"
    case nextResetAt = "next_reset_at"
    case resetDay = "reset_day"
  }

  init(planID: Int?, planName: String?, uploadedBytes: Int64, downloadedBytes: Int64, transferLimit: Int64, expiredAt: TimeInterval?, allowNewPeriod: Bool = false, nextResetAt: TimeInterval? = nil, resetDay: Int? = nil) {
    self.planID = planID
    self.planName = planName
    self.uploadedBytes = uploadedBytes
    self.downloadedBytes = downloadedBytes
    self.transferLimit = transferLimit
    self.expiredAt = expiredAt
    self.allowNewPeriod = allowNewPeriod
    self.newPeriod = nil
    self.nextResetAt = nextResetAt
    self.resetDay = resetDay
    self.hasUsageCounters = true
  }

  init(from decoder: Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    planID = values.flexibleInt(forKey: .planID)
    let nestedPlan = try? values.decode(Plan.self, forKey: .plan)
    planName = (try? values.decode(String.self, forKey: .planName)) ?? nestedPlan?.name
    uploadedBytes = Int64(values.flexibleDouble(forKey: .uploadedBytes) ?? 0)
    downloadedBytes = Int64(values.flexibleDouble(forKey: .downloadedBytes) ?? 0)
    transferLimit = Int64(values.flexibleDouble(forKey: .transferLimit) ?? 0)
    expiredAt = values.flexibleDouble(forKey: .expiredAt)
    allowNewPeriod = values.flexibleBool(forKey: .allowNewPeriod) ?? false
    newPeriod = try? values.decode(TVNewPeriodPreview.self, forKey: .newPeriod)
    nextResetAt = values.flexibleDouble(forKey: .nextResetAt)
    resetDay = values.flexibleInt(forKey: .resetDay)
    hasUsageCounters = values.flexibleDouble(forKey: .uploadedBytes) != nil
      && values.flexibleDouble(forKey: .downloadedBytes) != nil
  }
}

struct GatewayClient {
  static let serviceRequestFailed = Notification.Name("fastcat.service.requestFailed")
  static let serviceRequestSucceeded = Notification.Name("fastcat.service.requestSucceeded")
  enum SessionRejection: String {
    case tokenExpired = "TOKEN_EXPIRED"
    case deviceSessionExpired = "DEVICE_SESSION_EXPIRED"
    case deviceSessionInvalid = "DEVICE_SESSION_INVALID"
    case deviceKicked = "DEVICE_KICKED_BY_NEW_LOGIN"
    case deviceRevoked = "DEVICE_REVOKED"

    func message(language: String) -> String {
      switch self {
      case .deviceKicked:
        return tvText("账号在其他设备登录，请重新登录。", "Your account signed in on another device. Please sign in again.", language: language)
      case .deviceRevoked:
        return tvText("此设备已被移除，请重新登录。", "This device was removed. Please sign in again.", language: language)
      case .tokenExpired, .deviceSessionExpired, .deviceSessionInvalid:
        return tvText("登录状态已失效，请重新登录。", "Your session has expired. Please sign in again.", language: language)
      }
    }
  }

  enum GatewayError: LocalizedError {
    case missingBaseURL, invalidResponse, unauthorized, sessionTerminated(SessionRejection),
      server(String), temporarilyUnavailable(Int)
    var errorDescription: String? {
      let language = UserDefaults.standard.string(forKey: TVLanguage.preferenceKey) ?? "system"
      switch self {
      case .missingBaseURL: return tvText("未配置服务地址", "Service address is not configured", language: language)
      case .invalidResponse: return tvText("服务响应无效", "Invalid server response", language: language)
      case .unauthorized: return tvText("请求未获授权，请重试。", "Request was not authorized. Try again.", language: language)
      case .sessionTerminated(let reason): return reason.message(language: language)
      case .server(let message): return message
      case .temporarilyUnavailable: return tvText("服务暂时不可用，请稍后重试", "Service temporarily unavailable. Please try again.", language: language)
      }
    }
  }

  private let baseURL: URL
  private let contentLanguage: String

  private init(baseURL: URL) {
    self.baseURL = baseURL
    let language = UserDefaults.standard.string(forKey: TVLanguage.preferenceKey) ?? "system"
    contentLanguage = TVLanguage.resolved(from: language) == .simplifiedChinese ? "zh-CN" : "en-US"
  }

  static func configured(verifyGateway: Bool = false) async throws -> GatewayClient {
#if FASTCAT_NATIVE_IOS && DEBUG && targetEnvironment(simulator)
    if ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] != nil { return GatewayClient(baseURL: URL(string: "https://native-preview.invalid/api/v1")!) }
#endif
    let preferred = try await TVRemoteConfigManager.shared.apiBaseURL()
    guard verifyGateway else { return GatewayClient(baseURL: preferred) }
    let candidates = await TVRemoteConfigManager.shared.connectivityBaseURLs()
    let probe: @Sendable (URL) async throws -> Void = { url in
      let client = GatewayClient(baseURL: url)
      let _: TVGuestConfig = try await client.sendRequest(path: "/guest/comm/config", method: "GET", body: nil, timeout: 4)
    }
    let selected: URL
    do {
      selected = try await TVLoginGatewayVerification.shared.resolve(candidates: candidates, probe: probe)
    } catch {
      let original = error
      guard let refreshed = try? await TVRemoteConfigManager.shared.refreshGatewayCandidates(),
            !refreshed.isEmpty, refreshed != candidates else { throw original }
      selected = try await TVLoginGatewayVerification.shared.resolve(candidates: refreshed, probe: probe)
    }
    guard await TVRemoteConfigManager.shared.connectivityBaseURLs().contains(selected) else {
      throw GatewayError.server("登录服务配置已更新，请重试 / Sign-in configuration changed. Try again.")
    }
    await TVRemoteConfigManager.shared.useHealthyGateway(selected)
    return GatewayClient(baseURL: selected)
  }

  func createQRSession() async throws -> QRLoginChallenge {
    struct Request: Encodable { let device_id: String; let device_name: String; let platform: String; let app_version: String; let build_number: String; let delivery_ack = true }
    let id = KeychainStore.read(key: "device-id") ?? "fastcat-" + UUID().uuidString.lowercased()
    KeychainStore.write(id, key: "device-id")
    let bundle = Bundle.main
    let request = Request(device_id: id, device_name: "Apple TV", platform: "tvos", app_version: bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0", build_number: bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1")
    return try await sendRequest(path: "/auth/qr/sessions", method: "POST", body: AnyEncodable(request), timeout: 15)
  }

  func pollQRSession(_ challenge: QRLoginChallenge) async throws -> QRLoginResponse {
    let token = challenge.pollToken.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
    return try await sendRequest(path: "/auth/qr/sessions/\(challenge.id)?poll_token=\(token)", method: "GET", body: nil, timeout: 10)
  }

  func cancelQRSession(_ challenge: QRLoginChallenge) async throws {
    let token = challenge.pollToken.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
    try await sendVoidRequest(
      path: "/auth/qr/sessions/\(challenge.id)?poll_token=\(token)",
      method: "DELETE", timeout: 3
    )
  }

  func acknowledgeQRSession(_ challenge: QRLoginChallenge, deliveryID: String) async throws {
    guard challenge.deliveryACK, !deliveryID.isEmpty else { return }
    try await sendVoidRequest(path: "/auth/qr/sessions/\(challenge.id)/ack", method: "POST",
      body: AnyEncodable(["poll_token": challenge.pollToken, "delivery_id": deliveryID]),
      requireAcknowledgement: true, timeout: 3)
  }

  func fetchGuestConfig() async throws -> TVGuestConfig {
    try await send(path: "/guest/comm/config")
  }

  func sendEmailVerification(to email: String) async throws {
    struct Request: Encodable { let email: String }
    try await sendVoidOrEnvelope(path: "/passport/comm/sendEmailVerify", body: Request(email: email))
  }

  func register(
    email: String,
    password: String,
    emailCode: String?,
    inviteCode: String?
  ) async throws {
    struct Request: Encodable {
      let email: String
      let password: String
      let email_code: String?
      let invite_code: String?
    }
    try await sendVoidOrEnvelope(
      path: "/passport/auth/register",
      body: Request(email: email, password: password, email_code: emailCode, invite_code: inviteCode)
    )
  }

  func resetPassword(email: String, password: String, emailCode: String) async throws {
    struct Request: Encodable { let email: String; let password: String; let email_code: String }
    try await sendVoidOrEnvelope(
      path: "/passport/auth/forget",
      body: Request(email: email, password: password, email_code: emailCode)
    )
  }

  func login(email: String, password: String) async throws -> TVLoginCredentials {
    struct Request: Encodable {
      let email: String
      let password: String
      let device_id: String
      let device_name: String
      let platform: String
      let app_version: String
      let build_number: String
      let os_version: String
    }
#if os(iOS)
    let platform = "ios"
    let deviceName = await MainActor.run {
      let device = UIDevice.current
      let name = device.name.trimmingCharacters(in: .whitespacesAndNewlines)
      return name.isEmpty ? device.model : name
    }
    let existingID = UserDefaults.standard.string(forKey: "flutter.xboard_device_id")
#else
    let platform = "tvos"
    let deviceName = "Apple TV"
    let existingID: String? = nil
#endif
    let id = KeychainStore.read(key: "device-id") ?? existingID ?? "fastcat-" + UUID().uuidString.lowercased()
    KeychainStore.write(id, key: "device-id")
    let bundle = Bundle.main
    let request = Request(
      email: email,
      password: password,
      device_id: id,
      device_name: deviceName,
      platform: platform,
      app_version: bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0",
      build_number: bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1",
      os_version: ProcessInfo.processInfo.operatingSystemVersionString
    )
    let config = TVRemoteConfigManager.shared
    let backups = await config.connectivityBaseURLs().filter { $0 != baseURL }
    let gateways = [baseURL] + backups
    for (index, url) in gateways.enumerated() {
      try Task.checkCancellation()
      let client = url == baseURL ? self : GatewayClient(baseURL: url)
      do {
        let result: TVLoginCredentials = try await client.sendRequest(
          path: "/passport/auth/login",
          method: "POST",
          body: AnyEncodable(request),
          timeout: 10,
          surfaceBusinessReason: platform == "ios"
        )
        guard result.authData?.isEmpty == false || result.token?.isEmpty == false else {
          throw GatewayError.server("邮箱或密码错误")
        }
        if url != baseURL {
          await config.useHealthyGateway(url)
        }
        return result
      } catch where index < gateways.count - 1 && Self.isRetryableLoginFailure(error) {
        continue
      }
    }
    throw GatewayError.invalidResponse
  }

  private static func isRetryableLoginFailure(_ error: Error) -> Bool {
    if let gatewayError = error as? GatewayError,
       case .temporarilyUnavailable(let status) = gatewayError {
      return [408, 502, 503, 504].contains(status)
    }
    guard let networkError = error as? URLError else { return false }
    switch networkError.code {
    case .timedOut, .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed, .networkConnectionLost:
      return true
    default:
      return false
    }
  }

  /// Returns a locally cached subscription after authenticating and decrypting
  /// its server envelope entirely in memory.
  static func cachedSubscription(token: String, account: String? = nil) async throws -> String? {
    let buildConfiguration = try TVBuildConfiguration.load()
    if let cached = try await TVSubscriptionCache.shared.read(
      token: subscriptionCacheIdentity(token: token, account: account),
      configuration: buildConfiguration
    ) { return cached }
    // Upgrade from the earlier token-scoped cache without losing first-frame nodes.
    guard account != nil else { return nil }
    return try await TVSubscriptionCache.shared.read(token: token, configuration: buildConfiguration)
  }

  private static func subscriptionCacheIdentity(token: String, account: String?) -> String {
    guard let account, !account.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return token }
    return "native-ios-account:" + account.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
  }

  static func clearCachedSubscriptions() async {
    await TVSubscriptionCache.shared.clearAll()
  }

  static func clearCachedSubscription(token: String, account: String? = nil) async {
    await TVSubscriptionCache.shared.clear(token: token)
    if account != nil {
      await TVSubscriptionCache.shared.clear(token: subscriptionCacheIdentity(token: token, account: account))
    }
  }

  /// The panel returns the per-user subscription URL after authorization. The
  /// original authenticated envelope is cached; plaintext remains in memory.
  func downloadSubscription(token: String, account: String? = nil) async throws -> String {
    struct Subscription: Decodable { let subscribeURL: String?; enum CodingKeys: String, CodingKey { case subscribeURL = "subscribe_url" } }
    let info: Subscription = try await sendRequest(
      path: "/user/getSubscribe", method: "GET", body: nil, authorization: token
    )
    guard let rawURL = info.subscribeURL, var components = URLComponents(string: rawURL) else {
      throw GatewayError.server("未获取到订阅链接")
    }
    let buildConfiguration = try TVBuildConfiguration.load()
    var queryItems = components.queryItems ?? []
    queryItems.removeAll { $0.name == "flag" || $0.name == "fc_fcn3" }
    queryItems.append(URLQueryItem(name: "flag", value: buildConfiguration.subscriptionFlag))
    #if (os(tvOS) || os(iOS)) && !targetEnvironment(simulator)
    // The tvOS archive builds its packet tunnel core from the same revision.
    queryItems.append(URLQueryItem(name: "fc_fcn3", value: "1"))
    #endif
    components.queryItems = queryItems
    guard let url = components.url else { throw GatewayError.server("订阅链接无效") }
    var request = URLRequest(url: url)
    request.timeoutInterval = 20
    #if os(iOS)
    let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    request.setValue("FastCat/v\(version)/ios", forHTTPHeaderField: "User-Agent")
    #else
    request.setValue("FastCat 3.5.9 · Windows", forHTTPHeaderField: "User-Agent")
    #endif
    let (data, response) = try await URLSession.shared.data(for: request)
    guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode),
          let config = String(data: data, encoding: .utf8), !config.isEmpty else {
      throw GatewayError.server("订阅下载失败")
    }
    let plaintext = try FastCatSubscriptionDecoder.decode(
      config,
      configuration: buildConfiguration
    )
#if FASTCAT_NATIVE_IOS
    // Do not replace the last usable cache with a valid envelope containing no nodes.
    guard !TVSubscriptionNodes.parse(from: plaintext).isEmpty else {
      throw GatewayError.server("订阅中没有可选节点 / No selectable servers in the subscription")
    }
#endif
    do {
      try await TVSubscriptionCache.shared.write(envelope: config, token: Self.subscriptionCacheIdentity(token: token, account: account))
    } catch {
      // The verified network result remains usable when local storage is full
      // or unavailable. Never include the envelope, token or URL in this log.
      NSLog("[FastCatTV] Subscription cache write unavailable (code=%ld)", (error as NSError).code)
    }
    return plaintext
  }

  func fetchNotices(token: String) async throws -> [TVNotice] {
    let collection: TVNoticeCollection = try await sendRequest(
      path: "/user/notice/fetch", method: "GET", body: nil, authorization: token
    )
    return collection.items.filter(\.isVisible)
  }

  func fetchSubscriptionSummary(token: String) async throws -> TVSubscriptionSummary {
#if FASTCAT_NATIVE_IOS && DEBUG && targetEnvironment(simulator)
    if token == "ui-preview" { return try NativePreviewData.decode("/user/getSubscribe") }
#endif
    return try await sendRequest(
      path: "/user/getSubscribe", method: "GET", body: nil, authorization: token
    )
  }

  /// Changes the existing entitlement; does not create an order or checkout.
  /// This POST is deliberately never retried automatically.
  func startNewPeriod(token: String, preview: TVNewPeriodPreview? = nil) async throws {
    var body = ["operation_id": UUID().uuidString]
    if let resetAt = preview?.resetAt, let expiresAt = preview?.currentExpiresAt {
      body["preview_reset_at"] = String(resetAt)
      body["preview_expires_at"] = String(expiresAt)
    }
    try await sendVoidRequest(
      path: "/user/newPeriod", method: "POST",
      body: AnyEncodable(body), authorization: token,
      requireAcknowledgement: true
    )
  }

  func sendDeletionCode(token: String) async throws {
    let result: Bool = try await sendRequest(path: "/user/account/sendDeleteVerify", method: "POST", body: AnyEncodable([String:String]()), authorization: token)
    guard result else { throw GatewayError.invalidResponse }
  }
  func deleteAccount(token: String, code: String) async throws {
    guard code.range(of: "^[0-9]{6}$", options: .regularExpression) != nil else { throw GatewayError.invalidResponse }
    let result: Bool = try await sendRequest(path: "/user/account/delete", method: "POST", body: AnyEncodable(["email_code":code,"confirm":"DELETE"]), authorization:token)
    guard result else {throw GatewayError.invalidResponse}
  }

  func heartbeat(token: String) async throws -> String? {
    struct Status: Decodable { let device_policy: String? }
    let status: Status = try await sendRequest(
      path: "/user/devices/heartbeat", method: "POST",
      body: AnyEncodable([String: String]()), authorization: token
    )
    return status.device_policy
  }

#if os(iOS)
  #if FASTCAT_NATIVE_IOS
  func nativeDiagnosticRead(_ path: String, token: String) async throws -> NativeJSON {
    try await nativeUncachedRead(path, token: token)
  }
  func nativeBusinessEndpointHealth(token: String) async throws -> [NativeEndpointHealth] {
    let status = try await nativeDiagnosticRead("/user/service-status", token: token)
    return status["backends"].rows.map { row in
      let state = row["status"].text
      let http = row["status_code"].text
      return NativeEndpointHealth(
        endpoint: row["address"].text,
        elapsed: Int(row["latency_ms"].number ?? 0),
        available: ["healthy", "recovering"].contains(state),
        reason: [state, http.isEmpty ? "" : "HTTP " + http].filter { !$0.isEmpty }.joined(separator: " · ")
      )
    }
  }
  func nativeEndpointHealth(token: String) async -> [NativeEndpointHealth] {
    let alternatives = await TVRemoteConfigManager.shared.connectivityBaseURLs()
    let candidates = Array(([baseURL] + alternatives.filter { $0 != baseURL }).prefix(3))
    var results: [NativeEndpointHealth] = []
    for endpoint in candidates {
      if Task.isCancelled { break }
      let started = Date()
      do {
        let client = endpoint == baseURL ? self : GatewayClient(baseURL: endpoint)
        let _: NativeJSON = try await client.sendRequest(path: "/user/info", method: "GET", body: nil, authorization: token, timeout: 6, surfaceBusinessReason: true)
        results.append(.init(endpoint: endpoint.absoluteString, elapsed: Int(Date().timeIntervalSince(started) * 1000), available: true, reason: ""))
      } catch {
        results.append(.init(endpoint: endpoint.absoluteString, elapsed: Int(Date().timeIntervalSince(started) * 1000), available: false, reason: error.localizedDescription))
      }
    }
    return results
  }
  func nativeSnapshot(_ path: String, token: String) async -> NativeJSON? {
    guard NativeResponseCache.lifetime(path) > 0,
          let data = await NativeResponseCache.shared.snapshot(owner: token, key: baseURL.absoluteString + "|" + contentLanguage + "|" + path) else { return nil }
    return try? JSONDecoder().decode(NativeJSON.self, from: data)
  }
  #endif
  func nativeRead<T: Decodable>(_ path: String, token: String, forceRefresh: Bool = false) async throws -> T {
    try Task.checkCancellation()
#if FASTCAT_NATIVE_IOS && DEBUG && targetEnvironment(simulator)
    if token == "ui-preview" { return try NativePreviewData.decode(path) }
#endif
#if FASTCAT_NATIVE_IOS
    let key = baseURL.absoluteString + "|" + contentLanguage + "|" + path
    let data = try await NativeResponseCache.shared.read(owner: token, key: key, lifetime: NativeResponseCache.lifetime(path), forceRefresh: forceRefresh) {
      let value: NativeJSON = try await self.nativeUncachedRead(path, token: token)
      return try JSONEncoder().encode(value)
    }
    return try JSONDecoder().decode(T.self, from: data)
#else
    return try await nativeUncachedRead(path, token: token)
#endif
  }
  private func nativeUncachedRead<T: Decodable>(_ path: String, token: String) async throws -> T {
    // These legacy GET endpoints mutate state and must never be replayed.
    let canReplay = !path.hasPrefix("/user/invite/save") && !path.hasPrefix("/user/resetSecurity")
    let candidates = canReplay ? await TVRemoteConfigManager.shared.connectivityBaseURLs().filter { $0 != baseURL } : []
    let endpoints = Array(([baseURL] + candidates).prefix(3))
    for (index, endpoint) in endpoints.enumerated() {
      try Task.checkCancellation()
      do {
        let client = endpoint == baseURL ? self : GatewayClient(baseURL: endpoint)
        let value: T = try await client.sendRequest(path: path, method: "GET", body: nil, authorization: token, timeout: 8, surfaceBusinessReason: true)
        if endpoint != baseURL { await TVRemoteConfigManager.shared.useHealthyGateway(endpoint) }
        return value
      } catch where index < endpoints.count - 1 && Self.isRetryableLoginFailure(error) { continue }
    }
    throw GatewayError.invalidResponse
  }
  func nativeMutation<Body: Encodable>(_ path: String, method: String = "POST", body: Body, token: String) async throws {
#if FASTCAT_NATIVE_IOS && DEBUG && targetEnvironment(simulator)
    if token == "ui-preview" { throw GatewayError.server("布局预览不会提交操作 / No submissions in layout preview") }
#endif
    try await sendVoidRequest(path: path, method: method, body: AnyEncodable(body), authorization: token, requireAcknowledgement: true, surfaceBusinessReason: true)
#if FASTCAT_NATIVE_IOS
    await NativeResponseCache.shared.invalidate()
#endif
  }
  #if FASTCAT_NATIVE_IOS
  func nativeRedeemGiftCard(code: String, token: String) async throws {
    #if DEBUG && targetEnvironment(simulator)
    if token == "ui-preview" { throw GatewayError.server("布局预览不会提交操作 / No submissions in layout preview") }
    #endif
    let response: NativeJSON = try await sendRequest(path: "/user/redeemgiftcard", method: "POST",
      body: AnyEncodable(["giftcard": code.trimmingCharacters(in: .whitespacesAndNewlines)]), authorization: token,
      surfaceBusinessReason: true, unwrapData: false)
    let data = response["data"]
    let failed: Bool
    if case .boolean(false) = data { failed = true } else { failed = data.isNull }
    guard !failed else { throw GatewayError.server(response["message"].text.isEmpty ? "礼品卡兑换失败 / Gift card redemption failed" : response["message"].text) }
    await NativeResponseCache.shared.invalidate()
  }
  #endif

  func nativeWrite<T: Decodable, Body: Encodable>(_ path: String, body: Body, token: String) async throws -> T {
#if FASTCAT_NATIVE_IOS && DEBUG && targetEnvironment(simulator)
    if token == "ui-preview" {
      guard path == "/user/order/preview" else { throw GatewayError.server("布局预览不会提交操作 / No submissions in layout preview") }
      return try NativePreviewData.decode(path)
    }
#endif
    let value: T = try await sendRequest(path: path, method: "POST", body: AnyEncodable(body), authorization: token, surfaceBusinessReason: true)
#if FASTCAT_NATIVE_IOS
    if path != "/user/order/preview" { await NativeResponseCache.shared.invalidate() }
#endif
    return value
  }
  func nativeCheckout<T: Decodable>(body: [String: String], token: String) async throws -> T {
#if FASTCAT_NATIVE_IOS && DEBUG && targetEnvironment(simulator)
    if token == "ui-preview" { throw GatewayError.server("No submissions in layout preview") }
#endif
    return try await sendRequest(path: "/user/order/checkout", method: "POST", body: AnyEncodable(body), authorization: token, surfaceBusinessReason: true, unwrapData: false)
  }
#endif

  private func send<T: Decodable>(path: String) async throws -> T {
    try await sendRequest(path: path, method: "GET", body: nil)
  }

  private func send<T: Decodable, Body: Encodable>(path: String, method: String, body: Body) async throws -> T {
    try await sendRequest(path: path, method: method, body: AnyEncodable(body))
  }

  private func sendRequest<T: Decodable>(path: String, method: String, body: AnyEncodable?, authorization: String? = nil, timeout: TimeInterval = 20, surfaceBusinessReason: Bool = false, unwrapData: Bool = true) async throws -> T {
    var request = URLRequest(
      url: try endpointURL(path),
      cachePolicy: .reloadIgnoringLocalCacheData,
      timeoutInterval: timeout
    )
    request.httpMethod = method
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.setValue(contentLanguage, forHTTPHeaderField: "Accept-Language")
    request.setValue(contentLanguage, forHTTPHeaderField: "X-Locale")
    if let authorization, !authorization.isEmpty {
      request.setValue(authorization, forHTTPHeaderField: "Authorization")
    }
    if let body {
      request.httpBody = try JSONEncoder().encode(body)
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    }
    let (data, response) = try await performBusinessRequest(request)
    guard let http = response as? HTTPURLResponse else { throw GatewayError.invalidResponse }
    if let failure = Self.authorizationFailure(status: http.statusCode, data: data, authorization: authorization) {
      throw failure
    }
    if surfaceBusinessReason, !(200..<300).contains(http.statusCode), ![408, 429, 502, 503, 504].contains(http.statusCode), let reason = Self.businessReason(data) { throw GatewayError.server(reason) }
    if http.statusCode >= 500 || http.statusCode == 408 || http.statusCode == 429 {
      throw GatewayError.temporarilyUnavailable(http.statusCode)
    }
    guard (200..<300).contains(http.statusCode) else { throw GatewayError.server("服务暂时不可用（\(http.statusCode)）") }
    if !unwrapData { return try JSONDecoder().decode(T.self, from: data) }
    let envelope = try JSONDecoder().decode(APIEnvelope<T>.self, from: data)
    guard let value = envelope.data else { throw GatewayError.server(envelope.message ?? "请求失败") }
    return value
  }

  private func sendVoidOrEnvelope<Body: Encodable>(path: String, body: Body) async throws {
    try await sendVoidRequest(path: path, method: "POST", body: AnyEncodable(body))
  }

  private func performBusinessRequest(_ request: URLRequest) async throws -> (Data, URLResponse) {
    do {
      let result = try await URLSession.shared.data(for: request)
      if let response = result.1 as? HTTPURLResponse {
        if (200..<300).contains(response.statusCode) {
          NotificationCenter.default.post(name: Self.serviceRequestSucceeded, object: nil)
        } else if response.statusCode >= 500 {
          NotificationCenter.default.post(name: Self.serviceRequestFailed, object: nil)
        }
      }
      return result
    } catch {
      if (error as? URLError)?.code != .cancelled {
        NotificationCenter.default.post(name: Self.serviceRequestFailed, object: nil)
      }
      throw error
    }
  }

  private func sendVoidRequest(path: String, method: String, body: AnyEncodable? = nil, authorization: String? = nil, requireAcknowledgement: Bool = false, timeout: TimeInterval = 20, surfaceBusinessReason: Bool = false) async throws {
    var request = URLRequest(
      url: try endpointURL(path),
      cachePolicy: .reloadIgnoringLocalCacheData,
      timeoutInterval: timeout
    )
    request.httpMethod = method
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.setValue(contentLanguage, forHTTPHeaderField: "Accept-Language")
    request.setValue(contentLanguage, forHTTPHeaderField: "X-Locale")
    if let authorization {
      request.setValue(authorization, forHTTPHeaderField: "Authorization")
    }
    if let body {
      request.httpBody = try JSONEncoder().encode(body)
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    }
    let (data, response) = try await performBusinessRequest(request)
    guard let http = response as? HTTPURLResponse else { throw GatewayError.invalidResponse }
    if let failure = Self.authorizationFailure(status: http.statusCode, data: data, authorization: authorization) {
      throw failure
    }
    if surfaceBusinessReason, !(200..<300).contains(http.statusCode), let reason = Self.businessReason(data) { throw GatewayError.server(reason) }
    if requireAcknowledgement, path == "/user/newPeriod", [409, 422].contains(http.statusCode),
       let body = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
       let code = body["error_code"] as? String {
      let english = contentLanguage.lowercased().hasPrefix("en")
      let message: String?
      switch code {
      case "NEW_PERIOD_PREVIEW_CHANGED":
        message = english ? "Your subscription changed. Refresh and confirm again." : "套餐状态已变化，请刷新后重新确认。"
      case "NEW_PERIOD_NOT_ALLOWED":
        message = english ? "Starting the next period is unavailable." : "当前不可开启下一周期。"
      case "NEW_PERIOD_INSUFFICIENT_DURATION":
        message = english ? "Your subscription has insufficient time remaining." : "套餐剩余时长不足，无法开启下一周期。"
      case "NEW_PERIOD_USAGE_TOO_LOW":
        message = english ? "Use at least 90% of your plan data before starting the next period." : "已使用至少 90% 的套餐流量后，才能开启下一周期。"
      default:
        message = nil
      }
      if let message { throw GatewayError.server(message) }
    }
    // A server error might occur after an irreversible mutation was applied.
    if requireAcknowledgement && (http.statusCode >= 500 || http.statusCode == 408) {
      throw GatewayError.invalidResponse
    }
    guard (200..<300).contains(http.statusCode) else {
      throw GatewayError.server("服务暂时不可用（\(http.statusCode)）")
    }
    guard !data.isEmpty,
          let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
      if requireAcknowledgement { throw GatewayError.invalidResponse }
      return
    }
    if let success = object["success"] as? Bool, !success {
      throw GatewayError.server((object["message"] ?? object["msg"] ?? "请求失败") as? String ?? "请求失败")
    }
    if let code = object["code"] as? Int, code != 0, code != 200 {
      if requireAcknowledgement && (code >= 500 || code == 408) { throw GatewayError.invalidResponse }
      throw GatewayError.server((object["message"] ?? object["msg"] ?? "请求失败") as? String ?? "请求失败")
    }
    if let value = object["data"] as? Bool, !value {
      throw GatewayError.server((object["message"] ?? object["msg"] ?? "请求失败") as? String ?? "请求失败")
    }
    if requireAcknowledgement {
      let code = object["code"] as? Int
      guard object["data"] as? Bool == true || object["success"] as? Bool == true || code == 0 || code == 200 else {
        throw GatewayError.invalidResponse
      }
    }
  }

  private static func businessReason(_ data: Data) -> String? {
    guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any], let raw = (object["message"] ?? object["msg"]) as? String else { return nil }
    let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    return value.isEmpty ? nil : String(value.prefix(512))
  }

  private static func authorizationFailure(status: Int, data: Data, authorization: String?) -> GatewayError? {
    guard status == 401 || status == 403 else { return nil }
    if authorization?.isEmpty == false,
       let body = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
      if let code = body["code"] as? String, let reason = SessionRejection(rawValue: code) {
        return .sessionTerminated(reason)
      }
      let message = (body["message"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
      switch message {
      case "You are not signed in or your session has expired",
           "You are not signed in or your session has expired. Please sign in again.",
           "未登录或登录已过期，请重新登录",
           "未登录或登陆已过期":
        return .sessionTerminated(.tokenExpired)
      default: break
      }
    }
    return status == 401 ? .unauthorized : nil
  }

  /// `URL.appending(path:)` percent-encodes `?`, which turns poll_token into
  /// part of the route and makes every QR poll return 404. Preserve an already
  /// encoded query while appending only the route to the configured API base.
  private func endpointURL(_ endpoint: String) throws -> URL {
    let parts = endpoint.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
    guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
      throw GatewayError.missingBaseURL
    }
    let basePath = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    let endpointPath = String(parts[0]).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    components.path = "/" + [basePath, endpointPath].filter { !$0.isEmpty }.joined(separator: "/")
    components.percentEncodedQuery = parts.count == 2 ? String(parts[1]) : nil
    guard let url = components.url else { throw GatewayError.invalidResponse }
    return url
  }
}

private actor TVSubscriptionCache {
  static let shared = TVSubscriptionCache()

  private let fileManager = FileManager.default

  func read(token: String, configuration: TVBuildConfiguration) throws -> String? {
    let paths = try cachePaths(token: token)
    var currentError: Error?
    for url in [paths.current, paths.previous, paths.older] {
      guard fileManager.fileExists(atPath: url.path) else { continue }
      do {
        let envelope = try String(contentsOf: url, encoding: .utf8)
        let plaintext = try FastCatSubscriptionDecoder.decode(
          envelope,
          configuration: configuration
        )
        if url != paths.current {
          try? restoreFallback(from: url, paths: paths)
        }
        return plaintext
      } catch {
        currentError = currentError ?? error
      }
    }
    if let currentError { throw currentError }
    return nil
  }

  func write(envelope: String, token: String) throws {
    let paths = try cachePaths(token: token)
    try fileManager.createDirectory(
      at: paths.directory,
      withIntermediateDirectories: true
    )
    if fileManager.fileExists(atPath: paths.staging.path) {
      try fileManager.removeItem(at: paths.staging)
    }
    try Data(envelope.utf8).write(to: paths.staging, options: .atomic)
    do {
      if fileManager.fileExists(atPath: paths.older.path) {
        try fileManager.removeItem(at: paths.older)
      }
      if fileManager.fileExists(atPath: paths.previous.path) {
        try fileManager.moveItem(at: paths.previous, to: paths.older)
      }
      if fileManager.fileExists(atPath: paths.current.path) {
        try fileManager.moveItem(at: paths.current, to: paths.previous)
      }
      try fileManager.moveItem(at: paths.staging, to: paths.current)
      try? pruneOtherTokenDirectories(keeping: paths.directory)
    } catch {
      if !fileManager.fileExists(atPath: paths.current.path),
         fileManager.fileExists(atPath: paths.previous.path) {
        try? fileManager.copyItem(at: paths.previous, to: paths.current)
      }
      throw error
    }
  }

  func clearAll() {
    guard let root = try? cacheRoot(), fileManager.fileExists(atPath: root.path) else { return }
    try? fileManager.removeItem(at: root)
  }

  func clear(token: String) {
    guard let directory = try? cachePaths(token: token).directory else { return }
    try? fileManager.removeItem(at: directory)
  }

  private func restoreFallback(from fallback: URL, paths: CachePaths) throws {
    if fileManager.fileExists(atPath: paths.current.path) {
      try fileManager.removeItem(at: paths.current)
    }
    try fileManager.copyItem(at: fallback, to: paths.current)
  }

  private func pruneOtherTokenDirectories(keeping retainedDirectory: URL) throws {
    let root = try cacheRoot()
    guard fileManager.fileExists(atPath: root.path) else { return }
    let entries = try fileManager.contentsOfDirectory(
      at: root,
      includingPropertiesForKeys: [.isDirectoryKey],
      options: [.skipsHiddenFiles]
    )
    for entry in entries where entry.standardizedFileURL != retainedDirectory.standardizedFileURL {
      let values = try entry.resourceValues(forKeys: [.isDirectoryKey])
      guard values.isDirectory == true else { continue }
      try fileManager.removeItem(at: entry)
    }
  }

  private func cachePaths(token: String) throws -> CachePaths {
    let digest = SHA256.hash(data: Data(token.utf8))
      .map { String(format: "%02x", $0) }
      .joined()
    let directory = try cacheRoot().appendingPathComponent(digest, isDirectory: true)
    return CachePaths(
      directory: directory,
      current: directory.appendingPathComponent("current.fcat"),
      previous: directory.appendingPathComponent("previous.fcat"),
      older: directory.appendingPathComponent("previous-2.fcat"),
      staging: directory.appendingPathComponent("current.fcat.new")
    )
  }

  private func cacheRoot() throws -> URL {
    // tvOS local subscription data is disposable and may be evicted by the
    // system. Use its writable cache directory, not Application Support.
    let caches = try fileManager.url(
      for: .cachesDirectory,
      in: .userDomainMask,
      appropriateFor: nil,
      create: true
    )
    return caches.appendingPathComponent("FastCat/Subscriptions", isDirectory: true)
  }

  private struct CachePaths {
    let directory: URL
    let current: URL
    let previous: URL
    let older: URL
    let staging: URL
  }
}

private struct APIEnvelope<T: Decodable>: Decodable { let data: T?; let message: String? }

private struct TVNoticeCollection: Decodable {
  let items: [TVNotice]

  private enum CodingKeys: String, CodingKey { case data, notices, items, list, records }

  init(from decoder: Decoder) throws {
    if let array = try? decoder.singleValueContainer().decode([TVNotice].self) {
      items = array
      return
    }
    let values = try decoder.container(keyedBy: CodingKeys.self)
    for key in [CodingKeys.data, .notices, .items, .list, .records] {
      if let array = try? values.decode([TVNotice].self, forKey: key) {
        items = array
        return
      }
    }
    items = []
  }
}

private extension KeyedDecodingContainer {
  func flexibleInt(forKey key: Key) -> Int? {
    if let value = try? decode(Int.self, forKey: key) { return value }
    if let value = try? decode(Double.self, forKey: key) { return Int(value) }
    if let value = try? decode(String.self, forKey: key) { return Int(value) }
    return nil
  }

  func flexibleDouble(forKey key: Key) -> Double? {
    if let value = try? decode(Double.self, forKey: key) { return value }
    if let value = try? decode(Int64.self, forKey: key) { return Double(value) }
    if let value = try? decode(String.self, forKey: key) { return Double(value) }
    return nil
  }

  func flexibleBool(forKey key: Key) -> Bool? {
    if let value = try? decode(Bool.self, forKey: key) { return value }
    if let value = try? decode(Int.self, forKey: key) { return value != 0 }
    if let value = try? decode(String.self, forKey: key) {
      return ["1", "true", "yes", "on"].contains(value.lowercased())
    }
    return nil
  }
}

private struct AnyEncodable: Encodable {
  private let encodeBody: (Encoder) throws -> Void
  init(_ value: some Encodable) { encodeBody = value.encode }
  func encode(to encoder: Encoder) throws { try encodeBody(encoder) }
}

#if FASTCAT_NATIVE_IOS
/// Persisted announcement snapshots, isolated by account/language; no auth token is stored.
actor NativeNoticeRepository {
  static let shared = NativeNoticeRepository()
  private struct Item: Codable {
    let id: Int
    let title: String
    let content: String
    let visible: Bool
    let date: TimeInterval?
    init(_ value: TVNotice) {
      id = value.id; title = value.title; content = value.content
      visible = value.isVisible; date = value.createdAt
    }
    var notice: TVNotice { TVNotice(id: id, title: title, content: content, isVisible: visible, createdAt: date) }
  }
  private struct Snapshot: Codable { let items: [Item]; let fetchedAt: Date }
  private var pending: [String: Task<[TVNotice], Error>] = [:]
  private func key(_ scope: String) -> String {
    "native.notice.snapshot.v1." + Data(scope.utf8).base64EncodedString()
  }
  private func snapshot(_ scope: String) -> Snapshot? {
    guard let data = UserDefaults.standard.data(forKey: key(scope)) else { return nil }
    return try? JSONDecoder().decode(Snapshot.self, from: data)
  }
  func cached(scope: String) -> [TVNotice]? { snapshot(scope)?.items.map(\.notice) }
  func fetch(client: GatewayClient, token: String, scope: String, force: Bool = false) async throws -> [TVNotice] {
    if !force, let saved = snapshot(scope), (0..<300).contains(Date().timeIntervalSince(saved.fetchedAt)) {
      return saved.items.map(\.notice)
    }
    let requestKey = scope + "|" + token
    if let task = pending[requestKey] { return try await task.value }
    let task = Task { try await client.fetchNotices(token: token) }
    pending[requestKey] = task
    defer { pending[requestKey] = nil }
    let values = try await task.value
    let saved = Snapshot(items: values.map(Item.init), fetchedAt: Date())
    if let data = try? JSONEncoder().encode(saved) { UserDefaults.standard.set(data, forKey: key(scope)) }
    return values
  }
}

#endif

/// Verification is shared by startup, QR and password login, never by token-bearing reads.
private actor TVLoginGatewayVerification {
  static let shared = TVLoginGatewayVerification()
  private var verified: (url: URL, date: Date)?
  private var jobs: [String: Task<URL, Error>] = [:]
  func resolve(candidates: [URL], probe: @escaping @Sendable (URL) async throws -> Void) async throws -> URL {
    if let verified, candidates.contains(verified.url), (0..<60).contains(Date().timeIntervalSince(verified.date)) { return verified.url }
    let key = candidates.map(\.absoluteString).joined(separator: "|")
    if let task = jobs[key] { return try await task.value }
    let task = Task<URL, Error> {
      for candidate in candidates.prefix(3) {
        try Task.checkCancellation()
        do { try await probe(candidate); return candidate }
        catch is CancellationError { throw CancellationError() }
        catch { continue }
      }
      throw GatewayClient.GatewayError.server("登录服务暂时不可用，请检查网络后重试 / Sign-in service unavailable. Check your network and retry.")
    }
    jobs[key] = task
    defer { jobs[key] = nil }
    let url = try await task.value
    verified = (url, Date())
    return url
  }
}
