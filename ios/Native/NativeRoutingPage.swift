import SwiftUI

struct NativeRoutingPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @State private var rules: [NativeRoutingEntry] = []
  @State private var destination = ""
  @State private var useProxy = false
  @State private var editing: UUID?
  @State private var busy = false
  @State private var error: String?
  @State private var notice: String?
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  var body: some View {
    FCFlutterForm {
      Text(t("规则优先于订阅规则，域名默认包含所有子域名。", "Rules take priority over subscription rules. Domains include subdomains.")).fixedSize(horizontal: false, vertical: true)
      FCFlutterSection {
        NativeInputRow(title: t("域名、IP 或 CIDR", "Domain, IP or CIDR"), value: $destination, keyboard: .URL)
        Text("youtube.com / 8.8.8.8 / 1.1.1.0/24").fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        Picker(t("策略", "Policy"), selection: $useProxy) {
          Text(t("直连", "Direct")).tag(false)
          Text(t("代理", "Proxy")).tag(true)
        }.pickerStyle(.segmented)
        Button(editing == nil ? t("添加规则", "Add rule") : t("保存修改", "Save changes")) { add() }.buttonStyle(FCFlutterPrimaryButtonStyle())
          .disabled(destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        if editing != nil { Button(t("取消编辑", "Cancel editing")) { resetEditor() }.frame(minHeight: 44) }
      }.disabled(busy)
      if let error { Text(error).foregroundStyle(FCStatus.error).fixedSize(horizontal: false, vertical: true).accessibilityLabel(t("错误：", "Error: ") + error) }
      if let notice { Text(notice).fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
      if busy { ProgressView(t("正在应用…", "Applying…")) }
      if rules.isEmpty { Text(t("暂无自定义规则", "No custom rules")).foregroundStyle(.secondary).frame(maxWidth: .infinity, minHeight: 80) }
      ForEach(Array(rules.enumerated()), id: \.element.id) { index, rule in
        VStack(alignment: .leading, spacing: 8) {
          HStack(alignment: .top, spacing: 12) {
            FCFlutterIcon(name: rule.useProxy ? "public" : "link", size: 24)
            VStack(alignment: .leading, spacing: 4) {
              Text(rule.destination).fcFont(.input, weight: .medium).fixedSize(horizontal: false, vertical: true)
              Text(rule.useProxy ? t("代理", "Proxy") : t("直连", "Direct")).fcFont(.caption).foregroundStyle(.secondary)
            }.frame(maxWidth: .infinity, alignment: .leading)
          }
          HStack {
            control("arrow.up", t("上移", "Move up"), disabled: index == 0) { move(index, to: index - 1) }
            control("arrow.down", t("下移", "Move down"), disabled: index == rules.count - 1) { move(index, to: index + 1) }
            Spacer(minLength: 0)
            control("pencil", t("编辑", "Edit")) { editing = rule.id; destination = rule.destination; useProxy = rule.useProxy; notice = nil; error = nil }
            control("trash", t("删除", "Delete")) { commit(rules.filter { $0.id != rule.id }) }
          }
        }.fcCard().disabled(busy).accessibilityElement(children: .contain)
      }
    }.navigationTitle(t("自定义分流", "Custom routing")).navigationBarTitleDisplayMode(.inline).navigationBarHidden(false).navigationBarBackButtonHidden(busy).interactiveDismissDisabled(busy)
      .task(id: session.email) {
        NativeRoutingEntry.migrateLegacy(account: session.email ?? "")
        rules = NativeRoutingEntry.load(account: session.email ?? ""); resetEditor()
      }
  }
  private func control(_ icon: String, _ title: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
    Button(action: action) { Image(systemName: icon).frame(width: 44, height: 44) }.accessibilityLabel(title).disabled(disabled)
  }
  private func resetEditor() { destination = ""; editing = nil; useProxy = false }
  private func add() {
    let entry = NativeRoutingEntry(id: editing ?? UUID(), destination: destination.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), useProxy: useProxy)
    guard NativeRoutingEntry.valid([entry]) else { error = t("请输入有效的域名、IP 或 CIDR", "Enter a valid domain, IP address or CIDR."); return }
    var candidate = rules
    if let index = candidate.firstIndex(where: { $0.id == editing }) { candidate[index] = entry } else { candidate.append(entry) }
    guard NativeRoutingEntry.valid(candidate) else { error = t("此目标已有规则，请编辑原规则或调整顺序", "A rule for this destination already exists. Edit it or change its order."); return }
    commit(candidate)
  }
  private func move(_ from: Int, to: Int) {
    guard rules.indices.contains(from), rules.indices.contains(to) else { return }
    var candidate = rules; candidate.insert(candidate.remove(at: from), at: to); commit(candidate)
  }
  private func commit(_ candidate: [NativeRoutingEntry]) {
    guard !busy else { return }; busy = true; error = nil; notice = nil
    let owner = session.loginIdentity
    Task { @MainActor in
      defer { busy = false }
      do {
        try await NativeRoutingRuntime.shared.apply(candidate, session: session, language: language)
        guard session.loginIdentity == owner else { return }
        rules = candidate; resetEditor()
        notice = VPNManager.shared.statusString == "connected" ? t("规则已生效", "Rules applied") : t("已保存，下次连接生效。", "Saved. Applies on the next connection.")
      } catch { if session.loginIdentity == owner { self.error = error.localizedDescription } }
    }
  }
}
