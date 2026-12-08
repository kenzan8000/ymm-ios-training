import Observation

/// UI state for the weather screen.
@MainActor
@Observable
final class WeatherViewModel {
    private(set) var condition: WeatherCondition?

    private let service: any WeatherService

    init(service: any WeatherService, condition: WeatherCondition? = nil) {
        self.service = service
        self.condition = condition
    }

    func reload() async {
        if let condition = try? await service.fetchWeatherCondition(at: "Tokyo") {
            self.condition = condition
        }
    }
}
