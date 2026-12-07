import Foundation

@main struct NativePlanTests {
  static func main() {
    var calendar = Calendar(identifier: .gregorian); calendar.timeZone = TimeZone(secondsFromGMT: 0)!
    let now = ISO8601DateFormatter().date(from: "2026-12-05T12:00:00Z")!
    let time = now.timeIntervalSince1970; var count = 0
    func check(_ value: @autoclosure () -> Bool) { precondition(value()); count += 1 }
    check(NativePlanTiming.daysUntil(time + 86400, now: now, calendar: calendar) == 1)
    check(NativePlanTiming.daysUntil(time + 3600, now: now, calendar: calendar) == 0)
    check(NativePlanTiming.daysUntil(time - 86400, now: now, calendar: calendar) == -1)
    func reset(_ expiry: TimeInterval?, _ next: TimeInterval?, _ days: Int?) -> Int? {
      NativePlanTiming.resetDays(expiry: expiry, nextReset: next, explicitDays: days, now: now, calendar: calendar)
    }
    check(reset(nil, time + 86400, 1) == nil)
    check(reset(time - 1, time + 86400, 1) == nil)
    check(reset(time + 86400 * 30, nil, 0) == 0)
    check(reset(time + 86400 * 30, nil, 5) == 5)
    check(reset(time + 86400 * 5, nil, 5) == nil)
    check(reset(time + 86400 * 5, nil, 10) == nil)
    check(reset(time + 86400 * 30, time + 86400 * 5, nil) == 5)
    check(reset(time + 86400 * 30, time - 1, nil) == nil)
    check(reset(time + 86400 * 30, nil, nil) == nil)
    print("Native plan timing: \(count) checks passed")
  }
}
