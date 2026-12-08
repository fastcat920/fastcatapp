import SwiftUI

/// A native, fixed leading navigation title, sized to its actual text.
/// iOS 26 otherwise treats custom toolbar text as a compact glass item.
private struct FCNativeLeadingTitleModifier<Title: View>: ViewModifier {
  let enabled: Bool
  let plain: Bool
  let title: Title
  @ViewBuilder func body(content: Content) -> some View {
    if !enabled { content }
    else if #available(iOS 26.0, *), plain {
      content.toolbar {
        ToolbarItem(placement: .navigationBarLeading) { title.fixedSize(horizontal: true, vertical: false) }
          .sharedBackgroundVisibility(.hidden)
      }
    } else {
      content.toolbar {
        ToolbarItem(placement: .navigationBarLeading) { title.fixedSize(horizontal: true, vertical: false) }
      }
    }
  }
}

extension View {
  func fcNativeLeadingTitle<Title: View>(enabled: Bool = true, plain: Bool = true, @ViewBuilder title: () -> Title) -> some View {
    modifier(FCNativeLeadingTitleModifier(enabled: enabled, plain: plain, title: title()))
  }
}

/// One adaptive palette for success, pending and failure, shared with latency.
enum FCStatus {
  static let success = adaptive(0x4CAF50, 0x66BB6A)
  static let warning = adaptive(0xFF9800, 0xFFB74D)
  static let error = adaptive(0xF44336, 0xEF5350)
  private static func adaptive(_ light: UInt32, _ dark: UInt32) -> Color {
    Color(UIColor { traits in
      let value = traits.userInterfaceStyle == .dark ? dark : light
      return UIColor(red: Double((value >> 16) & 255) / 255, green: Double((value >> 8) & 255) / 255, blue: Double(value & 255) / 255, alpha: 1)
    })
  }
}

/// Values mirrored from lib/fcboard/features/shared/styles/ui_tokens.dart.
enum FCFlutterStyle {
  static func hex(_ value: UInt32) -> Color { Color(red: Double((value >> 16) & 255) / 255, green: Double((value >> 8) & 255) / 255, blue: Double(value & 255) / 255) }
  static func orderStatus(_ status: Int, scheme: ColorScheme) -> Color {
    let palette: [UInt32] = scheme == .dark
      ? [0xFFB74D, 0x42A5F5, 0xEF5350, 0x66BB6A, 0xAB47BC]
      : [0xFF9800, 0x2196F3, 0xF44336, 0x4CAF50, 0x9C27B0]
    return hex(palette.indices.contains(status) ? palette[status] : 0x90909A)
  }
  // Material SchemeContent, seed #4566AE, contrast 0: same defaults as Flutter.
  static func primary(_ scheme: ColorScheme) -> Color { hex(scheme == .dark ? 0xB0C6FF : 0x2A4D94) }
  static let darkPage = hex(0x121318)
  static let darkCard = hex(0x1A1B20)
  static let darkOutline = hex(0x8E909C)
  static let darkText = hex(0xE2E2E8)
  static func fieldError(_ scheme: ColorScheme) -> Color { FCStatus.error }
  static let page = Color(red: 250 / 255, green: 251 / 255, blue: 253 / 255)
  static let border = Color(red: 238 / 255, green: 240 / 255, blue: 244 / 255)
  static let input = Color(red: 245 / 255, green: 247 / 255, blue: 250 / 255)
  static let divider = Color(red: 240 / 255, green: 242 / 255, blue: 245 / 255)
  static let chevron = Color(red: 188 / 255, green: 195 / 255, blue: 206 / 255)
  static let radius: CGFloat = 20
  static let fieldRadius: CGFloat = 14
  static let pageInset: CGFloat = 16
  static func onPrimary(_ scheme: ColorScheme) -> Color {
    scheme == .dark ? hex(0x002D6E) : .white
  }
}

