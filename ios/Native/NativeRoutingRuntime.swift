import Foundation
import Combine

/// Keeps an unmodified subscription configuration in memory, never on disk.
/// A rule edit is committed only after the running core acknowledges it.
@MainActor final class NativeRoutingRuntime: ObservableObject {
  static let shared = NativeRoutingRuntime()
  private var base: [String: Any]?
  private var token: String?
  private var proxyGroup = ""
  @Published private(set) var applying = false

  func capture(_ config: [String: Any], token: String?, proxyGroup: String) {
    base = config; self.token = token; self.proxyGroup = proxyGroup
  }
  func clear() { base = nil; token = nil; proxyGroup = "" }

  func applyDNS(_ settings: NativeDNSSettings, session: SessionStore, language: String) async throws {
    guard settings.valid else { throw NativeDNSSettings.ValidationError.invalidServer }
    try await apply(NativeRoutingEntry.load(account: session.email ?? ""), session: session, language: language, dnsSettings: settings)
  }

  func apply(_ entries: [NativeRoutingEntry], session: SessionStore, language: String, dnsSettings: NativeDNSSettings? = nil) async throws {
    guard !applying else { throw NativeFailure(message: tvText("正在应用规则，请稍后重试。", "Rules are being applied. Please wait and retry.", language: language)) }
    guard NativeRoutingEntry.valid(entries), let owner = session.loginIdentity, let email = session.email, !email.isEmpty else {
      throw NativeFailure(message: tvText("无法保存规则，请重新登录后重试。", "Could not save rules. Sign in again and retry.", language: language))
    }
    applying = true; defer { applying = false }
    let previous = NativeRoutingEntry.load(account: email)
    guard VPNManager.shared.statusString == "connected" else {
      guard session.loginIdentity == owner else { return }
      if let dnsSettings { try dnsSettings.save() } else { try NativeRoutingEntry.save(entries, account: email) }
      return
    }
    guard token == owner.token, let base, !proxyGroup.isEmpty else {
      throw NativeFailure(message: dnsSettings != nil ? tvText("请重新连接后再应用 DNS 设置。", "Reconnect before applying DNS settings.", language: language) : tvText("当前连接尚未准备好应用规则，请重新连接。", "Reconnect before applying routing rules.", language: language))
    }
    guard !entries.contains(where: { $0.useProxy }) || proxyGroup.rangeOfCharacter(from: CharacterSet(charactersIn: ",\r\n")) == nil else {
      throw NativeFailure(message: tvText("当前代理组名称不能用于分流规则。", "The current proxy group name cannot be used in routing rules.", language: language))
    }
    guard let snapshot = await NativeCoreIPC.invoke("getProxies"), let data = snapshot.data(using: .utf8),
          let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any], session.loginIdentity == owner else {
      throw NativeFailure(message: dnsSettings != nil ? tvText("无法读取当前节点状态，DNS 设置未修改。", "Could not read the selected server. DNS settings were not changed.", language: language) : tvText("无法读取当前节点状态，规则未修改。", "Could not read the selected server. Rules were not changed.", language: language))
    }
    let proxies = root["proxies"] as? [String: Any] ?? root
    let selections = proxies.reduce(into: [String: String]()) { result, item in
      if let row = item.value as? [String: Any], row["all"] is [Any], let selected = row["now"] as? String { result[item.key] = selected }
    }
    let mode = UserDefaults.standard.string(forKey: "fastcat.native-ios.mode") ?? "rule"
    func update(_ rules: [NativeRoutingEntry], dns: NativeDNSSettings? = nil) async -> Bool {
      guard session.loginIdentity == owner, token == owner.token else { return false }
      var config = NativeRuntimeOptions.patch(base, selected: proxyGroup, routing: rules, dns: dns)
      config["mode"] = mode
      guard let bytes = try? JSONSerialization.data(withJSONObject: ["config": config, "selected-map": selections, "deadlineUnixMs": Int64(Date().addingTimeInterval(30).timeIntervalSince1970 * 1000)]) else { return false }
      let reply = await NativeCoreIPC.invoke("_updateConfig", data: String(decoding: bytes, as: UTF8.self))
      return IOSVPNIPC.isAcknowledged(reply)
    }
    let success = await update(entries, dns: dnsSettings)
    guard session.loginIdentity == owner else { return }
    if success {
      if let dnsSettings { try dnsSettings.save() } else { try NativeRoutingEntry.save(entries, account: email) }
      NativeActivityLog.shared.append(dnsSettings == nil ? "Routing rules applied" : "DNS settings applied")
    } else {
      let restored = await update(previous)
      if dnsSettings != nil {
        throw NativeFailure(message: tvText(restored ? "DNS 设置未生效，已恢复之前的配置" : "DNS 设置未生效，内核恢复失败，请重新连接", restored ? "DNS settings could not be applied. The previous configuration was restored." : "DNS settings were not applied and core recovery failed. Please reconnect.", language: language))
      }
      throw NativeFailure(message: tvText(
        restored ? "规则未生效，已恢复之前的配置" : "规则未生效；设置已还原，但内核恢复失败，请重新连接",
        restored ? "Rules could not be applied. The previous configuration was restored." : "Rules were not applied. Settings were restored but core recovery failed. Please reconnect.", language: language))
    }
  }
}
