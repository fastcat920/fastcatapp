import ActivityKit
import AppIntents
import Combine
import Foundation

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
    let connect: Bool
  }

  @Published var pending: Request?
}

@available(iOS 18, *)
struct SetFastCatVPNIntent: SetValueIntent {
  static let title: LocalizedStringResource = "FastCat VPN"
  static let openAppWhenRun = true
  static let authenticationPolicy: IntentAuthenticationPolicy = .requiresLocalDeviceAuthentication

  @Parameter(title: "Connected")
  var value: Bool

  @MainActor
  func perform() async throws -> some IntentResult {
    FastCatVPNControlRequests.shared.pending = .init(connect: value)
    return .result()
  }
}

@available(iOS 16.2, *)
struct FastCatTrafficActivity: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    let up: Int64
    let down: Int64
    var localeIdentifier: String?
    var connectedSince: Date?
  }
}
