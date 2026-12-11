/// The forecast for one area, as the service returns it.
nonisolated struct AreaWeather: Sendable, Equatable {
    let area: String
    let weather: Weather
}
