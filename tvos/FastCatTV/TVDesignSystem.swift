import SwiftUI
import UIKit

enum TVLanguage: String, CaseIterable, Sendable {
  case system
  case simplifiedChinese = "zh-CN"
  case english = "en"

  static let preferenceKey = "fastcat.tv.language"

  static func resolved(from rawValue: String) -> TVLanguage {
    let selected = TVLanguage(rawValue: rawValue) ?? .system
    guard selected == .system else { return selected }
    return Locale.preferredLanguages.first?.lowercased().hasPrefix("zh") == true
      ? .simplifiedChinese : .english
  }

  var locale: Locale {
    Locale(identifier: self == .simplifiedChinese ? "zh_CN" : "en_US")
  }

  var displayName: String {
    switch self {
    case .system: return "跟随系统 / System"
    case .simplifiedChinese: return "简体中文"
    case .english: return "English"
    }
  }
}

func tvText(_ chinese: String, _ english: String, language: String) -> String {
#if os(tvOS)
  TVLanguage.resolved(from: language) == .simplifiedChinese ? chinese : (TVSharedResources.strings[chinese] ?? english)
#else
  TVLanguage.resolved(from: language) == .simplifiedChinese ? chinese : english
#endif
}

#if os(tvOS)
/// Shared design dimensions are converted to native points exactly once.
/// Font enlargement is separate; responsive decisions use design-space sizes.
enum TVLayout {
  static var interfaceScale: CGFloat {
    let bounds = UIScreen.main.bounds
    return CGFloat(TVDesignMetrics.density(width: Double(bounds.width), height: Double(bounds.height)))
  }
  static func logicalSize(_ native: CGSize) -> CGSize {
    CGSize(width: native.width / (interfaceScale * controlScale), height: native.height / (interfaceScale * controlScale))
  }
  static let controlScale: CGFloat = 1.3
  static let textScale: CGFloat = 1.4

  static func value(_ designValue: CGFloat) -> CGFloat {
    let outputScale = max(UIScreen.main.scale, 1)
    return (designValue * outputScale).rounded() / outputScale
  }

  static func interfaceValue(_ designValue: CGFloat) -> CGFloat {
    value(designValue * interfaceScale * controlScale)
  }
}

@inline(__always)
func tv(_ designValue: CGFloat) -> CGFloat {
  TVLayout.interfaceValue(designValue)
}

/// Structural values use the same logical-pixel scale as reusable controls.
@inline(__always)
func tvLayout(_ designValue: CGFloat) -> CGFloat {
  TVLayout.value(designValue)
}

/// Generated from config.yaml and the same ARB files used by Flutter.
private enum TVSharedResources {
  static let data: [String: Any] = {
    guard let url = Bundle.main.url(forResource: "tv_design_contract", withExtension: "json"),
          let content = try? Data(contentsOf: url),
          let result = try? JSONSerialization.jsonObject(with: content) as? [String: Any]
    else { return [:] }
    return result
  }()
  static let strings = data["strings"] as? [String: String] ?? [:]
  static func color(_ key: String, dark: Bool, fallback: UInt32) -> UIColor {
    let palette = data[dark ? "dark" : "light"] as? [String: NSNumber]
    let value = palette?[key]?.uint32Value ?? fallback
    return UIColor(red: CGFloat((value >> 16) & 255) / 255,
      green: CGFloat((value >> 8) & 255) / 255,
      blue: CGFloat(value & 255) / 255, alpha: 1)
  }
}

/// A single window-level owner. Automatic explicitly removes the override;
/// a nil SwiftUI presentation preference can retain a modal's previous style.
struct TVWindowAppearance: UIViewRepresentable {
  let mode: String
  let legacyDark: Bool

  func makeUIView(context: Context) -> AppearanceView { AppearanceView() }
  func updateUIView(_ view: AppearanceView, context: Context) {
    view.style = UIUserInterfaceStyle(rawValue:
      TVThemePreference.windowStyle(mode: mode, legacyDark: legacyDark)) ?? .unspecified
    view.apply()
  }

