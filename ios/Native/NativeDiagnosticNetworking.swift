import Foundation
import Network
import Darwin

struct NativeEndpointHealth: Sendable {
  let endpoint: String
  let elapsed: Int
  let available: Bool
  let reason: String
}

enum NativeDiagnosticNetworking {
  struct Lookup: Sendable { let ipv4: [String]; let ipv6: [String]; let milliseconds: Int; let error: String? }
  private final class Reply<T>: @unchecked Sendable {
    private let lock = NSLock()
    private var continuation: CheckedContinuation<T, Never>?
    init(_ value: CheckedContinuation<T, Never>) { continuation = value }
    func finish(_ value: T) {
      lock.lock(); let current = continuation; continuation = nil; lock.unlock()
      current?.resume(returning: value)
    }
  }
  private static let queue: OperationQueue = { let value = OperationQueue(); value.maxConcurrentOperationCount = 2; return value }()
  static func maskedPort(_ port: String) -> String {
    guard port.count > 2 else { return String(repeating: "*", count: port.count) }
    return port.prefix(1) + String(repeating: "*", count: port.count - 2) + port.suffix(1)
  }

  static func maskedEndpoint(_ host: String) -> String {
    if host.contains(":") {
      let parts = host.components(separatedBy: ":")
      return (parts.first ?? "") + ":***:***:" + (parts.last ?? "")
    }
    let parts = host.components(separatedBy: ".")
    if parts.count == 4, parts.allSatisfy({ UInt8($0) != nil }) { return parts[0] + ".***.***." + parts[3] }
    return parts.map { part in
      guard let first = part.first, let last = part.last, part.count > 1 else { return "*" }
      return part.count == 2 ? "\(first)*" : "\(first)" + String(repeating: "*", count: part.count - 2) + "\(last)"
    }.joined(separator: ".")
  }

  static func validDomain(_ value: String) -> Bool {
    !value.isEmpty && value.count <= 253 && value.split(separator: ".", omittingEmptySubsequences: false).allSatisfy {
      !$0.isEmpty && $0.count <= 63 && $0.range(of: "^[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?$", options: .regularExpression) != nil
    }
  }
  static func lookup(_ domain: String) async -> Lookup {
    guard validDomain(domain) else { return Lookup(ipv4: [], ipv6: [], milliseconds: 0, error: "Invalid domain") }
    return await withCheckedContinuation { continuation in
      let reply = Reply(continuation), started = Date()
      DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 8) { reply.finish(.init(ipv4: [], ipv6: [], milliseconds: 8000, error: "DNS timeout")) }
      queue.addOperation {
        var hints = addrinfo(); hints.ai_family = AF_UNSPEC; hints.ai_socktype = SOCK_STREAM
        var address: UnsafeMutablePointer<addrinfo>?
        let status = getaddrinfo(domain, nil, &hints, &address)
        defer { if let address { freeaddrinfo(address) } }
        var ipv4: [String] = [], ipv6: [String] = [], cursor = address
        while let entry = cursor {
          var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
          if getnameinfo(entry.pointee.ai_addr, entry.pointee.ai_addrlen, &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST) == 0 {
            let value = String(cString: host)
            if entry.pointee.ai_family == AF_INET, !ipv4.contains(value) { ipv4.append(value) }
            if entry.pointee.ai_family == AF_INET6, !ipv6.contains(value) { ipv6.append(value) }
          }
          cursor = entry.pointee.ai_next
        }
        reply.finish(.init(ipv4: ipv4, ipv6: ipv6, milliseconds: Int(Date().timeIntervalSince(started) * 1000), error: status == 0 ? nil : String(cString: gai_strerror(status))))
      }
    }
  }
  static func networkType() async -> String {
    await withCheckedContinuation { continuation in
      let reply = Reply(continuation), monitor = NWPathMonitor()
      monitor.pathUpdateHandler = { path in
        let name = path.status != .satisfied ? "Offline" : path.usesInterfaceType(.wifi) ? "Wi-Fi" : path.usesInterfaceType(.cellular) ? "Cellular" : path.usesInterfaceType(.wiredEthernet) ? "Ethernet" : "Other"
        reply.finish(name); monitor.cancel()
      }
      monitor.start(queue: DispatchQueue(label: "fastcat.diagnostic.path"))
      DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 2) { reply.finish("Unknown"); monitor.cancel() }
    }
  }
}
