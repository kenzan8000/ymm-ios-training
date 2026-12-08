import SwiftUI

/// The weather image with the minimum and maximum temperature labels directly under it.
struct WeatherSummaryView: View {
    let weather: Weather?
    let side: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            icon
                .frame(width: side, height: side)
            HStack(spacing: 0) {
                Text(weather?.minTemperatureText ?? "--")
                    .foregroundStyle(.blue)
                    .fixedSize()
                    .frame(width: side / 2)
                Text(weather?.maxTemperatureText ?? "--")
                    .foregroundStyle(.red)
                    .fixedSize()
                    .frame(width: side / 2)
            }
            .font(.title3)
        }
    }

    @ViewBuilder private var icon: some View {
        if let condition = weather?.condition {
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
    WeatherSummaryView(weather: nil, side: 195)
}

#Preview("Sunny") {
    WeatherSummaryView(weather: .sample(.sunny), side: 195)
}

#Preview("Cloudy") {
    WeatherSummaryView(weather: .sample(.cloudy), side: 195)
}

#Preview("Rainy") {
    WeatherSummaryView(weather: .sample(.rainy), side: 195)
}
