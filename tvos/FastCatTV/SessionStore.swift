import Combine
import Foundation

@MainActor
final class SessionStore: ObservableObject {
  struct LoginIdentity: Equatable {
    let token: String
    fileprivate let generation: Int
  }

  @Published private(set) var token: String?
  @Published private(set) var email: String?
  @Published var errorMessage: String?
  private var generation = 0
  private var terminating: LoginIdentity?

  var isSignedIn: Bool { token?.isEmpty == false }
  var loginIdentity: LoginIdentity? {
    guard let token, !token.isEmpty else { return nil }
    return LoginIdentity(token: token, generation: generation)
  }

  func restore() async {
#if FASTCAT_NATIVE_IOS
    FastCatQuickConnectProfile.removeLegacySnapshot()
#endif
    advanceLoginIdentity()
#if DEBUG && os(iOS) && targetEnvironment(simulator)
    if ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] != nil {
      token = ProcessInfo.processInfo.environment["FASTCAT_UI_SCENARIO"] == "login" ? nil : "ui-preview"
      email = token == nil ? nil : "preview@example.com"
      return
    }
#endif
#if DEBUG && os(tvOS)
    if ProcessInfo.processInfo.arguments.contains("-FastCatPreviewHome")
      || ProcessInfo.processInfo.environment["FASTCAT_PREVIEW_HOME"] == "1" {
      token = "preview-token"
      email = "preview@fastcat.tv"
      return
    }
#endif
    token = KeychainStore.read(key: "auth-token")
    email = KeychainStore.read(key: "account-email")
  }

  func signIn(token: String, email: String?) {
#if FASTCAT_NATIVE_IOS
    FastCatQuickConnectProfile.clear()
    NativeSupportNotifications.shared.endSession(email: self.email)
#endif
    advanceLoginIdentity()
#if FASTCAT_NATIVE_IOS
    let saveStatus = KeychainStore.write(token, key: "auth-token")
#else
    KeychainStore.write(token, key: "auth-token")
#endif
    if let email, !email.isEmpty { KeychainStore.write(email, key: "account-email") }
    self.token = token
    self.email = email
    errorMessage = nil
#if FASTCAT_NATIVE_IOS
    NativeActivityLog.shared.append("Session credential storage status: \(saveStatus)")
#endif
  }

  func signOut() {
#if FASTCAT_NATIVE_IOS
    FastCatQuickConnectProfile.clear()
    Task { await NativeResponseCache.shared.invalidate() }
    NativeSupportNotifications.shared.unregister(email: email)
#endif
    advanceLoginIdentity()
    KeychainStore.delete(key: "auth-token")
    KeychainStore.delete(key: "account-email")
    token = nil
    email = nil
    errorMessage = nil
  }

  private func advanceLoginIdentity() {
    generation &+= 1
    terminating = nil
  }

  /// Only an authenticated request from this login can revoke it. Keep the
  /// same check across asynchronous VPN and subscription-cache cleanup.
  func handleSessionRejection(_ error: Error, owner: LoginIdentity) -> Bool {
    guard case GatewayClient.GatewayError.sessionTerminated(let reason) = error else { return false }
    guard loginIdentity == owner, terminating != owner else { return true }
    terminating = owner
    Task { @MainActor in
      guard loginIdentity == owner else { return }
      await withCheckedContinuation { continuation in
        VPNManager.shared.disconnect { _ in continuation.resume() }
      }
      guard loginIdentity == owner else { return }
      await GatewayClient.clearCachedSubscription(token: owner.token)
      guard loginIdentity == owner else { return }
      let language = UserDefaults.standard.string(forKey: TVLanguage.preferenceKey) ?? "system"
      signOut()
      errorMessage = reason.message(language: language)
    }
    return true
  }

  /// Keep device leases and revocation behavior in sync with the Flutter client.
  func maintainSession() async {
    guard let owner = loginIdentity, owner.token.contains("dg_") else { return }
    var failures = 0
    var strict = false
    while !Task.isCancelled && loginIdentity == owner {
      do {
        let client = try await GatewayClient.configured()
        let policy = try await client.heartbeat(token: owner.token)
        guard !Task.isCancelled, loginIdentity == owner else { return }
        strict = policy == "strict"
        failures = 0
      } catch {
        guard !Task.isCancelled, loginIdentity == owner else { return }
        if handleSessionRejection(error, owner: owner) { return }
        failures += 1
      }
      let seconds = strict ? (failures == 0 ? Int.random(in: 120...300) : 600)
        : (failures == 0 ? Int.random(in: 20...30) : min(120, 60 * failures))
      do { try await Task.sleep(nanoseconds: UInt64(seconds) * 1_000_000_000) } catch { return }
    }
  }
}
