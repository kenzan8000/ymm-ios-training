import Observation

/// The forecast for one area as UI state.
///
/// Built from the `AreaWeather` value the service returns. Views that share this instance update when `weather` changes.
@MainActor
@Observable
final class AreaWeatherModel: Identifiable {
    let area: String
    var weather: Weather

    var id: String { area }

    init(area: String, weather: Weather) {
        self.area = area
        self.weather = weather
    }

    convenience init(_ areaWeather: AreaWeather) {
        self.init(area: areaWeather.area, weather: areaWeather.weather)
    }
}
