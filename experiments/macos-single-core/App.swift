import AppKit
import ServiceManagement

let service = SMAppService.daemon(plistName: "com.fastcat.validation.singlecore.helper.plist")
let socketPath = "/var/run/com.fastcat.validation.singlecore.sock"

func prepareService() throws -> SMAppService.Status {
    let initial = service.status
    if initial == .notRegistered || initial == .notFound {
        let plist = Bundle.main.bundleURL.appendingPathComponent("Contents/Library/LaunchDaemons/com.fastcat.validation.singlecore.helper.plist")
        guard FileManager.default.fileExists(atPath: plist.path) else {
            throw NSError(domain: "FastCat", code: 1, userInfo: [NSLocalizedDescriptionKey: "安装包缺少后台服务配置，请重新安装验证版。"])
        }
        try service.register()
    }
    return service.status
}

func runVerification() throws -> String {
    let fd = socket(AF_UNIX, SOCK_STREAM, 0)
    guard fd >= 0 else { throw POSIXError(.EIO) }
    let handle = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
    defer { try? handle.close() }
    var timeout = timeval(tv_sec: 200, tv_usec: 0)
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &timeout, socklen_t(MemoryLayout.size(ofValue: timeout)))
    var addr = sockaddr_un()
    addr.sun_family = sa_family_t(AF_UNIX)
    addr.sun_len = UInt8(MemoryLayout<sockaddr_un>.size)
    withUnsafeMutableBytes(of: &addr.sun_path) { dest in socketPath.utf8CString.withUnsafeBytes { dest.copyBytes(from: $0) } }
    let result = withUnsafePointer(to: &addr) {
        $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { connect(fd, $0, socklen_t(MemoryLayout<sockaddr_un>.size)) }
    }
    guard result == 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
    let data = try handle.readToEnd() ?? Data()
    guard let output = String(data: data, encoding: .utf8), !output.isEmpty else {
        throw NSError(domain: "FastCat", code: 1, userInfo: [NSLocalizedDescriptionKey: "验证服务未返回结果，请检查后台服务授权。"])
    }
    return output
}

final class Delegate: NSObject, NSApplicationDelegate {
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 610, height: 460),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
    let output = NSTextView()
    let start = NSButton(title: "开始验证", target: nil, action: nil)
    let remove = NSButton(title: "移除验证服务", target: nil, action: nil)
    func applicationDidFinishLaunching(_ notification: Notification) {
        window.title = "快猫 · 单内核 TUN 验证"
        let detail = NSTextField(wrappingLabelWithString: "连续开关 TUN 10 次，检查本地代理 7890 和测试地址的路由。请先将此应用放入「应用程序」。若 7890 正被占用，测试会停止。")
        let row = NSStackView(views: [start, remove])
        start.target = self; start.action = #selector(begin)
        remove.target = self; remove.action = #selector(unregister)
        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        output.isEditable = false; output.isSelectable = true
        output.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        output.autoresizingMask = [.width]; output.isVerticallyResizable = true
        scroll.documentView = output
        let stack = NSStackView(views: [detail, row, scroll])
        stack.orientation = .vertical; stack.alignment = .leading; stack.spacing = 16
        let view = window.contentView!
        view.addSubview(stack); stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            stack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20),
            scroll.widthAnchor.constraint(equalTo: stack.widthAnchor)])
        window.center(); window.makeKeyAndOrderFront(nil); NSApp.activate(ignoringOtherApps: true)
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
    @objc func begin() {
        guard Bundle.main.bundlePath.hasPrefix("/Applications/") else { output.string = "请将验证应用复制到「应用程序」后重新打开。"; return }
        do {
            let status = try prepareService()
            if status == .requiresApproval {
                output.string = "请在系统设置中允许快猫验证服务，再点击「开始验证」。"
                SMAppService.openSystemSettingsLoginItems(); return
            }
            guard status == .enabled else { output.string = "后台服务已提交注册，当前系统状态码为 \(status.rawValue)。请稍后再试。"; return }
        } catch { let e = error as NSError; output.string = "注册失败：\(e.localizedDescription)（\(e.domain) \(e.code)）"; return }
        start.isEnabled = false; remove.isEnabled = false; output.string = "正在检查端口、网卡和路由…"
        DispatchQueue.global().async {
            let result: String
            do { result = try runVerification() } catch { result = error.localizedDescription }
            DispatchQueue.main.async { self.output.string = result; self.start.isEnabled = true; self.remove.isEnabled = true }
        }
    }
    @objc func unregister() {
        service.unregister { error in DispatchQueue.main.async { self.output.string = error?.localizedDescription ?? "验证服务已移除。" } }
    }
}
if CommandLine.arguments.dropFirst() == ["--prepare-service"] {
    do {
        let initial = service.status.rawValue
        let result = try prepareService()
        print("before=\(initial) after=\(result.rawValue) requiresApproval=\(result == .requiresApproval) enabled=\(result == .enabled)")
        exit(result == .enabled || result == .requiresApproval ? 0 : 1)
    } catch { print(error as NSError); exit(1) }
}
let app = NSApplication.shared
let delegate = Delegate()
app.delegate = delegate; app.setActivationPolicy(.regular); app.run()
