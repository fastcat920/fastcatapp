import SwiftUI

struct NativeAccountHomeView<Destination: View>: View {
  let email: String?
  let summary: TVSubscriptionSummary?
  let banned: Bool
  let language: String
  let groupURL: URL?
  let unreadCount: Int
  let presented: Bool
  @Binding var legacySupportActive: Bool
  let close: () -> Void
  let managePlan: () -> Void
  let refresh: () async -> Void
  @ViewBuilder let destination: (NativeAccountDestination) -> Destination
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(\.colorScheme) private var scheme
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }

  var body: some View {
    FCFlutterPage(topInset: 16) {
      accountLink(.overview) {
        FCFlutterRow(title: l("fcboardAccountInfo"), icon: "person_outline", subtitle: email ?? "—", tileIcon: true)
      }.buttonStyle(.plain).padding(.horizontal, 16).padding(.vertical, 4).fcCard(padding: 0)
      if let summary {
        VStack(alignment: .leading, spacing: 12) {
          NativeAccountPlanSummary(summary: summary, language: language, banned: banned)
          if !banned {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: typeSize.isAccessibilitySize ? 1 : (summary.nativeShowRecovery ? 2 : 1)), spacing: 10) {
              Button(action: managePlan) {
                HStack(spacing: 6) { FCFlutterIcon(name: !summary.nativeNoPlan ? "refresh" : "shopping_cart_outlined", size: 16, color: FCFlutterStyle.onPrimary(scheme)); Text(l(!summary.nativeNoPlan ? "fcboardRenewPlan" : "fcboardPurchasePlan")) }
              }.buttonStyle(FCFlutterPrimaryButtonStyle(fill: summary.nativeRenewColor))
              if summary.nativeShowRecovery {
                accountLink(summary.showNewPeriodAction ? .nextCycle : .resetTraffic) {
                  HStack(spacing: 6) { FCFlutterIcon(name: "restart_alt", size: 16, color: FCFlutterStyle.onPrimary(scheme)); Text(l(summary.showNewPeriodAction ? "fcboardStartNewPeriod" : "fcboardResetTraffic")) }
                }.buttonStyle(FCFlutterPrimaryButtonStyle(fill: summary.nativeTrafficColor))
              }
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
      accountLink(.tools) {
        FCFlutterRow(title: l("fcboardToolsSettings"), icon: "settings_outlined", tileIcon: true)
      }.buttonStyle(.plain).padding(.horizontal, 16).padding(.vertical, 4).fcCard(padding: 0)
      accountLink(.about) { NativeVersionLabel(language: language) }.buttonStyle(.plain)
    }.navigationTitle("").navigationBarTitleDisplayMode(.inline).navigationBarHidden(false)
      .fcNativeLeadingTitle { Text(l("userCenter")).font(.headline).accessibilityAddTraits(.isHeader) }
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          accountLink(.support) {
            FCServiceActionLabel(support: true, language: language)
              .overlay(alignment: .topTrailing) {
                if unreadCount > 0 {
                  Text(unreadCount > 99 ? "99+" : "\(unreadCount)")
                    .font(.caption2.weight(.semibold))
                    .monospacedDigit()
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .foregroundStyle(.white)
                    .background(FCStatus.error, in: Capsule())
                    .offset(x: 6, y: -4)
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
                }
              }
          }
            .accessibilityValue(unreadCount > 0 ? "\(unreadCount)" : "")
        }
        ToolbarItem(placement: .cancellationAction) { if presented { Button(tvText("完成", "Done", language: language), action: close) } }
      }
      .refreshable { await NativeResponseCache.shared.invalidate(); await refresh() }
  }
  @ViewBuilder
  private func accountLink<LinkLabel: View>(
    _ route: NativeAccountDestination,
    @ViewBuilder label: () -> LinkLabel
  ) -> some View {
    if #available(iOS 16, *) {
      NavigationLink(value: route, label: label)
    } else if route == .support {
      NavigationLink(destination: destination(route), isActive: $legacySupportActive, label: label)
    } else {
      NavigationLink(destination: destination(route), label: label)
    }
  }

  private var divider: some View { Rectangle().fill(scheme == .dark ? FCFlutterStyle.darkOutline.opacity(0.18) : FCFlutterStyle.divider).frame(height: 1).padding(.leading, 40) }
  private func route(_ key: String, icon: String, _ route: NativeAccountDestination) -> some View {
    accountLink(route) { FCFlutterRow(title: l(key), icon: icon, tileIcon: true) }
  }
}
