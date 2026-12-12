import Observation
import SwiftUI

@MainActor
@Observable
final class AppCoordinator {
    var presentedRoute: Route? {
        didSet {
            if presentedRoute == nil {
                path = []
            }
        }
    }

    var path: [WeatherDetail] = []

    private let service: any WeatherService
    private let listViewModel: WeatherListViewModel

    init(service: any WeatherService) {
        self.service = service
        self.listViewModel = WeatherListViewModel(service: service)
    }

    func showWeatherList() {
        presentedRoute = .weatherList
    }

    func closeWeatherList() {
        presentedRoute = nil
    }

    func openDetail(_ model: AreaWeatherModel) {
        path = [WeatherDetail(area: model.area)]
    }

    func closeWeather() {
        path = []
    }

    @ViewBuilder
    func screen(for route: Route) -> some View {
        switch route {
        case .weatherList:
            WeatherListScreen(
                viewModel: listViewModel,
                foregroundReload: ListForegroundReload(isWeatherScreenOpen: { !self.path.isEmpty }),
                onSelect: openDetail
            )
        }
    }

    @ViewBuilder
    func detailScreen(for detail: WeatherDetail) -> some View {
        if let model = listViewModel.rows.first(where: { $0.area == detail.area }) {
            WeatherScreen(
                viewModel: WeatherViewModel(model: model, service: service),
                onClose: closeWeather
            )
        }
    }
}