enum FCFlutterText {
  private static let en = read("en")
  private static let zh = read("zh_CN")
  private static func read(_ name: String) -> [String: String] {
    guard let url = Bundle.main.url(forResource: name, withExtension: "json", subdirectory: "FlutterUI"),
          let data = try? Data(contentsOf: url),
          let value = try? JSONDecoder().decode([String: String].self, from: data) else { return [:] }
    return value
  }
  static func get(_ key: String, language: String, fallback: String = "") -> String {
    (TVLanguage.resolved(from: language).locale.languageCode == "zh" ? zh[key] : en[key]) ?? (fallback.isEmpty ? key : fallback)
  }
  static func format(_ key: String, language: String, arguments: [String]) -> String {
    arguments.enumerated().reduce(get(key, language: language)) { $0.replacingOccurrences(of: "{\($1.offset)}", with: $1.element) }
  }
}

struct FCFlutterIcon: View {
  let name: String
  var size: CGFloat = 24
  var color: Color? = .accentColor
  private static let glyphs: [String: UInt32] = {
    guard let url = Bundle.main.url(forResource: "icons", withExtension: "json", subdirectory: "FlutterUI"),
          let data = try? Data(contentsOf: url) else { return [:] }
    return (try? JSONDecoder().decode([String: UInt32].self, from: data)) ?? [:]
  }()
  var body: some View {
    let glyph = Text(UnicodeScalar(Self.glyphs[name] ?? 0xe88e).map(String.init) ?? "")
      .font(.custom("MaterialIcons-Regular", fixedSize: size))
    Group { if let color { glyph.foregroundStyle(color) } else { glyph } }
      .frame(width: size, height: size).accessibilityHidden(true)
  }
}

enum FCFlutterFont: CGFloat {
  case caption = 12, feature = 13, body = 14, input = 16, heading = 18, page = 22, amount = 24, price = 28
}

private struct FCFlutterFontModifier: ViewModifier {
  let role: FCFlutterFont
  let weight: Font.Weight
  @ScaledMetric(relativeTo: .body) private var scale = 1
  func body(content: Content) -> some View { content.font(.system(size: role.rawValue * min(1.4, scale), weight: weight)) }
}

struct FCFlutterCard: ViewModifier {
  var padding: CGFloat = 16
  var radius: CGFloat = FCFlutterStyle.radius
  @Environment(\.colorScheme) private var scheme
  func body(content: Content) -> some View {
    content.padding(padding).frame(maxWidth: .infinity, alignment: .leading)
      .background(scheme == .dark ? FCFlutterStyle.darkCard : .white, in: RoundedRectangle(cornerRadius: radius))
      .overlay { RoundedRectangle(cornerRadius: radius).stroke(scheme == .dark ? FCFlutterStyle.darkOutline.opacity(0.18) : FCFlutterStyle.border, lineWidth: 1) }
  }
}

struct FCFlutterPage<Content: View>: View {
  var maxWidth: CGFloat = 760
  var topInset: CGFloat = 12
  @ViewBuilder var content: () -> Content
  @Environment(\.colorScheme) private var scheme
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 12, content: content)
        .padding(.horizontal, 16).padding(.top, topInset).padding(.bottom, 24)
        .frame(maxWidth: maxWidth).frame(maxWidth: .infinity)
    }.background((scheme == .dark ? FCFlutterStyle.darkPage : FCFlutterStyle.page).ignoresSafeArea())
      .fcFont(.body).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
  }
}

/// The four root screens share one fixed header and the same safe-area inset.
struct FCRootHeader<Title: View, Actions: View>: View {
  @ViewBuilder var title: () -> Title
  @ViewBuilder var actions: () -> Actions
  @Environment(\.colorScheme) private var scheme
  @Environment(\.dynamicTypeSize) private var typeSize
  var body: some View {
    Group {
      if typeSize.isAccessibilitySize {
        VStack(alignment: .leading, spacing: 8) {
          title().fcFont(.page, weight: .medium).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
          actions().fcFont(.body).frame(maxWidth: .infinity, alignment: .trailing)
        }
      } else {
        HStack(spacing: 12) {
          title().fcFont(.page, weight: .medium).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
          Spacer(minLength: 8)
          actions().fcFont(.body)
        }
      }
    }.frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
      .padding(.horizontal, 16).padding(.vertical, 4)
      .background(scheme == .dark ? FCFlutterStyle.darkPage : FCFlutterStyle.page)
  }
}

