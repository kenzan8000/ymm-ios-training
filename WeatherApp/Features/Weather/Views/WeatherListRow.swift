import SwiftUI

/// One area of the weather list: the condition icon, the area name, and the minimum and maximum temperatures.
struct WeatherListRow: View {
    let areaWeather: AreaWeather

    private let stepSpacing = StepSpacing()
    private let iconSize = IconSize()

    var body: some View {
        // Falls back to the temperatures under the name when the name and temperatures do not fit on one line.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: stepSpacing.medium) {
                iconAndName
                Spacer()
                temperatures
            }
            VStack(alignment: .leading, spacing: stepSpacing.medium) {
                iconAndName
                temperatures
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var iconAndName: some View {
        HStack(spacing: stepSpacing.medium) {
            Image(areaWeather.weather.condition.image)
                .resizable()
                .scaledToFit()
                .foregroundStyle(areaWeather.weather.condition.tint)
                .frame(width: iconSize.medium, height: iconSize.medium)
            Text(areaWeather.area)
        }
    }

    private var temperatures: some View {
        HStack(spacing: stepSpacing.medium) {
            Text(areaWeather.weather.minTemperatureText)
                .foregroundStyle(.blue)
            Text(areaWeather.weather.maxTemperatureText)
                .foregroundStyle(.red)
        }
    }
}

#Preview("Sunny") {
    WeatherListRow(areaWeather: AreaWeather(area: "Tokyo", weather: .sample(.sunny)))
        .padding()
}

#Preview("Cloudy") {
    WeatherListRow(areaWeather: AreaWeather(area: "Osaka", weather: .sample(.cloudy)))
        .padding()
}

#Preview("Rainy") {
    WeatherListRow(areaWeather: AreaWeather(area: "Sapporo", weather: .sample(.rainy)))
        .padding()
}

#Preview("Large text") {
    WeatherListRow(areaWeather: AreaWeather(area: "Kagoshima", weather: .sample()))
        .padding()
        .dynamicTypeSize(.accessibility3)
}
