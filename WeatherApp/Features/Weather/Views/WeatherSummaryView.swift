import SwiftUI

/// The weather image with the minimum and maximum temperature labels directly under it.
struct WeatherSummaryView: View {
    let weather: Weather?

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay { icon }
            HStack(spacing: 0) {
                Text(weather?.minTemperatureText ?? "--")
                    .foregroundStyle(.blue)
                    .fixedSize()
                    .frame(maxWidth: .infinity)
                Text(weather?.maxTemperatureText ?? "--")
                    .foregroundStyle(.red)
                    .fixedSize()
                    .frame(maxWidth: .infinity)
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
        }
    }
}

#Preview("Empty") {
    WeatherSummaryView(weather: nil)
        .frame(width: 195)
}

#Preview("Sunny") {
    WeatherSummaryView(weather: .sample(.sunny))
        .frame(width: 195)
}

#Preview("Cloudy") {
    WeatherSummaryView(weather: .sample(.cloudy))
        .frame(width: 195)
}

#Preview("Rainy") {
    WeatherSummaryView(weather: .sample(.rainy))
        .frame(width: 195)
}
