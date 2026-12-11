/// The forecast for one area, as a row of the weather list.
nonisolated struct AreaWeather: Sendable, Equatable, Identifiable {
    let area: String
    let weather: Weather

    var id: String { area }
}
