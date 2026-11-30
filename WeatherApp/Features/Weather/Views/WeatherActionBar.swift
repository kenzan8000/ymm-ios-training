import SwiftUI

/// The Close and Reload buttons. The bar is `width` wide, so each button is centered under
/// one of the two temperature labels. Both actions are placeholders for this session.
struct WeatherActionBar: View {
    let width: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            Button("Close") {}
                .frame(width: width / 2)
            Button("Reload") {}
                .frame(width: width / 2)
        }
        .font(.body)
    }
}

#Preview {
    WeatherActionBar(width: 195)
}
