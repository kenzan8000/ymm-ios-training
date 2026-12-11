import Foundation
import Observation

@MainActor
@Observable
final class WeatherListViewModel {
    /// The weather of each area, in the order the service returns it.
    private(set) var rows: [AreaWeather]
    /// Whether a load is in flight.
    private(set) var isLoading: Bool

    var alertError: WeatherServiceError? {
        error == .cancelled ? nil : error
    }

    private var error: WeatherServiceError?

    private let service: any WeatherService

    init(
        service: any WeatherService,
        rows: [AreaWeather] = [],
        error: WeatherServiceError? = nil,
        isLoading: Bool = false
    ) {
        self.service = service
        self.rows = rows
        self.error = error
        self.isLoading = isLoading
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            rows = try await service.fetchWeatherList(date: Date())
            error = nil
        } catch {
            self.error = (error as? WeatherServiceError) ?? .unknown
        }
    }

    func dismissError() {
        error = nil
    }
}
