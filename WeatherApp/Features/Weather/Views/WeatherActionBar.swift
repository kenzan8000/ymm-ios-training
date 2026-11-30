import SwiftUI

/// The Close and Reload buttons. The bar is `width` wide at normal text sizes, so each button is
/// centered under one of the two temperature labels. Both actions are placeholders for this session.
struct WeatherActionBar: View {
    let width: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            // fixedSize keeps each title on one line. At large text sizes a title can be wider
            // than half of `width`, so each button is at least half and the bar grows, still centered.
            Button("Close") {}
                .fixedSize()
                .padding(.horizontal, 12)
                .frame(minWidth: width / 2)
            Button("Reload") {}
                .fixedSize()
                .padding(.horizontal, 12)
                .frame(minWidth: width / 2)
        }
        // Ignore the proposed width, so the bar is as wide as its buttons need and does not overlap.
        .fixedSize(horizontal: true, vertical: false)
        .font(.body)
    }
}

#Preview {
    WeatherActionBar(width: 195)
}
