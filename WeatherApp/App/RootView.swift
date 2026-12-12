import SwiftUI

struct RootView: View {
    @Bindable private var coordinator: AppCoordinator

    init(coordinator: AppCoordinator) {
        self.coordinator = coordinator
    }

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            coordinator.weatherList()
                .navigationDestination(for: WeatherDetail.self) { detail in
                    coordinator.detailScreen(for: detail)
                }
        }
    }
}

#Preview {
    RootView(coordinator: AppCoordinator(service: MockWeatherService()))
}