  final class AppearanceView: UIView {
    var style: UIUserInterfaceStyle = .unspecified
    override func didMoveToWindow() {
      super.didMoveToWindow()
      apply()
    }
    func apply() {
      guard let window else { return }
      // Presentations and their child hosts inherit from the window as well.
      // Never derive the requested style from already overridden traits.
      func clearPresentationOverrides(_ controller: UIViewController) {
        if controller.overrideUserInterfaceStyle != .unspecified {
          controller.overrideUserInterfaceStyle = .unspecified
        }
        for child in controller.children { clearPresentationOverrides(child) }
        if let presented = controller.presentedViewController { clearPresentationOverrides(presented) }
      }
      if let root = window.rootViewController { clearPresentationOverrides(root) }
      window.overrideUserInterfaceStyle = style
      NSLog("[TVAppearance] window override=%ld effective=%ld", style.rawValue,
            window.traitCollection.userInterfaceStyle.rawValue)
    }
  }
}

enum TVTheme {
  static let modeKey = "fastcat.tv.theme-mode"
  static let preferenceKey = "fastcat.tv.prefers-dark-theme"
  static let background = dynamicColor(
    light: hex(0xFAFBFD), dark: hex(0x121318)
  )
  static let surface = dynamicColor(
    light: .white, dark: hex(0x1A1B20)
  )
  static let surfaceStrong = dynamicColor(
    light: hex(0xF0F2F5), dark: hex(0x1E1F25)
  )
  static let surfaceHighest = sharedColor("surfaceContainerHighest", light: 0xE2E2E9, dark: 0x33353A)
  static let inputFill = dynamicColor(light: hex(0xF5F7FA), dark: hex(0x1E1F25))
  static let stroke = dynamicColor(
    light: hex(0xEEF0F4), dark: hex(0x8F9099, alpha: 0.18)
  )
  static let primary = sharedColor("primary", light: 0x475D91, dark: 0xB0C6FF)
  static let primaryBright = primary
  static let primaryContainer = sharedColor("primaryContainer", light: 0xD9E2FF, dark: 0x2E4578)
  static let onPrimaryContainer = sharedColor("onPrimaryContainer", light: 0x2E4578, dark: 0xD9E2FF)
  static let focusRing = primary
  static let success = dynamicColor(light: hex(0x4CAF50), dark: hex(0x66BB6A))
  static let danger = dynamicColor(light: hex(0xF44336), dark: hex(0xEF5350))
  static let warning = dynamicColor(light: hex(0xFF9800), dark: hex(0xFFB74D))
  static let error = dynamicColor(light: hex(0xBA1A1A), dark: hex(0xFFB4AB))
  static let errorContainer = dynamicColor(light: hex(0xFFDAD6), dark: hex(0x93000A))
  static let textPrimary = sharedColor("onSurface", light: 0x1A1B20, dark: 0xE2E2E9)
  static let textSecondary = sharedColor("onSurfaceVariant", light: 0x44464F, dark: 0xC5C6D0)
  static let outline = sharedColor("outline", light: 0x757780, dark: 0x8F9099)
  static let outlineVariant = sharedColor("outlineVariant", light: 0xC5C6D0, dark: 0x44464F)
  static let inputBorder = dynamicColor(light: hex(0xEEF0F4), dark: hex(0x8F9099))
  static let onPrimary = sharedColor("onPrimary", light: 0xFFFFFF, dark: 0x152E60)
  static let cardRadius: CGFloat = tv(20)
  static let compactRadius: CGFloat = tv(14)
  static let controlRadius: CGFloat = tv(12)
  static let smallRadius: CGFloat = tv(10)
  static let focusWidth: CGFloat = tv(2)

  private static func sharedColor(_ key: String, light: UInt32, dark: UInt32) -> Color {
    dynamicColor(light: TVSharedResources.color(key, dark: false, fallback: light),
      dark: TVSharedResources.color(key, dark: true, fallback: dark))
  }

  private static func dynamicColor(light: UIColor, dark: UIColor) -> Color {
    Color(uiColor: UIColor { traits in
      traits.userInterfaceStyle == .dark ? dark : light
    })
  }

  private static func hex(_ value: UInt32, alpha: CGFloat = 1) -> UIColor {
    UIColor(
      red: CGFloat((value >> 16) & 0xff) / 255,
      green: CGFloat((value >> 8) & 0xff) / 255,
      blue: CGFloat(value & 0xff) / 255,
      alpha: alpha
    )
  }
}

