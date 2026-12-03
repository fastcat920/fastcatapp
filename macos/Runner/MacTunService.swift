import Cocoa
import FlutterMacOS
import Security
import ServiceManagement
import SystemConfiguration

/// Only the TUN helper is privileged. The desktop core and its control channel
/// use the same process and listener for both proxy modes.
final class MacTunService {
    static let shared = MacTunService()
    private static let label = "com.fastcat.app.tun-helper"
    private static let installed = "/Library/PrivilegedHelperTools/" + label
    private static let plist = "/Library/LaunchDaemons/" + label + ".plist"
    private static let socket = "/var/run/" + label + ".sock"
    private let installQueue = DispatchQueue(label: "com.fastcat.app.tun-install")
    private var authorizationResult: FlutterResult? // main thread only
    private var approvalObserver: NSObjectProtocol? // main thread only
    private var approvalRequest: UUID?
    private var checkingApproval = false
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
                self.installQueue.async {
                    let ready = self.state() == .ready
                    DispatchQueue.main.async { result(ready) }
                }
            case "authorize", "authorizeForRepair":
                guard #available(macOS 13, *) else {
                    result(FlutterError(code: "MAC_TUN_OS", message: chinese ? "开启 TUN 需要 macOS 13 或更高版本。" : "TUN requires macOS 13 or later.", details: nil))
                    return
                }
                self.authorize(
                    chinese: chinese, resumeAfterApproval: call.method == "authorize", result: result
                )
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    private enum InstallationState { case ready, install, approval, conflict, unavailable }

    private var bundledHelper: URL {
        Bundle.main.bundleURL.resolvingSymlinksInPath().appendingPathComponent("Contents/MacOS/fastcatTunHelper")
    }

    // Keep this in sync with the requirement checked on the root-owned staged copy.
    private static let requirement = #"anchor apple generic and identifier "com.fastcat.app.tun-helper" and certificate leaf[subject.OU] = "995AQ265K2" and certificate leaf[field.1.2.840.113635.100.6.1.13] exists and !(entitlement["com.apple.security.get-task-allow"] exists)"#

    private func trustedHelper(_ path: String) -> Bool {
        var code: SecStaticCode?
        var requirement: SecRequirement?
        return SecStaticCodeCreateWithPath(URL(fileURLWithPath: path) as CFURL, [], &code) == errSecSuccess
            && SecRequirementCreateWithString(Self.requirement as CFString, [], &requirement) == errSecSuccess
            && code.map {
                SecStaticCodeCheckValidity($0, SecCSFlags(rawValue: kSecCSStrictValidate | kSecCSCheckAllArchitectures), requirement) == errSecSuccess
            } == true
    }

    private func rootOwned(_ path: String, type: mode_t, readOnly: Bool) -> Bool {
        var info = stat()
        return lstat(path, &info) == 0 && info.st_uid == 0
            && info.st_mode & S_IFMT == type && (!readOnly || info.st_mode & 0o022 == 0)
    }

    /// Called on installQueue. Neither the shell nor the Flutter engine handles a password.
    private func run(_ executable: String, _ arguments: [String]) -> (status: Int32, text: String) {
        let task = Process()
        let pipe = Pipe()
        task.executableURL = URL(fileURLWithPath: executable)
        task.arguments = arguments
        task.environment = ["PATH": "/usr/bin:/bin:/usr/sbin:/sbin", "LC_ALL": "C"]
        task.standardOutput = pipe
        task.standardError = pipe
        do { try task.run() } catch { return (-1, "") }
        let output = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()
        return (task.terminationStatus, String(decoding: output, as: UTF8.self))
    }

    @available(macOS 13, *)
    private func state() -> InstallationState {
        let bundled = SMAppService.daemon(plistName: Self.label + ".plist").status
        let systemPlist = URL(fileURLWithPath: Self.plist)
        let hasInstalledPlist = rootOwned(Self.plist, type: S_IFREG, readOnly: true)
        if bundled == .requiresApproval || (hasInstalledPlist && SMAppService.statusForLegacyPlist(at: systemPlist) == .requiresApproval) { return .approval }
        let overrides = run("/bin/launchctl", ["print-disabled", "system"])
        guard overrides.status == 0 else { return .unavailable }
        let disabled = overrides.text.split(separator: "\n").contains { line in
            let fields = line.split(whereSeparator: { $0.isWhitespace })
            return fields.count == 3 && fields[0] == "\"\(Self.label)\"" && ["true", "disabled"].contains(fields[2])
        }
        if disabled { return .approval }
        let job = run("/bin/launchctl", ["print", "system/" + Self.label])
        let socketReady = rootOwned(Self.socket, type: S_IFSOCK, readOnly: false)
        let jobPaths = job.text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }
        let fromInstalledPlist = jobPaths.contains("path = \(Self.plist)")
        if fromInstalledPlist && !jobPaths.contains("program = \(Self.installed)") { return .conflict }
        if hasInstalledPlist && fromInstalledPlist && job.status == 0 && socketReady
            && rootOwned(Self.installed, type: S_IFREG, readOnly: true) && trustedHelper(Self.installed) {
            let version = run(Self.installed, ["--installation-version"])
            return version.status == 0 && version.text.trimmingCharacters(in: .whitespacesAndNewlines) == "fastcat-tun-helper/2" ? .ready : .install
        }
        // ServiceManagement submits bundle jobs by relative program identifier.
        // launchd attests the team and signing identifier in its LWCR.
        let managedBundleJob = job.status == 0 &&
            jobPaths.contains("managed_by = com.apple.xpc.ServiceManagement") &&
            jobPaths.contains("parent bundle identifier = com.fastcat.app") &&
            jobPaths.contains(where: { $0 == "program identifier = Contents/MacOS/fastcatTunHelper" || $0.hasPrefix("program identifier = Contents/MacOS/fastcatTunHelper (mode: ") }) &&
            jobPaths.contains(#""team-identifier" => "995AQ265K2""#) &&
            jobPaths.contains(#""signing-identifier" => "com.fastcat.app.tun-helper""#)
        if managedBundleJob && !hasInstalledPlist {
            return bundled == .enabled && socketReady && trustedHelper(bundledHelper.path) ? .ready : .unavailable
        }
        // Reuse an already approved bundle daemon. Its registration remains owned by SMAppService.
        if bundled == .enabled && !hasInstalledPlist {
            if job.status == 0 {
                let bundlePlist = Bundle.main.bundleURL.resolvingSymlinksInPath()
                    .appendingPathComponent("Contents/Library/LaunchDaemons/" + Self.label + ".plist")
                let program = jobPaths.first { $0.hasPrefix("program = ") }
                let matchesBundle = program.map { $0 == "program = \(bundledHelper.path)" }
                    ?? jobPaths.contains("path = \(bundlePlist.path)")
                guard matchesBundle else {
                    return .conflict
                }
            }
            return socketReady && trustedHelper(bundledHelper.path) ? .ready : .unavailable
        }
        if job.status == 0 && !fromInstalledPlist { return .conflict }
        return .install
    }

    @available(macOS 13, *)
    private func authorize(chinese: Bool, resumeAfterApproval: Bool, result: @escaping FlutterResult) {
        guard authorizationResult == nil else {
            result(cancelledAuthorization())
            return
        }
        authorizationResult = result
        installQueue.async {
            let outcome = self.performAuthorization(chinese: chinese)
            DispatchQueue.main.async {
                if let approval = outcome as? FlutterError, approval.code == "MAC_TUN_APPROVAL" {
                    self.requestBackgroundApproval(
                        chinese: chinese, resumeAfterApproval: resumeAfterApproval, approval: approval
                    )
                } else {
                    self.finishAuthorization(outcome)
                }
            }
        }
    }

    private func finishAuthorization(_ outcome: Any) {
        clearApprovalWait()
        let result = authorizationResult
        authorizationResult = nil
        result?(outcome)
    }

    private func clearApprovalWait() {
        if let approvalObserver { NotificationCenter.default.removeObserver(approvalObserver) }
        approvalObserver = nil
        approvalRequest = nil
        checkingApproval = false
    }

    private func cancelledAuthorization() -> FlutterError {
        FlutterError(code: "MAC_TUN_CANCELLED", message: nil, details: nil)
    }

    @available(macOS 13, *)
    private func requestBackgroundApproval(chinese: Bool, resumeAfterApproval: Bool, approval: FlutterError) {
        let alert = NSAlert()
        alert.messageText = chinese ? "快猫需要后台服务权限" : "FastCat needs background service approval"
        if resumeAfterApproval {
            alert.informativeText = chinese
                ? "请在「后台 App 活动」中允许快猫。返回快猫后将自动继续启用 TUN。"
                : "Allow FastCat under Background App Activity, then return to FastCat to continue enabling TUN."
        } else {
            alert.informativeText = chinese
                ? "请在「后台 App 活动」中允许快猫，然后返回重试。"
                : "Allow FastCat under Background App Activity, then try again."
        }
        alert.addButton(withTitle: chinese ? "打开系统设置" : "Open System Settings")
        alert.addButton(withTitle: chinese ? "取消" : "Cancel")
        guard alert.runModal() == .alertFirstButtonReturn else {
            finishAuthorization(cancelledAuthorization())
            return
        }
        guard resumeAfterApproval else {
            // Diagnostic repair holds the connection lock. Release it while
            // the user is in Settings; only an interactive toggle waits.
            SMAppService.openSystemSettingsLoginItems()
            finishAuthorization(approval)
            return
        }

        let request = UUID()
        approvalRequest = request
        approvalObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification, object: NSApp, queue: .main
        ) { [weak self] _ in
            self?.checkBackgroundApproval(request, chinese: chinese)
        }
        SMAppService.openSystemSettingsLoginItems()
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(300)) { [weak self] in
            guard let self, self.approvalRequest == request else { return }
            self.finishAuthorization(self.cancelledAuthorization())
        }
    }

    @available(macOS 13, *)
    private func checkBackgroundApproval(_ request: UUID, chinese: Bool) {
        guard approvalRequest == request, !checkingApproval else { return }
        checkingApproval = true
        installQueue.async {
            // BTM and launchd can lag briefly behind the Settings switch.
            var observed = self.state()
            for _ in 0..<8 {
                if observed != .approval && observed != .unavailable { break }
                Thread.sleep(forTimeInterval: 0.25)
                observed = self.state()
            }
            let state = observed
            DispatchQueue.main.async {
                guard self.approvalRequest == request else { return }
                self.checkingApproval = false
                guard NSApp.isActive else { return }
                switch state {
                case .ready:
                    self.finishAuthorization(true)
                case .approval:
                    // The user returned without approving. Keep the switch off.
                    self.finishAuthorization(self.cancelledAuthorization())
                case .install, .conflict, .unavailable:
                    self.clearApprovalWait()
                    self.installQueue.async {
                        let outcome = self.performAuthorization(chinese: chinese)
                        DispatchQueue.main.async { self.finishAuthorization(outcome) }
                    }
                }
            }
        }
    }

    @available(macOS 13, *)
    private func performAuthorization(chinese: Bool) -> Any {
        func error(_ code: String, _ zh: String, _ en: String) -> FlutterError {
            FlutterError(code: code, message: chinese ? zh : en, details: nil)
        }
        let approval = error("MAC_TUN_APPROVAL", "请在系统设置的「后台 App 活动」中允许快猫，再返回快猫。", "Allow FastCat under Background App Activity in System Settings, then return to FastCat.")
        let helper = bundledHelper
        guard helper.path.hasPrefix("/Applications/") else {
            return error("MAC_TUN_LOCATION", "请先将快猫移到「应用程序」，再打开 TUN。", "Move FastCat to Applications before enabling TUN.")
        }
        switch state() {
        case .ready: return true
        case .approval: return approval
        case .conflict: return error("MAC_TUN_CONFLICT", "已有其他服务占用了快猫的服务名称。", "Another service is using the FastCat helper label.")
        case .unavailable: return error("MAC_TUN_NOT_READY", "无法确认后台服务状态，请稍后重试。", "Could not confirm the background service status. Try again shortly.")
        case .install: break
        }
        guard trustedHelper(helper.path) else {
            return error("MAC_TUN_SIGNATURE", "无法验证快猫 TUN 助手的发布签名，请安装官方签名版。", "The TUN helper failed signature verification. Install the signed FastCat release.")
        }
        let prompt = chinese ? "安装或更新快猫 TUN 网络助手，以启用虚拟网卡。" : "Install or update the FastCat TUN network helper to enable the virtual adapter."
        let execution = run("/usr/bin/osascript", ["-e", Self.requestScript, Self.installScript, helper.path, prompt])
        if execution.text.contains("FASTCAT_TUN_CANCELLED") {
            return error("MAC_TUN_CANCELLED", "已取消安装 TUN 助手。", "TUN helper installation was cancelled.")
        }
        if execution.text.contains("FASTCAT_TUN_APPROVAL") { return approval }
        guard execution.status == 0 else {
            // BTM may only publish a denial after launchd rejects bootstrap.
            // The authorization script uses no localized launchctl text to infer consent.
            switch state() {
            case .approval: return approval
            case .ready: return true
            default: break
            }
            return error("MAC_TUN_INSTALL", "TUN 助手安装失败，请检查快猫安装包和后台服务状态。", "TUN helper installation failed. Check the FastCat installation and background service status.")
        }
        for _ in 0..<12 {
            switch state() {
            case .ready: return true
            case .approval: return approval
            default: Thread.sleep(forTimeInterval: 0.15)
            }
        }
        return error("MAC_TUN_NOT_READY", "TUN 助手已安装，尚未确认服务就绪，请稍后重试。", "TUN helper installed, but the service is not ready yet. Try again shortly.")
    }

    private static let requestScript = """
    on run argv
        set cmd to "/usr/bin/env -i PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C /bin/sh -c " & quoted form of (item 1 of argv) & " fastcat-install " & quoted form of (item 2 of argv)
        try
            do shell script cmd with administrator privileges with prompt (item 3 of argv)
        on error msg number n
            if n is -128 then return "FASTCAT_TUN_CANCELLED"
            error msg number n
        end try
    end run
    """

    // Passed as data to osascript. No script, plist, or executable from the app is run as root.
    // Only a fresh copy of the helper, verified inside a root-private directory, is published.
    private static let installScript = #"""
    set -eu
    cd /
    umask 077
    label=com.fastcat.app.tun-helper
    helpers=/Library/PrivilegedHelperTools
    daemons=/Library/LaunchDaemons
    installed="$helpers/$label"
    plist="$daemons/$label.plist"
    requirement='anchor apple generic and identifier "com.fastcat.app.tun-helper" and certificate leaf[subject.OU] = "995AQ265K2" and certificate leaf[field.1.2.840.113635.100.6.1.13] exists and !(entitlement["com.apple.security.get-task-allow"] exists)'

    safe_owner() {
        [ ! -L "$1" ] && [ "$(/usr/bin/stat -f %u "$1")" = 0 ] || return 1
        mode=$(/usr/bin/stat -f %OLp "$1")
        [ $((0$mode & 022)) -eq 0 ] || return 1
        acl=$(/bin/ls -lde "$1") || return 1
        case "$acl" in *' allow '*) return 1;; esac
    }
    verify_helper() {
        /usr/bin/codesign --verify --strict --all-architectures "-R=$requirement" "$1"
    }
    [ "$#" -eq 1 ] && [ -f "$1" ] && [ ! -L "$1" ] || exit 1
    case "$1" in /Applications/*.app/Contents/MacOS/fastcatTunHelper) ;; *) exit 1;; esac
    safe_owner /Library
    for dir in "$helpers" "$daemons"; do
        if [ ! -e "$dir" ] && [ ! -L "$dir" ]; then /bin/mkdir -m 755 "$dir"; fi
        [ -d "$dir" ] && safe_owner "$dir" || exit 1
    done
    lock="$helpers/.$label.install-lock"
    /usr/bin/shlock -p "$$" -f "$lock"
    stage=''
    tmpplist=''
    publishing=0
    was_loaded=0
    new_plist=0
    new_job=0
    cleanup() {
        status=$?
        trap - EXIT HUP INT TERM
        set +e
        if [ "$publishing" = 1 ] && [ "$status" != 0 ]; then
            if [ "$new_job" = 1 ]; then /bin/launchctl bootout "system/$label"; fi
            if [ -f "$stage/previous" ]; then
                /bin/mv -f "$stage/previous" "$installed"
            else
                /bin/rm -f "$installed"
            fi
            if [ "$new_plist" = 1 ]; then /bin/rm -f "$plist"; fi
            if [ "$was_loaded" = 1 ]; then /bin/launchctl bootstrap system "$plist"; fi
        fi
        if [ -n "$stage" ]; then /bin/rm -rf "$stage"; fi
        if [ -n "$tmpplist" ]; then /bin/rm -f "$tmpplist"; fi
        /bin/rm -f "$lock"
        exit "$status"
    }
    trap cleanup EXIT
    trap 'exit 1' HUP INT TERM
    stage=$(/usr/bin/mktemp -d "$helpers/.$label.XXXXXXXX")
    /bin/cat "$1" > "$stage/helper"
    /bin/chmod 0555 "$stage/helper"
    verify_helper "$stage/helper"
    tmpplist=$(/usr/bin/mktemp "$daemons/.$label.XXXXXXXX")
    /bin/cat > "$tmpplist" <<'PLIST'
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0"><dict>
    <key>Label</key><string>com.fastcat.app.tun-helper</string>
    <key>Program</key><string>/Library/PrivilegedHelperTools/com.fastcat.app.tun-helper</string>
    <key>AssociatedBundleIdentifiers</key><array><string>com.fastcat.app</string></array>
    <key>Sockets</key><dict><key>Control</key><dict>
    <key>SockPathName</key><string>/var/run/com.fastcat.app.tun-helper.sock</string>
    <key>SockPathMode</key><integer>438</integer>
    </dict></dict></dict></plist>
    PLIST
    /bin/chmod 0644 "$tmpplist"
    if [ -e "$plist" ] || [ -L "$plist" ]; then
        [ -f "$plist" ] && safe_owner "$plist" && /usr/bin/cmp -s "$plist" "$tmpplist" || exit 1
    fi
    if [ -e "$installed" ] || [ -L "$installed" ]; then
        [ -f "$installed" ] && safe_owner "$installed" && verify_helper "$installed" || exit 1
        /bin/ln "$installed" "$stage/previous"
    fi
    overrides=$(/bin/launchctl print-disabled system)
    if printf '%s\n' "$overrides" | /usr/bin/awk -v key="\"$label\"" '$1 == key && ($3 == "disabled" || $3 == "true") { found=1 } END { exit !found }'; then
        echo FASTCAT_TUN_APPROVAL >&2
        exit 1
    fi
    if job=$(/bin/launchctl print "system/$label" 2>/dev/null); then
        # Only restart a system job loaded from our own fixed manifest.
        [ -f "$plist" ] && printf '%s\n' "$job" | /usr/bin/grep -Eq '^[[:space:]]*path = /Library/LaunchDaemons/com\.fastcat\.app\.tun-helper\.plist$' || exit 1
        printf '%s\n' "$job" | /usr/bin/grep -Eq '^[[:space:]]*program = /Library/PrivilegedHelperTools/com\.fastcat\.app\.tun-helper$' || exit 1
        /bin/launchctl bootout "system/$label"
        was_loaded=1
    fi
    publishing=1
    /bin/mv -f "$stage/helper" "$installed"
    if [ ! -f "$plist" ]; then
        new_plist=1
        /bin/mv -f "$tmpplist" "$plist"
        tmpplist=''
    fi
    /bin/launchctl bootstrap system "$plist"
    new_job=1
    socket=/var/run/com.fastcat.app.tun-helper.sock
    attempt=0
    while [ "$attempt" -lt 25 ]; do
        if [ ! -L "$socket" ] && [ -S "$socket" ] && [ "$(/usr/bin/stat -f %u "$socket")" = 0 ]; then exit 0; fi
        attempt=$((attempt + 1))
        /bin/sleep 0.2
    done
    exit 1
    """#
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
