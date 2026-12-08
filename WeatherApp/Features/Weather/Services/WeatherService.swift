/// Fetches weather data. The view model depends on this protocol, never on `YumemiWeather`.
nonisolated protocol WeatherService: Sendable {
    func fetchWeatherCondition(at area: String) async throws -> WeatherCondition
}

nonisolated enum WeatherServiceError: Error, Equatable {
    /// The API rejected the request parameters.
    case invalidParameter
    /// The API failed for a reason it does not describe.
    case unknown
    /// The API returned a condition this app does not know.
    case unexpectedCondition(String)
}
