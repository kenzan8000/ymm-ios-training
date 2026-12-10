import Foundation
import Observation

/// UI state for the weather screen.
@MainActor
@Observable
final class WeatherViewModel {
    // TODO: Replace with the selected area once the list screen exists (session 13).
    private static let area = "Tokyo"

    /// The weather shown on screen.
    private(set) var weather: Weather?
    /// Whether a reload is in flight.
    private(set) var isLoading: Bool

    var alertError: WeatherServiceError? {
        error == .cancelled ? nil : error
    }

    private var error: WeatherServiceError?

    private let service: any WeatherService

    init(
        service: any WeatherService,
        weather: Weather? = nil,
        error: WeatherServiceError? = nil,
        isLoading: Bool = false
    ) {
        self.service = service
        self.weather = weather
        self.error = error
        self.isLoading = isLoading
    }

    func reload() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            weather = try await service.fetchWeather(at: Self.area, date: Date())
            error = nil
        } catch {
            self.error = (error as? WeatherServiceError) ?? .unknown
        }
    }

    func dismissError() {
        error = nil
    }
}
