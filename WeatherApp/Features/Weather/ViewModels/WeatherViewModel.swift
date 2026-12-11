import Foundation
import Observation

/// UI state for the weather screen.
@MainActor
@Observable
final class WeatherViewModel {
    /// The weather shown on screen.
    private(set) var weather: Weather?
    /// Whether a reload is in flight.
    private(set) var isLoading: Bool

    var alertError: WeatherServiceError? {
        error == .cancelled ? nil : error
    }

    private var error: WeatherServiceError?

    private let area: String
    private let service: any WeatherService

    init(
        area: String,
        service: any WeatherService,
        weather: Weather? = nil,
        error: WeatherServiceError? = nil,
        isLoading: Bool = false
    ) {
        self.area = area
        self.service = service
        self.weather = weather
        self.error = error
        self.isLoading = isLoading
    }

    /// Reloads only when there is no weather yet, so a screen opened with a forecast does not refetch it.
    func reloadIfEmpty() async {
        guard weather == nil else { return }
        await reload()
    }

    func reload() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            weather = try await service.fetchWeather(at: area, date: Date())
            error = nil
        } catch {
            self.error = (error as? WeatherServiceError) ?? .unknown
        }
    }

    func dismissError() {
        error = nil
    }
}
