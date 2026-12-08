#if DEBUG
import Foundation

nonisolated struct MockWeatherService: WeatherService {
    var result: Result<Weather, WeatherServiceError> = .success(.sample())

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        try result.get()
    }
}

nonisolated extension Weather {
    /// A fixed forecast for previews and tests.
    static func sample(_ condition: WeatherCondition = .sunny) -> Weather {
        Weather(
            condition: condition,
            minTemperature: Measurement(value: 7, unit: .celsius),
            maxTemperature: Measurement(value: 25, unit: .celsius)
        )
    }
}
#endif
