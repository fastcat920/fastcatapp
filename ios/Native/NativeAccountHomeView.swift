import SwiftUI

struct NativeAccountHomeView<Destination: View>: View {
  let email: String?
  let summary: TVSubscriptionSummary?
  let language: String
  let groupURL: URL?
  let unreadCount: Int
  let presented: Bool
  let close: () -> Void
  let managePlan: () -> Void
  let refresh: () async -> Void
  @ViewBuilder let destination: (NativeAccountDestination) -> Destination
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(\.colorScheme) private var scheme
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }

  var body: some View {
    FCFlutterPage(topInset: 16) {
      NavigationLink { destination(.overview) } label: {
        FCFlutterRow(title: l("fcboardAccountInfo"), icon: "person_outline", subtitle: email ?? "—", tileIcon: true)
      }.buttonStyle(.plain).padding(.horizontal, 16).padding(.vertical, 4).fcCard(padding: 0)
      if let summary {
        VStack(alignment: .leading, spacing: 12) {
          NativeAccountPlanSummary(summary: summary, language: language)
          LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: typeSize.isAccessibilitySize ? 1 : (summary.showNewPeriodAction ? 2 : 1)), spacing: 10) {
            Button(action: managePlan) {
              HStack(spacing: 6) { FCFlutterIcon(name: (summary.planID ?? 0) > 0 ? "refresh" : "shopping_cart_outlined", size: 16, color: FCFlutterStyle.onPrimary(scheme)); Text(l((summary.planID ?? 0) > 0 ? "fcboardRenewPlan" : "fcboardPurchasePlan")) }
            }.buttonStyle(FCFlutterPrimaryButtonStyle())
            if summary.showNewPeriodAction {
              NavigationLink { destination(.nextCycle) } label: {
                HStack(spacing: 6) { FCFlutterIcon(name: "restart_alt", size: 16, color: FCFlutterStyle.onPrimary(scheme)); Text(l("fcboardStartNewPeriod")) }
              }.buttonStyle(FCFlutterPrimaryButtonStyle())
            }
          }
        }.fcCard()
      }
      Text(l("fcboardMyServices")).fcFont(.body, weight: .medium).foregroundStyle(.secondary).padding(.top, 4)
      VStack(spacing: 0) {
        route("fcboardOrderRecords", icon: "receipt_long_outlined", .orders)
        divider
        route("fcboardDeviceManagement", icon: "devices_outlined", .devices)
        divider
        route("fcboardTrafficDetails", icon: "data_usage_outlined", .traffic)
        divider
        route("walletBalance", icon: "account_balance_wallet_outlined", .wallet)
        divider
        route("fcboardDocsCenter", icon: "menu_book_outlined", .guide)
        divider
        route("fcboardGiftCardRedeem", icon: "card_giftcard_outlined", .giftCard)
        if let groupURL {
          divider
          Link(destination: groupURL) { FCFlutterRow(title: l("fcboardJoinGroup"), icon: "send_outlined", tileIcon: true) }
        }
      }.buttonStyle(.plain).padding(.horizontal, 16).padding(.vertical, 4).fcCard(padding: 0)
      NavigationLink { destination(.tools) } label: {
        FCFlutterRow(title: l("fcboardToolsSettings"), icon: "settings_outlined", tileIcon: true)
      }.buttonStyle(.plain).padding(.horizontal, 16).padding(.vertical, 4).fcCard(padding: 0)
      NativeVersionLink(language: language) { destination(.about) }
    }.navigationTitle("").navigationBarTitleDisplayMode(.inline).navigationBarHidden(false)
      .fcNativeLeadingTitle { Text(l("userCenter")).font(.headline).accessibilityAddTraits(.isHeader) }
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          NavigationLink { destination(.support) } label: { FCServiceActionLabel(support: true, language: language) }
            .accessibilityValue(unreadCount > 0 ? "\(unreadCount)" : "")
        }
        ToolbarItem(placement: .cancellationAction) { if presented { Button(tvText("完成", "Done", language: language), action: close) } }
      }
      .refreshable { await NativeResponseCache.shared.invalidate(); await refresh() }
  }
  private var divider: some View { Rectangle().fill(scheme == .dark ? FCFlutterStyle.darkOutline.opacity(0.18) : FCFlutterStyle.divider).frame(height: 1).padding(.leading, 40) }
  private func route(_ key: String, icon: String, _ route: NativeAccountDestination) -> some View {
    NavigationLink { destination(route) } label: { FCFlutterRow(title: l(key), icon: icon, tileIcon: true) }
  }
}
