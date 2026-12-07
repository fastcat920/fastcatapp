import Foundation
import Network

enum NativeRememberedLogin {
  static func restore(enabled: Bool, email: String, savedEmail: String?, savedPassword: String?) -> (email: String, password: String) {
    guard enabled else { return (email, "") }
    return (savedEmail.flatMap { $0.isEmpty ? nil : $0 } ?? email, savedPassword ?? "")
  }
}

enum NativeAuthRules {
  static func validEmail(_ value: String) -> Bool {
    value.trimmingCharacters(in: .whitespacesAndNewlines).range(of: "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$", options: .regularExpression) != nil
  }
  static func validCode(_ value: String) -> Bool {
    value.range(of: "^[0-9]{6}$", options: .regularExpression) != nil
  }
}

enum NativeOrderText {
  static func statusKey(_ status: Int) -> String {
    switch status {
    case 0: return "fcboardOrderStatusPending"
    case 1: return "fcboardOrderStatusOpening"
    case 2: return "fcboardOrderStatusCancelled"
    case 3: return "fcboardOrderStatusCompleted"
    case 4: return "fcboardOrderStatusOffset"
    default: return "unknown"
    }
  }
  static func periodKey(_ period: String) -> String? {
    switch period {
    case "month_price": return "fcboardMonthlyPayment"
    case "quarter_price": return "fcboardQuarterlyPayment"
    case "half_year_price": return "fcboardHalfYearlyPayment"
    case "year_price": return "fcboardYearlyPayment"
    case "two_year_price": return "fcboardTwoYearPayment"
    case "three_year_price": return "fcboardThreeYearPayment"
    case "onetime_price": return "fcboardOneTimePayment"
    case "reset_price": return "fcboardResetTraffic"
    case "deposit": return "fcboardRecharge"
    default: return nil
    }
  }
}

struct NativeDeviceState {
  let status: String
  let online: Bool
  let lastSeen: Date?
  var now = Date()
  var isActive: Bool { status == "active" }
  var isOnline: Bool { isActive && (online || lastSeen.map { $0.timeIntervalSince1970 > 0 && abs(now.timeIntervalSince($0)) <= 300 } == true) }
  static func date(_ raw: String) -> Date? {
    if let seconds = Double(raw), seconds > 0 { return Date(timeIntervalSince1970: seconds > 1e12 ? seconds / 1000 : seconds) }
    let formatter = ISO8601DateFormatter()
    if let date = formatter.date(from: raw) { return date }
    formatter.formatOptions.insert(.withFractionalSeconds)
    if let date = formatter.date(from: raw) { return date }
    let sql = DateFormatter(); sql.locale = Locale(identifier: "en_US_POSIX"); sql.dateFormat = "yyyy-MM-dd HH:mm:ss"; sql.timeZone = .current
    return sql.date(from: raw)
  }
}

/// Bounded hours keep the connection button stable even for long sessions.
enum NativeConnectionClock {
  static func format(_ elapsed: TimeInterval) -> String {
    let seconds = elapsed.isFinite ? Int(min(3_599_999, max(0, elapsed))) : 0
    return String(format: "%02d:%02d:%02d", seconds / 3600, seconds / 60 % 60, seconds % 60)
  }
}

/// All amounts remain in backend cents. total_amount already excludes balance.
struct NativeLockedOrderBill {
  let package: Double
  let due: Double
  let balance: Double
  let activity: Double
  let coupon: Double
  let member: Double
  init(total: Double, balance: Double, discount: Double, activity: Double, coupon: Double,
       surplus: Double, refund: Double, deposit: Bool, depositAmount: Double = 0,
       commission: Double = 0, planPrice: Double = 0) {
    self.due = max(0, total); self.balance = max(0, balance)
    self.activity = max(0, activity); self.coupon = max(0, coupon)
    self.member = max(0, discount - self.activity - self.coupon)
    let locked = max(0, total + balance + discount + surplus - refund)
    if deposit { self.package = depositAmount > 0 ? depositAmount : total + balance + surplus > 0 ? total + balance + surplus : max(0, commission) }
    else { self.package = locked > 0 ? locked : max(0, planPrice) }
  }
}

