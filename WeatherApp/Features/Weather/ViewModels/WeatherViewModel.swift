import Observation

/// UI state for the weather screen.
@MainActor
@Observable
final class WeatherViewModel {
    // TODO: Replace with the selected area once the list screen exists (session 13).
    private static let area = "Tokyo"

    /// The weather shown on screen.
    private(set) var condition: WeatherCondition?
    /// Why the last reload failed.
    private(set) var error: WeatherServiceError?

    private let service: any WeatherService

    init(
        service: any WeatherService,
        condition: WeatherCondition? = nil,
        error: WeatherServiceError? = nil
    ) {
        self.service = service
        self.condition = condition
        self.error = error
    }

    func reload() async {
        error = nil
        do {
            condition = try await service.fetchWeatherCondition(at: Self.area)
        } catch {
            self.error = (error as? WeatherServiceError) ?? .unknown
        }
    }

    func dismissError() {
        error = nil
    }
}
