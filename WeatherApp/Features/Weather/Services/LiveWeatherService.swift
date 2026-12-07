import YumemiWeather

/// The only type that calls `YumemiWeather`.
nonisolated struct LiveWeatherService: WeatherService {
    @concurrent
    func fetchWeatherCondition() async throws -> WeatherCondition {
        let value = YumemiWeather.fetchWeatherCondition()
        guard let condition = WeatherCondition(rawValue: value) else {
            throw WeatherServiceError.unexpectedCondition(value)
        }
        return condition
    }
}
