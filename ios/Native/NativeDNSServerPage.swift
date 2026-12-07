import SwiftUI

struct NativeDNSServerPage: View {
  let title: String
  let language: String
  @Binding var values: [String]
  var ipOnly = false
  @Environment(\.dismiss) private var dismiss
  @State private var text = ""
  @State private var error: String?
  @FocusState private var focused: Bool
  @Environment(\.colorScheme) private var scheme
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  var body: some View {
    FCFlutterForm(maxWidth: 480) {
      Text(t("每行一个地址", "One address per line")).foregroundStyle(.secondary)
      Group {
        if #available(iOS 16.0, *) { TextField("", text: $text, axis: .vertical).lineLimit(5...10) }
        else { TextEditor(text: $text).frame(minHeight: 160) }
      }.focused($focused).textInputAutocapitalization(.never).autocorrectionDisabled().fcFont(.input).padding(16)
        .frame(maxWidth: .infinity, minHeight: 180, alignment: .topLeading)
        .background(scheme == .dark ? FCFlutterStyle.darkCard : FCFlutterStyle.input, in: RoundedRectangle(cornerRadius: 14))
        .overlay { RoundedRectangle(cornerRadius: 14).stroke(focused ? Color.accentColor : scheme == .dark ? Color.secondary : FCFlutterStyle.border, lineWidth: focused ? 1.5 : 1) }.accessibilityLabel(title)
      if let error { Text(error).foregroundStyle(FCStatus.error).fixedSize(horizontal: false, vertical: true) }
      Button(FCFlutterText.get("save", language: language)) {
        let servers = NativeDNSSettings.lines(text)
        if let index = servers.firstIndex(where: { !NativeDNSSettings.validServer($0, ipOnly: ipOnly) }) {
          error = t("第 \(index + 1) 行地址无效。", "Invalid address on line \(index + 1).")
        } else { values = servers; dismiss() }
      }.buttonStyle(FCFlutterPrimaryButtonStyle())
    }.navigationTitle(title).navigationBarTitleDisplayMode(.inline).task { text = values.joined(separator: "\n") }
  }
}
