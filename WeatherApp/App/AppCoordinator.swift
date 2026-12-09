import Observation
import SwiftUI

@MainActor
@Observable
final class AppCoordinator {
    var path: [Route] = []

    private let service: any WeatherService

    init(service: any WeatherService) {
        self.service = service
    }

    func showWeather() {
        path.append(.weather)
    }

    func closeWeather() {
        path.removeAll()
    }

    @ViewBuilder
    func destination(for route: Route) -> some View {
        switch route {
        case .weather:
            WeatherScreen(viewModel: WeatherViewModel(service: service), onClose: closeWeather)
        }
    }
}
