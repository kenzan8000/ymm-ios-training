import Foundation

/// The request body `YumemiWeather` expects for the weather list. An empty `areas` asks for every area.
nonisolated struct WeatherListRequestBody: Encodable, Sendable {
    let areas: [String]
    let date: Date
}