enum NativeReferralRules {
  static func progress(invites: Double, requiredInvites: Double, revenue: Double, requiredRevenue: Double) -> Double {
    guard [invites, requiredInvites, revenue, requiredRevenue].allSatisfy(\.isFinite) else { return 0 }
    let inviteProgress = requiredInvites <= 0 ? 1 : invites / requiredInvites
    let revenueProgress = requiredRevenue <= 0 ? 1 : revenue / requiredRevenue
    return min(1, max(0, min(inviteProgress, revenueProgress)))
  }
}

struct NativeCheckoutResponse: Decodable {
  let type: Int
  let redirect: String?
  var completed: Bool { type == -1 || type == 2 }
  private enum Keys: String, CodingKey { case type, data }
  init(from decoder: Decoder) throws {
    let root = try decoder.container(keyedBy: Keys.self)
    if let nested = try? root.nestedContainer(keyedBy: Keys.self, forKey: .data), nested.contains(.type) {
      type = try nested.decode(Int.self, forKey: .type); redirect = try? nested.decode(String.self, forKey: .data)
    } else {
      type = (try? root.decode(Int.self, forKey: .type)) ?? 0; redirect = try? root.decode(String.self, forKey: .data)
    }
  }
}

enum NativeRoutingRules {
  static func validate(_ input: String) -> Bool {
    input.components(separatedBy: .newlines).allSatisfy { row in
      let value = row.trimmingCharacters(in: .whitespacesAndNewlines)
      if value.isEmpty { return true }
      let parts = value.split(separator: "/", omittingEmptySubsequences: false)
      if parts.count <= 2, let host = parts.first {
        if IPv4Address(String(host)) != nil { return parts.count == 1 || Int(parts[1]).map { (0...32).contains($0) } == true }
        if IPv6Address(String(host)) != nil { return parts.count == 1 || Int(parts[1]).map { (0...128).contains($0) } == true }
      }
      guard !value.contains("/"), !value.allSatisfy({ $0.isNumber || $0 == "." }), value.count <= 253 else { return false }
      return value.split(separator: ".", omittingEmptySubsequences: false).allSatisfy { label in
        !label.isEmpty && label.count <= 63 && label.range(of: "^[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?$", options: .regularExpression) != nil
      }
    }
  }
  static func rule(_ value: String, target: String) -> String {
    let parts = value.split(separator: "/").map(String.init); let host = parts.first ?? value
    if IPv4Address(host) != nil { return "IP-CIDR,\(host)/\(parts.count > 1 ? parts[1] : "32"),\(target),no-resolve" }
    if IPv6Address(host) != nil { return "IP-CIDR6,\(host)/\(parts.count > 1 ? parts[1] : "128"),\(target),no-resolve" }
    return "DOMAIN-SUFFIX,\(value),\(target)"
  }
}

enum NativeMoney {
  static func symbol(_ value: String) -> String {
    let clean = value.trimmingCharacters(in: .whitespacesAndNewlines)
    return ["CNY": "¥", "RMB": "¥", "USD": "$", "EUR": "€", "GBP": "£", "HKD": "HK$", "JPY": "JP¥" ][clean.uppercased()] ?? (clean.isEmpty ? "¥" : clean)
  }
  static func cents(_ input: String, locale: Locale = .current) -> Int? {
    var raw = input.trimmingCharacters(in: .whitespacesAndNewlines)
    if let separator = locale.decimalSeparator, separator != "." { raw = raw.replacingOccurrences(of: separator, with: ".") }
    guard raw.range(of: "^[0-9]+(\\.[0-9]{1,2})?$", options: .regularExpression) != nil,
          let value = Decimal(string: raw, locale: Locale(identifier: "en_US_POSIX")), value > 0,
          value < Decimal(Int.max / 100) else { return nil }
    return NSDecimalNumber(decimal: value * 100).intValue
  }
  static func format(_ cents: Double, currency: String? = nil) -> String {
    let symbol = currency ?? UserDefaults.standard.string(forKey: "native.currency.symbol") ?? ""
    return String(format: "%.2f", cents / 100) + (symbol.isEmpty ? "" : " " + symbol)
  }
}