enum TVFont {
  static func bold(_ size: CGFloat) -> Font {
    .custom("Roboto-Medium", fixedSize: TVLayout.value(size * TVLayout.interfaceScale * TVLayout.textScale)).weight(.bold)
  }
  static func regular(_ size: CGFloat) -> Font {
    .custom("Roboto-Regular", fixedSize: TVLayout.value(size * TVLayout.interfaceScale * TVLayout.textScale))
  }

  static func medium(_ size: CGFloat) -> Font {
    .custom("Roboto-Medium", fixedSize: TVLayout.value(size * TVLayout.interfaceScale * TVLayout.textScale))
  }
}

/// Android TV authentication intentionally uses 1.0× text, unlike the dashboard.
enum TVAuthFont {
  static func regular(_ size: CGFloat) -> Font {
    .custom("Roboto-Regular", fixedSize: tv(size))
  }
  static func medium(_ size: CGFloat) -> Font {
    .custom("Roboto-Medium", fixedSize: tv(size))
  }
}

enum MaterialGlyph: String {
  case articleOutlined = "\u{ee93}"
  case close = "\u{e16a}"
  case brightnessSix = "\u{e10a}"
  case route = "\u{f0561}"
  case liveTV = "\u{e387}"
  case infoOutlined = "\u{e33d}"
  case logout = "\u{e3b3}"
  case deleteForever = "\u{e1ba}"
  case systemUpdateOutlined = "\u{f41a}"

  case settingsOutlined = "\u{f36e}"
  case altRoute = "\u{e080}"
  case arrowBack = "\u{e092}"
  case campaignOutlined = "\u{ef27}"
  case checkBox = "\u{e157}"
  case checkBoxOutlineBlank = "\u{e158}"
  case checkCircle = "\u{e159}"
  case chevronRight = "\u{e15f}"
  case circleOutlined = "\u{ef53}"
  case darkModeOutlined = "\u{ef9f}"
  case emailOutlined = "\u{f018}"
  case language = "\u{e366}"
  case languageOutlined = "\u{f14f}"
  case hubOutlined = "\u{f0616}"
  case lightModeOutlined = "\u{f162}"
  case lockOutlined = "\u{f197}"
  case logoutOutlined = "\u{f199}"
  case networkCheck = "\u{e424}"
  case passwordOutlined = "\u{f25e}"
  case personAddOutlined = "\u{f278}"
  case personOutline = "\u{e497}"
  case powerSettingsNew = "\u{e4e3}"
  case qrCodeOutlined = "\u{f2d8}"
  case refresh = "\u{e514}"
  case verifiedUserOutlined = "\u{f47d}"
  case wifiOff = "\u{e6eb}"
}

struct MaterialIcon: View {
  let glyph: MaterialGlyph
  let size: CGFloat
  var color: Color = TVTheme.textPrimary

  var body: some View {
    Text(glyph.rawValue)
      .font(.custom("MaterialIcons-Regular", fixedSize: tv(size)))
      .foregroundStyle(color)
      .frame(width: tv(size), height: tv(size))
  }
}

/// A full-screen native canvas. Individual pages own their responsive
/// breakpoints just like their Android TV counterparts.
struct TVDesignCanvas<Content: View>: View {
  @ViewBuilder let content: () -> Content

  var body: some View {
    content()
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    .ignoresSafeArea()
  }
}

private struct TVBareButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
  }
}

struct TVFocusButton<Label: View>: View {
  @Environment(\.isEnabled) private var isEnabled
  let action: () -> Void
  let cornerRadius: CGFloat
  let autofocus: Bool
  let externalFocus: FocusState<Bool>.Binding?
  @ViewBuilder let label: (Bool) -> Label

  @FocusState private var focused: Bool

  init(
    cornerRadius: CGFloat = TVTheme.compactRadius,
    autofocus: Bool = false,
    focus: FocusState<Bool>.Binding? = nil,
    action: @escaping () -> Void,
    @ViewBuilder label: @escaping (Bool) -> Label
  ) {
    self.action = action
    self.cornerRadius = cornerRadius
    self.autofocus = autofocus
    self.externalFocus = focus
    self.label = label
  }

