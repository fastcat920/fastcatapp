import SwiftUI

struct NativeDiagnosticResult: Identifiable {
  enum Status { case pending, running, success, warning, failure, cancelled }
  let id: String
  let title: String
  var status: Status = .pending
  var detail = ""
  var resultLabel: String?
  var color: Color {
    switch status { case .success: return FCStatus.success; case .failure: return FCStatus.error; case .warning: return FCStatus.warning; case .running: return .accentColor; default: return .secondary }
  }
  var symbol: String {
    switch status { case .success: return "checkmark.circle.fill"; case .failure: return "xmark.circle.fill"; case .warning: return "exclamationmark.circle.fill"; case .cancelled: return "stop.circle"; default: return "circle.dotted" }
  }
  func label(_ language: String) -> String {
    let value: (String, String)
    switch status {
    case .pending: value = ("等待检测", "Waiting")
    case .running: value = ("检测中", "Checking")
    case .success: value = ("正常", "Passed")
    case .warning: value = ("需留意", "Needs attention")
    case .failure: value = ("失败", "Failed")
    case .cancelled: value = ("已停止", "Stopped")
    }
    return tvText(value.0, value.1, language: language)
  }
}

struct NativeDiagnosticResultRow: View {
  let item: NativeDiagnosticResult
  let language: String
  var icon: String? = nil

  var body: some View {
    HStack(alignment: .top, spacing: 12) {
      if let icon {
        Image(systemName: icon).foregroundStyle(Color.accentColor)
          .frame(width: 22).accessibilityHidden(true)
      }
      VStack(alignment: .leading, spacing: 6) {
        Text(item.title).fcFont(.input, weight: .medium).fixedSize(horizontal: false, vertical: true)
        if !item.detail.isEmpty {
          Text(item.detail).fcFont(.caption).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
        }
      }.frame(maxWidth: .infinity, alignment: .leading)
      HStack(spacing: 4) {
        if item.status == .running { ProgressView().controlSize(.small).accessibilityHidden(true) }
        else { Image(systemName: item.symbol).accessibilityHidden(true) }
        Text(item.resultLabel ?? item.label(language)).multilineTextAlignment(.trailing)
      }.fcFont(.caption, weight: .medium).foregroundStyle(item.color).frame(maxWidth: 132, alignment: .trailing)
    }.padding(.vertical, 9).accessibilityElement(children: .combine)
  }
}

@MainActor final class NativeDiagnosticHistory {
  static let shared = NativeDiagnosticHistory()
  struct Snapshot { let items: [NativeDiagnosticResult]; let checkedAt: Date?; let node: String }
  private var owner = ""
  private var values: [String: Snapshot] = [:]
  func load(owner: String, key: String) -> Snapshot? {
    if self.owner != owner { self.owner = owner; values.removeAll() }
    return values[key]
  }
  func save(owner: String, key: String, value: Snapshot) {
    if self.owner != owner { self.owner = owner; values.removeAll() }
    values[key] = value
  }
}
