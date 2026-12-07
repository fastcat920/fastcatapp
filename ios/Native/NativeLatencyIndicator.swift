import SwiftUI

/// Mirrors Flutter's LatencyIndicator: the icon always uses the measured result.
struct NativeLatencyIndicator: View {
  let delay: Int?
  let language: String
  var showUntestedIcon = false
  @AppStorage(TVLatencyDisplaySettings.displayNumberKey) private var number = false
  @AppStorage(TVLatencyDisplaySettings.discountPercentKey) private var discount = 0.0
  @Environment(\.colorScheme) private var scheme
  private var failed: Bool { (delay ?? 1) < 0 }
  private var slow: Bool { (delay ?? 0) >= 500 }
  private var color: Color {
    failed ? FCStatus.error : slow ? FCStatus.warning : FCStatus.success
  }
  var body: some View {
    Group {
      if delay == 0 {
        ProgressView().scaleEffect(0.7).frame(width: 32, height: 28)
      }
      else if delay == nil && (showUntestedIcon || !number) {
        FCFlutterIcon(name: "bolt_rounded", size: 22).frame(width: 32, height: 28)
      } else if number {
        Text(delay.map { $0 < 0 ? FCFlutterText.get("fcboardTimeout", language: language) : "\(max(1, $0 * (100 - Int(min(90, max(0, discount)))) / 100))ms" } ?? "—")
          .fcFont(.caption).foregroundStyle(delay == nil ? Color.secondary : color).fixedSize()
          .padding(.horizontal, 4).padding(.vertical, 2)
          .background(delay == nil ? Color.clear : color.opacity(0.1), in: Capsule())
          .overlay(Capsule().stroke(delay == nil ? Color.clear : color.opacity(0.3), lineWidth: 1))
      } else {
        Canvas { context, size in
          let active = failed ? 1 : slow ? 2 : 3
          let barWidth = size.width * 0.21
          for index in 0..<3 {
            let height = size.height * (0.36 + CGFloat(index) * 0.29)
            let rect = CGRect(x: CGFloat(index) * size.width * 0.33,
                              y: size.height - height, width: barWidth, height: height)
            let path = Path(roundedRect: rect, cornerRadius: barWidth * 0.42)
            context.fill(path, with: .color(index < active ? color : Color.primary.opacity(scheme == .dark ? 0.22 : 0.14)))
          }
          if failed {
            var cross = Path()
            cross.move(to: CGPoint(x: size.width * 0.53, y: size.height * 0.52))
            cross.addLine(to: CGPoint(x: size.width * 0.85, y: size.height * 0.89))
            cross.move(to: CGPoint(x: size.width * 0.85, y: size.height * 0.52))
            cross.addLine(to: CGPoint(x: size.width * 0.53, y: size.height * 0.89))
            context.stroke(cross, with: .color(scheme == .dark ? .black : .white), style: StrokeStyle(lineWidth: size.width * (4.5 / 26), lineCap: .round))
            context.stroke(cross, with: .color(color), style: StrokeStyle(lineWidth: size.width * (2.3 / 26), lineCap: .round))
          }
        }
        .frame(width: 26 * 2 / 3, height: 22 * 2 / 3)
        .frame(width: 32, height: 28, alignment: .center)
      }
    }.accessibilityHidden(true)
  }
}
