import Foundation
import OSLog
import UserNotifications

/// Owns the single passive speed notification while this tunnel is routing packets.
final class TunnelTrafficNotification {
  private let queue = DispatchQueue(label: "fastcat.tunnel.traffic-notification", qos: .utility)
  private let center = UNUserNotificationCenter.current()
  private let logger = Logger(subsystem: "com.fastcat.app.PacketTunnel", category: "TrafficNotice")
  private let preferences: UserDefaults?
  private let container: URL?
  private var presentation: TrafficNoticePresentation?
  private var heldSamples = 0
  private var timer: DispatchSourceTimer?
  private var sampler = NativeTrafficRateSampler(window: 1)
  private var submissionPending = false
  private var sessionID: String?
  private var started: TimeInterval = 0

  init(groupIdentifier: String) {
    preferences = UserDefaults(suiteName: groupIdentifier)
    container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupIdentifier)
  }

  func start() {
    queue.sync {
      guard timer == nil else { return }
      let session = UUID()
      let id = session.uuidString
      if let container {
        if let previous = preferences?.string(forKey: NativeTrafficNotice.sessionKey),
           let previousID = UUID(uuidString: previous) {
          TrafficNoticePresentation(container: container, session: previousID).endSession()
        }
        let tracker = TrafficNoticePresentation(container: container, session: session)
        do {
          try tracker.prepare()
          presentation = tracker
        } catch {
          logger.error("Could not prepare notification presentation tracking")
        }
      }
      sessionID = id
      preferences?.set(id, forKey: NativeTrafficNotice.sessionKey)
      started = ProcessInfo.processInfo.systemUptime
      sampler = NativeTrafficRateSampler(window: 1)
      _ = measuredRate(at: started)
      let source = DispatchSource.makeTimerSource(queue: queue)
      source.schedule(deadline: .now() + 1, repeating: .seconds(1), leeway: .milliseconds(50))
      source.setEventHandler { [weak self] in self?.publish() }
      timer = source
      source.resume()
    }
  }

  func stop() {
    queue.sync {
      timer?.cancel()
      timer = nil
      if let sessionID, preferences?.string(forKey: NativeTrafficNotice.sessionKey) == sessionID {
        preferences?.removeObject(forKey: NativeTrafficNotice.sessionKey)
      }
      sessionID = nil
      presentation?.endSession()
      presentation = nil
      heldSamples = 0
      clearNotification()
    }
  }

  private func measuredRate(at time: TimeInterval) -> NativeTrafficRateSampler.Counters? {
    guard let ptr = ClashCore_invoke("getTotalTraffic", nil) else { return nil }
    defer { ClashCore_free(ptr) }
    guard let counts = try? JSONDecoder().decode(NativeTrafficRateSampler.Counters.self,
      from: Data(String(cString: ptr).utf8)) else { return nil }
    return sampler.append(counts, at: time)
  }

  private func clearNotification() {
    let identifiers = [NativeTrafficNotice.identifier]
    center.removePendingNotificationRequests(withIdentifiers: identifiers)
    center.removeDeliveredNotifications(withIdentifiers: identifiers)
  }

  private func publish() {
    guard let sessionID, timer != nil else { return }
    let now = ProcessInfo.processInfo.systemUptime
    let rate = measuredRate(at: now)
    if presentation?.hasVisibleView() == true {
      if heldSamples == 0 { logger.notice("Expanded speed notification: holding replacements") }
      heldSamples += 1
      return
    }
    if heldSamples > 0 {
      logger.notice("Resuming speed notification after \(self.heldSamples, privacy: .public) sample ticks")
      heldSamples = 0
    }
    // Keep sampling while the notification center is busy. Submit the latest reading on the next tick.
    guard !submissionPending else { return }
    let identifier = preferences?.string(forKey: NativeTrafficNotice.languageKey)
      ?? Locale.preferredLanguages.first ?? "en"
    let locale = Locale(identifier: identifier)
    let language = NativeTrafficNotice.Language(locale: locale)
    let content = UNMutableNotificationContent()
    let duration = NativeTrafficNotice.duration(now - started)
    content.title = language.title(duration: duration)
    content.categoryIdentifier = language.category
    content.threadIdentifier = NativeTrafficNotice.identifier + "." + sessionID
    content.userInfo = [NativeTrafficNotice.sessionKey: sessionID]
    if let rate {
      content.body = "↑ \(NativeTrafficNotice.rate(rate.up, locale: locale))    ↓ \(NativeTrafficNotice.rate(rate.down, locale: locale))"
    } else {
      content.body = language == .chinese ? "正在采样…" : "Measuring speed…"
    }
    content.interruptionLevel = .passive
    content.sound = nil
    let request = UNNotificationRequest(identifier: NativeTrafficNotice.identifier, content: content, trigger: nil)
    submissionPending = true
    center.add(request) { error in
      self.queue.async {
        self.submissionPending = false
        // A submitted request may finish after a stop. An active replacement session owns the identifier.
        if self.timer == nil { self.clearNotification(); return }
        if let error {
          self.logger.debug("Rate notification rejected, code \((error as NSError).code, privacy: .public)")
        }
      }
    }
  }
}
