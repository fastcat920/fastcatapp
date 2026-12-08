import SwiftUI

struct NativeAccountPlanSummary: View {
  let summary: TVSubscriptionSummary
  let language: String
  var banned = false
  var reserveRefreshSpace = false

  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }
  var body: some View {
    if banned || summary.nativeNoPlan {
      let color: Color = banned ? FCStatus.error : .accentColor
      HStack(spacing: 12) {
        Image(systemName: banned ? "nosign" : "gift").foregroundStyle(color).padding(10)
          .background(color.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
        VStack(alignment: .leading, spacing: 2) {
          Text(l(banned ? "fcboardAccountBanned" : "fcboardNoAvailableSubscription")).fcFont(.input, weight: .bold).foregroundStyle(color)
          Text(l(banned ? "fcboardAccountBannedDetail" : "fcboardPurchaseSubscriptionToUse")).fcFont(.body).foregroundStyle(.secondary)
        }
      }
    } else { details }
  }
  private var details: some View {
    let usage = summary.transferLimit > 0 ? Double(summary.usedBytes) / Double(summary.transferLimit) : 0
    let fraction = min(1, max(0, usage))
    let progressColor = summary.nativeTrafficColor
    return VStack(alignment: .leading, spacing: 0) {
      Text((summary.planName ?? "").isEmpty ? l("fcboardSubscription") : summary.planName ?? "").tracking(0.3).fcFont(.input, weight: .semibold)
       .padding(.trailing, reserveRefreshSpace ? 24 : 0).fixedSize(horizontal: false, vertical: true)
      if let expiry = summary.expiredAt {
        let expired = expiry <= Date().timeIntervalSince1970
        let days = max(0, NativePlanTiming.daysUntil(expiry))
        let date = NativePlanTiming.dateText(expiry, includeTime: true)
        Text(FCFlutterText.format(expired ? "fcboardExpiredOnDate" : "fcboardExpiresOnWithDays", language: language, arguments: expired ? [date] : [date, String(days)]))
          .fcFont(.caption, weight: expired || days < 7 ? .bold : .regular)
          .foregroundStyle(expired || days < 7 ? summary.nativeRenewColor : Color.secondary)
          .padding(.top, 4).fixedSize(horizontal: false, vertical: true)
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
        }.frame(height: 5).accessibilityLabel(l("fcboardUsedTraffic")).accessibilityValue(NativePlanTiming.percentText(usage))
        Text(NativePlanTiming.percentText(usage)).fcFont(.caption, weight: .bold).foregroundStyle(progressColor)
      }.padding(.top, 10)
      Text(l("fcboardUsedTraffic") + " " + NativePlanTiming.trafficText(summary.usedBytes)
        + " / " + l("fcboardTotalTraffic") + " " + NativePlanTiming.trafficText(summary.transferLimit))
        .fcFont(.caption, weight: .medium).foregroundStyle(summary.usageFraction >= 0.9 ? progressColor : .primary)
        .padding(.top, 5).fixedSize(horizontal: false, vertical: true)
    }
  }
}
extension TVSubscriptionSummary {
  var nativeNoPlan: Bool { transferLimit <= 0 && (expiredAt ?? 0) <= 0 }
  var nativeShowRecovery: Bool {
    if showNewPeriodAction { return true }
    return !allowNewPeriod && (planID ?? 0) > 0 && usageFraction >= 0.9 && (expiredAt ?? .infinity) > Date().timeIntervalSince1970
  }
  var nativeTrafficColor: Color {
    usageFraction >= 1 ? FCStatus.error : usageFraction >= 0.9 ? FCStatus.warning : .accentColor
  }
  var nativeRenewColor: Color {
    guard let expiredAt else { return .accentColor }
    if expiredAt <= Date().timeIntervalSince1970 { return FCStatus.error }
    return NativePlanTiming.daysUntil(expiredAt) < 7 ? FCStatus.warning : .accentColor
  }
}
