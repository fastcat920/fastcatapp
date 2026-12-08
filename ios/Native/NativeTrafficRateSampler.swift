import Foundation

/// Uses cumulative counters and elapsed monotonic time, so short bursts are
/// counted even when no packets arrive during an individual poll.
struct NativeTrafficRateSampler {
  struct Counters: Decodable, Equatable {
    let up: Int64
    let down: Int64
  }

  private struct Sample {
    let counters: Counters
    let time: TimeInterval
  }

  private let window: TimeInterval
  private let maximumGap: TimeInterval

  init(window: TimeInterval = 3, maximumGap: TimeInterval = 5) {
    self.window = window
    self.maximumGap = maximumGap
  }
  private var samples: [Sample] = []

  mutating func append(_ counters: Counters, at time: TimeInterval) -> Counters? {
    guard counters.up >= 0, counters.down >= 0, time.isFinite else { return nil }
    let current = Sample(counters: counters, time: time)
    if let last = samples.last {
      guard time > last.time else { return nil }
      if time - last.time > maximumGap || counters.up < last.counters.up || counters.down < last.counters.down {
        samples.removeAll(keepingCapacity: true)
      }
    }
    samples.append(current)

    // Keep the last sample at or before the window start as our baseline.
    while samples.count > 2 && samples[1].time <= time - window {
      samples.removeFirst()
    }
    guard let baseline = samples.first, time - baseline.time >= 0.75 else { return nil }
    let duration = time - baseline.time
    return Counters(
      up: bytesPerSecond(counters.up - baseline.counters.up, over: duration),
      down: bytesPerSecond(counters.down - baseline.counters.down, over: duration)
    )
  }

  private func bytesPerSecond(_ bytes: Int64, over duration: TimeInterval) -> Int64 {
    let rate = Double(bytes) / duration
    if rate >= Double(Int64.max) { return .max }
    return Int64(rate.rounded())
  }
}

enum NativeTrafficNotice {
  static let identifier = "com.fastcat.vpn.traffic-rate"
  static let languageKey = "fastcat.traffic-notice.locale"
  static let sessionKey = "fastcat.traffic-notice.session"
  static let disconnectAction = "fastcat.traffic-notice.disconnect"

  enum Language: String, CaseIterable {
    case chinese = "zh"
    case english = "en"

    init(locale: Locale) {
      self = locale.identifier.lowercased().hasPrefix("zh") ? .chinese : .english
    }

    var category: String { NativeTrafficNotice.identifier + "." + rawValue }
    var disconnectTitle: String { self == .chinese ? "断开连接" : "Disconnect" }

    func title(duration: String) -> String {
      self == .chinese ? "快猫 · 已连接 \(duration)" : "FastCat · Connected \(duration)"
    }
  }

  static func rate(_ bytes: Int64, locale: Locale) -> String {
    let units = ["B/s", "KB/s", "MB/s", "GB/s"]
    var value = Double(bytes)
    var unit = 0
    while value >= 1024 && unit < units.count - 1 {
      value /= 1024
      unit += 1
    }
    return value.formatted(.number.locale(locale).precision(.fractionLength(0...2)).grouping(.never)) + " " + units[unit]
  }

  static func duration(_ seconds: TimeInterval) -> String {
    let total = max(0, Int(seconds))
    return String(format: "%02d:%02d:%02d", total / 3600, total / 60 % 60, total % 60)
  }
}
