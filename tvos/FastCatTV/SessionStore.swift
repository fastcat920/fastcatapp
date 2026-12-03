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
    advanceLoginIdentity()
#if DEBUG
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
    advanceLoginIdentity()
    KeychainStore.write(token, key: "auth-token")
    if let email, !email.isEmpty { KeychainStore.write(email, key: "account-email") }
    self.token = token
    self.email = email
    errorMessage = nil
  }

  func signOut() {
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
      do { try await Task.sleep(for: .seconds(seconds)) } catch { return }
    }
  }
}
