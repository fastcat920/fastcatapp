import Foundation
import NetworkExtension

// App Group identifier shared between Runner and PacketTunnel.
// Dynamically derived from the bundle ID at runtime, so it works with both
// TrollStore (no build-time variable replacement) and TestFlight/App Store.
// setup_ios.rb also patches this as a safety net, but runtime derivation is primary.
private let kAppGroupId: String = {
  // Try Info.plist first (set by setup_ios.rb or Xcode build settings)
  if let fromPlist = Bundle.main.object(forInfoDictionaryKey: "AppGroupIdentifier") as? String,
     !fromPlist.isEmpty, !fromPlist.contains("$(") {
    return fromPlist
  }
  // Derive from bundle ID
  return "group.\(Bundle.main.bundleIdentifier ?? "com.fastcat.app")"
}()

/// User-initiated VPN manager. The app does not create or start a tunnel during
/// launch; the first connection is initiated only after the in-app data notice.
class VPNManager: NSObject {
  static let shared = VPNManager()
  static let statusDidChangeNotification = Notification.Name("fastcat.vpn.statusChanged")
  private var manager: NETunnelProviderManager?
  /// Last error message from VPN operations, readable from Dart.
  var lastError: String = ""

  /// Whether traffic routing is active (proxy/DNS settings applied).
  /// This is the user-facing "connected" state.
  private(set) var isTrafficActive = false

  /// Whether the tunnel process is running (mihomo available for IPC).
  var isTunnelRunning: Bool {
    let status = manager?.connection.status ?? .invalid
    return status == .connected || status == .connecting
  }

  var connectedSince: Date? {
    guard manager?.connection.status == .connected, isTrafficActive else { return nil }
    return manager?.connection.connectedDate
  }

  var isConnected: Bool {
    return isTrafficActive && isTunnelRunning
  }

  var statusString: String {
    switch manager?.connection.status {
    case .connected where isTrafficActive: return "connected"
    case .connecting: return "connecting"
    case .disconnecting: return "disconnecting"
    default: return "disconnected"
    }
  }

