import Foundation

@main struct NativeRoutingTests {
  static func main() throws {
    var count = 0
    func check(_ value: @autoclosure () -> Bool) { precondition(value()); count += 1 }
    func rule(_ destination: String, proxy: Bool = false) -> NativeRoutingEntry { NativeRoutingEntry(destination: destination, useProxy: proxy) }
    check(NativeRoutingEntry.valid([rule("youtube.com"), rule("8.8.8.8"), rule("2001:db8::/32", proxy: true)]))
    for value in ["", "localhost", "https://example.com", "*.example.com", "example.com,DIRECT", "a.com\nb.com", "192.0.2.1/33", "2001:db8::/129"] { check(!NativeRoutingEntry.valid([rule(value)])) }
    for pair in [["Example.COM", " example.com "], ["+.example.com", "example.com"], ["192.0.2.1", "192.0.2.1/32"], ["192.0.2.1/24", "192.0.2.200/24"], ["2001:db8::1/64", "2001:db8::2/64"]] {
      check(!NativeRoutingEntry.valid(pair.map { rule($0) }))
    }
    check(rule("192.0.2.25/24").rule(proxyGroup: "Servers") == "IP-CIDR,192.0.2.0/24,DIRECT,no-resolve")
    check(rule("+.Example.COM", proxy: true).rule(proxyGroup: "Servers") == "DOMAIN-SUFFIX,example.com,Servers")
    let suite = "fastcat-routing-tests-" + UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    let entries = [rule("example.com", proxy: true), rule("192.0.2.2")]
    try NativeRoutingEntry.save(entries, account: "first@example.com", defaults: defaults)
    check(NativeRoutingEntry.load(account: " FIRST@example.com ", defaults: defaults) == entries)
    check(NativeRoutingEntry.load(account: "second@example.com", defaults: defaults).isEmpty)
    check(NativeRoutingEntry.load(account: "", defaults: defaults).isEmpty)
    check(NativeRoutingEntry.load(account: "first@example.com", defaults: defaults).map { $0.rule(proxyGroup: "Servers") } == ["DOMAIN-SUFFIX,example.com,Servers", "IP-CIDR,192.0.2.2/32,DIRECT,no-resolve"])
    try NativeRoutingEntry.save([], account: "first@example.com", defaults: defaults)
    check(NativeRoutingEntry.load(account: "first@example.com", defaults: defaults).isEmpty)
    defaults.set("legacy.example.com\nlegacy.example.com", forKey: "native.routing.direct")
    defaults.set("proxy.example.com", forKey: "native.routing.proxy")
    NativeRoutingEntry.migrateLegacy(account: "second@example.com", defaults: defaults)
    check(NativeRoutingEntry.load(account: "second@example.com", defaults: defaults).count == 2)
    check(defaults.string(forKey: "native.routing.direct") == nil)
    NativeRoutingEntry.migrateLegacy(account: "third@example.com", defaults: defaults)
    check(NativeRoutingEntry.load(account: "third@example.com", defaults: defaults).isEmpty)
    print("Native routing: \(count) checks passed")
  }
}
