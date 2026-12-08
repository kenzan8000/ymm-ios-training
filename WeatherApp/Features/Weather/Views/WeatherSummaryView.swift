import SwiftUI

/// The weather image with the minimum and maximum temperature labels directly under it.
struct WeatherSummaryView: View {
    let condition: WeatherCondition?
    let side: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            icon
                .frame(width: side, height: side)
            HStack(spacing: 0) {
                // TODO: Show real temperatures as Measurement<UnitTemperature> so the unit follows the region (session 4).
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

    // No condition yet: keep the space, draw nothing.
    @ViewBuilder private var icon: some View {
        if let condition {
            Image(condition.image)
                .resizable()
                .scaledToFit()
                .foregroundStyle(condition.tint)
        } else {
            Color.clear
        }
    }
}

#Preview("Empty") {
    WeatherSummaryView(condition: nil, side: 195)
}

#Preview("Sunny") {
    WeatherSummaryView(condition: .sunny, side: 195)
}

#Preview("Cloudy") {
    WeatherSummaryView(condition: .cloudy, side: 195)
}

#Preview("Rainy") {
    WeatherSummaryView(condition: .rainy, side: 195)
}
