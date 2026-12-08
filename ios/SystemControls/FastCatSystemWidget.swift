import ActivityKit
import SwiftUI
import WidgetKit

@main
struct FastCatSystemWidgets: WidgetBundle {
  var body: some Widget {
    FastCatTrafficWidget()
    if #available(iOS 18, *) { FastCatVPNControl() }
  }
}

@available(iOS 18, *)
struct FastCatVPNControl: ControlWidget {
  var body: some ControlWidgetConfiguration {
    StaticControlConfiguration(
      kind: FastCatVPNSystemState.kind, provider: FastCatVPNValueProvider()
    ) { connected in
      ControlWidgetToggle("FastCat VPN", isOn: connected, action: SetFastCatVPNIntent()) { value in
        Label {
          Text(value ? "Connected" : "Disconnected")
        } icon: {
          controlLogo(connected: value)
        }
      }
    }
    .displayName("FastCat VPN")
    .description("Connect or disconnect FastCat.")
  }

  @ViewBuilder
  private func controlLogo(connected: Bool) -> some View {
    let logo = Image("FastCatControlLogo")
    if connected {
      if #available(iOS 26, *) {
        logo.symbolRenderingMode(.multicolor).symbolColorRenderingMode(.gradient)
      } else {
        logo.symbolRenderingMode(.multicolor)
      }
    } else {
      logo.symbolRenderingMode(.monochrome).foregroundStyle(.white)
    }
  }
}

@available(iOS 18, *)
private struct FastCatVPNValueProvider: ControlValueProvider {
  let previewValue = false
  func currentValue() async throws -> Bool {
    FastCatVPNSystemState.connected
  }
}

struct FastCatTrafficWidget: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: FastCatTrafficActivity.self) { context in
      HStack(alignment: .center, spacing: 12) {
        brandLogo(size: 36)
        VStack(alignment: .leading, spacing: 4) {
          HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("FastCat").font(.subheadline.bold())
            Spacer(minLength: 0)
            connectionDetail(context.state)
          }
          if context.isStale {
            Text("Speed temporarily unavailable")
              .font(.footnote)
              .foregroundStyle(.secondary)
          } else {
            ViewThatFits(in: .horizontal) {
              HStack(spacing: 16) { rates(context.state) }
              VStack(alignment: .leading, spacing: 4) { rates(context.state) }
            }
            .font(.callout)
          }
        }
      }
      .padding(16)
      .frame(maxWidth: .infinity, alignment: .leading)
      .activityBackgroundTint(lockScreenTint)
      .environment(\.locale, locale(for: context.state))
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          HStack(spacing: 6) {
            brandLogo(size: 24)
            Text("FastCat").font(.subheadline.bold())
          }
          .environment(\.locale, locale(for: context.state))
        }
        DynamicIslandExpandedRegion(.trailing) {
          connectionDetail(context.state)
            .environment(\.locale, locale(for: context.state))
        }
        DynamicIslandExpandedRegion(.bottom) {
          Group {
            if context.isStale { Text("Speed temporarily unavailable").font(.footnote) }
            else { HStack(spacing: 18) { rates(context.state) }.font(.callout) }
          }
          .environment(\.locale, locale(for: context.state))
        }
      } compactLeading: {
        brandLogo(size: 18)
      } compactTrailing: {
        if context.isStale { Image(systemName: "arrow.down") }
        else { Text(rate(context.state.down)).font(.footnote).monospacedDigit() }
      } minimal: {
        brandLogo(size: 18)
      }
    }
  }

  private var lockScreenTint: Color? {
    if #available(iOS 26, *) { return .clear }
    return nil
  }

  private func connectionDetail(_ state: FastCatTrafficActivity.ContentState) -> some View {
    HStack(spacing: 4) {
      Text("Connected")
      if let start = state.connectedSince {
        if #available(iOS 18, *) {
          Text(.currentDate, format: .stopwatch(startingAt: start, maxFieldCount: 3, maxPrecision: .seconds(1)))
            .monospacedDigit()
        } else {
          Text(timerInterval: start...Date.distantFuture, countsDown: false)
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
            .frame(width: clockWidth)
        }
      }
    }
    .font(.caption2)
    .foregroundStyle(.secondary)
    .accessibilityElement(children: .combine)
  }

  @ScaledMetric(relativeTo: .caption2) private var clockWidth: CGFloat = 55

  private func brandLogo(size: CGFloat) -> some View {
    Image("FastCatLogo").resizable().scaledToFit()
      .background(.white)
      .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
      .frame(width: size, height: size)
      .accessibilityHidden(true)
  }

  private func locale(for state: FastCatTrafficActivity.ContentState) -> Locale {
    state.localeIdentifier.map(Locale.init(identifier:)) ?? .current
  }

  @ViewBuilder
  private func rates(_ state: FastCatTrafficActivity.ContentState) -> some View {
    Label {
      Text(rate(state.up)).monospacedDigit()
    } icon: { Image(systemName: "arrow.up") }
    .accessibilityLabel("Upload speed")
    .accessibilityValue(rate(state.up))

    Label {
      Text(rate(state.down)).monospacedDigit()
    } icon: { Image(systemName: "arrow.down") }
    .accessibilityLabel("Download speed")
    .accessibilityValue(rate(state.down))
  }

  private func rate(_ bytes: Int64) -> String {
    let units = ["B", "KB", "MB", "GB"]
    var value = Double(bytes)
    var unit = 0
    while value > 1024 && unit < units.count - 1 {
      value /= 1024
      unit += 1
    }
    let number = value.formatted(.number.precision(.fractionLength(0...2)).grouping(.never))
    return "\(number) \(units[unit])/s"
  }
}
