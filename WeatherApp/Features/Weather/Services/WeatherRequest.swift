import Foundation

/// The request body `YumemiWeather` expects.
nonisolated struct WeatherRequest: Encodable, Sendable {
    let area: String
    let date: Date
}
