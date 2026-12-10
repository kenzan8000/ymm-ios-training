import Foundation

/// The request body `YumemiWeather` expects.
nonisolated struct WeatherRequestBody: Encodable, Sendable {
    let area: String
    let date: Date
}
