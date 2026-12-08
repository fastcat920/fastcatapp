import ActivityKit
import Foundation
import UIKit
import UserNotifications
import WidgetKit

@MainActor
enum NativeTrafficActivity {
  static func registerNotificationActions() {
    UNUserNotificationCenter.current().getNotificationCategories { existing in
      let categories = NativeTrafficNotice.Language.allCases.map { language in
        let action = UNNotificationAction(identifier: NativeTrafficNotice.disconnectAction,
          title: language.disconnectTitle, options: [.authenticationRequired], icon: .init(systemImageName: "power"))
        return UNNotificationCategory(identifier: language.category, actions: [action], intentIdentifiers: [])
      }
      let identifiers = Set(categories.map(\.identifier))
      let others = existing.filter { !identifiers.contains($0.identifier) }
      UNUserNotificationCenter.current().setNotificationCategories(Set(others).union(categories))
    }
  }

  static func disconnectFromNotification(sessionID: String) async {
    let group = UserDefaults(suiteName: "group." + (Bundle.main.bundleIdentifier ?? "com.fastcat.app"))
    let vpn = VPNManager.shared
    let stopped = await withCheckedContinuation { next in
      vpn.disconnectSavedTunnel(when: {
        // A long-pressed notification from an earlier connection must not stop a new session.
        guard group?.string(forKey: NativeTrafficNotice.sessionKey) == sessionID else { return false }
        FastCatVPNControlRequests.shared.pending = nil
        NativeVPNConnection.cancelPending()
        return true
      }) { next.resume(returning: $0) }
    }
    if stopped {
      publishConnection(vpn.isConnected)
      NativeActivityLog.shared.append("VPN disconnected from traffic notification")
    }
  }

  static func publishConnection(_ connected: Bool) {
    FastCatVPNSystemState.update(connected: connected)
    if #available(iOS 18, *) {
      ControlCenter.shared.reloadControls(ofKind: FastCatVPNSystemState.kind)
    }
  }

  static func syncNotification(status: String, language: String) async {
    let group = UserDefaults(suiteName: "group." + (Bundle.main.bundleIdentifier ?? "com.fastcat.app"))
    group?.set(TVLanguage.resolved(from: language).locale.identifier, forKey: NativeTrafficNotice.languageKey)
    if #available(iOS 16.2, *) {
      for activity in Activity<FastCatTrafficActivity>.activities {
        await activity.end(nil, dismissalPolicy: .immediate)
      }
    }
    guard !Task.isCancelled else { return }
    let center = UNUserNotificationCenter.current()
    if status == "idle" || status == "disconnected" {
      center.removeDeliveredNotifications(withIdentifiers: [NativeTrafficNotice.identifier])
    } else if status == "connected", UIApplication.shared.applicationState == .active {
      let settings = await center.notificationSettings()
      if settings.authorizationStatus == .notDetermined, !Task.isCancelled {
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
      }
    }
  }
}
