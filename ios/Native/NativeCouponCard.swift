import SwiftUI

struct NativeCouponCard: View {
  let coupon: NativeJSON
  let language: String
  var planNames: [String: String] = [:]
  @Environment(\.colorScheme) private var scheme
  @Environment(\.dynamicTypeSize) private var typeSize
  private func t(_ zh: String, _ en: String) -> String { tvText(zh, en, language: language) }
  private var template: NativeJSON { coupon["template"] }
  private var status: String {
    switch coupon["status"].text {
    case "locked": return t("订单占用中", "Reserved for order")
    case "pending": return t("待生效", "Upcoming")
    case "used": return t("已使用", "Used")
    case "expired": return t("已过期", "Expired")
    case "revoked": return t("已失效", "Inactive")
    default: return t("可使用", "Available")
    }
  }
  private func localized(_ key: String) -> String {
    let english = TVLanguage.resolved(from: language).locale.languageCode == "en"
    let translated = english ? template[key + "_en"].text : ""
    return translated.isEmpty ? template[key].text : translated
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      VStack(alignment: .leading, spacing: 10) {
        if typeSize.isAccessibilitySize { value; Text(status).fcFont(.caption, weight: .medium) }
        else { HStack(alignment: .top) { value; Spacer(minLength: 8); Text(status).fcFont(.caption, weight: .medium).padding(8).background(Color.white.opacity(0.15), in: Capsule()) } }
      }.foregroundStyle(FCFlutterStyle.onPrimary(scheme)).padding(20).frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [.accentColor, Color.accentColor.opacity(0.72)], startPoint: .topLeading, endPoint: .bottomTrailing))
      VStack(alignment: .leading, spacing: 12) {
        Text(localized("name")).fcFont(.input, weight: .medium).fixedSize(horizontal: false, vertical: true)
        if !localized("description").isEmpty { Text(localized("description")).fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
        detail(t("适用套餐", "Plans"), values: template["plan_ids"].rows.map { planNames[$0.text] ?? "#" + $0.text }, fallback: t("全部套餐", "All plans"))
        detail(t("适用周期", "Periods"), values: template["periods"].rows.map { period($0.text) }, fallback: t("全部周期", "All periods"))
        Text(t("使用条件", "Conditions") + ": " + (template["first_order_only"].flag ? t("仅限首单", "First order only") : t("首购/续费/换购可用", "New, renewal or plan change"))).fcFont(.caption).fixedSize(horizontal: false, vertical: true)
        Text(template["stackable"].flag ? t("可叠加会员折扣", "Stacks with membership discount") : t("不可叠加会员折扣", "Cannot stack with membership discount")).fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        Text(t("有效期", "Valid") + ": " + date(coupon["starts_at"]) + " – " + date(coupon["expires_at"])).fcFont(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      }.padding(16)
    }.background(scheme == .dark ? FCFlutterStyle.darkCard : .white)
      .clipShape(RoundedRectangle(cornerRadius: 20))
      .overlay { RoundedRectangle(cornerRadius: 20).stroke(FCFlutterStyle.border.opacity(scheme == .dark ? 0.12 : 1), lineWidth: 1) }
  }
  private var value: some View {
    VStack(alignment: .leading, spacing: 7) {
      Text(discountLabel).fcFont(.price, weight: .medium).fixedSize(horizontal: false, vertical: true)
      Text(template["discount_type"].text == "percent" ? t("折扣券", "Discount coupon") : t("金额券", "Amount coupon")).fcFont(.caption)
    }
  }
  private var discountLabel: String {
    let value = template["discount_value"].number ?? 0
    if template["discount_type"].text == "percent" { return String(format: "%g%%", value) }
    let symbol = UserDefaults.standard.string(forKey: "native.currency.symbol") ?? "¥"
    return (symbol.isEmpty ? "¥" : symbol) + String(format: "%.2f", value / 100)
  }
  private func detail(_ title: String, values: [String], fallback: String) -> some View {
    Text(title + ": " + (values.isEmpty ? fallback : values.joined(separator: ", "))).fcFont(.caption).fixedSize(horizontal: false, vertical: true)
  }
  private func date(_ value: NativeJSON) -> String {
    let parsed = value.number.map { Date(timeIntervalSince1970: $0) } ?? ISO8601DateFormatter().date(from: value.text)
    return parsed?.formatted(.dateTime.year().month(.twoDigits).day(.twoDigits).locale(TVLanguage.resolved(from: language).locale)) ?? (value.text.isEmpty ? "—" : value.text)
  }
  private func period(_ key: String) -> String {
    let map = ["month_price": "fcboardMonthlyPayment", "quarter_price": "fcboardQuarterlyPayment", "half_year_price": "fcboardHalfYearlyPayment", "year_price": "fcboardYearlyPayment", "two_year_price": "fcboardTwoYearPayment", "three_year_price": "fcboardThreeYearPayment", "onetime_price": "fcboardOneTimePayment"]
    return map[key].map { FCFlutterText.get($0, language: language) } ?? key
  }
}
