import SwiftUI

struct RootView: View {
    private let coordinator: AppCoordinator

    init(coordinator: AppCoordinator) {
        self.coordinator = coordinator
    }

    var body: some View {
        LaunchView()
            .fullScreenCover(item: presentedRoute) { route in
                coordinator.screen(for: route)
            }
            .onAppear { coordinator.showWeatherList() }
    }

    private var presentedRoute: Binding<Route?> {
        Binding(
            get: { coordinator.presentedRoute },
            set: { route in
                if route == nil { coordinator.closeWeatherList() }
            }
        )
    }
}

#Preview {
    RootView(coordinator: AppCoordinator(service: MockWeatherService()))
}