  var body: some View {
    let focusBinding = externalFocus ?? $focused
    let isFocused = externalFocus?.wrappedValue ?? focused
    let visuallyFocused = isEnabled && isFocused
    Button(action: action) { label(visuallyFocused) }
      .buttonStyle(TVBareButtonStyle())
      .focused(focusBinding)
      .overlay {
        RoundedRectangle(cornerRadius:cornerRadius,style:.continuous)
          .strokeBorder(visuallyFocused ? TVTheme.focusRing:.clear,lineWidth:TVTheme.focusWidth)
          .allowsHitTesting(false)
      }
      .animation(.easeOut(duration: 0.15), value: visuallyFocused)
      .onAppear {
        if autofocus {
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if let externalFocus { externalFocus.wrappedValue = true }
            else { focused = true }
          }
        }
      }
      .focusEffectDisabled()
  }
}

struct TVGlassCard<Content: View>: View {
  @Environment(\.colorScheme) private var colorScheme
  let cornerRadius: CGFloat
  let showsShadow: Bool
  @ViewBuilder let content: () -> Content

  init(cornerRadius: CGFloat = TVTheme.cardRadius, showsShadow: Bool = true, @ViewBuilder content: @escaping () -> Content) {
    self.cornerRadius = cornerRadius
    self.showsShadow = showsShadow
    self.content = content
  }

  var body: some View {
    content()
      .background(TVTheme.surface)
      .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
      .overlay {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
          .strokeBorder(TVTheme.stroke, lineWidth: tv(1))
      }
      .shadow(color: colorScheme == .dark || !showsShadow ? .clear : Color.black.opacity(0.08), radius: tv(14), x: tv(0), y: tv(4))
  }
}

struct TVToolbarButton: View {
  let title: String
  let icon: MaterialGlyph
  var horizontalPadding: CGFloat = 16
  var cornerRadius: CGFloat = TVTheme.smallRadius
  var height: CGFloat = 40
  var focus: FocusState<Bool>.Binding? = nil
  let action: () -> Void

  var body: some View {
    TVFocusButton(cornerRadius: cornerRadius, focus: focus, action: action) { _ in
      HStack(spacing: tv(8)) {
        MaterialIcon(glyph: icon, size: 20, color: TVTheme.primary)
        Text(title).font(TVFont.medium(14)).foregroundStyle(TVTheme.primary)
      }
      .padding(.horizontal, tv(horizontalPadding))
      .frame(height: tv(height))
      .background(TVTheme.primary.opacity(0.10))
      .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
  }
}

struct TVBrandLogo: View {
  private var image: UIImage? {
    guard let url = Bundle.main.url(forResource: "icon", withExtension: "png") else { return nil }
    return UIImage(contentsOfFile: url.path)
  }

  var body: some View {
    Group {
      if let image {
        Image(uiImage: image).resizable().interpolation(.high).scaledToFit()
      } else {
        MaterialIcon(glyph: .powerSettingsNew, size: 36, color: TVTheme.primary)
      }
    }
  }
}

struct TVDialog<Content: View, Actions: View>: View {
  let title: String
  let icon: MaterialGlyph?
  @ViewBuilder let content: () -> Content
  @ViewBuilder let actions: () -> Actions

  var body: some View {
    ZStack {
      Color.black.opacity(0.54).ignoresSafeArea()
      VStack(spacing: tv(0)) {
        HStack(spacing: tv(9)) {
          if let icon { MaterialIcon(glyph: icon, size: 20, color: TVTheme.primary) }
          Text(title).font(TVFont.medium(16)).foregroundStyle(TVTheme.textPrimary)
          Spacer()
        }
        .padding(tv(16))
        Rectangle().fill(TVTheme.outline.opacity(0.12)).frame(height: tv(1))
        content()
          .font(TVFont.regular(14))
          .foregroundStyle(TVTheme.textSecondary)
          .multilineTextAlignment(.leading)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(tv(16))
        Rectangle().fill(TVTheme.outline.opacity(0.12)).frame(height: tv(1))
        actions()
          .frame(maxWidth: .infinity, alignment: .trailing)
          .padding(.leading, tv(16)).padding(.trailing, tv(16)).padding(.top, tv(12)).padding(.bottom, tv(16))
      }
      .frame(width: tv(560))
      .background(TVTheme.surface)
      .clipShape(RoundedRectangle(cornerRadius: tv(24), style: .continuous))
      .overlay { RoundedRectangle(cornerRadius: tv(24), style: .continuous).strokeBorder(TVTheme.outline.opacity(0.10), lineWidth: tv(1)) }
      .shadow(color: .black.opacity(0.20), radius: tv(20), y: tv(10))
    }
    .transition(.opacity.combined(with: .scale(scale: 0.98)))
  }
}

/// Matches Flutter's compact Material latency indicator.
struct TVLatencySpinner: View {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    TimelineView(.animation(paused: reduceMotion)) { context in
      let elapsed = context.date.timeIntervalSinceReferenceDate
      let path = (elapsed / 1.333).truncatingRemainder(dividingBy: 1)
      let rotation = (elapsed / 2.222).truncatingRemainder(dividingBy: 1)
      let head = ease(min(path * 2, 1))
      let tail = ease(max(path * 2 - 1, 0))
      Circle()
        .trim(from: 0, to: reduceMotion ? 0.26 : max(0.001, (head - tail) * 0.75))
        .stroke(TVTheme.primary, style: StrokeStyle(lineWidth: tv(1.7), lineCap: .round))
        .rotationEffect(.degrees(reduceMotion ? -90 : -90 + tail * 270 + rotation * 360 + path * 90))
        .padding(tv(0.85))
    }
    .frame(width: tv(14), height: tv(14))
    .accessibilityHidden(true)
  }

