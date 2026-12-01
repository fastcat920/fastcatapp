import Cocoa
import FlutterMacOS
import ServiceManagement
import SystemConfiguration

/// Only the TUN helper is privileged. The desktop core and its control channel
/// use the same process and listener for both proxy modes.
final class MacTunService {
    static let shared = MacTunService()
    private let plistName = "com.fastcat.app.tun-helper.plist"
    private let migrationQueue = DispatchQueue(label: "com.fastcat.app.tun-migration")
    private var checkedLegacyTunnel = false // Access only on migrationQueue.

    func attach(_ messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(name: "fastcat/mac_core", binaryMessenger: messenger)
        channel.setMethodCallHandler { call, result in
            let language = call.arguments as? String ?? Locale.preferredLanguages.first ?? "en"
            let chinese = language.lowercased().hasPrefix("zh")
            switch call.method {
            case "prepareForConnection":
                self.migrationQueue.async {
                    do {
                        if !self.checkedLegacyTunnel {
                            try self.stopLegacyTunnel(chinese: chinese)
                            self.checkedLegacyTunnel = true
                        }
                        DispatchQueue.main.async { result(true) }
                    } catch {
                        DispatchQueue.main.async {
                            result(FlutterError(code: "MAC_TUN_MIGRATION", message: error.localizedDescription, details: nil))
                        }
                    }
                }
            case "available":
                guard #available(macOS 13, *) else { result(false); return }
                result(SMAppService.daemon(plistName: self.plistName).status == .enabled)
            case "authorize":
                guard #available(macOS 13, *) else {
                    result(FlutterError(code: "MAC_TUN_OS", message: chinese ? "开启 TUN 需要 macOS 13 或更高版本。" : "TUN requires macOS 13 or later.", details: nil))
                    return
                }
                self.authorize(chinese: chinese, result: result)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    @available(macOS 13, *)
    private func authorize(chinese: Bool, result: FlutterResult) {
        let app = Bundle.main.bundleURL.resolvingSymlinksInPath()
        guard app.path.hasPrefix("/Applications/") else {
            result(FlutterError(code: "MAC_TUN_LOCATION", message: chinese ? "请将快猫复制到「应用程序」，重新打开后再启用 TUN。" : "Move FastCat to Applications and reopen it before enabling TUN.", details: nil))
            return
        }
        let plist = app.appendingPathComponent("Contents/Library/LaunchDaemons/" + plistName)
        let helper = app.appendingPathComponent("Contents/MacOS/fastcatTunHelper")
        guard FileManager.default.isReadableFile(atPath: plist.path),
              FileManager.default.isExecutableFile(atPath: helper.path) else {
            result(FlutterError(code: "MAC_TUN_HELPER_MISSING", message: chinese ? "当前安装包缺少 TUN 后台服务，请重新安装完整的 macOS 版快猫。" : "The TUN helper is missing. Reinstall the full macOS build of FastCat.", details: nil))
            return
        }
        let service = SMAppService.daemon(plistName: plistName)
        func requestApproval() {
            SMAppService.openSystemSettingsLoginItems()
            result(FlutterError(code: "MAC_TUN_APPROVAL", message: chinese ? "请在「登录项与扩展」中允许快猫在后台运行，再启用 TUN。" : "Allow FastCat to run in the background in Login Items, then enable TUN again.", details: nil))
        }
        switch service.status {
        case .enabled: result(true); return
        case .requiresApproval: requestApproval(); return
        default: break
        }
        do {
            try service.register()
        } catch {
            let failure = error as NSError
            if service.status == .enabled { result(true); return }
            // Some system versions record a disallowed item and return EPERM
            // from register() before status changes to requiresApproval.
            if service.status == .requiresApproval ||
                (failure.domain == "SMAppServiceErrorDomain" && [Int(EPERM), Int(kSMErrorLaunchDeniedByUser)].contains(failure.code)) {
                requestApproval()
                return
            }
            let prefix = chinese ? "注册 TUN 后台服务失败" : "Could not register the TUN helper"
            result(FlutterError(code: "MAC_TUN_REGISTER", message: "\(prefix): \(failure.localizedDescription) (\(failure.domain) \(failure.code))", details: nil))
            return
        }
        switch service.status {
        case .enabled: result(true)
        case .requiresApproval: requestApproval()
        default:
            result(FlutterError(code: "MAC_TUN_NOT_READY", message: chinese ? "TUN 后台服务尚未就绪，请稍后重试。" : "The TUN helper is not ready yet. Try again shortly.", details: nil))
        }
    }

    /// Older builds could leave their packet provider running after the UI
    /// exited. SystemConfiguration can stop that specific VPN without adding
    /// Network Extension entitlements or creating/deleting a VPN profile.
    private func stopLegacyTunnel(chinese: Bool) throws {
        guard let bundleID = Bundle.main.bundleIdentifier,
              let prefs = SCPreferencesCreate(nil, "FastCat VPN migration" as CFString, nil),
              let services = SCPreferencesGetValue(prefs, kSCPrefNetworkServices) as? [String: [String: Any]]
        else { return }
        for (id, config) in services {
            guard let vpn = config["VPN"] as? [String: Any],
                  vpn["NEProviderBundleIdentifier"] as? String == bundleID + ".PacketTunnel",
                  let connection = SCNetworkConnectionCreateWithServiceID(nil, id as CFString, nil, nil)
            else { continue }
            switch SCNetworkConnectionGetStatus(connection) {
            case .connected, .connecting:
                guard SCNetworkConnectionStop(connection, true) else {
                    throw migrationError(chinese: chinese)
                }
            case .disconnecting: break
            default: continue
            }
            let deadline = DispatchTime.now() + .seconds(10)
            while SCNetworkConnectionGetStatus(connection) != .disconnected {
                if DispatchTime.now() >= deadline { throw migrationError(chinese: chinese) }
                Thread.sleep(forTimeInterval: 0.1)
            }
        }
    }

    private func migrationError(chinese: Bool) -> NSError {
        NSError(domain: "FastCat", code: 1, userInfo: [NSLocalizedDescriptionKey: chinese
                ? "旧版快猫的 VPN 仍在运行，请在系统设置中断开快猫 VPN 后重试。"
                : "The previous FastCat VPN is still running. Disconnect FastCat VPN in System Settings and try again."])
    }
}
