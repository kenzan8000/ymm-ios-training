import SwiftUI

/// The weather image with the minimum and maximum temperature labels directly under it.
/// The image is a square of `side`. Each label is half of `side` wide.
struct WeatherSummaryView: View {
    let side: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "sun.max.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(.orange)
                .frame(width: side, height: side)
            HStack(spacing: 0) {
                Text("--℃")
                    .foregroundStyle(.blue)
                    .fixedSize()
                    .frame(width: side / 2)
                Text("--℃")
                    .foregroundStyle(.red)
                    .fixedSize()
                    .frame(width: side / 2)
            }
            .font(.title3)
        }
    }
}

#Preview {
    WeatherSummaryView(side: 195)
}
