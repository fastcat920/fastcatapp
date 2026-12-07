import SwiftUI

struct NativeOrderDetailContent: View {
  @Environment(\.colorScheme) private var scheme
  let order: NativeJSON
  let plan: NativeJSON
  let trade: String
  let methods: [NativeJSON]
  @Binding var method: String
  let language: String
  let currency: String
  let busy: Bool
  let refresh: () -> Void
  let pay: () -> Void
  let cancel: () -> Void
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private func money(_ cents: Double) -> String { NativeMoney.symbol(currency) + String(format: "%.2f", cents / 100) }
  private var status: Int { Int(order["status"].number ?? -1) }
  private var deposit: Bool { order["period"].text == "deposit" }
  private var bill: NativeLockedOrderBill {
    .init(total: order["total_amount"].number ?? 0, balance: order["balance_amount"].number ?? 0,
          discount: order["discount_amount"].number ?? 0, activity: order["flash_sale_discount_amount"].number ?? 0,
          coupon: order["coupon_discount_amount"].number ?? 0, surplus: order["surplus_amount"].number ?? 0,
          refund: order["refund_amount"].number ?? 0, deposit: deposit, depositAmount: order["deposit_amount"].number ?? 0,
          commission: order["actual_commission_balance"].number ?? order["commission_balance"].number ?? 0,
          planPrice: plan[order["period"].text].number ?? 0)
  }
  private var fee: Double {
    if let locked = order["handling_amount"].number, status != 0 || order["payment_id"].text.isEmpty || order["payment_id"].text == method { return max(0, locked) }
    guard status == 0, bill.due > 0, let selected = methods.first(where: { $0["id"].text == method }) else { return 0 }
    return max(0, selected["handling_fee_fixed"].number ?? 0) + (bill.due * max(0, selected["handling_fee_percent"].number ?? 0) / 100).rounded()
  }
  private var statusColor: Color { FCFlutterStyle.orderStatus(status, scheme: scheme) }
  private var amountColor: Color { scheme == .dark ? .white : .accentColor }
  private var mutedValue: Color { Color.primary.opacity(0.48) }
  private func l(_ key: String) -> String { FCFlutterText.get(key, language: language) }
  var body: some View {
    VStack(spacing: 16) {
      section(l("fcboardProductInfo")) {
        info(l("fcboardPlanName"), deposit ? FCFlutterText.get("fcboardRechargeBalance", language: language) : !plan["name"].text.isEmpty ? plan["name"].text : !order["plan_name"].text.isEmpty ? order["plan_name"].text : FCFlutterText.get("fcboardUnknownPlan", language: language))
        info(l("fcboardPeriod"), NativeOrderText.periodKey(order["period"].text).map { FCFlutterText.get($0, language: language) } ?? order["period"].text)
        if !deposit { info(l("fcboardTraffic"), plan["transfer_enable"].number.map { $0 == 0 ? FCFlutterText.get("fcboardUnlimited", language: language) : "\(Int($0)) GB" } ?? "—") }
      }
      section(l("fcboardOrderInfo")) {
        HStack(alignment: .center, spacing: 8) {
          Text(l("fcboardOrderNumber")).fcFont(.caption, weight: .medium).foregroundStyle(.secondary)
          Text(trade).fcFont(.caption, weight: .medium).foregroundStyle(mutedValue)
            .multilineTextAlignment(.trailing).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .trailing).textSelection(.enabled)
          Button { UIPasteboard.general.string = trade } label: {
            Image(systemName: "doc.on.doc").foregroundStyle(Color.accentColor)
              .frame(width: 44, height: 44).contentShape(Rectangle())
          }.buttonStyle(.plain).accessibilityLabel(t("复制订单号", "Copy order number"))
        }
        info(l("fcboardCreatedAt"), order["created_at"].number.map { NativePlanTiming.dateText($0, includeTime: true) } ?? "—")
        info(deposit ? l("fcboardRechargeAmount") : t("套餐原价", "Original package price"), money(bill.package), color: amountColor, bold: true)
        if !deposit {
          if bill.activity > 0 { adjustment(t("限时优惠", "Limited-time offer"), bill.activity) }
          if let value = order["surplus_amount"].number, value > 0 { adjustment(t("旧套餐抵扣", "Previous package credit"), value) }
          if bill.coupon > 0 { adjustment(t("优惠券优惠", "Coupon discount"), bill.coupon) }
          if bill.member > 0 { adjustment(t("会员等级优惠", "Member discount"), bill.member) }
        } else {
          if let bonus = order["bounus"].number ?? order["deposit_bonus_amount"].number, bonus > 0 { info(l("fcboardRechargeBonus"), "+" + money(bonus), color: FCStatus.success, bold: true) }
          info(l("fcboardCreditedAmount"), (order["get_amount"].number ?? order["deposit_credited_amount"].number).map(money) ?? "—", color: FCStatus.success, bold: true)
          if let discount = order["discount_amount"].number, discount > 0 { adjustment(l("fcboardDiscountAmount"), discount) }
          if let value = order["surplus_amount"].number, value > 0 {
            info(l("fcboardCommissionOffsetAmount"), "−" + money(value), color: .secondary)
          }
        }
        if let value = order["refund_amount"].number, value > 0 {
          info(l("fcboardRefundAmount"), "+" + money(value), color: FCFlutterStyle.orderStatus(1, scheme: scheme))
        }
        if bill.balance > 0 { info(deposit ? l("fcboardUseBalance") : t("余额抵扣", "Balance deduction"), "−" + money(bill.balance), color: amountColor, bold: true) }
        if fee > 0 { info(t("支付手续费", "Payment fee"), money(fee)) }
        Divider()
        info(status == 0 ? t("还需支付", "Amount due") : status == 2 ? t("应付金额", "Payable amount") : t("实际支付", "Actual payment"),
             money(bill.due + fee), color: amountColor, bold: true, total: true)
      }
      section(FCFlutterText.get("fcboardOrderStatus", language: language)) {
        HStack(spacing: 18) {
          Image(systemName: status == 3 || status == 4 ? "checkmark.circle.fill" : status == 2 ? "xmark.circle" : "clock").font(.system(size: 34)).foregroundStyle(statusColor).accessibilityHidden(true)
          VStack(alignment: .leading, spacing: 6) {
            Text(FCFlutterText.get(NativeOrderText.statusKey(status), language: language)).fcFont(.input, weight: .bold).foregroundStyle(statusColor)
            Text(statusDescription).fcFont(.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
          }.frame(maxWidth: .infinity, alignment: .leading)
        }
      }
      if status == 0, bill.due > 0 {
        section(t("支付方式", "Payment methods")) {
          if methods.isEmpty { Text(FCFlutterText.get("fcboardNoPaymentMethods", language: language)).foregroundStyle(.secondary) }
          ForEach(Array(methods.enumerated()), id: \.offset) { _, entry in
            Button { method = entry["id"].text } label: {
              HStack(spacing: 12) {
                Image(systemName: method == entry["id"].text ? "checkmark.circle.fill" : "circle").foregroundStyle(method == entry["id"].text ? Color.accentColor : .secondary)
                Text(entry["name"].text).foregroundStyle(.primary).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
              }.frame(minHeight: 44).padding(.horizontal, 12).padding(.vertical, 4)
                .background(method == entry["id"].text ? Color.accentColor.opacity(0.08) : .clear, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(method == entry["id"].text ? Color.accentColor : FCFlutterStyle.border, lineWidth: 1))
            }.buttonStyle(.plain).accessibilityAddTraits(method == entry["id"].text ? .isSelected : [])
          }
        }.disabled(busy)
      }
      if status == 0 {
        VStack(spacing: 10) {
          Button(action: pay) { Text(bill.due > 0 ? FCFlutterText.get("fcboardPayNow", language: language) : t("余额支付", "Pay with balance")) }
            .buttonStyle(FCFlutterPrimaryButtonStyle(busy: busy)).disabled(busy || (bill.due > 0 && method.isEmpty))
          Button(action: refresh) { Label(t("我已支付，检查结果", "I have paid · Check status"), systemImage: "arrow.clockwise").frame(maxWidth: .infinity, minHeight: 44) }.disabled(busy)
          Button(t("取消订单", "Cancel order"), role: .destructive, action: cancel).frame(minHeight: 44).disabled(busy)
        }
      }
    }
  }
  private var statusDescription: String {
    switch status {
    case 0: return t("请选择支付方式并完成支付。", "Choose a payment method and complete your payment.")
    case 1: return t("支付已确认，正在开通服务，请稍候。", "Payment confirmed. Your service is being activated.")
    case 2: return t("订单已取消，无需支付。", "This order was cancelled. No payment is required.")
    case 3: return t("订单已完成，服务已生效。", "Order completed. Your service is active.")
    case 4: return t("订单金额已折抵到新订单。", "This order has been credited to a new order.")
    default: return t("请下拉刷新获取最新状态。", "Pull to refresh for the latest status.")
    }
  }
  private func info(_ title: String, _ value: String, color: Color? = nil, bold: Bool = false, total: Bool = false) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 12) {
      Text(title).fcFont(total ? .body : .caption, weight: .medium).foregroundStyle(.secondary)
      Text(value).fcFont(total ? .heading : bold ? .body : .caption, weight: bold ? .bold : .semibold)
        .foregroundStyle(color ?? mutedValue).multilineTextAlignment(.trailing)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }.fixedSize(horizontal: false, vertical: true)
  }

  private func adjustment(_ title: String, _ value: Double) -> some View {
    info(title, "−" + money(value), color: FCStatus.success)
  }

  private func section<Content: View>(_ title: String, @ViewBuilder content: @escaping () -> Content) -> some View {
    FCFlutterSection(title, spacing: 12, content: content)
  }
}
