import SwiftUI

struct NativeAccountPlanSummary: View {
  let summary: TVSubscriptionSummary
  let language: String
  var compactHome = false
  var homeCard = false
  @Environment(\.locale) private var locale
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }
  var body: some View {
    if (summary.planID ?? 0) == 0 && (summary.planName ?? "").isEmpty && summary.transferLimit == 0 {
      VStack(alignment: .leading, spacing: 8) {
        Text(l("subscriptionNoSubscription")).fcFont(.input, weight: .medium)
        Text(l("fcboardNoSubscriptionInfo")).fcFont(.body).foregroundStyle(.secondary)
      }
    } else if homeCard { homeDetails }
    else if compactHome { compactDetails }
    else { details }
  }
  private var homeDetails: some View {
    let fraction = min(1, max(0, summary.usageFraction))
    let progressColor: Color = summary.usageFraction >= 1 ? FCStatus.error : summary.usageFraction >= 0.9 ? FCStatus.warning : .accentColor
    return VStack(alignment: .leading, spacing: 0) {
      Text(summary.planName ?? l("fcboardSubscription")).tracking(0.3).fcFont(.input, weight: .semibold)
       .padding(.trailing, summary.showNewPeriodAction ? 44 : 0).fixedSize(horizontal: false, vertical: true)
      if let expiry = summary.expiredAt {
        let expired = expiry <= Date().timeIntervalSince1970
        let days = max(0, NativePlanTiming.daysUntil(expiry))
        let date = NativePlanTiming.dateText(expiry, includeTime: true)
        Text(FCFlutterText.format(expired ? "fcboardExpiredOnDate" : "fcboardExpiresOnWithDays", language: language, arguments: expired ? [date] : [date, String(days)]))
          .fcFont(.caption, weight: expired || days < 7 ? .bold : .regular)
          .foregroundStyle(expired ? FCStatus.error : days < 7 ? FCStatus.warning : .secondary)
          .padding(.top, 4).padding(.trailing, summary.showNewPeriodAction ? 44 : 0).fixedSize(horizontal: false, vertical: true)
      }
      if let days = NativePlanTiming.resetDays(expiry: summary.expiredAt, nextReset: summary.nextResetAt, explicitDays: summary.resetDay) {
        Text(days == 0 ? l("fcboardResetTrafficToday") : FCFlutterText.format("fcboardResetTrafficInDays", language: language, arguments: [String(days)]))
          .fcFont(.caption).foregroundStyle(.secondary).padding(.top, 3).fixedSize(horizontal: false, vertical: true)
      }
      HStack(spacing: 8) {
        GeometryReader { area in
          ZStack(alignment: .leading) {
            Capsule().fill(Color.secondary.opacity(0.18))
            Capsule().fill(progressColor).frame(width: area.size.width * fraction)
          }
        }.frame(height: 5).accessibilityLabel(l("fcboardUsedTraffic")).accessibilityValue("\(Int(fraction * 100))%")
        Text(String(format: summary.usageFraction * 100 >= 100 || (summary.usageFraction * 100).rounded() == summary.usageFraction * 100 ? "%.0f%%" : "%.1f%%", summary.usageFraction * 100)).fcFont(.caption, weight: .bold).foregroundStyle(progressColor)
      }.padding(.top, 10)
      Text(l("fcboardUsedTraffic") + " " + ByteCountFormatter.string(fromByteCount: summary.usedBytes, countStyle: .binary)
        + " / " + l("fcboardTotalTraffic") + " " + ByteCountFormatter.string(fromByteCount: summary.transferLimit, countStyle: .binary))
        .fcFont(.caption, weight: .medium).foregroundStyle(summary.usageFraction >= 0.9 ? progressColor : .primary)
        .padding(.top, 5).fixedSize(horizontal: false, vertical: true)
    }
  }
  private var compactDetails: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(summary.planName ?? l("fcboardSubscription")).fcFont(.input, weight: .medium).lineLimit(1)
      if let expiry = summary.expiredAt {
        Text((expiry <= Date().timeIntervalSince1970 ? tvText("已到期：", "Expired: ", language: language) : tvText("到期：", "Expires: ", language: language)) + NativePlanTiming.dateText(expiry))
          .fcFont(.caption).foregroundStyle(expiry <= Date().timeIntervalSince1970 ? FCStatus.error : .secondary)
      }
      if let days = NativePlanTiming.resetDays(expiry: summary.expiredAt, nextReset: summary.nextResetAt, explicitDays: summary.resetDay) {
        Text(days == 0 ? l("fcboardResetTrafficToday") : FCFlutterText.format("fcboardResetTrafficInDays", language: language, arguments: [String(days)]))
          .fcFont(.caption).foregroundStyle(.secondary).lineLimit(1)
      }
      HStack(spacing: 8) {
        ProgressView(value: min(1, max(0, summary.usageFraction))).frame(width: 44)
          .tint(summary.usageFraction >= 0.9 ? FCStatus.warning : .accentColor)
          .accessibilityLabel(l("fcboardUsedTraffic")).accessibilityValue("\(Int(summary.usageFraction * 100))%")
        Text(ByteCountFormatter.string(fromByteCount: summary.usedBytes, countStyle: .binary) + " / " + ByteCountFormatter.string(fromByteCount: summary.transferLimit, countStyle: .binary))
          .fcFont(.caption, weight: .medium).lineLimit(1)
      }
    }
  }
  private var details: some View {
    VStack(alignment: .leading, spacing: compactHome ? 3 : 5) {
      Text(summary.planName ?? l("fcboardSubscription")).fcFont(.input, weight: .medium).lineLimit(compactHome ? 1 : nil).fixedSize(horizontal: false, vertical: true)
      if let expiry = summary.expiredAt {
        let expired = expiry <= Date().timeIntervalSince1970
        let days = max(0, NativePlanTiming.daysUntil(expiry))
        let date = NativePlanTiming.dateText(expiry, includeTime: !compactHome)
        Text(FCFlutterText.format(expired ? "fcboardExpiredOnDate" : "fcboardExpiresOnWithDays", language: language, arguments: expired ? [date] : [date, String(days)]))
          .fcFont(.caption, weight: expired || days < 7 ? .medium : .regular).foregroundStyle(expired ? FCStatus.error : days < 7 ? FCStatus.warning : .secondary).fixedSize(horizontal: false, vertical: true)
      }
      if let days = NativePlanTiming.resetDays(expiry: summary.expiredAt, nextReset: summary.nextResetAt, explicitDays: summary.resetDay) {
        Text(days == 0 ? l("fcboardResetTrafficToday") : FCFlutterText.format("fcboardResetTrafficInDays", language: language, arguments: [String(days)]))
          .fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      }
      HStack(spacing: 8) {
        ProgressView(value: min(1, max(0, summary.usageFraction)))
          .tint(summary.usageFraction >= 0.9 ? FCStatus.warning : .accentColor)
          .accessibilityLabel(l("fcboardUsedTraffic"))
        Text(String(format: summary.usageFraction * 100 == (summary.usageFraction * 100).rounded() ? "%.0f%%" : "%.1f%%", summary.usageFraction * 100))
          .fcFont(.caption, weight: .medium).foregroundStyle(summary.usageFraction >= 0.9 ? FCStatus.warning : .accentColor)
      }.padding(.top, 5)
      Text(l("fcboardUsedTraffic") + " " + ByteCountFormatter.string(fromByteCount: summary.usedBytes, countStyle: .binary)
           + " / " + l("fcboardTotalTraffic") + " " + ByteCountFormatter.string(fromByteCount: summary.transferLimit, countStyle: .binary))
        .fcFont(.caption, weight: .medium).fixedSize(horizontal: false, vertical: true)
    }
  }
}
