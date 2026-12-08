import ActivityKit
import AppIntents
import Combine
import Foundation
import NetworkExtension
import WidgetKit

enum FastCatQuickConnectProfile {
  private static var preferences: UserDefaults? { UserDefaults(suiteName: "group.com.fastcat.app") }
  static var generation: Int { preferences?.integer(forKey: "fastcat.quick-connect.generation") ?? 0 }
  enum Failure: LocalizedError {
    case requiresApp
    case notReady
    var errorDescription: String? {
      switch self {
      case .requiresApp:
        return NSLocalizedString("Open FastCat and connect once to enable quick connection.", comment: "VPN quick control missing configuration")
      case .notReady:
        return NSLocalizedString("VPN did not acknowledge the connection request. Open FastCat to retry.", comment: "VPN quick control failed")
      }
    }
  }
  private static var url: URL? {
    FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.fastcat.app")?
      .appendingPathComponent("quick-connect-profile.json")
  }

  static func removeLegacySnapshot() {
    if let url { try? FileManager.default.removeItem(at: url) }
  }

  static func clear() {
    preferences?.set(generation &+ 1, forKey: "fastcat.quick-connect.generation")
    removeLegacySnapshot()
  }
}

enum FastCatVPNSystemState {
  static let kind = "FastCatVPNControl"
  private static let key = "fastcat.system-control.connected"
  private static var preferences: UserDefaults? { UserDefaults(suiteName: "group.com.fastcat.app") }

  static var connected: Bool { preferences?.bool(forKey: key) ?? false }

  static func update(connected: Bool) {
    preferences?.set(connected, forKey: key)
  }
}

@MainActor
final class FastCatVPNControlRequests: ObservableObject {
  static let shared = FastCatVPNControlRequests()

  struct Request: Equatable {
    let id = UUID()
    let expiresAt = Date().addingTimeInterval(300)
    let connect: Bool
  }

  @Published var pending: Request?
}

@available(iOS 18, *)
struct SetFastCatVPNIntent: SetValueIntent, LiveActivityIntent {
  static let title: LocalizedStringResource = "FastCat VPN"
  static let openAppWhenRun = false
  static let authenticationPolicy: IntentAuthenticationPolicy = .requiresLocalDeviceAuthentication

  @available(iOS 26, *)
  static var supportedModes: IntentModes { [.background, .foreground(.dynamic)] }

  @Parameter(title: "Connected")
  var value: Bool

  @MainActor
  func perform() async throws -> some IntentResult {
    try await apply()
    return .result()
  }

  @MainActor
  private func apply() async throws {
#if FASTCAT_NATIVE_IOS
    defer { ControlCenter.shared.reloadControls(ofKind: FastCatVPNSystemState.kind) }
    let vpn = VPNManager.shared
    let state: [String: Any]? = await withCheckedContinuation { next in
      vpn.restoreState { next.resume(returning: $0) }
    }
    guard state != nil else { throw FastCatQuickConnectProfile.Failure.notReady }
    if value {
      if !vpn.isConnected {
        do { try await startFromSubscription(vpn) }
        catch FastCatQuickConnectProfile.Failure.requiresApp {
          if #available(iOS 26, *) {
            try await continueInForeground("Open FastCat to finish VPN setup.")
          } else {
            try await requestToContinueInForeground("Open FastCat to finish VPN setup.")
          }
          FastCatVPNControlRequests.shared.pending = .init(connect: true)
          return
        }
      }
    } else {
      FastCatVPNControlRequests.shared.pending = nil
      NativeVPNConnection.cancelPending()
      let stopped = await withCheckedContinuation { next in vpn.disconnect { next.resume(returning: $0) } }
      guard stopped else { throw FastCatQuickConnectProfile.Failure.notReady }
    }
    NativeTrafficActivity.publishConnection(vpn.isConnected)
#else
    throw FastCatQuickConnectProfile.Failure.requiresApp
#endif
  }

#if FASTCAT_NATIVE_IOS
  @MainActor
  private func startFromSubscription(_ vpn: VPNManager) async throws {
    let defaults = UserDefaults.standard
    guard defaults.bool(forKey: "fastcat.native-ios.privacy-accepted"), vpn.hasEnabledConfiguration,
          let token = KeychainStore.read(key: "auth-token"), !token.isEmpty else {
      throw FastCatQuickConnectProfile.Failure.requiresApp
    }
    let revision = NativeVPNConnection.revision
    let generation = FastCatQuickConnectProfile.generation
    let account = KeychainStore.read(key: "account-email")
    guard let profile = try? await GatewayClient.cachedSubscription(token: token, account: account) else {
      throw FastCatQuickConnectProfile.Failure.requiresApp
    }
    let nodes = TVSubscriptionNodes.parse(from: profile)
    let selected = defaults.string(forKey: "fastcat.native-ios.selected-node")
    guard let node = nodes.first(where: { $0.name == selected }) ?? nodes.first else {
      throw FastCatQuickConnectProfile.Failure.requiresApp
    }
    let language = defaults.string(forKey: "fastcat.native-ios.language") ?? "system"
    let plan: TVSubscriptionSummary
    do {
      plan = try await NativeVPNConnection.fetchPlan(token: token, seconds: 5)
    } catch GatewayClient.GatewayError.sessionTerminated, GatewayClient.GatewayError.unauthorized {
      throw FastCatQuickConnectProfile.Failure.requiresApp
    } catch {
      // Reuse only a recent account-scoped plan when the verification endpoint is offline.
      await NativeResponseCache.shared.bind(owner: token, account: account ?? "")
      guard let client = try? await GatewayClient.configured(),
            let snapshot = await client.nativeSnapshot("/user/getSubscribe", token: token),
            let data = try? JSONEncoder().encode(snapshot),
            let saved = try? JSONDecoder().decode(TVSubscriptionSummary.self, from: data) else {
        throw FastCatQuickConnectProfile.Failure.requiresApp
      }
      plan = saved
    }
    try NativeVPNConnection.validate(plan) { tvText($0, $1, language: language) }
    try await NativeVPNConnection.connect(profile: profile, token: token, account: account ?? "",
      selected: node.name, mode: defaults.string(forKey: "fastcat.native-ios.mode") ?? "rule",
      language: language, checkOwner: {
        try Task.checkCancellation()
        guard revision == NativeVPNConnection.revision, generation == FastCatQuickConnectProfile.generation, KeychainStore.read(key: "auth-token") == token
          else { throw CancellationError() }
      })
  }
#endif
}

#if FASTCAT_NATIVE_IOS
@available(iOS 18, *)
extension SetFastCatVPNIntent: ForegroundContinuableIntent {}
#endif

@available(iOS 16.2, *)
struct FastCatTrafficActivity: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    let up: Int64
    let down: Int64
    var localeIdentifier: String?
    var connectedSince: Date?
  }
}
