import Foundation

@_silgen_name("ClashCore_init_probe") private func probeInit(_ home: UnsafePointer<CChar>, _ config: UnsafePointer<CChar>) -> Int32
@_silgen_name("ClashCore_invoke") private func probeInvoke(_ method: UnsafePointer<CChar>, _ payload: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>?
@_silgen_name("ClashCore_free") private func probeFree(_ pointer: UnsafeMutablePointer<CChar>?)
@_silgen_name("ClashCore_shutdown") private func probeShutdown()

/// Lives in the application process, separate from PacketTunnel. It never
/// creates a VPN, changes the selected node or takes over system routing.
final class NativeLatencyProbe: @unchecked Sendable {
  static let shared = NativeLatencyProbe()
  private let queue: OperationQueue = { let q = OperationQueue(); q.maxConcurrentOperationCount = 4; return q }()
  private let lock = NSCondition()
  private var configuration: String?
  private var running = 0
  private var revision = 0

  func test(config: String, node: String, url: String, assets: URL = Bundle.main.bundleURL.appendingPathComponent("data")) async -> Int? {
    await withCheckedContinuation { continuation in
      queue.addOperation {
        guard let data = try? JSONSerialization.data(withJSONObject: ["proxy-name": node, "test-url": url, "timeout": 5000]) else { continuation.resume(returning: nil); return }
        let payload = String(decoding: data, as: UTF8.self)
        self.lock.lock()
        while self.running > 0 && self.configuration != config { self.lock.wait() }
        self.revision += 1
        do {
          if self.configuration != config {
            if self.configuration != nil { probeShutdown(); self.configuration = nil }
            let home = try FileManager.default.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("FastCat/Latency")
            try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
            for name in ["GeoIP.dat", "GeoSite.dat", "ASN.mmdb", "geoip.metadb"] {
              let destination = home.appendingPathComponent(name)
              if !FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.copyItem(at: assets.appendingPathComponent(name), to: destination)
              }
            }
            let status = home.path.withCString { h in config.withCString { probeInit(h, $0) } }
            guard status == 0 else { throw CocoaError(.executableLoad) }
            self.configuration = config
          }
          self.running += 1; self.lock.unlock()
          let pointer = "asyncTestDelay".withCString { method in payload.withCString { probeInvoke(method, $0) } }
          let response = pointer.map { Data(String(cString: $0).utf8) }; probeFree(pointer)
          let value = response.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }?["value"] as? Int
          self.lock.lock(); self.running -= 1; self.lock.broadcast()
          let revision = self.revision; self.lock.unlock()
          DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 2) {
            self.lock.lock(); defer { self.lock.unlock() }
            guard self.running == 0, self.revision == revision else { return }
            probeShutdown(); self.configuration = nil
          }
          continuation.resume(returning: value)
        } catch {
          probeShutdown(); self.configuration = nil
          self.lock.unlock(); continuation.resume(returning: nil)
        }
      }
    }
  }
}
