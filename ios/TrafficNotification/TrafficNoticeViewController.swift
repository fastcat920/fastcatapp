import UIKit
import UserNotifications
import UserNotificationsUI

/// The system presents the category's Disconnect action and forwards the response to FastCat.
final class TrafficNoticeViewController: UIViewController, UNNotificationContentExtension {
  private let viewer = UUID()
  private var session: UUID?
  private var presentation: TrafficNoticePresentation?
  private var heartbeat: Timer?
  private var isClosing = false
  // iOS renders the notification's icon, title, body and actions. Only reserve a
  // minimal transparent view for receiving the presentation lifecycle.
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .clear
    view.isAccessibilityElement = false
    preferredContentSize.height = 1
  }

  func didReceive(_ notification: UNNotification) {
    loadViewIfNeeded()
    let content = notification.request.content
    guard notification.request.identifier == NativeTrafficNotice.identifier,
          NativeTrafficNotice.Language.allCases.contains(where: { $0.category == content.categoryIdentifier }),
          let raw = content.userInfo[NativeTrafficNotice.sessionKey] as? String,
          let id = UUID(uuidString: raw) else { return }
    if session != id {
      stopHeartbeat()
      session = id
      presentation = nil
      if let group = Bundle.main.object(forInfoDictionaryKey: "AppGroupIdentifier") as? String,
         let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) {
        presentation = TrafficNoticePresentation(container: container, session: id)
      }
    }
    startHeartbeat()
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    isClosing = false
    startHeartbeat()
  }

  override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    isClosing = true
    stopHeartbeat()
  }

  private func startHeartbeat() {
    guard !isClosing, heartbeat == nil, let presentation else { return }
    try? presentation.renew(view: viewer)
    let timer = Timer(timeInterval: TrafficNoticePresentation.heartbeatInterval, repeats: true) { [weak self] _ in
      guard let self else { return }
      try? self.presentation?.renew(view: self.viewer)
    }
    heartbeat = timer
    RunLoop.main.add(timer, forMode: .common)
  }

  private func stopHeartbeat() {
    heartbeat?.invalidate()
    heartbeat = nil
    presentation?.close(view: viewer)
  }

  deinit {
    heartbeat?.invalidate()
    presentation?.close(view: viewer)
  }
}