  private override init() {
    super.init()
    loadManager(createIfMissing: false, completion: nil)
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(vpnStatusDidChange),
      name: .NEVPNStatusDidChange,
      object: nil
    )
  }

  // MARK: - Manager lifecycle

  private func loadManager(
    createIfMissing: Bool,
    completion: (() -> Void)? = nil
  ) {
    NETunnelProviderManager.loadAllFromPreferences { [weak self] managers, error in
      if let error = error {
        NSLog("[VPNManager] loadAllFromPreferences error: %@", error.localizedDescription)
        self?.lastError = "loadPreferences: \(error.localizedDescription)"
      }
      let providerID = (Bundle.main.bundleIdentifier ?? "com.fastcat.app") + ".PacketTunnel"
      if let existing = managers?.first(where: { ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier == providerID }) {
        NSLog("[VPNManager] loaded existing manager")
        // Migrate older builds away from always-on behavior. This prevents an
        // idle Packet Tunnel from being restarted before a user action.
        if existing.isOnDemandEnabled || !(existing.onDemandRules?.isEmpty ?? true) {
          existing.isOnDemandEnabled = false
          existing.onDemandRules = []
          existing.saveToPreferences { saveError in
            if let saveError = saveError {
              NSLog("[VPNManager] disable on-demand error: %@", saveError.localizedDescription)
            }
          }
        }
        self?.manager = existing
        completion?()
      } else if createIfMissing {
        NSLog("[VPNManager] no existing manager, creating on user request")
        self?.createManager(completion: completion)
      } else {
        NSLog("[VPNManager] no existing manager; waiting for user connection")
        self?.manager = nil
        completion?()
      }
    }
  }

  private func createManager(completion: (() -> Void)? = nil) {
    let mgr = NETunnelProviderManager()
    let proto = NETunnelProviderProtocol()
    // Must match the PacketTunnel extension bundle ID set in build.yaml
    proto.providerBundleIdentifier = Bundle.main.bundleIdentifier! + ".PacketTunnel"
    proto.serverAddress = "FastCat"
    mgr.protocolConfiguration = proto
    mgr.localizedDescription = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "FastCat"
    mgr.isEnabled = true

    mgr.onDemandRules = []
    mgr.isOnDemandEnabled = false

    NSLog("[VPNManager] saving new manager, provider=%@", proto.providerBundleIdentifier!)
    mgr.saveToPreferences { [weak self] error in
      if let error = error {
        NSLog("[VPNManager] createManager saveToPreferences error: %@", error.localizedDescription)
        self?.lastError = "createManager: \(error.localizedDescription)"
      } else {
        NSLog("[VPNManager] createManager saveToPreferences success")
      }
      self?.manager = mgr
      completion?()
    }
  }

  // MARK: - Ensure tunnel running (idle mode)

  /// Start the tunnel in idle mode if not already running.
  /// mihomo will be initialized and available for IPC (delay tests, proxy queries)
  /// but no traffic is routed through it.
  func ensureTunnelRunning(config: String, completion: @escaping (String?) -> Void) {
    // Already running — just make sure config is up to date
    if isTunnelRunning {
      NSLog("[VPNManager] ensureTunnelRunning: tunnel already running")
      if !config.isEmpty {
        sendConfigUpdate(config, completion: completion)
      } else {
        completion(nil)
      }
      return
    }

    guard let mgr = manager else {
      NSLog("[VPNManager] ensureTunnelRunning: manager is nil, loading...")
      loadManager(createIfMissing: true) { [weak self] in
        guard self?.manager != nil else {
          let err = "Failed to load VPN manager"
          NSLog("[VPNManager] %@", err)
          self?.lastError = err
          completion(err)
          return
        }
        self?.ensureTunnelRunning(config: config, completion: completion)
      }
      return
    }

    mgr.isEnabled = true
    // Never persist profile YAML in VPN preferences.
    (mgr.protocolConfiguration as? NETunnelProviderProtocol)?
      .providerConfiguration = ["profileFormat": "FCATCFG1"]

    mgr.onDemandRules = []
    mgr.isOnDemandEnabled = false

    NSLog("[VPNManager] ensureTunnelRunning: saving preferences...")
    mgr.saveToPreferences { [weak self] error in
      if let error = error {
        let err = "saveToPreferences: \(error.localizedDescription)"
        NSLog("[VPNManager] ensureTunnelRunning %@", err)
        self?.lastError = err
        completion(err)
        return
      }
      mgr.loadFromPreferences { [weak self] loadError in
        if let loadError = loadError {
          let err = "loadFromPreferences: \(loadError.localizedDescription)"
          NSLog("[VPNManager] ensureTunnelRunning %@", err)
          self?.lastError = err
          completion(err)
          return
        }
        self?.manager = mgr
        do {
          // Start in idle mode — mihomo runs but no traffic routing
          let options: [String: NSObject] = [
            "mode": "idle" as NSObject,
            "config": config as NSObject,
          ]
          NSLog("[VPNManager] ensureTunnelRunning: starting tunnel in idle mode...")
          try mgr.connection.startVPNTunnel(options: options)
          NSLog("[VPNManager] ensureTunnelRunning: startVPNTunnel called successfully")
          completion(nil)
        } catch {
          let err = "startVPNTunnel: \(error.localizedDescription)"
          NSLog("[VPNManager] ensureTunnelRunning %@", err)
          self?.lastError = err
          completion(err)
        }
      }
    }
  }

  // MARK: - Connect / Disconnect (traffic routing toggle)

  /// Supply the decoded profile only to the active tunnel; never persist YAML.
  func connect(config: String, completion: @escaping (String?) -> Void) {
    if isTunnelRunning {
      // The subscription or mode may have changed while the tunnel was idle.
      // Reload the supplied profile before enabling traffic so reconnecting never
      // resumes a stale configuration.
      NSLog("[VPNManager] connect: tunnel running, updating config before enabling traffic")
      sendConfigUpdate(config) { [weak self] updateError in
        if let updateError {
          completion(updateError)
          return
        }
        self?.setTrafficMode(active: true) { error in
          if let error = error {
            completion(error)
          } else {
            self?.isTrafficActive = true
            self?.notifyStatusChange()
            completion(nil)
          }
        }
      }
      return
    }

    // Tunnel not running — start it with traffic enabled
    guard let mgr = manager else {
      NSLog("[VPNManager] connect: manager is nil, loading...")
      loadManager(createIfMissing: true) { [weak self] in
        guard self?.manager != nil else {
          let err = "Failed to load VPN manager"
          NSLog("[VPNManager] %@", err)
          self?.lastError = err
          completion(err)
          return
        }
        self?.connect(config: config, completion: completion)
      }
      return
    }
    mgr.isEnabled = true
    (mgr.protocolConfiguration as? NETunnelProviderProtocol)?
      .providerConfiguration = ["profileFormat": "FCATCFG1"]

    mgr.onDemandRules = []
    mgr.isOnDemandEnabled = false

    NSLog("[VPNManager] connect: saving preferences...")
    mgr.saveToPreferences { [weak self] error in
      if let error = error {
        let err = "saveToPreferences: \(error.localizedDescription)"
        NSLog("[VPNManager] connect %@", err)
        self?.lastError = err
        completion(err)
        return
      }
      NSLog("[VPNManager] connect: reloading after save...")
      mgr.loadFromPreferences { [weak self] loadError in
        if let loadError = loadError {
          let err = "loadFromPreferences: \(loadError.localizedDescription)"
          NSLog("[VPNManager] connect %@", err)
          self?.lastError = err
          completion(err)
          return
        }
        self?.manager = mgr
        do {
          // Start with traffic active
          let options: [String: NSObject] = [
            "mode": "active" as NSObject,
            "config": config as NSObject,
          ]
          NSLog("[VPNManager] connect: starting VPN tunnel (active mode)...")
          try mgr.connection.startVPNTunnel(options: options)
          self?.isTrafficActive = true
          NSLog("[VPNManager] connect: waiting for provider readiness")
          self?.waitForActiveTunnel(deadline: Date().addingTimeInterval(30), completion: completion)
        } catch {
          let err = "startVPNTunnel: \(error.localizedDescription)"
          NSLog("[VPNManager] connect %@", err)
          self?.lastError = err
          completion(err)
        }
      }
    }
  }

  private func waitForActiveTunnel(deadline: Date, completion: @escaping (String?) -> Void) {
    guard Date() < deadline else {
      lastError = message("VPN 核心未就绪，请重试", "VPN core did not become ready. Please try again.")
      manager?.connection.stopVPNTunnel()
      completion(lastError)
      return
    }
    if manager?.connection.status == .connected {
      sendClashMessage(method: "_getTrafficMode", data: nil) { [weak self] response in
        guard let self else { return }
        if response == "active" {
          self.isTrafficActive = true
          self.notifyStatusChange()
          completion(nil)
        } else {
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.waitForActiveTunnel(deadline: deadline, completion: completion)
          }
        }
      }
    } else {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
        self?.waitForActiveTunnel(deadline: deadline, completion: completion)
      }
    }
  }

  /// Fully stop the tunnel when the user disconnects.
  func disconnect(completion: @escaping (Bool) -> Void) {
    NSLog("[VPNManager] disconnect: stopping user-initiated tunnel")
    guard let mgr = manager else {
      isTrafficActive = false
      notifyStatusChange()
      completion(true)
      return
    }
    if mgr.isOnDemandEnabled || !(mgr.onDemandRules?.isEmpty ?? true) {
      mgr.isOnDemandEnabled = false
      mgr.onDemandRules = []
      mgr.saveToPreferences { saveError in
        if let saveError {
          NSLog("[VPNManager] disconnect save error: %@", saveError.localizedDescription)
        }
      }
    }
    let connection = mgr.connection
    connection.stopVPNTunnel()
    waitForTunnelStop(connection, deadline: .now() + .seconds(5), completion: completion)
  }

  private func waitForTunnelStop(
    _ connection: NEVPNConnection, deadline: DispatchTime, completion: @escaping (Bool) -> Void
  ) {
    if connection.status == .disconnected || connection.status == .invalid {
      isTrafficActive = false
      notifyStatusChange()
      completion(true)
    } else if DispatchTime.now() >= deadline {
      notifyStatusChange()
      completion(false)
    } else {
      DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(100)) {
        self.waitForTunnelStop(connection, deadline: deadline, completion: completion)
      }
    }
  }

  /// Fully stop the tunnel (kills mihomo). Used on app termination or explicit request.
  func stopTunnel(completion: @escaping (Bool) -> Void) {
    NSLog("[VPNManager] stopTunnel: fully stopping tunnel")
    // Disable on-demand so the system doesn't restart it
    if let mgr = manager {
      mgr.isOnDemandEnabled = false
      mgr.saveToPreferences { _ in }
    }
    manager?.connection.stopVPNTunnel()
    isTrafficActive = false
    notifyStatusChange()
    completion(true)
  }

  // MARK: - Traffic mode IPC

  /// Reconfigure an already-running tunnel without writing YAML to disk.
  func sendConfigUpdate(_ config: String, completion: @escaping (String?) -> Void) {
    sendClashMessage(method: "_updateConfig", data: config) { response in
      completion(TVCoreProtocol.isAcknowledged(response) ? nil : self.message(
        "配置应用未确认，请断开后重试", "Configuration was not confirmed. Disconnect and try again."))
    }
  }

  private func message(_ chinese: String, _ english: String) -> String {
    tvText(chinese, english, language: UserDefaults.standard.string(forKey: TVLanguage.preferenceKey) ?? "system")
  }

  /// Apply a Clash routing mode without reconnecting the packet tunnel.
  func updateMode(_ mode: String, completion: @escaping (String?) -> Void) {
    guard isTunnelRunning else {
      completion(message("VPN 核心尚未启动", "The VPN core is not running"))
      return
    }
    guard let data = try? JSONSerialization.data(withJSONObject: ["mode": mode]),
          let payload = String(data: data, encoding: .utf8) else {
      completion(message("代理模式参数无效", "Invalid proxy mode"))
      return
    }
    sendClashMessage(method: "updateConfig", data: payload) { response in
      completion(TVCoreProtocol.isAcknowledged(response) ? nil : self.message(
        "代理模式应用未确认", "Proxy mode change was not confirmed"))
    }
  }

  /// Select a proxy in a live Mihomo group.
  func changeProxy(groupName: String, proxyName: String, completion: @escaping (String?) -> Void) {
    guard isTunnelRunning else {
      completion(message("VPN 核心尚未启动", "The VPN core is not running"))
      return
    }
    let value = ["group-name": groupName, "proxy-name": proxyName]
    guard let data = try? JSONSerialization.data(withJSONObject: value),
          let payload = String(data: data, encoding: .utf8) else {
      completion(message("线路参数无效", "Invalid node selection"))
      return
    }
    sendClashMessage(method: "changeProxy", data: payload) { response in
      completion(TVCoreProtocol.isAcknowledged(response) ? nil : self.message(
        "线路切换未确认", "Node change was not confirmed"))
    }
  }

  /// Return Mihomo's live proxy/group graph as JSON.
  func getProxies(timeout: TimeInterval? = nil, completion: @escaping (String?) -> Void) {
    guard isTunnelRunning else {
      completion(nil)
      return
    }
    sendClashMessage(method: "getProxies", data: nil, timeout: timeout, completion: completion)
  }

  func logCommand(_ method:String) async -> String? {
    guard ["startLog","stopLog","drainLogs"].contains(method),isTunnelRunning else {return nil}
    return await withCheckedContinuation { continuation in
      sendClashMessage(method:method,data:nil) {continuation.resume(returning:$0)}
    }
  }

  func cancelStreaming(runID: String) {
    let data = try? JSONSerialization.data(withJSONObject:["run-id":runID])
    sendClashMessage(method:"cancelStreamingProbes",data:data.map{String(decoding:$0,as:UTF8.self)}) {_ in}
  }
  func streamingProbe(runID: String,node: String,url: String, method: String = "GET", body: String = "", headers: [String:String] = [:], timeout: Int = 8000, maxBodySize: Int = 262144) async -> [String:Any]? {
    let value: [String:Any] = ["run-id":runID,"proxy-name":node,"url":url,"method":method,"body":body,"headers":headers,"timeout":timeout,"max-body-size":maxBodySize]
    guard let data=try? JSONSerialization.data(withJSONObject:value) else {return nil}
    let raw: String? = await withCheckedContinuation { c in
      sendClashMessage(method:"streamingProbe",data:String(decoding:data,as:UTF8.self)) {c.resume(returning:$0)}
    }
    guard let raw,let bytes=raw.data(using:.utf8) else {return nil}
    return try? JSONSerialization.jsonObject(with:bytes) as? [String:Any]
  }

  /// Measure one proxy with the same Mihomo action used by the Android TV client.
  func testDelay(
    proxyName: String,
    testURL: String = "https://www.gstatic.com/generate_204",
    timeoutMilliseconds: Int = 5_000,
    completion: @escaping (Int?) -> Void
  ) {
    guard isTunnelRunning else {
      completion(nil)
      return
    }
    let value: [String: Any] = [
      "proxy-name": proxyName,
      "test-url": testURL,
      "timeout": timeoutMilliseconds,
    ]
    guard let data = try? JSONSerialization.data(withJSONObject: value),
          let payload = String(data: data, encoding: .utf8) else {
      completion(nil)
      return
    }
    sendClashMessage(method: "asyncTestDelay", data: payload) { response in
      guard let response,
            let responseData = response.data(using: .utf8),
            let result = try? JSONSerialization.jsonObject(with: responseData) as? [String: Any],
            let value = result["value"] as? Int else {
        completion(nil)
        return
      }
      completion(value)
    }
  }

  /// Reconcile the in-memory state with the Network Extension after app launch.
  func refreshStatus(completion: @escaping (String) -> Void) {
    loadManager(createIfMissing: false) { [weak self] in
      guard let self else {
        completion("disconnected")
        return
      }
      guard self.isTunnelRunning else {
        self.isTrafficActive = false
        self.notifyStatusChange()
        completion(self.statusString)
        return
      }
      self.sendClashMessage(method: "_getTrafficMode", data: nil) { response in
        self.isTrafficActive = response == "active"
        self.notifyStatusChange()
        completion(self.statusString)
      }
    }
  }

  /// Toggle traffic routing in the PacketTunnel extension via IPC.
  private func setTrafficMode(active: Bool, completion: @escaping (String?) -> Void) {
    let mode = active ? "active" : "idle"
    sendClashMessage(method: "_setTrafficMode", data: mode) { response in
      completion(TVCoreProtocol.isAcknowledged(response) ? nil : self.message(
        "网络设置应用未确认", "Network settings were not confirmed"))
    }
  }

  // MARK: - Clash IPC

  /// Forward a Clash operation to the running PacketTunnel extension.
  /// Missing/late responses stay nil; only explicit extension ACKs confirm writes.
  func sendClashMessage(method: String, data: String?, timeout: TimeInterval? = nil, completion: @escaping (String?) -> Void) {
    guard let session = manager?.connection as? NETunnelProviderSession else {
      NSLog("[VPNManager] sendClashMessage(%@): no session available", method)
      completion(nil)
      return
    }
    let status = manager?.connection.status ?? .invalid
    guard status == .connected else {
      NSLog("[VPNManager] sendClashMessage(%@): tunnel not running (status=%d)", method, status.rawValue)
      completion(nil)
      return
    }
    var payload: [String: Any] = ["method": method]
    if let data = data { payload["data"] = data }
    guard let encoded = try? JSONSerialization.data(withJSONObject: payload) else {
      NSLog("[VPNManager] sendClashMessage(%@): JSON encoding failed", method)
      completion(nil)
      return
    }
    let reply = TVOnceReply(completion)
    let timeout = timeout ?? (method == "_updateConfig" ? 30 : (method == "streamingProbe" ? 20 : 10))
    DispatchQueue.global().asyncAfter(deadline: .now() + timeout) { reply.finish(nil) }
    do {
      try session.sendProviderMessage(encoded) { responseData in
        guard let d = responseData else { reply.finish(nil); return }
        reply.finish(String(data: d, encoding: .utf8))
      }
    } catch {
      NSLog("[VPNManager] sendClashMessage(%@): IPC error: %@", method, error.localizedDescription)
      reply.finish(nil)
    }
  }

  // MARK: - Status notification

  @objc private func vpnStatusDidChange() {
    if !isTunnelRunning {
      isTrafficActive = false
      notifyStatusChange()
      return
    }
    if manager?.connection.status == .connecting {
      notifyStatusChange()
      return
    }
    sendClashMessage(method: "_getTrafficMode", data: nil) { [weak self] response in
      guard let self else { return }
      if response == "active" || response == "idle" {
        self.isTrafficActive = response == "active"
      }
      NSLog("[VPNManager] VPN status changed: %@ (tunnelRunning=%d, trafficActive=%d)",
            self.statusString, self.isTunnelRunning ? 1 : 0, self.isTrafficActive ? 1 : 0)
      self.notifyStatusChange()
    }
  }

  private func notifyStatusChange() {
    NotificationCenter.default.post(
      name: Self.statusDidChangeNotification,
      object: statusString
    )
  }
}

