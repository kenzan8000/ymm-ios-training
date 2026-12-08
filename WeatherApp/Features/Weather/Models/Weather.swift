import Foundation

/// The forecast the API reports for one area.
nonisolated struct Weather: Sendable, Equatable {
    let condition: WeatherCondition
    let minTemperature: Measurement<UnitTemperature>
    let maxTemperature: Measurement<UnitTemperature>
}
