import Foundation

enum TVLanguage {
  case simplifiedChinese, english
  static let preferenceKey = "fastcat.test.language"
  static func resolved(from _: String) -> TVLanguage { .english }
}

func tvText(_ chinese: String, _ english: String, language: String) -> String { english }

enum KeychainStore {
  private static var entries: [String: String] = [:]
  static func read(key: String) -> String? { entries[key] }
  static func write(_ value: String, key: String) { entries[key] = value }
  static func delete(key: String) { entries[key] = nil }
}

struct TVBuildConfiguration {
  let subscriptionFlag = "test"
  static func load() throws -> TVBuildConfiguration { fatalError("Unexpected configuration access") }
}

enum FastCatSubscriptionDecoder {
  static func decode(_ text: String, configuration: TVBuildConfiguration) throws -> String {
    fatalError("Unexpected subscription decryption")
  }
}

actor TVRemoteConfigManager {
  static let shared = TVRemoteConfigManager()
  func apiBaseURL() throws -> URL { URL(string: "https://fastcat-session-test.invalid/api/v1")! }
  func connectivityBaseURLs() -> [URL] { [] }
  func refreshGatewayCandidates() async throws -> [URL] { connectivityBaseURLs() }
  func useHealthyGateway(_ url: URL) {}
}

@MainActor
final class VPNManager {
  static let shared = VPNManager()
  private(set) var disconnectCount = 0
  var pendingDisconnect: ((Bool) -> Void)?

  func disconnect(completion: @escaping (Bool) -> Void) {
    precondition(pendingDisconnect == nil)
    disconnectCount += 1
    pendingDisconnect = completion
  }

  func finishDisconnect() {
    let completion = pendingDisconnect!
    pendingDisconnect = nil
    completion(true)
  }
}

final class SessionTestAPI: URLProtocol {
  static var status = 401
  static var body = "{}"
  static var expectedToken: String?

  override class func canInit(with request: URLRequest) -> Bool { true }
  override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

  override func startLoading() {
    precondition(request.url?.host == "fastcat-session-test.invalid")
    precondition(request.value(forHTTPHeaderField: "Authorization") == Self.expectedToken)
    let response = HTTPURLResponse(url: request.url!, statusCode: Self.status,
      httpVersion: nil, headerFields: ["Content-Type": "application/json"])!
    client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
    client?.urlProtocol(self, didLoad: Data(Self.body.utf8))
    client?.urlProtocolDidFinishLoading(self)
  }

  override func stopLoading() {}
}

@main
@MainActor
struct SessionAuthTests {
  static func waitUntil(_ condition: () -> Bool) async throws {
    for _ in 0..<100 {
      if condition() { return }
      try await Task.sleep(for: .milliseconds(10))
    }
    preconditionFailure("Timed out waiting for session state")
  }

  static func main() async throws {
    URLProtocol.registerClass(SessionTestAPI.self)
    defer { URLProtocol.unregisterClass(SessionTestAPI.self) }
    let token = "test-dg_" + UUID().uuidString
    let session = SessionStore()
    let vpn = VPNManager.shared
    let client = try await GatewayClient.configured()
    session.signIn(token: token, email: nil)
    let owner = session.loginIdentity!
    SessionTestAPI.expectedToken = token

    for body in ["", "<html>401</html>", #"{"code":"GATEWAY_UNAVAILABLE"}"#] {
      SessionTestAPI.body = body
      do {
        _ = try await client.heartbeat(token: token)
        preconditionFailure("Expected an unauthorized request")
      } catch let error as GatewayClient.GatewayError {
        guard case .unauthorized = error else { throw error }
        precondition(!session.handleSessionRejection(error, owner: owner))
        precondition(session.loginIdentity == owner && vpn.disconnectCount == 0)
        precondition(KeychainStore.read(key: "auth-token") == token)
      }
    }

    SessionTestAPI.expectedToken = nil
    SessionTestAPI.body = #"{"code":"TOKEN_EXPIRED"}"#
    do {
      _ = try await client.createQRSession()
      preconditionFailure("Expected an unauthorized anonymous request")
    } catch GatewayClient.GatewayError.unauthorized {}

    SessionTestAPI.expectedToken = token
    SessionTestAPI.status = 403
    SessionTestAPI.body = #"{"message":"未登录或登录已过期，请重新登录"}"#
    do {
      try await client.startNewPeriod(token: token)
      preconditionFailure("Expected explicit token expiration")
    } catch GatewayClient.GatewayError.sessionTerminated(.tokenExpired) {}

    SessionTestAPI.status = 401
    SessionTestAPI.body = #"{"code":"DEVICE_REVOKED"}"#
    let rejection: GatewayClient.GatewayError
    do {
      _ = try await client.heartbeat(token: token)
      preconditionFailure("Expected explicit device revocation")
    } catch let error as GatewayClient.GatewayError {
      guard case .sessionTerminated(.deviceRevoked) = error else { throw error }
      rejection = error
    }
    precondition(session.handleSessionRejection(rejection, owner: owner))
    precondition(session.handleSessionRejection(rejection, owner: owner))
    try await waitUntil { vpn.pendingDisconnect != nil }
    precondition(vpn.disconnectCount == 1)

    session.signIn(token: token, email: nil)
    let currentOwner = session.loginIdentity!
    precondition(currentOwner != owner)
    precondition(session.handleSessionRejection(rejection, owner: owner))
    vpn.finishDisconnect()
    await Task.yield()
    precondition(session.loginIdentity == currentOwner && vpn.disconnectCount == 1)

    precondition(session.handleSessionRejection(rejection, owner: currentOwner))
    try await waitUntil { vpn.pendingDisconnect != nil }
    vpn.finishDisconnect()
    try await waitUntil { session.errorMessage != nil }
    precondition(!session.isSignedIn && KeychainStore.read(key: "auth-token") == nil)
    precondition(session.errorMessage == "This device was removed. Please sign in again.")
    print("PASS: ordinary 401 retains login, explicit rejection signs out, stale rejection preserves the new login.")
  }
}
