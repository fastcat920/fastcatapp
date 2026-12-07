import SwiftUI

struct NativeDNSSettingsPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @State private var draft = NativeDNSSettings.load()
  @State private var saved = NativeDNSSettings.load()
  @State private var busy = false
  @State private var confirm = false
  @State private var reset = false
  @State private var error: String?
  @State private var notice: String?
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }
  var body: some View {
    FCFlutterForm {
      FCFlutterSection(l("options")) {
        toggle(t("IPv6 流量", "IPv6 traffic"), subtitle: t("允许 VPN/TUN 接收并转发 IPv6 流量", "Allow VPN/TUN to receive and forward IPv6 traffic"), icon: "public_outlined", value: $draft.ipv6Traffic)
        Divider()
        toggle(l("overrideDns"), subtitle: l("overrideDnsDesc"), icon: "layers_outlined", value: $draft.enabled)
        Divider()
        toggle("DNS IPv6", subtitle: t("允许 DNS 返回 IPv6（AAAA）解析结果", "Allow DNS to return IPv6 (AAAA) records"), icon: "language_outlined", value: $draft.ipv6Answers).disabled(!draft.enabled)
        NativeChoicePicker(title: l("dnsMode"), selection: $draft.mode, options: [("fake-ip", "fake-ip"), ("redir-host", "redir-host")], icon: "route_outlined").disabled(!draft.enabled)
      }
      FCFlutterSection(t("服务器", "Servers"), spacing: 0) {
        server("nameserver", values: $draft.nameservers)
        Divider(); server("proxyNameserver", values: $draft.proxyServers)
        Divider(); server("defaultNameserver", values: $draft.defaultServers, ipOnly: true)
        Divider(); server("fallback", values: $draft.fallbackServers)
      }.disabled(!draft.enabled)
      if let error { Text(error).foregroundStyle(FCStatus.error).fixedSize(horizontal: false, vertical: true) }
      if let notice { Text(notice).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
    }.navigationTitle("DNS").navigationBarTitleDisplayMode(.inline).navigationBarHidden(false)
      .disabled(busy).interactiveDismissDisabled(busy).navigationBarBackButtonHidden(busy)
      .toolbar { Button(l("reset")) { reset = true }.disabled(busy) }
      .safeAreaInset(edge: .bottom) {
        if draft != saved {
          Button {
            if VPNManager.shared.statusString == "connected" { confirm = true } else { apply() }
          } label: { HStack { if busy { ProgressView() }; Text(t("设置待生效 · 立即应用", "Pending changes · Apply now")) } }
            .buttonStyle(FCFlutterPrimaryButtonStyle()).disabled(busy).padding(16).background(.regularMaterial)
        }
      }
      .alert(t("应用 DNS 设置？", "Apply DNS settings?"), isPresented: $confirm) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(t("立即应用", "Apply now")) { apply() }
      } message: { Text(t("将应用新的 DNS 设置，网络可能短暂中断。", "Applying DNS settings may briefly interrupt your network.")) }
      .alert(t("恢复默认 DNS 设置？", "Reset DNS settings?"), isPresented: $reset) {
        Button(t("取消", "Cancel"), role: .cancel) {}
        Button(l("reset")) { draft = NativeDNSSettings(); error = nil; notice = nil }
      }
  }
  private func toggle(_ title: String, subtitle: String, icon: String, value: Binding<Bool>) -> some View {
    Toggle(isOn: value) {
      HStack(spacing: 16) {
        FCFlutterIcon(name: icon)
        VStack(alignment: .leading, spacing: 4) { Text(title).fcFont(.input); Text(subtitle).fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
      }
    }.accessibilityLabel(title).accessibilityHint(subtitle)
  }
  private func server(_ key: String, values: Binding<[String]>, ipOnly: Bool = false) -> some View {
    NavigationLink { NativeDNSServerPage(title: l(key), language: language, values: values, ipOnly: ipOnly) } label: {
      FCFlutterRow(title: l(key), icon: "storage_outlined", subtitle: values.wrappedValue.first.map { $0 + (values.wrappedValue.count > 1 ? "  (+\(values.wrappedValue.count - 1))" : "") } ?? FCFlutterText.get(key + "Desc", language: language, fallback: t("未设置", "Not set")))
    }.buttonStyle(.plain)
  }
  private func apply() {
    guard !busy else { return }
    guard draft.valid else { error = t("DNS 地址无效，请检查服务器设置。默认 DNS 仅支持 IP 地址。", "Invalid DNS server. Check server settings; default DNS requires IP addresses."); return }
    let candidate = draft; let owner = session.loginIdentity
    busy = true; error = nil; notice = nil
    Task { @MainActor in
      defer { busy = false }
      do {
        try await NativeRoutingRuntime.shared.applyDNS(candidate, session: session, language: language)
        guard session.loginIdentity == owner else { return }
        saved = candidate
        notice = VPNManager.shared.statusString == "connected" ? t("DNS 设置已应用", "DNS settings applied") : t("已保存，下次连接时生效", "Saved. Applies on your next connection.")
      } catch { if session.loginIdentity == owner { self.error = error.localizedDescription } }
    }
  }
}
