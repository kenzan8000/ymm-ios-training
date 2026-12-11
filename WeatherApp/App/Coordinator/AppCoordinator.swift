import Observation
import SwiftUI

@MainActor
@Observable
final class AppCoordinator {
    private(set) var presentedRoute: Route?

    private let service: any WeatherService

    init(service: any WeatherService) {
        self.service = service
    }

    func showWeather() {
        presentedRoute = .weather
    }

    func closeWeather() {
        presentedRoute = nil
    }

    @ViewBuilder
    func screen(for route: Route) -> some View {
        switch route {
        case .weather:
            WeatherScreen(viewModel: WeatherViewModel(area: "Tokyo", service: service), onClose: closeWeather)
        }
    }
}
