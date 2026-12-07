import SwiftUI

struct NativeReferralGrowthCard: View {
  let program: NativeJSON
  let language: String
  let currency: String
  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.dynamicTypeSize) private var typeSize
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private var level: NativeJSON { program["level"] }
  private var next: NativeJSON { program["next_level"] }
  private var hasNext: Bool { if case .object(let value) = next { return !value.isEmpty }; return false }
  private func name(_ value: NativeJSON, fallback: String) -> String {
    let english = TVLanguage.resolved(from: language).locale.languageCode == "en"
    let preferred = value[english ? "name_en" : "name"].text.trimmingCharacters(in: .whitespacesAndNewlines)
    return !preferred.isEmpty ? preferred : !value["name"].text.isEmpty ? value["name"].text : !value["name_en"].text.isEmpty ? value["name_en"].text : fallback
  }
  private func count(_ value: NativeJSON) -> Int { Int(value.number ?? 0) }
  private func money(_ value: NativeJSON) -> String { NativeMoney.symbol(currency) + String(format: "%.2f", (value.number ?? 0) / 100) }
  private var progress: Double {
    let invitations = next["required_invites"].number ?? 0
    let revenue = next["required_revenue"].number ?? 0
    return NativeReferralRules.progress(invites: program["effective_invites"].number ?? 0, requiredInvites: invitations,
                                        revenue: program["referral_revenue"].number ?? 0, requiredRevenue: revenue)
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      VStack(alignment: .leading, spacing: 12) {
        if typeSize.isAccessibilitySize {
          VStack(alignment: .leading, spacing: 12) { levelIcon; levelTitle }
        } else {
          HStack(spacing: 12) { levelIcon; levelTitle }
        }
        benefits(rate: program["commission_rate"], discount: level["member_discount"])
      }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .background(Color.accentColor.opacity(colorScheme == .dark ? 0.24 : 0.12))
      Divider()
      VStack(alignment: .leading, spacing: 12) {
        if hasNext {
          if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) { nextLevelTitle; inviteCount }
          } else {
            HStack(alignment: .firstTextBaseline, spacing: 8) { nextLevelTitle; Spacer(minLength: 0); inviteCount }
          }
          ProgressView(value: progress).accessibilityLabel(t("升级进度", "Level progress")).accessibilityValue("\(Int(progress * 100))%")
          if case .object(let reward) = next["reward"], !reward.isEmpty {
            Text(t("达标奖励：", "Achievement reward: ") + rewardText(next["reward"])).fcFont(.body).fixedSize(horizontal: false, vertical: true)
          }
          if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) { privilegesTitle; benefits(rate: next["commission_rate"], discount: next["member_discount"]) }
          } else {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
              privilegesTitle
              Spacer(minLength: 0)
              Text(t("佣金", "Commission") + " \(count(next["commission_rate"]))% · " + t("优惠", "Discount") + " \(count(next["member_discount"]))%")
                .fcFont(.body).fixedSize(horizontal: false, vertical: true)
            }
          }
          if (next["required_revenue"].number ?? 0) > 0 {
            Text(t("邀请成交额：", "Referral revenue: ") + money(program["referral_revenue"]) + " / " + money(next["required_revenue"]))
              .fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
          }
        } else {
          Text(t("您已达到最高成长等级", "You have reached the highest growth level")).fcFont(.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
      }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
    }.fcCard(padding: 0, radius: 20).clipShape(RoundedRectangle(cornerRadius: 20))
  }
  private var levelIcon: some View {
    FCFlutterIcon(name: "workspace_premium_rounded", size: 24).frame(width: 42, height: 42)
      .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
  }
  private var nextLevelTitle: some View {
    Text(t("下一等级：", "Next level: ") + name(next, fallback: "—")).fcFont(.body, weight: .medium).fixedSize(horizontal: false, vertical: true)
  }
  private var inviteCount: some View {
    Text(t("有效邀请数", "Effective invites") + " \(count(program["effective_invites"])) / \(count(next["required_invites"]))").fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
  }
  private var privilegesTitle: some View {
    Text(t("等级特权", "Privileges")).fcFont(.caption, weight: .medium).fixedSize(horizontal: false, vertical: true)
  }
  private var levelTitle: some View {
    Text(name(level, fallback: t("普通会员", "Member"))).fcFont(.heading, weight: .bold)
      .foregroundStyle(colorScheme == .dark ? Color.primary : Color.accentColor).fixedSize(horizontal: false, vertical: true)
  }
  private func benefits(rate: NativeJSON, discount: NativeJSON) -> some View {
    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), alignment: .leading), count: typeSize.isAccessibilitySize ? 1 : 2), alignment: .leading, spacing: 6) {
      Text(t("佣金比例：", "Commission rate: ") + "\(count(rate))%")
      Text(t("套餐优惠：", "Plan discount: ") + "\(count(discount))%")
    }.fcFont(.body).fixedSize(horizontal: false, vertical: true)
  }
  private func rewardText(_ reward: NativeJSON) -> String {
    switch reward["reward_type"].text {
    case "traffic": return t("流量", "Data") + " \(count(reward["reward_value"])) GB"
    case "duration": return t("套餐时长", "Plan duration") + " \(count(reward["reward_value"])) " + t("天", "days")
    case "commission_balance": return t("推广佣金", "Commission") + " " + money(reward["reward_value"])
    default: return t("账户余额", "Balance") + " " + money(reward["reward_value"])
    }
  }
}
