#if DEBUG
import Foundation

nonisolated struct MockWeatherService: WeatherService {
    var result: Result<Weather, WeatherServiceError> = .success(.sample())
    var listResult: Result<[AreaWeather], WeatherServiceError> = .success(AreaWeather.samples)

    func fetchWeather(at area: String, date: Date) async throws -> Weather {
        try result.get()
    }

    func fetchWeatherList(date: Date) async throws -> [AreaWeather] {
        try listResult.get()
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

nonisolated extension AreaWeather {
    static let samples = [
        AreaWeather(area: "Tokyo", weather: .sample(.sunny)),
        AreaWeather(area: "Osaka", weather: .sample(.cloudy)),
        AreaWeather(area: "Sapporo", weather: .sample(.rainy))
    ]
}

extension AreaWeatherModel {
    static var samples: [AreaWeatherModel] {
        AreaWeather.samples.map(AreaWeatherModel.init)
    }
}
#endif