struct FCFlutterRow: View {
  let title: String
  let icon: String
  var subtitle: String? = nil
  var value: String? = nil
  var chevron = true
  var tileIcon = false
  var iconSize: CGFloat? = nil
  var iconColor: Color? = nil
  @Environment(\.colorScheme) private var scheme
  @Environment(\.dynamicTypeSize) private var typeSize
  var body: some View {
    HStack(spacing: 16) {
      FCFlutterIcon(name: icon, size: iconSize ?? (tileIcon && scheme == .light ? 20 : 24), color: iconColor ?? .accentColor)
        .frame(width: tileIcon ? 36 : 24, height: tileIcon ? 36 : 24)
        .background(tileIcon && scheme == .light ? Color.accentColor.opacity(0.1) : .clear, in: RoundedRectangle(cornerRadius: 10))
      VStack(alignment: .leading, spacing: 4) {
        Text(title).fcFont(.input).foregroundStyle(.primary).fixedSize(horizontal: false, vertical: true)
        if let subtitle { Text(subtitle).fcFont(.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
        if typeSize.isAccessibilitySize, let value { Text(value).fcFont(.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
      }.frame(maxWidth: .infinity, alignment: .leading)
      if !typeSize.isAccessibilitySize, let value { Text(value).fcFont(.body).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true) }
      if chevron { FCFlutterIcon(name: "chevron_right", size: 24, color: scheme == .dark ? .secondary : FCFlutterStyle.chevron) }
    }.frame(minHeight: 52).padding(.vertical, 2).contentShape(Rectangle())
  }
}

struct FCFlutterPrimaryButtonStyle: ButtonStyle {
  var fill: Color = .accentColor
  var busy = false
  var horizontalPadding: CGFloat = 14
  @Environment(\.isEnabled) private var enabled
  @Environment(\.colorScheme) private var scheme
  func makeBody(configuration: Configuration) -> some View {
    configuration.label.fcFont(.input, weight: .medium)
      .foregroundStyle(enabled || busy ? FCFlutterStyle.onPrimary(scheme) : (scheme == .dark ? FCFlutterStyle.darkText : Color.primary).opacity(0.38)).frame(maxWidth: .infinity, minHeight: 48)
      .padding(.horizontal, horizontalPadding)
      .background(enabled || busy ? fill.opacity(configuration.isPressed ? 0.82 : 1) : (scheme == .dark ? FCFlutterStyle.darkText : Color.primary).opacity(0.12),
                  in: RoundedRectangle(cornerRadius: FCFlutterStyle.fieldRadius))
  }
}

struct FCNativeTabBarVisibility: ViewModifier {
  let hidden: Bool
  @ViewBuilder func body(content: Content) -> some View {
    if #available(iOS 16.0, *) { content.toolbar(hidden ? .hidden : .visible, for: .tabBar) }
    else { content }
  }
}

struct FCFlutterForm<Content: View>: View {
  var maxWidth: CGFloat = 760
  @ViewBuilder var content: () -> Content
  var body: some View { FCFlutterPage(maxWidth: maxWidth, content: content).buttonStyle(.plain) }
}

struct FCFlutterSection<Content: View>: View {
  var title: String?
  var spacing: CGFloat
  var verticalInset: CGFloat
  @ViewBuilder var content: () -> Content
  init(_ title: String? = nil, spacing: CGFloat = 16, verticalInset: CGFloat? = nil, @ViewBuilder content: @escaping () -> Content) {
    self.title = title; self.spacing = spacing; self.verticalInset = verticalInset ?? (spacing == 0 ? 4 : 16); self.content = content
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      if let title, !title.isEmpty { Text(title).fcFont(.body, weight: .semibold).foregroundStyle(.secondary) }
      VStack(alignment: .leading, spacing: spacing, content: content)
        .padding(.horizontal, 16).padding(.vertical, verticalInset).fcCard(padding: 0)
    }
  }
}

extension View {
  func fcFont(_ role: FCFlutterFont, weight: Font.Weight = .regular) -> some View { modifier(FCFlutterFontModifier(role: role, weight: weight)) }
  func fcCard(padding: CGFloat = 16, radius: CGFloat = FCFlutterStyle.radius) -> some View { modifier(FCFlutterCard(padding: padding, radius: radius)) }
}

/// Both signed-out and account screens use the same version entry and action.
struct NativeVersionLink<Destination: View>: View {
  let language: String
  @ViewBuilder var destination: () -> Destination
  var body: some View {
    NavigationLink(destination: destination) {
      NativeVersionLabel(language: language)
    }.buttonStyle(.plain)
  }
}

struct NativeVersionLabel: View {
  let language: String
  var body: some View {
    Text(tvText("当前版本：V", "Current version: V", language: language) + (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""))
      .fcFont(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, minHeight: 44)
  }
}

struct NativeCouponEntryIcon: View {
  let count: Int
  var body: some View {
    ZStack(alignment: .topTrailing) {
      if count > 0 {
        LinearGradient(colors: [FCFlutterStyle.hex(0xFF6B6B), FCFlutterStyle.hex(0xFFB020), FCFlutterStyle.hex(0x6C63FF)], startPoint: .leading, endPoint: .trailing)
          .frame(width: 24, height: 24).mask(FCFlutterIcon(name: "confirmation_number_rounded", size: 24, color: .white))
      } else { FCFlutterIcon(name: "confirmation_number_outlined", size: 24, color: .secondary) }
      if count > 0 {
        Text(count > 9 ? "9+" : String(count)).font(.system(size: 9, weight: .bold)).foregroundStyle(.white)
          .padding(.horizontal, 3).frame(minWidth: 14, minHeight: 14).background(FCStatus.error, in: Capsule()).offset(x: 5, y: -5)
      }
    }.accessibilityHidden(true)
  }
}

/// Keeps the system segmented control rendering at the home page’s 40pt height.
struct NativeTallModePicker<Value: Equatable>: UIViewRepresentable {
  @ScaledMetric(relativeTo: .body) private var textSize: CGFloat = 14
  let titles: [String]
  let values: [Value]
  @Binding var selection: Value
  var enabled = true

  final class Control: UISegmentedControl {
    override var intrinsicContentSize: CGSize { CGSize(width: super.intrinsicContentSize.width, height: 40) }
  }
  final class Coordinator: NSObject {
    var parent: NativeTallModePicker
    init(_ parent: NativeTallModePicker) { self.parent = parent }
    @objc func changed(_ sender: UISegmentedControl) {
      let index = sender.selectedSegmentIndex
      if parent.values.indices.contains(index) { parent.selection = parent.values[index] }
    }
  }
  func makeCoordinator() -> Coordinator { Coordinator(self) }
  func makeUIView(context: Context) -> Control {
    let view = Control(items: titles)
    view.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .valueChanged)
    view.setContentHuggingPriority(.defaultLow, for: .horizontal)
    return view
  }
  func updateUIView(_ view: Control, context: Context) {
    context.coordinator.parent = self
    for (index, title) in titles.enumerated() { view.setTitle(title, forSegmentAt: index) }
    let font = UIFont.systemFont(ofSize: min(19.6, textSize), weight: .bold)
    view.setTitleTextAttributes([.font: font], for: .normal)
    view.setTitleTextAttributes([.font: font], for: .selected)
    view.selectedSegmentIndex = values.firstIndex(of: selection) ?? UISegmentedControl.noSegment
    view.isEnabled = enabled
  }
}

/// Shared label for the existing website and support navigation actions.
struct FCServiceActionLabel: View {
  let support: Bool
  let language: String
  var body: some View {
    HStack(spacing: 4) {
      FCFlutterIcon(name: support ? "support_agent_outlined" : "language_outlined", size: 18)
      Text(support ? tvText("客服", "Support", language: language) : FCFlutterText.get("officialWebsite", language: language))
    }
    .font(.subheadline)
    .foregroundStyle(Color.accentColor)
    .fixedSize()
    .frame(minWidth: 72, minHeight: 32)
  }
}
