import SwiftUI

/// One area of the weather list: the condition icon, the area name, and the minimum and maximum temperatures.
struct WeatherListRow: View {
    let model: AreaWeatherModel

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
            Image(model.weather.condition.image)
                .resizable()
                .scaledToFit()
                .foregroundStyle(model.weather.condition.tint)
                .frame(width: iconSize.medium, height: iconSize.medium)
            Text(model.area)
        }
    }

    private var temperatures: some View {
        HStack(spacing: stepSpacing.medium) {
            Text(model.weather.minTemperatureText)
                .foregroundStyle(.blue)
            Text(model.weather.maxTemperatureText)
                .foregroundStyle(.red)
        }
    }
}

#Preview("Sunny") {
    WeatherListRow(model: AreaWeatherModel(area: "Tokyo", weather: .sample(.sunny)))
        .padding()
}

#Preview("Cloudy") {
    WeatherListRow(model: AreaWeatherModel(area: "Osaka", weather: .sample(.cloudy)))
        .padding()
}

#Preview("Rainy") {
    WeatherListRow(model: AreaWeatherModel(area: "Sapporo", weather: .sample(.rainy)))
        .padding()
}

#Preview("Large text") {
    WeatherListRow(model: AreaWeatherModel(area: "Kagoshima", weather: .sample()))
        .padding()
        .dynamicTypeSize(.accessibility3)
}