/// A separate process-local core. It never creates a VPN configuration or routes.
final class TVLatencyProbe {
  static let shared = TVLatencyProbe()
  private let queue: OperationQueue = {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 4
    return queue
  }()
  private let lock = NSCondition()
  private var config: String?
  private var running = 0
  private var cleanup: DispatchWorkItem?

  func test(config: String, proxyName: String, testURL: String, completion: @escaping (Int?, Bool) -> Void) {
    queue.addOperation {
      self.lock.lock()
      while self.running > 0 && self.config != config { self.lock.wait() }
      self.cleanup?.cancel()
      do {
        let home = try FileManager.default.url(for: .cachesDirectory, in: .userDomainMask,
          appropriateFor: nil, create: true).appendingPathComponent("FastCat/Latency", isDirectory: true)
        try TVRoutingAssets.prepare(home: home)
        let code = self.config == config ? 0 : ClashCore_init_probe(home.path, config)
        guard code == 0 else {
          self.lock.unlock()
          NSLog("[TVLatencyProbe] initialization failed code=%d", code)
          DispatchQueue.main.async { completion(nil, false) }
          return
        }
      } catch {
        self.lock.unlock()
        NSLog("[TVLatencyProbe] cache unavailable code=%ld", (error as NSError).code)
        DispatchQueue.main.async { completion(nil, false) }
        return
      }
      self.config = config
      self.running += 1
      self.lock.unlock()
      let payload: [String: Any] = ["proxy-name": proxyName,
        "test-url": testURL, "timeout": 5000]
      let data = try! JSONSerialization.data(withJSONObject: payload)
      let pointer = ClashCore_invoke("asyncTestDelay", String(data: data, encoding: .utf8)!)
      let response = pointer.map { Data(String(cString: $0).utf8) }
      ClashCore_free(pointer)
      let result = response.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
      let value = result?["value"] as? Int
      self.lock.lock()
      self.running -= 1
      self.lock.broadcast()
      let cleanup = DispatchWorkItem {
        self.lock.lock()
        defer { self.lock.unlock() }
        guard self.running == 0 else { return }
        ClashCore_shutdown()
        self.config = nil
      }
      self.cleanup = cleanup
      DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 2, execute: cleanup)
      self.lock.unlock()
      DispatchQueue.main.async { completion(value, value != nil) }
    }
  }
}
