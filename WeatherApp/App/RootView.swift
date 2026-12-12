import SwiftUI

struct RootView: View {
    @Bindable private var coordinator: AppCoordinator

    init(coordinator: AppCoordinator) {
        self.coordinator = coordinator
    }

    var body: some View {
        LaunchView()
            .fullScreenCover(item: $coordinator.presentedRoute) { route in
                NavigationStack(path: $coordinator.path) {
                    coordinator.screen(for: route)
                        .navigationDestination(for: WeatherDetail.self) { detail in
                            coordinator.detailScreen(for: detail)
                        }
                }
            }
            .onAppear { coordinator.showWeatherList() }
    }
}

#Preview {
    RootView(coordinator: AppCoordinator(service: MockWeatherService()))
}
