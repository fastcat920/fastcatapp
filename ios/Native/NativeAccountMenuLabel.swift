import SwiftUI

struct NativeAccountMenuLabel: View {
  let title: String
  let symbol: String
  @ScaledMetric(relativeTo: .body) private var symbolWidth = 24

  var body: some View {
    Label {
      Text(title).foregroundStyle(.primary).fixedSize(horizontal: false, vertical: true)
    } icon: {
      Image(systemName: symbol).foregroundStyle(Color.accentColor)
        .frame(width: symbolWidth).accessibilityHidden(true)
    }.font(.body).frame(minHeight: 44, alignment: .leading)
  }
}
