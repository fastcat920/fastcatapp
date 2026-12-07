import SwiftUI

struct NativeTrafficPage: View {
  @ObservedObject var session: SessionStore
  let language: String
  @StateObject private var state = NativeBusinessState()
  @State private var rows: [NativeJSON] = []
  @State private var limit = 10
  @Environment(\.dynamicTypeSize) private var typeSize
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }
  var body: some View {
    FCFlutterPage {
      NativeBusinessFeedback(state: state)
      if state.error != nil { Button(FCFlutterText.get("retry", language: language, fallback: tvText("重试", "Retry", language: language))) { Task { await load() } }.buttonStyle(FCFlutterPrimaryButtonStyle()) }
      if rows.isEmpty, !state.busy, state.error == nil {
        VStack(spacing: 16) { FCFlutterIcon(name: "bar_chart_outlined", size: 64, color: .secondary); Text(l("fcboardNoTrafficRecords")).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, minHeight: 240)
      }
      LazyVStack(spacing: 12) {
      ForEach(Array(rows.prefix(limit).enumerated()), id: \.offset) { index, row in
        VStack(alignment: .leading, spacing: 12) {
          HStack(spacing: 6) {
            FCFlutterIcon(name: "calendar_today_outlined", size: 16)
            Text(NativePlanTiming.dateText(row["record_at"].number ?? 0)).fcFont(.body, weight: .medium).foregroundStyle(Color.accentColor)
          }
          if typeSize.isAccessibilitySize { VStack(spacing: 12) { stats(row) } }
          else { HStack(spacing: 12) { stats(row) } }
        }.fcCard(padding: 14, radius: 14)
          .onAppear { if index == limit - 1, limit < rows.count { limit += 10 } }
      }
      }
      if limit >= rows.count, !rows.isEmpty { Text(l("fcboardTrafficLogHint")).fcFont(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity) }
    }.navigationTitle(l("fcboardTrafficDetails")).navigationBarTitleDisplayMode(.inline)
      .task(id: session.token) { await load() }.refreshable { guard !state.busy else { return }; await NativeResponseCache.shared.invalidate(); await load() }
  }
  @ViewBuilder private func stats(_ row: NativeJSON) -> some View {
    stat("upload_outlined", title: l("upload"), value: row["u"].number ?? 0, color: .blue)
    stat("download_outlined", title: l("download"), value: row["d"].number ?? 0, color: FCStatus.success)
    stat("data_usage_outlined", title: l("fcboardTotal"), value: (row["u"].number ?? 0) + (row["d"].number ?? 0), color: .purple)
  }
  private func stat(_ icon: String, title: String, value: Double, color: Color) -> some View {
    VStack(spacing: 4) {
      HStack(spacing: 4) { FCFlutterIcon(name: icon, size: 14, color: color); Text(title).fcFont(.caption).foregroundStyle(color) }
      Text(bytes(value)).fcFont(.body, weight: .medium)
    }.frame(maxWidth: .infinity).accessibilityElement(children: .ignore).accessibilityLabel(title + ": " + bytes(value))
  }
  private func bytes(_ bytes: Double) -> String {
    guard bytes.isFinite, bytes > 0 else { return "0 B" }
    let units = ["B", "KB", "MB", "GB"]; var value = bytes; var unit = 0
    while value >= 1024 && unit < 3 { value /= 1024; unit += 1 }
    return String(format: value >= 100 ? "%.0f %@" : value >= 10 ? "%.1f %@" : "%.2f %@", value, units[unit])
  }
  @MainActor private func load() async {
    guard !state.busy, let owner = session.loginIdentity else { return }
    await state.load(session: session, path: "/user/stat/getTrafficLog")
    guard session.loginIdentity == owner, !Task.isCancelled, state.error == nil else { return }
    let incoming = state.data.rows.isEmpty ? state.data.groupedRows.flatMap(\.1) : state.data.rows
    rows = incoming.sorted { ($0["record_at"].number ?? 0) > ($1["record_at"].number ?? 0) }; limit = 10
  }
}
