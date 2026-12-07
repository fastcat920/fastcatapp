import Foundation

enum NativePlanTiming {
  static func dateText(_ timestamp: TimeInterval, includeTime: Bool = false) -> String {
    let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day, .hour, .minute], from: Date(timeIntervalSince1970: timestamp))
    if includeTime { return String(format: "%04d/%02d/%02d %02d:%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0, parts.hour ?? 0, parts.minute ?? 0) }
    return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
  }
  static func daysUntil(_ timestamp: TimeInterval, now: Date = Date(), calendar: Calendar = .current) -> Int {
    calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: Date(timeIntervalSince1970: timestamp))).day ?? 0
  }
  static func resetDays(expiry: TimeInterval?, nextReset: TimeInterval?, explicitDays: Int?, now: Date = Date(), calendar: Calendar = .current) -> Int? {
    guard let expiry, expiry > now.timeIntervalSince1970 else { return nil }
    let days: Int?
    if let explicitDays, explicitDays >= 0 { days = explicitDays }
    else if let nextReset, nextReset > now.timeIntervalSince1970 { days = daysUntil(nextReset, now: now, calendar: calendar) }
    else { days = nil }
    guard let days, daysUntil(expiry, now: now, calendar: calendar) > days else { return nil }
    return days
  }
}
