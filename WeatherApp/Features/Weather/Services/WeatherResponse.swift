import Foundation

/// The response body `YumemiWeather` returns.
nonisolated struct WeatherResponse: Decodable, Sendable {
    let weatherCondition: String
    let minTemperature: Int
    let maxTemperature: Int
}
