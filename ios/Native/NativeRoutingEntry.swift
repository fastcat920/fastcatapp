import Foundation
import CryptoKit
import Network

struct NativeRoutingEntry: Codable, Identifiable, Equatable {
  enum ValidationError: Error { case invalidRules }
  var id = UUID()
  var destination: String
  var useProxy: Bool

  var normalizedDestination: String {
    rule(proxyGroup: "DIRECT").components(separatedBy: ",").prefix(2).joined(separator: ",")
  }
  func rule(proxyGroup: String) -> String {
    var value = destination.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if value.hasPrefix("+.") { value = String(value.dropFirst(2)) }
    let parts = value.components(separatedBy: "/")
    let ipv4 = IPv4Address(parts[0]); let ipv6 = IPv6Address(parts[0])
    if let data = ipv4?.rawValue ?? ipv6?.rawValue {
      let prefix = parts.count == 2 ? Int(parts[1]) ?? -1 : data.count * 8
      if (0...(data.count * 8)).contains(prefix) {
        let network = Data(data.enumerated().map { index, byte -> UInt8 in
          let bits = min(8, max(0, prefix - index * 8))
          return byte & (bits == 0 ? 0 : UInt8(truncatingIfNeeded: 0xff << (8 - bits)))
        })
        let address = ipv4 != nil ? IPv4Address(network)?.debugDescription : IPv6Address(network)?.debugDescription
        if let address { value = address + "/\(prefix)" }
      }
    }
    return NativeRoutingRules.rule(value, target: useProxy ? proxyGroup : "DIRECT")
  }
  static func valid(_ entries: [Self]) -> Bool {
    var destinations = Set<String>()
    return entries.allSatisfy {
      var value = $0.destination.trimmingCharacters(in: .whitespacesAndNewlines)
      if value.hasPrefix("+.") { value = String(value.dropFirst(2)) }
      let host = value.components(separatedBy: "/")[0]
      let address = IPv4Address(host) != nil || IPv6Address(host) != nil
      return !value.isEmpty && (address || value.contains(".")) && !value.contains("\n") && !value.contains("\r") && NativeRoutingRules.validate(value) && destinations.insert($0.normalizedDestination).inserted
    }
  }
  static func storageKey(account: String) -> String? {
    let address = account.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    guard !address.isEmpty else { return nil }
    return "native.routing.v2." + SHA256.hash(data: Data(address.utf8)).map { String(format: "%02x", $0) }.joined()
  }
  static func load(account: String, defaults: UserDefaults = .standard) -> [Self] {
    guard let key = storageKey(account: account), let data = defaults.data(forKey: key),
          let entries = try? JSONDecoder().decode([Self].self, from: data), valid(entries) else { return [] }
    return entries
  }
  static func migrateLegacy(account: String, defaults: UserDefaults = .standard) {
    guard let key = storageKey(account: account), defaults.data(forKey: key) == nil else { return }
    var entries: [Self] = []
    for (legacy, proxy) in [("native.routing.direct", false), ("native.routing.proxy", true)] {
      for destination in (defaults.string(forKey: legacy) ?? "").components(separatedBy: .newlines) {
        let item = Self(destination: destination.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), useProxy: proxy)
        if Self.valid(entries + [item]) { entries.append(item) }
      }
    }
    guard !entries.isEmpty, (try? save(entries, account: account, defaults: defaults)) != nil else { return }
    defaults.removeObject(forKey: "native.routing.direct"); defaults.removeObject(forKey: "native.routing.proxy")
  }
  static func save(_ entries: [Self], account: String, defaults: UserDefaults = .standard) throws {
    guard let key = storageKey(account: account), valid(entries) else { throw ValidationError.invalidRules }
    defaults.set(try JSONEncoder().encode(entries), forKey: key)
  }
}
