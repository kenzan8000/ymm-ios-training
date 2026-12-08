import YumemiWeather

/// The only type that calls `YumemiWeather`.
nonisolated struct LiveWeatherService: WeatherService {
    @concurrent
    func fetchWeatherCondition(at area: String) async throws -> WeatherCondition {
        let value: String
        do {
            value = try YumemiWeather.fetchWeatherCondition(at: area)
        } catch let error as YumemiWeatherError {
            switch error {
            case .invalidParameterError: throw WeatherServiceError.invalidParameter
            case .unknownError: throw WeatherServiceError.unknown
            }
        } catch {
            throw WeatherServiceError.unknown
        }
        guard let condition = WeatherCondition(rawValue: value) else {
            throw WeatherServiceError.unexpectedCondition(value)
        }
        return condition
    }
}