enum NativeBusinessRules {
  static func qrChallenge(_ input: String) -> String? {
    guard let url = URLComponents(string: input.trimmingCharacters(in: .whitespacesAndNewlines)), url.scheme == "fastcat", url.host == "login", url.path == "/qr", url.user == nil, url.password == nil,
          let items = url.queryItems?.filter({ $0.name == "challenge" }), items.count == 1,
          let id = items.first?.value, id.range(of: "^[A-Za-z0-9_-]{1,128}$", options: .regularExpression) != nil else { return nil }
    return id
  }
  static func paymentURL(_ input: String) -> URL? {
    guard let url = URL(string: input), url.scheme == "https", let host = url.host, !host.isEmpty, url.user == nil, url.password == nil else { return nil }
    return url
  }
}

enum NativeStreamingStatus: String {
  case reachable, restricted, originalsOnly, verificationRequired, uncertain, unreachable
}

enum NativeStreamingRules {
  // Keep public-service signals separate from a claim that paid content plays.
  static func classify(service: String, status: Int, body: String, finalURL: String = "") -> NativeStreamingStatus {
    guard status > 0 else { return .unreachable }
    let lower = body.lowercased(), url = finalURL.lowercased()
    if lower.contains("cf-chl-") || lower.contains("just a moment") || lower.contains("challenge-platform") { return .verificationRequired }
    if lower.contains("not available in your region") || lower.contains("not available in your country") || lower.contains("unsupported_country") || url.contains("geo-availability") || url.contains("unavailable") { return .restricted }
    if status == 403 || status == 451 { return .restricted }
    switch service {
    case "Netflix":
      if status == 404 || lower.contains("oh no!") { return .originalsOnly }
      return (200..<400).contains(status) ? .reachable : .uncertain
    case "YouTube":
      if lower.contains("www.google.cn") { return .restricted }
      return ["premiumpurchasebutton", "managesubscriptionbutton", "ad-free", "/month"].contains(where: lower.contains) ? .reachable : .uncertain
    case "Prime Video":
      if lower.range(of: "\"isservicerestricted\"\\s*:\\s*true", options: .regularExpression) != nil { return .restricted }
      return lower.contains("currentterritory") ? .reachable : .uncertain
    case "TikTok":
      if lower.contains("tiktok.com/hk/notfound") { return .restricted }
      return lower.range(of: "\"region\"\\s*:\\s*\"[a-z]{2}\"", options: .regularExpression) != nil ? .reachable : .uncertain
    default: return (200..<400).contains(status) ? .reachable : .uncertain
    }
  }
}


enum NativeConnectionSubscriptionPolicy {
  static func canReuse(age: TimeInterval?, now: TimeInterval, limit: Int64, used: Int64, expiry: TimeInterval?, reset: TimeInterval?) -> Bool {
    guard let age, age >= 0, age < 60, limit > 0, used >= 0, used < limit - limit / 10 else { return false }
    if let expiry, expiry <= now + 3600 { return false }
    return reset == nil || reset! > now + 60
  }
}

enum NativeAutomaticLatencyPolicy {
  static func shouldTest(last: Date?, now: Date = Date(), force: Bool = false) -> Bool {
    guard !force, let last else { return true }
    let age = now.timeIntervalSince(last)
    return age < 0 || age >= 120
  }
}

enum NativeDocumentDate {
  static func text(_ raw: String) -> String? {
    let raw = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !raw.isEmpty else { return nil }
    if let value = Double(raw), !value.isFinite { return "—" }
    let date: Date?
    if let value = Double(raw), value > 1e14 { date = Date(timeIntervalSince1970: value / 1e6) }
    else { date = NativeDeviceState.date(raw) }
    guard let date else { return "—" }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = "yyyy-MM-dd HH:mm"
    return formatter.string(from: date)
  }
}
