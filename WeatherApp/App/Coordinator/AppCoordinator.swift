import Observation
import SwiftUI

@MainActor
@Observable
final class AppCoordinator {
    private(set) var presentedRoute: Route?
    private(set) var selectedWeather: AreaWeatherModel?

    private let service: any WeatherService

    private var selectedWeatherBinding: Binding<AreaWeatherModel?> {
        Binding(
            get: { self.selectedWeather },
            set: { model in
                if model == nil { self.closeWeather() }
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

    func openWeather(_ model: AreaWeatherModel) {
        selectedWeather = model
    }

    func closeWeather() {
        selectedWeather = nil
    }

    @ViewBuilder
    func screen(for route: Route) -> some View {
        switch route {
        case .weatherList:
            WeatherListScreen(
                viewModel: WeatherListViewModel(service: service),
                foregroundReload: ListForegroundReload(isWeatherScreenOpen: { self.selectedWeather != nil }),
                onSelect: openWeather
            )
                .fullScreenCover(item: selectedWeatherBinding) { model in
                    self.weatherScreen(for: model)
                }
        }
    }

    private func weatherScreen(for model: AreaWeatherModel) -> some View {
        WeatherScreen(viewModel: WeatherViewModel(model: model, service: service), onClose: closeWeather)
    }
}
