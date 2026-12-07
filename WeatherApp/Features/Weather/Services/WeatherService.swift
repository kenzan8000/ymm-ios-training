/// Fetches weather data. The view model depends on this protocol, never on `YumemiWeather`.
nonisolated protocol WeatherService: Sendable {
    func fetchWeatherCondition() async throws -> WeatherCondition
}

nonisolated enum WeatherServiceError: Error, Equatable {
    /// The API returned a condition this app does not know.
    case unexpectedCondition(String)
}