  private func ease(_ progress: Double) -> Double {
    (1 - cos(progress * .pi)) / 2
  }
}

struct TVLatencyIndicator: View {
  let delay: Int?
  var testing = false
  @Environment(\.colorScheme) private var scheme
  private var failed: Bool { (delay ?? 1) < 0 }
  private var active: Int { failed ? 1 : ((delay ?? 0) >= 500 ? 2 : 3) }
  private var color: Color { failed ? TVTheme.danger : (active == 2 ? TVTheme.warning : TVTheme.success) }
  private var displayNumber: Bool { UserDefaults.standard.bool(forKey: TVLatencyDisplaySettings.displayNumberKey) }
  private var displayDelay: Int? {
    guard let delay, delay > 0 else { return delay }
    let discount = min(max(UserDefaults.standard.integer(forKey: TVLatencyDisplaySettings.discountPercentKey), 0), 90)
    return max(1, delay * (100 - discount) / 100)
  }
  var body: some View {
    Group {
      if testing { TVLatencySpinner() }
      else if delay == nil || delay == 0 { Image(systemName: "bolt.fill").font(.system(size: tv(22))).foregroundStyle(TVTheme.primary) }
      else if displayNumber {
        Text(failed ? "Timeout" : "\(displayDelay ?? delay!)ms")
          .font(TVFont.medium(12))
          .foregroundStyle(color)
          .padding(.horizontal, tv(5)).padding(.vertical, tv(3))
          .background(color.opacity(0.1), in: Capsule())
          .overlay(Capsule().strokeBorder(color.opacity(0.3), lineWidth: tv(1)))
      }
      else {
        Canvas { context, size in
          let w = size.width * 0.21
          for i in 0..<3 {
            let h = size.height * (0.36 + Double(i) * 0.29)
            let rect = CGRect(x: Double(i) * size.width * 0.33, y: size.height-h, width:w, height:h)
            context.fill(Path(roundedRect:rect,cornerRadius:w*0.42),with:.color(i < active ? color : TVTheme.textPrimary.opacity(scheme == .dark ? 0.22 : 0.14)))
          }
          if failed {
            var cross=Path();cross.move(to:CGPoint(x:size.width*0.53,y:size.height*0.52));cross.addLine(to:CGPoint(x:size.width*0.85,y:size.height*0.89));cross.move(to:CGPoint(x:size.width*0.85,y:size.height*0.52));cross.addLine(to:CGPoint(x:size.width*0.53,y:size.height*0.89))
            context.stroke(cross,with:.color(TVTheme.surface),style:StrokeStyle(lineWidth:size.width*4.5/26,lineCap:.round))
            context.stroke(cross,with:.color(color),style:StrokeStyle(lineWidth:size.width*2.3/26,lineCap:.round))
          }
        }.frame(width:tv(26*2/3),height:tv(22*2/3))
      }
    }.frame(width:tv(44),height:tv(44))
    .accessibilityLabel(tvText(testing ? "测速中" : (failed ? "超时" : "测试延迟"), testing ? "Testing" : (failed ? "Timeout" : "Test latency"), language: UserDefaults.standard.string(forKey: TVLanguage.preferenceKey) ?? "system"))
  }
}
#endif
