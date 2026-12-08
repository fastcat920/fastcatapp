import Foundation
import NetworkExtension
#if FASTCAT_NATIVE_IOS
#elseif os(macOS)
import FlutterMacOS
#else
import Flutter
#endif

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
  private var manager: NETunnelProviderManager?
  private var connectionIdentity = UUID()
  private var managerLoadIdentity = UUID()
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

#if FASTCAT_NATIVE_IOS
  var hasEnabledConfiguration: Bool { manager?.isEnabled == true }
#endif

  var isConnected: Bool {
    return isTrafficActive && isTunnelRunning
  }

  var connectedSince: Date? { isConnected ? manager?.connection.connectedDate : nil }

  var statusString: String {
    switch manager?.connection.status {
    case .connecting: return "connecting"
    case .reasserting: return "recovering"
    case .disconnecting: return "disconnecting"
    case .connected: return isTrafficActive ? "connected" : "idle"
    default: return "disconnected"
    }
  }

  /// `startVPNTunnel` only submits a launch request.  The Packet Tunnel needs
  /// a short time to enter `.connected` and expose its IPC endpoint.  Flutter
  /// queries mihomo immediately after this callback, so reporting success too
  /// early makes a healthy tunnel look like a failed core and triggers a
  /// rollback.
  private func waitForTunnelReady(
    timeout: TimeInterval = 45,
    completion: @escaping (String?) -> Void
  ) {
    let deadline = Date().addingTimeInterval(timeout)
    var finished = false
    var observedStarting = false

    func finish(_ error: String?) {
      guard !finished else { return }
      finished = true
      completion(error)
    }

    func poll() {
      DispatchQueue.main.async {
        guard !finished else { return }
        let status = self.manager?.connection.status ?? .invalid
        if status == .connecting || status == .reasserting {
          observedStarting = true
        }
        switch status {
        case .connected:
          NSLog("[VPNManager] tunnel is connected and ready")
          finish(nil)
        case .disconnected, .invalid:
          // The status notification arrives asynchronously after the start
          // request. An initial disconnected value is not a failed launch.
          if observedStarting || Date() >= deadline {
            if #available(iOS 16.0, macOS 13.0, *) {
              self.manager?.connection.fetchLastDisconnectError { error in
                DispatchQueue.main.async {
                  finish(error?.localizedDescription ?? "VPN tunnel stopped before it became ready (status=\(status.rawValue))")
                }
              }
            } else {
              finish("VPN tunnel stopped before it became ready (status=\(status.rawValue))")
            }
          } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { poll() }
          }
        default:
          guard Date() < deadline else {
            finish("Timed out waiting for VPN tunnel readiness")
            return
          }
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            poll()
          }
        }
      }
    }

    poll()
  }

  private override init() {
    super.init()
    loadManager(createIfMissing: false, completion: nil)
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(vpnStatusDidChange(_:)),
      name: .NEVPNStatusDidChange,
      object: nil
    )
  }

  func restoreState(completion: @escaping ([String: Any]?) -> Void) {
    loadManager(createIfMissing: false) {
      let connection = self.manager?.connection
      let snapshot = {
        completion(["status": self.statusString,
                    "connectedAt": connection?.connectedDate.map { $0.timeIntervalSince1970 * 1000 } ?? 0])
      }
      guard connection?.status == .connected else {
        self.isTrafficActive = false
        snapshot()
        return
      }
      self.sendClashMessage(method: "_getTrafficMode", data: nil) { mode in
        guard let mode = mode else { completion(nil); return }
        self.isTrafficActive = mode == "active"
        snapshot()
      }
    }
  }

  // MARK: - Manager lifecycle

  private static func appManager(in managers: [NETunnelProviderManager]?) -> NETunnelProviderManager? {
    guard let appID = Bundle.main.bundleIdentifier else { return nil }
    return managers?.first {
      ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier == appID + ".PacketTunnel"
    }
  }

  private func loadManager(
    createIfMissing: Bool,
    completion: (() -> Void)? = nil
  ) {
    let request = UUID()
    managerLoadIdentity = request
    NETunnelProviderManager.loadAllFromPreferences { [weak self] managers, error in
      guard let self = self else { completion?(); return }
      guard self.managerLoadIdentity == request else { completion?(); return }
      if let error = error {
        NSLog("[VPNManager] loadAllFromPreferences error: %@", error.localizedDescription)
        self.lastError = "loadPreferences: \(error.localizedDescription)"
      }
      if let existing = Self.appManager(in: managers) {
        NSLog("[VPNManager] loaded existing manager")
        self.manager = existing
        completion?()
      } else if createIfMissing {
        NSLog("[VPNManager] no existing manager, creating on user request")
        self.createManager(completion: completion)
      } else {
        NSLog("[VPNManager] no existing manager; waiting for user connection")
        self.manager = nil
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

  private static func tunnelOptions(mode: String, config: String) -> [String: NSObject] {
    var options: [String: NSObject] = ["mode": mode as NSString, "config": config as NSString]
#if FASTCAT_NATIVE_IOS
    options["trafficRateNotice"] = true as NSNumber
#endif
    return options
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
          let options = Self.tunnelOptions(mode: "idle", config: config)
          NSLog("[VPNManager] ensureTunnelRunning: starting tunnel in idle mode...")
          try mgr.connection.startVPNTunnel(options: options)
          NSLog("[VPNManager] ensureTunnelRunning: startVPNTunnel called successfully")
          self?.waitForTunnelReady(completion: completion)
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

#if FASTCAT_NATIVE_IOS
  func activatePreparedTunnel(completion: @escaping (String?) -> Void) {
    setTrafficMode(active: true) { error in
      if error == nil {
        self.isTrafficActive = true
        self.notifyStatusChange()
      }
      completion(error)
    }
  }
#endif

  /// Supply the decoded profile only to the active tunnel; never persist YAML.
  func connect(config: String, completion: @escaping (String?) -> Void) {
    if isTunnelRunning {
      // A running extension may still hold a different profile. Never enable
      // traffic until it has acknowledged the configuration supplied by Dart.
      NSLog("[VPNManager] connect: updating running tunnel before enabling traffic")
      sendConfigUpdate(config) { [weak self] updateError in
        guard updateError == nil else {
          completion(updateError)
          return
        }
        guard let self = self else {
          completion("VPN manager unavailable")
          return
        }
        self.setTrafficMode(active: true) { error in
          if let error = error {
            completion(error)
          } else {
            self.isTrafficActive = true
            self.notifyStatusChange()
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
          let options = Self.tunnelOptions(mode: "active", config: config)
          NSLog("[VPNManager] connect: starting VPN tunnel (active mode)...")
          try mgr.connection.startVPNTunnel(options: options)
          NSLog("[VPNManager] connect: startVPNTunnel called successfully")
          self?.waitForTunnelReady { readyError in
            if let readyError = readyError {
              self?.lastError = readyError
              completion(readyError)
              return
            }
            self?.isTrafficActive = true
            self?.notifyStatusChange()
            completion(nil)
          }
        } catch {
          let err = "startVPNTunnel: \(error.localizedDescription)"
          NSLog("[VPNManager] connect %@", err)
          self?.lastError = err
          completion(err)
        }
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

#if FASTCAT_NATIVE_IOS
  /// iOS can deliver a notification action before the app has restored its VPN manager.
  func disconnectSavedTunnel(when isCurrent: @escaping () -> Bool, completion: @escaping (Bool) -> Void) {
    NETunnelProviderManager.loadAllFromPreferences { managers, error in
      DispatchQueue.main.async {
        guard error == nil, let saved = Self.appManager(in: managers), isCurrent() else {
          completion(false)
          return
        }
        self.manager = saved
        self.disconnect(completion: completion)
      }
    }
  }
#endif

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
  private func sendConfigUpdate(_ config: String, completion: @escaping (String?) -> Void) {
    IOSVPNIPC.applyProfile(config, send: sendClashMessage, completion: completion)
  }

  /// Toggle traffic routing in the PacketTunnel extension via IPC.
  private func setTrafficMode(active: Bool, completion: @escaping (String?) -> Void) {
    let mode = active ? "active" : "idle"
    sendClashMessage(method: "_setTrafficMode", data: mode) { response in
      if IOSVPNIPC.isAcknowledged(response) {
        NSLog("[VPNManager] setTrafficMode(%@) success", mode)
        completion(nil)
      } else {
        completion("VPN network settings were not acknowledged")
      }
    }
  }

  // MARK: - Clash IPC

  /// Forward a Clash operation to the running PacketTunnel extension.
  /// A missing/late reply stays nil, distinct from an explicit empty ACK.
  func sendClashMessage(method: String, data: String?, completion: @escaping (String?) -> Void) {
    guard let session = manager?.connection as? NETunnelProviderSession else {
      NSLog("[VPNManager] sendClashMessage(%@): no session available", method)
      completion(nil)
      return
    }
    let status = manager?.connection.status ?? .invalid
    guard status == .connected || status == .connecting else {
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
    let identity = connectionIdentity
    let connectedDate = session.connectedDate
    let reply = IOSVPNReply(completion)
    let timeout: Double
    if method == "streamingProbe" {
      // Allow time to return the result after the ten-second sampling window.
      timeout = 20
    } else {
      timeout = method == "_updateConfig" ? 30 : 10
    }
    DispatchQueue.global().asyncAfter(deadline: .now() + timeout) { reply.finish(nil) }
    do {
      try session.sendProviderMessage(encoded) { responseData in
        DispatchQueue.main.async {
          guard self.connectionIdentity == identity,
                self.manager?.connection === session,
                session.connectedDate == connectedDate,
                session.status == .connected,
                let d = responseData else { reply.finish(nil); return }
          reply.finish(String(data: d, encoding: .utf8))
        }
      }
    } catch {
      NSLog("[VPNManager] sendClashMessage(%@): IPC error: %@", method, error.localizedDescription)
      reply.finish(nil)
    }
  }

  // MARK: - Status notification

  @objc private func vpnStatusDidChange(_ notification: Notification) {
    guard let source = notification.object as? NEVPNConnection,
          source === manager?.connection else { return }
    if let nativeStatus = manager?.connection.status,
       nativeStatus == .disconnected || nativeStatus == .invalid {
      isTrafficActive = false
    }
    connectionIdentity = UUID()
    let status = statusString
    NSLog("[VPNManager] VPN status changed: %@ (tunnelRunning=%d, trafficActive=%d)",
          status, isTunnelRunning ? 1 : 0, isTrafficActive ? 1 : 0)
    notifyStatusChange()
  }

  private func notifyStatusChange() {
    NotificationCenter.default.post(
      name: Notification.Name("fastcat.vpn.statusChanged"),
      object: statusString
    )
  }
}

// MARK: - Foundation-only IPC acknowledgement policy
// Kept in this target's existing source file so no Xcode source membership or
// extension wire protocol changes are required. Exercised by native tests.
enum IOSVPNIPC {
  typealias Send = (String, String?, @escaping (String?) -> Void) -> Void

  static func isAcknowledged(_ response: String?) -> Bool {
    response == "" || response == "ok"
  }

  static func applyProfile(_ profile: String, send: @escaping Send,
                           completion: @escaping (String?) -> Void) {
    guard !profile.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
      completion("Missing VPN configuration")
      return
    }
    // Startup accepts raw YAML/JSON; _updateConfig expects JSON SetupParams.
    // Reuse the core parser rather than introducing a second YAML parser.
    send("getConfigContent", profile) { parsed in
      guard let parsed = parsed, let data = parsed.data(using: .utf8),
            let config = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            !config.isEmpty else {
        completion("VPN configuration could not be parsed")
        return
      }
      let payload: [String: Any] = [
        "config": config,
        "deadlineUnixMs": Int64(Date().addingTimeInterval(30).timeIntervalSince1970 * 1000),
      ]
      guard let encoded = try? JSONSerialization.data(withJSONObject: payload),
            let value = String(data: encoded, encoding: .utf8) else {
        completion("VPN configuration could not be encoded")
        return
      }
      send("_updateConfig", value) { response in
        completion(isAcknowledged(response) ? nil : "VPN configuration was not acknowledged")
      }
    }
  }
}

final class IOSVPNReply {
  private let lock = NSLock()
  private var completion: ((String?) -> Void)?

  init(_ completion: @escaping (String?) -> Void) { self.completion = completion }

  func finish(_ value: String?) {
    lock.lock()
    let callback = completion
    completion = nil
    lock.unlock()
    guard let callback = callback else { return }
    if Thread.isMainThread {
      callback(value)
    } else {
      DispatchQueue.main.async { callback(value) }
    }
  }
}

// MARK: - Status event stream handler

#if !FASTCAT_NATIVE_IOS
class VPNStatusStreamHandler: NSObject, FlutterStreamHandler {
  private var sink: FlutterEventSink?

  func onListen(withArguments _: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    NotificationCenter.default.addObserver(
      self, selector: #selector(statusChanged(_:)),
      name: Notification.Name("fastcat.vpn.statusChanged"), object: nil
    )
    events(VPNManager.shared.statusString)
    return nil
  }

  func onCancel(withArguments _: Any?) -> FlutterError? {
    NotificationCenter.default.removeObserver(self)
    sink = nil
    return nil
  }

  @objc private func statusChanged(_ n: Notification) {
    sink?(n.object as? String ?? "disconnected")
  }
}
#endif
