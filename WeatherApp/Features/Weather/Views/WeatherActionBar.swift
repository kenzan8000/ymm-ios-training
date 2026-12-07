import SwiftUI

/// The Close and Reload buttons, each centered under one of the temperature labels.
struct WeatherActionBar: View {
    let width: CGFloat
    var onClose: () -> Void = {}
    var onReload: () -> Void = {}

    @ScaledMetric(relativeTo: .body) private var buttonInset: CGFloat = 12

    var body: some View {
        HStack(spacing: 0) {
            // At large text sizes a title can be wider than half of `width`. fixedSize stops it
            // from wrapping, and minWidth lets the bar grow instead of overlapping.
            Button("Close", action: onClose)
                .fixedSize()
                .padding(.horizontal, buttonInset)
                .frame(minWidth: width / 2)
            Button("Reload", action: onReload)
                .fixedSize()
                .padding(.horizontal, buttonInset)
                .frame(minWidth: width / 2)
        }
        .fixedSize(horizontal: true, vertical: false)
        .font(.body)
    }
}

#Preview {
    WeatherActionBar(width: 195)
}
