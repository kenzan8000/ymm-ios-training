import Foundation

/// Fetches weather data. The view model depends on this protocol, never on `YumemiWeather`.
nonisolated protocol WeatherService: Sendable {
    func fetchWeather(at area: String, date: Date) async throws -> Weather
    /// Fetches the weather of every area the API knows.
    func fetchWeatherList(date: Date) async throws -> [AreaWeather]
}

nonisolated enum WeatherServiceError: Error, Equatable {
    /// The caller cancelled the fetch before it finished.
    case cancelled
    /// The API rejected the request parameters.
    case invalidParameter
    /// The API failed for a reason it does not describe.
    case unknown
    /// The API returned a condition this app does not know.
    case unexpectedCondition(String)
    /// The API returned JSON that is missing a field or has a field of the wrong type.
    case malformedResponse
}
