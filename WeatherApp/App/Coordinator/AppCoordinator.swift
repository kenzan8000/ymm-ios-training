import Observation
import SwiftUI

@MainActor
@Observable
final class AppCoordinator {
    private(set) var presentedRoute: Route?
    private(set) var selectedWeather: AreaWeather?

    private let service: any WeatherService

    private var selectedWeatherBinding: Binding<AreaWeather?> {
        Binding(
            get: { self.selectedWeather },
            set: { areaWeather in
                if areaWeather == nil { self.closeWeather() }
            }
        )
    }

    init(service: any WeatherService) {
        self.service = service
    }

    func showWeatherList() {
        presentedRoute = .weatherList
    }

    func closeWeatherList() {
        presentedRoute = nil
        selectedWeather = nil
    }

    func openWeather(_ areaWeather: AreaWeather) {
        selectedWeather = areaWeather
    }

    func closeWeather() {
        selectedWeather = nil
    }

    @ViewBuilder
    func screen(for route: Route) -> some View {
        switch route {
        case .weatherList:
            WeatherListScreen(viewModel: WeatherListViewModel(service: service), onSelect: openWeather)
                .fullScreenCover(item: selectedWeatherBinding) { areaWeather in
                    self.weatherScreen(for: areaWeather)
                }
        }
    }

    private func weatherScreen(for areaWeather: AreaWeather) -> some View {
        let viewModel = WeatherViewModel(area: areaWeather.area, service: service, weather: areaWeather.weather)
        return WeatherScreen(viewModel: viewModel, onClose: closeWeather)
    }
}
