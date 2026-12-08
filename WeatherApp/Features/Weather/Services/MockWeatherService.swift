#if DEBUG
nonisolated struct MockWeatherService: WeatherService {
    var result: Result<WeatherCondition, WeatherServiceError> = .success(.sunny)

    func fetchWeatherCondition(at area: String) async throws -> WeatherCondition {
        try result.get()
    }
}
#endif
