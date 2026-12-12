import Foundation
import Observation

@MainActor
@Observable
final class WeatherListViewModel {
    /// Where the list is in loading. A load that fails or is cancelled still ends in `loaded`.
    enum Phase {
        case idle
        case loading
        case loaded
    }

    /// The weather of each area, in the order the service returns it.
    private(set) var rows: [AreaWeatherModel]
    private(set) var phase: Phase

    var alertError: WeatherServiceError? {
        error == .cancelled ? nil : error
    }

    private var error: WeatherServiceError?

    private let service: any WeatherService

    init(
        service: any WeatherService,
        rows: [AreaWeatherModel] = [],
        error: WeatherServiceError? = nil,
        phase: Phase = .idle
    ) {
        self.service = service
        self.rows = rows
        self.error = error
        self.phase = phase
    }

    /// Loads only while the list has never loaded, so appearing again does not fetch.
    func loadIfIdle() async {
        guard phase == .idle else { return }
        await load()
    }

    func load() async {
        switch phase {
        case .loading: return
        case .idle, .loaded: break
        }
        phase = .loading
        defer { phase = .loaded }
        do {
            let areaWeathers = try await service.fetchWeatherList(date: Date())
            rows = areaWeathers.map(updatedModel(for:))
            error = nil
        } catch {
            self.error = (error as? WeatherServiceError) ?? .unknown
        }
    }

    func dismissError() {
        error = nil
    }

    private func updatedModel(for areaWeather: AreaWeather) -> AreaWeatherModel {
        guard let model = rows.first(where: { $0.area == areaWeather.area }) else {
            return AreaWeatherModel(areaWeather)
        }
        model.weather = areaWeather.weather
        return model
    }
}
