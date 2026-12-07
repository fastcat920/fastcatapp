import Foundation
import Network

struct NativeDNSSettings: Codable, Equatable {
  static let storageKey = "native.dns.v2"
  var enabled = false
  var ipv6Traffic = true
  var ipv6Answers = true
  var mode = "fake-ip"
  var nameservers = ["https://doh.pub/dns-query", "https://dns.alidns.com/dns-query"]
  var proxyServers = ["https://dns.alidns.com/dns-query", "https://doh.pub/dns-query"]
  var defaultServers = ["223.5.5.5", "119.29.29.29", "180.76.76.76", "1.1.1.1"]
  var fallbackServers = ["tls://8.8.4.4", "tls://1.1.1.1"]

  static func load(defaults: UserDefaults = .standard) -> Self {
    if let data = defaults.data(forKey: storageKey), let saved = try? JSONDecoder().decode(Self.self, from: data) { return saved }
    var result = Self()
    result.enabled = defaults.bool(forKey: "native.dns.enabled")
    if defaults.object(forKey: "native.dns.ipv6") != nil { result.ipv6Answers = defaults.bool(forKey: "native.dns.ipv6") }
    result.mode = defaults.string(forKey: "native.dns.mode") ?? "fake-ip"
    for (key, path) in [("native.dns.servers", \Self.nameservers), ("native.dns.proxy", \Self.proxyServers), ("native.dns.default", \Self.defaultServers), ("native.dns.fallback", \Self.fallbackServers)] {
      if let raw = defaults.string(forKey: key), !raw.isEmpty { result[keyPath: path] = lines(raw) }
    }
    return result
  }
  func save(defaults: UserDefaults = .standard) throws {
    guard valid else { throw ValidationError.invalidServer }
    defaults.set(try JSONEncoder().encode(self), forKey: Self.storageKey)
  }
  enum ValidationError: Error { case invalidServer }
  var valid: Bool {
    ["fake-ip", "redir-host"].contains(mode) && (!enabled || !nameservers.isEmpty) && nameservers.allSatisfy { Self.validServer($0) } && proxyServers.allSatisfy { Self.validServer($0) } && defaultServers.allSatisfy { Self.validServer($0, ipOnly: true) } && fallbackServers.allSatisfy { Self.validServer($0) }
  }
  static func lines(_ raw: String) -> [String] { raw.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty } }
  static func validServer(_ value: String, ipOnly: Bool = false) -> Bool {
    guard !value.isEmpty, value.rangeOfCharacter(from: .whitespacesAndNewlines) == nil else { return false }
    if IPv4Address(value) != nil || IPv6Address(value) != nil { return true }
    if let endpoint = URLComponents(string: "udp://" + value), let host = endpoint.host,
       isIP(host),
       let port = endpoint.port, (1...65535).contains(port), endpoint.path.isEmpty, endpoint.query == nil, endpoint.fragment == nil, endpoint.user == nil, endpoint.password == nil { return true }
    guard !ipOnly else { return false }
    if value == "system" || value == "system://" { return true }
    guard let url = URLComponents(string: value), let scheme = url.scheme?.lowercased(),
          ["http", "https", "tls", "quic", "udp", "tcp", "dhcp"].contains(scheme), let host = url.host, !host.isEmpty, url.user == nil, url.password == nil,
          url.port.map({ (1...65535).contains($0) }) ?? true else { return false }
    return isIP(host) || (host.count <= 253 && NativeRoutingRules.validate(host))
  }
  private static func isIP(_ raw: String) -> Bool {
    let host = raw.hasPrefix("[") && raw.hasSuffix("]") ? String(raw.dropFirst().dropLast()) : raw
    return IPv4Address(host) != nil || IPv6Address(host) != nil
  }
  func patch(_ original: [String: Any]) -> [String: Any] {
    var config = original
    config["ipv6"] = ipv6Traffic
    guard enabled else { return config }
    var dns = config["dns"] as? [String: Any] ?? [:]
    dns["enable"] = true; dns["ipv6"] = ipv6Answers; dns["enhanced-mode"] = mode
    dns["nameserver"] = nameservers; dns["proxy-server-nameserver"] = proxyServers
    dns["default-nameserver"] = defaultServers; dns["fallback"] = fallbackServers
    config["dns"] = dns
    return config
  }
}
