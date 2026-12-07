import Foundation

@main struct NativeDNSTests {
  static func main() throws {
    var count = 0
    func check(_ result: @autoclosure () -> Bool, _ message: String = "DNS validation failed") { precondition(result(), message); count += 1 }
    for server in ["223.5.5.5", "2001:4860:4860::8888", "1.1.1.1:5353", "[2001:4860:4860::8888]:5353", "https://Example.com/DNS/Query", "tls://8.8.8.8", "quic://dns.example.com", "udp://8.8.8.8:53", "tcp://8.8.8.8", "dhcp://en0", "system", "system://", "http://dns.example.com/query"] {
      check(NativeDNSSettings.validServer(server), server)
    }
    for server in ["", "example.com", "https://user:pass@example.com/query", "https://a..com", "https://.com", "ftp://example.com", "https://example.com:65536", "1.1.1.1:0", "1.1.1.1/path", "https://example.com/has space", "dns.example.com,OTHER"] { check(!NativeDNSSettings.validServer(server), server) }
    check(NativeDNSSettings.validServer("1.1.1.1:53", ipOnly: true))
    check(!NativeDNSSettings.validServer("https://dns.example.com", ipOnly: true))
    check(NativeDNSSettings().valid)
    var settings = NativeDNSSettings(); settings.enabled = true; settings.ipv6Traffic = false
    settings.nameservers = ["https://Example.com/DNS/Query"]; settings.fallbackServers = []
    let patched = settings.patch(["rules": ["MATCH,DIRECT"], "dns": ["fake-ip-range": "198.18.0.1/16"]])
    let dns = patched["dns"] as! [String: Any]
    check(patched["ipv6"] as? Bool == false)
    check(dns["nameserver"] as? [String] == settings.nameservers)
    check(dns["fallback"] as? [String] == [])
    check(dns["fake-ip-range"] as? String == "198.18.0.1/16")
    check(patched["rules"] as? [String] == ["MATCH,DIRECT"])
    settings.enabled = false
    check(settings.patch(["dns": ["nameserver": ["9.9.9.9"]]])["dns"] as? [String: [String]] == ["nameserver": ["9.9.9.9"]])
    let suite = "fastcat-dns-tests-" + UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    check(defaults.data(forKey: NativeDNSSettings.storageKey) == nil)
    try settings.save(defaults: defaults)
    check(NativeDNSSettings.load(defaults: defaults) == settings)
    var bad = settings; bad.nameservers = ["ftp://example.com"]
    do { try bad.save(defaults: defaults); preconditionFailure("Invalid DNS was persisted") } catch { count += 1 }
    check(NativeDNSSettings.load(defaults: defaults) == settings)
    print("Native DNS: \(count) checks passed")
  }
}
