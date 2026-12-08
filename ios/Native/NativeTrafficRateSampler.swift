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

  private let window: TimeInterval = 3
  private let maximumGap: TimeInterval = 5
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
